---@diagnostic disable: undefined-global
-- Shared helpers for every place the bridge sits inside upstream's runtime
-- call path, plus the data-mutation helpers:
--   IsTranslatable / TranslateIfNeeded / SafeTranslate
--                     — secret-safe "is this ours to translate" gate and a
--                       resolver call that can never throw.
--   WrapMethodArgs / WrapMethodReturns
--                     — transparent method replacement that rewrites
--                       display arguments / return values.
--   HookMethodPost    — yield-safe post-hook for upstream Lua methods.
--   StashOriginal     — remember the upstream value (resolver side table)
--                       before mutating row[field].
--   RegisterPostInit  — register ADDON_LOADED + optional PLAYER_LOGIN +
--                       PLAYER_ENTERING_WORLD-firstPEW handlers in one call.
--
-- Wrapper contract (Tools/_wrapper_contract.lua enforces it): upstream sees
-- the same argument count including nil holes, the same `self`, the
-- original runs exactly once and outside any pcall (so its errors and its
-- coroutine yields pass straight through), every return value comes back,
-- caller tables are cloned, never mutated, and secret values are never
-- compared, measured, concatenated or indexed.

local _, ns = ...

ns.Patches = ns.Patches or {}

-- One secret detector for the whole addon: the resolver's (loaded before
-- Patches). Core/Init's copy only covers the Core files' load window.
if type(ns.Resolver) == "table" and type(ns.Resolver.IsSecret) == "function" then
    ns.IsSecret = ns.Resolver.IsSecret
end
local IsSecret = ns.IsSecret
local unpack, select, pcall = unpack, select, pcall

-- ── Gates ────────────────────────────────────────────────────────────
-- Every translation key holds a byte >= 0x80; ASCII text (which is what an
-- English client already shows) is never ours to touch.
local function IsTranslatable(value)
    if IsSecret(value) or type(value) ~= "string" then return false end
    return value:find("[\128-\255]") ~= nil
end

-- Upstream payloads are plain tables, but a forbidden (secret) table
-- errors on any index, so check before reading fields.
local function CanReadTable(t)
    if type(t) ~= "table" or IsSecret(t) then return false end
    local probe = canaccesstable
    if type(probe) == "function" then
        local ok, readable = pcall(probe, t)
        return ok and readable == true
    end
    return true
end

local function SafeTranslate(text)
    if not IsTranslatable(text) then return text end
    local R = ns.Resolver
    local fn = type(R) == "table" and R.DisplayText or nil
    if type(fn) ~= "function" then return text end
    local ok, out = pcall(fn, text)
    if ok and not IsSecret(out) and type(out) == "string" and out ~= "" then return out end
    return text
end

-- Translated string, or nil when nothing would change (lets rewrites skip
-- the clone in the common already-English case).
local function TranslateIfNeeded(value)
    if not IsTranslatable(value) then return nil end
    local out = SafeTranslate(value)
    if out ~= value then return out end
    return nil
end

ns.IsTranslatable = IsTranslatable
ns.CanReadTable = CanReadTable
ns.SafeTranslate = SafeTranslate
ns.TranslateIfNeeded = TranslateIfNeeded

function ns.Patches.ShallowCopy(src)
    local out = {}
    for k, v in pairs(src) do out[k] = v end
    return out
end

-- ── Transparent method replacement ───────────────────────────────────
-- Installed (owner, method, label) triples; weak so a discarded upstream
-- table does not pin anything.
local installed = setmetatable({}, { __mode = "k" })
local warned = {}

local function WarnOnce(label, err)
    if warned[label] then return end
    warned[label] = true
    ns.Warn(label .. ": " .. ns.SafeText(err))
end

local function Claim(owner, method, label)
    if type(owner) ~= "table" or type(method) ~= "string" then return nil end
    local orig = owner[method]
    if type(orig) ~= "function" then return nil end
    local byOwner = installed[owner]
    if not byOwner then byOwner = {}; installed[owner] = byOwner end
    local key = method .. "\0" .. tostring(label)
    if byOwner[key] then return nil end
    byOwner[key] = true
    return orig
end

-- rewrite(...) runs in pcall and returns `changed, r1, ..., rk`; when
-- changed is true, positions 1..min(n, k) take r1..rk and every other
-- position (extra varargs, trailing nils) keeps the caller's value. Any
-- error or a non-true `changed` means "use the originals".
local function Replacements(label, ok, changed, ...)
    if not ok then
        WarnOnce(label, changed)
        return nil
    end
    if changed ~= true then return nil end
    return { n = select("#", ...), ... }
end

local function Rewritten(label, rewrite, ...)
    local rep = Replacements(label, pcall(rewrite, ...))
    if not rep then return nil end
    local n = select("#", ...)
    local out = { ... }
    local covered = rep.n < n and rep.n or n
    for i = 1, covered do out[i] = rep[i] end
    return out, n
end

-- Pre-call rewrite of display arguments. Returns true when installed.
function ns.WrapMethodArgs(label, owner, method, rewrite)
    if type(rewrite) ~= "function" then return false end
    local orig = Claim(owner, method, label)
    if not orig then return false end
    owner[method] = function(...)
        local out, n = Rewritten(label, rewrite, ...)
        if out then return orig(unpack(out, 1, n)) end
        return orig(...)
    end
    return true
end

-- Post-call rewrite of return values. rewrite(callArgs, ...returns) gets
-- the call's arguments packed as { n = count, ... } (read-only) so it can
-- tell what upstream produced from what the caller passed in; its
-- `changed, r1..r4` apply to the returns. Returns true when installed.
function ns.WrapMethodReturns(label, owner, method, rewrite)
    if type(rewrite) ~= "function" then return false end
    local orig = Claim(owner, method, label)
    if not orig then return false end
    local function bound(callArgs)
        return function(...) return rewrite(callArgs, ...) end
    end
    local function finish(callArgs, ...)
        local out, n = Rewritten(label, bound(callArgs), ...)
        if out then return unpack(out, 1, n) end
        return ...
    end
    owner[method] = function(...)
        local callArgs = { n = select("#", ...), ... }
        return finish(callArgs, orig(...))
    end
    return true
end

-- ── HookMethodPost ───────────────────────────────────────────────────
-- In combat a render hook can fire every frame; identical calls collapse
-- into one deferred callback per argument shape, and the number of shapes
-- per callback is capped (the combat queue is capped as well).
local MAX_PENDING_SHAPES = 16
local pendingPost = setmetatable({}, { __mode = "k" })

local function SameShape(a, b)
    if a.n ~= b.n then return false end
    for i = 1, a.n do
        local x, y = a[i], b[i]
        if IsSecret(x) or IsSecret(y) then return false end
        if not rawequal(x, y) then return false end
    end
    return true
end

local function RemovePending(list, args)
    for i = #list, 1, -1 do
        if list[i] == args then table.remove(list, i); return end
    end
end

local function RunPost(label, callback, args)
    if not ns.InCombat() then
        local ok, err = pcall(callback, unpack(args, 1, args.n))
        if not ok then ns.Warn("HookMethodPost(" .. ns.SafeText(label) .. "): " .. ns.SafeText(err)) end
        return
    end
    local list = pendingPost[callback]
    if not list then list = {}; pendingPost[callback] = list end
    for i = 1, #list do
        if SameShape(list[i], args) then return end
    end
    if #list >= MAX_PENDING_SHAPES then return end
    list[#list + 1] = args
    local _, queued = ns.RunSafe(label, function()
        RemovePending(list, args)
        callback(unpack(args, 1, args.n))
    end)
    if not queued then RemovePending(list, args) end
end

-- ns.HookMethodPost(label, owner, method, callback) -> bool
-- hooksecurefunc inserts a C frame, so a hooked method that yields inside
-- a coroutine (ExwindTools.UI:StartFrameTask bodies, formerly LibAsync)
-- dies with "attempt to yield across metamethod/C-call boundary". A plain
-- Lua wrapper is transparent to yields: the coroutine suspends and resumes
-- through it and the callback fires once the original returns. Methods
-- that only *schedule* a frame task return before the task body runs, so
-- "post" means "after the call", not "after the deferred render".
-- Use this for upstream Lua methods; hooksecurefunc stays fine for C
-- widget methods and load-time seams.
function ns.HookMethodPost(label, owner, method, callback)
    if type(owner) ~= "table"
       or type(owner[method]) ~= "function"
       or type(callback) ~= "function" then
        return false
    end
    local orig = owner[method]
    local function finish(args, ...)
        RunPost(label, callback, args)
        return ...
    end
    owner[method] = function(...)
        local args = { n = select("#", ...), ... }
        return finish(args, orig(...))
    end
    return true
end

-- ── Data-mutation helpers ────────────────────────────────────────────
-- Originals live in the resolver's weak side table, never as extra fields
-- on upstream rows (upstream iterates/serialises some of them).
function ns.Patches.StashOriginal(row, field)
    local R = ns.Resolver
    if type(R) == "table" and type(R.StashOriginal) == "function" then
        R.StashOriginal(row, field)
    end
end

-- ns.Patches.RegisterPostInit { deps = ..., apply = ... [, login, afterPEW] }
--   deps      string | array of lowercase target-addon names
--   apply     function called for each fire (must be marker-guarded internally)
--   login     register OnPlayerLogin too (default false)
--   afterPEW  register OnPlayerEnteringWorld(firstPEW) too (default true)
function ns.Patches.RegisterPostInit(opts)
    if type(opts) ~= "table" or type(opts.apply) ~= "function" then return end
    local apply = opts.apply

    local deps = opts.deps
    if type(deps) == "string" then deps = { deps } end
    if type(deps) == "table" then
        for _, dep in ipairs(deps) do
            if type(dep) == "string" and dep ~= "" then
                ns.OnAddonLoaded(dep, apply)
            end
        end
    end

    if opts.login then
        ns.OnPlayerLogin(apply)
    end

    if opts.afterPEW ~= false then
        ns.OnPlayerEnteringWorld(function(firstPEW)
            if firstPEW then apply() end
        end)
    end
end

-- The resolver builds its sorted key index on first use; that is a
-- multi-thousand-key sort we want at login, not on the first zh string
-- that reaches a display wrapper mid-pull.
ns.OnPlayerEnteringWorld(function(firstPEW)
    if not firstPEW or ns.InCombat() then return end
    SafeTranslate("\228\184\128")
end)
