---@diagnostic disable: undefined-global
-- Settings-scope primitives shared by every display-layer text/font pass.
--
-- Upstream's frame pools are shared between settings-page previews and the
-- live combat displays: a RuntimeTextWidget leased to a settings preview is
-- released and re-leased to a timer bar, BunBar or nameplate icon, where it
-- receives secret values via SetSecretText. A permanent SetText hook or a
-- font override installed on such an object while it sat in a preview
-- would follow it into combat. So the scope here is strict and fail-closed:
--
--   * only descendants of the known settings-panel roots are in scope;
--   * a subtree is pruned at any renderer object (TextWidget, preview dock,
--     preview flag) and at any pooled frame whose pool is not a known
--     settings-widget pool — an unknown pool is treated as runtime;
--   * EditBoxes and everything beneath them are never touched;
--   * secret values are detected before any compare/len/pattern;
--   * nothing runs in combat — the post-combat walk catches up instead.
--
-- Per-object state lives in weak-keyed tables rather than fields on upstream
-- frames, so we never write into objects we do not own.
--
-- Cost model: the walk visits thousands of regions on the Boss page, so
-- verdicts are cached where they cannot go stale — object type per object
-- (immutable), pool verdict per pool *name* (the lease is re-read live:
-- ExwindFactory:Release clears _fromPool and Acquire sets it again, so a
-- re-leased frame is re-classified on its next visit) — and pcall is used
-- once per frame, never per region.

local _, ns = ...

ns.UI = ns.UI or {}

local Scope = {}
ns.UI.Scope = Scope

local MAX_ANCESTRY = 40

-- Names that mark a pool as preview/runtime even if a broader settings
-- pattern below would match (e.g. EXUI.SettingsV2.TexturePreview,
-- CompositePreviewCanvas).
local RUNTIME_POOL_PATTERNS = {
    "Preview",
    "^Runtime",
    "Nameplate",
}

-- Pools that only ever back settings widgets (enumerated from upstream's
-- InitPool/InitCompositePool/Acquire sites). Anything pooled and not
-- matching here (Runtime*, EXUIStandardPreview*, ExBoss_BunBarNode,
-- ExBoss_TrashCDNameplateIcon, ExTargetAlertBar, MythicIconOverlay, the M+
-- statistics frame's StatRow/RunRow/IconTextCard, ...) is pruned.
local SETTINGS_POOL_PATTERNS = {
    "^EXUI%.",
    "^Grid",
    "^Composite",
    "SettingsGroup",
    "^StandardTimerBarAlertIconsGroup$",
    "^ExBoss%.Home",
    "^SimpleFrame$",
}

local _poolVerdict = {}      -- pool name -> "pooled" | "renderer"
local _kindCache = setmetatable({}, { __mode = "k" })   -- obj -> type or false

-- issecretvalue is a predicate over any value and does not raise, so it is
-- called directly on the hot path; a missing global means no secrets exist.
local function IsSecret(value)
    local probe = issecretvalue
    if type(probe) ~= "function" then return false end
    return probe(value) == true
end
Scope.IsSecret = IsSecret

local function InCombat()
    return type(ns.InCombat) == "function" and ns.InCombat() == true
end
Scope.InCombat = InCombat

local function SafeMethod(obj, method, ...)
    if type(obj) ~= "table" then return nil end
    local fn = obj[method]
    if type(fn) ~= "function" then return nil end
    local ok, a, b, c, d = pcall(fn, obj, ...)
    if not ok then return nil end
    return a, b, c, d
end
Scope.SafeMethod = SafeMethod

-- An object's type never changes; probe it once.
local function ObjectType(obj)
    local cached = _kindCache[obj]
    if cached ~= nil then return cached or nil end
    if type(obj) ~= "table" then return nil end
    local t = SafeMethod(obj, "GetObjectType")
    if IsSecret(t) or type(t) ~= "string" then t = false end
    _kindCache[obj] = t
    return t or nil
end
Scope.ObjectType = ObjectType

local function IsEditBox(obj)
    return ObjectType(obj) == "EditBox"
end
Scope.IsEditBox = IsEditBox

-- Current text of a known FontString as a plain string, or nil when
-- absent/secret. FontString:GetText returns nothing rather than raising
-- when the text is inaccessible, so no pcall is needed.
local function PlainText(fs)
    local getter = type(fs) == "table" and fs.GetText
    if type(getter) ~= "function" then return nil end
    local text = getter(fs)
    if IsSecret(text) or type(text) ~= "string" or text == "" then return nil end
    return text
end
Scope.PlainText = PlainText

local function IsSettingsPool(name)
    if type(name) ~= "string" or name == "" then return false end
    local verdict = _poolVerdict[name]
    if verdict == nil then
        verdict = "renderer"
        local denied = false
        for i = 1, #RUNTIME_POOL_PATTERNS do
            if name:find(RUNTIME_POOL_PATTERNS[i]) then denied = true break end
        end
        if not denied then
            for i = 1, #SETTINGS_POOL_PATTERNS do
                if name:find(SETTINGS_POOL_PATTERNS[i]) then verdict = "pooled" break end
            end
        end
        _poolVerdict[name] = verdict
    end
    return verdict == "pooled"
end
Scope.IsSettingsPool = IsSettingsPool

local function PreviewRoots()
    local ET = _G.ExwindTools
    local EXUI = type(ET) == "table" and rawget(ET, "UI") or nil
    if type(EXUI) ~= "table" then return nil, nil end
    return rawget(EXUI, "ModulePreviewDock"), rawget(EXUI, "ModulePreviewShell")
end

-- rawget: these flags are plain Lua fields upstream sets on its own frames.
-- Raises only on a forbidden table; callers wrap it (once per frame).
local function ClassifyFrameUnsafe(frame, dock, shell)
    if rawget(frame, "_isEXUITextWidget") then return "renderer" end
    if rawget(frame, "_isPreview") == true then return "renderer" end
    if frame == dock or frame == shell then return "renderer" end
    local pool = rawget(frame, "_fromPool")
    if pool ~= nil then
        if IsSettingsPool(pool) then return "pooled" end
        return "renderer"
    end
    return "plain"
end

-- "renderer" | "pooled" (settings pool) | "plain"
function Scope.ClassifyFrame(frame)
    if type(frame) ~= "table" then return "renderer" end
    local dock, shell = PreviewRoots()
    local ok, kind = pcall(ClassifyFrameUnsafe, frame, dock, shell)
    if not ok then return "renderer" end
    return kind
end

local function AddRoot(list, seen, root)
    if type(root) ~= "table" or seen[root] then return end
    seen[root] = true
    list[#list + 1] = root
end

-- Settings-panel roots only. Never UIParent-level display anchors, never
-- edit-mode overlays, never nameplates.
function Scope.CollectRoots()
    local list, seen = {}, {}
    local ET = _G.ExwindTools
    if type(ET) == "table" then
        local unified = rawget(ET, "UnifiedPanel")
        if type(unified) == "table" then AddRoot(list, seen, rawget(unified, "Frame")) end
        local EXUI = rawget(ET, "UI")
        if type(EXUI) == "table" then
            AddRoot(list, seen, rawget(EXUI, "MainFrame"))
            AddRoot(list, seen, rawget(EXUI, "RightPanel"))
            AddRoot(list, seen, rawget(EXUI, "SidebarPanel"))
            AddRoot(list, seen, rawget(EXUI, "ActivePageFrame"))
            AddRoot(list, seen, rawget(EXUI, "ModuleScrollChild"))
        end
    end
    local EB = _G.ExBoss
    local panel = type(EB) == "table" and type(EB.UI) == "table" and EB.UI.Panel or nil
    if type(panel) == "table" then
        AddRoot(list, seen, rawget(panel, "_frame"))
        AddRoot(list, seen, rawget(panel, "leftFrame"))
        AddRoot(list, seen, rawget(panel, "contentFrame"))
    end
    AddRoot(list, seen, rawget(_G, "ExBoss_MainPanel"))
    -- Standalone settings window (/extextures, EXUI:OpenTexturePicker):
    -- texture thumbnails and settings controls only, no runtime text.
    AddRoot(list, seen, rawget(_G, "ExwindTextureBrowserWindow"))
    return list, seen
end

-- Roots move (ActivePageFrame is reassigned on every page change), so the
-- set is rebuilt at most once per rendered frame and on every trigger.
local _rootSet, _rootStamp = nil, nil
function Scope.InvalidateRoots() _rootSet = nil end
local function RootSet()
    local stamp = type(GetTime) == "function" and GetTime() or 0
    if not _rootSet or stamp ~= _rootStamp then
        local _, set = Scope.CollectRoots()
        _rootSet, _rootStamp = set, stamp
    end
    return _rootSet
end

local function ClassifyUnsafe(obj)
    if IsEditBox(obj) then return "editbox" end
    local roots = RootSet()
    local dock, shell = PreviewRoots()
    local pooled = false
    local node = obj
    for _ = 1, MAX_ANCESTRY do
        local kind = ClassifyFrameUnsafe(node, dock, shell)
        if kind == "renderer" then return "renderer" end
        if kind == "pooled" then pooled = true end
        if roots[node] then return pooled and "pooled" or "settings" end
        local getParent = node.GetParent
        local parent = type(getParent) == "function" and getParent(node) or nil
        if type(parent) ~= "table" then return "outside" end
        if IsEditBox(parent) then return "editbox" end
        node = parent
    end
    return "outside"
end

-- Where does `obj` sit right now? Evaluated live (no verdict cache), so a
-- reparented or re-leased object is judged by where it is, not where it was.
--   "settings"  under a root, no pooled frame in between
--   "pooled"    under a root, inside a settings-widget pool lease
--   "renderer"  inside a renderer/runtime subtree
--   "editbox"   inside an EditBox
--   "outside"   not under any settings root
function Scope.Classify(obj)
    if type(obj) ~= "table" then return "outside" end
    local ok, verdict = pcall(ClassifyUnsafe, obj)
    if not ok then return "outside" end
    return verdict
end

-- ── Walker ───────────────────────────────────────────────────────────────
-- Depth-first over parallel arrays (no per-entry tables); one pcall per
-- frame covers classification and the region/child fetch.
local function Inspect(frame, dock, shell)
    local kind = ClassifyFrameUnsafe(frame, dock, shell)
    if kind == "renderer" then return kind end
    return kind, { frame:GetRegions() }, { frame:GetChildren() }
end

local Walk = {}
Walk.__index = Walk

-- visit(fontString, pooled) is called for every FontString reachable from
-- the roots without crossing a pruned frame.
--
-- A chunked walk yields between Step calls, and upstream code runs in that
-- gap: ExwindFactory:Release clears _fromPool and reparents to UIParent,
-- Acquire hands the frame to its next owner. So an entry pushed in an
-- earlier chunk carries nothing trusted — when popped it is re-judged from
-- the object itself (live ancestry), and dropped unless it still sits in
-- settings scope. Entries pushed and popped within one chunk need no
-- re-check: no upstream code ran in between.
function Scope.NewWalk(roots, visit, maxDepth)
    local w = setmetatable({
        frames = {}, depths = {}, pooled = {}, epochs = {}, n = 0, chunk = 0,
        seen = {}, visit = visit, visits = 0,
    }, Walk)
    maxDepth = maxDepth or 24
    for i = #roots, 1, -1 do
        w.n = w.n + 1
        w.frames[w.n], w.depths[w.n], w.pooled[w.n], w.epochs[w.n] = roots[i], maxDepth, false, 0
    end
    return w
end

-- Processes up to `units` frames+regions. Returns true when finished.
function Walk:Step(units)
    self.chunk = self.chunk + 1
    local chunk = self.chunk
    Scope.InvalidateRoots()
    local dock, shell = PreviewRoots()
    local seen, visit = self.seen, self.visit
    local frames, depths, pooledArr, epochs = self.frames, self.depths, self.pooled, self.epochs
    local used = 0
    while self.n > 0 do
        if used >= units then return false end
        local n = self.n
        local frame, depth, pooled = frames[n], depths[n], pooledArr[n]
        if epochs[n] < chunk then
            local verdict = Scope.Classify(frame)
            if verdict == "settings" then pooled = false
            elseif verdict == "pooled" then pooled = true
            else frame = nil end
        end
        frames[n], self.n = nil, n - 1
        used = used + 1
        if type(frame) == "table" and not seen[frame] and depth >= 0 then
            seen[frame] = true
            if not IsEditBox(frame) then
                local ok, kind, regions, children = pcall(Inspect, frame, dock, shell)
                if ok and kind ~= "renderer" then
                    if kind == "pooled" then pooled = true end
                    for i = 1, #regions do
                        local region = regions[i]
                        if not seen[region] and ObjectType(region) == "FontString" then
                            seen[region] = true
                            used = used + 1
                            self.visits = self.visits + 1
                            visit(region, pooled)
                        end
                    end
                    for i = #children, 1, -1 do
                        local m = self.n + 1
                        self.n = m
                        frames[m], depths[m], pooledArr[m], epochs[m] = children[i], depth - 1, pooled, chunk
                    end
                end
            end
        end
    end
    return true
end

function Scope.ForEachText(root, visit, maxDepth)
    local w = Scope.NewWalk({ root }, visit, maxDepth)
    w:Step(math.huge)
    return w.seen
end

-- ── SetText watcher ──────────────────────────────────────────────────────
-- ns.UI.WatchSetText(target, translateFn, opts) -> bool
--
-- translateFn(plainString) -> (newText, didChange). Never receives a secret
-- and, unless opts.asciiToo, never receives pure-ASCII text.
--
-- opts:
--   scopeKey     per-target marker; re-install = no-op (default "default")
--   guard        function(target) -> bool, evaluated on every fire that
--                would translate; the hook does nothing unless it is true
--   repaintNow   translate the current text on install (default true)
--   afterApply   optional callback(target, newValue), out of combat only
--   asciiToo     also pass pure-ASCII text to translateFn
--
-- Refuses EditBoxes (and anything under one). Returns true iff the hook
-- was installed on this call.
local _watched = {}
local _suppress = setmetatable({}, { __mode = "k" })
local _lastText = setmetatable({}, { __mode = "k" })

local function WatchedSet(scopeKey)
    local set = _watched[scopeKey]
    if not set then
        set = setmetatable({}, { __mode = "k" })
        _watched[scopeKey] = set
    end
    return set
end

local function IsUnderEditBox(obj)
    local parent = SafeMethod(obj, "GetParent")
    for _ = 1, MAX_ANCESTRY do
        if type(parent) ~= "table" then return false end
        if IsEditBox(parent) then return true end
        parent = SafeMethod(parent, "GetParent")
    end
    return false
end

local function HasHighByte(text)
    return text:find("[\128-\255]") ~= nil
end
Scope.HasHighByte = HasHighByte

local function TranslatePlain(translateFn, value)
    local ok, out, changed = pcall(translateFn, value)
    if not ok or not changed or type(out) ~= "string" or out == value then return nil end
    return out
end

-- Writes `value` without re-entering our own hook.
local function ApplyText(target, value, afterApply)
    _suppress[target] = true
    local ok = pcall(target.SetText, target, value)
    _suppress[target] = nil
    if ok then
        _lastText[target] = value
        if afterApply then pcall(afterApply, target, value) end
    end
    return ok
end
Scope.ApplyText = ApplyText

-- One-shot repaint of the current text. Returns true if text changed.
-- Text already seen unchanged since our last visit is skipped; `guard`, if
-- given, is checked live right before anything would be written, so the
-- common unchanged/ASCII case costs no ancestry walk.
function Scope.Repaint(target, translateFn, afterApply, guard)
    if InCombat() then return false end
    if IsEditBox(target) then return false end
    local current = PlainText(target)
    if not current or _lastText[target] == current then return false end
    if not HasHighByte(current) then
        _lastText[target] = current
        return false
    end
    if guard and not guard(target) then return false end
    _lastText[target] = current
    local out = TranslatePlain(translateFn, current)
    if not out then return false end
    return ApplyText(target, out, afterApply)
end

function ns.UI.WatchSetText(target, translateFn, opts)
    if type(target) ~= "table" or type(target.SetText) ~= "function" then return false end
    if type(translateFn) ~= "function" then return false end
    if type(hooksecurefunc) ~= "function" then return false end

    opts = opts or {}
    local set = WatchedSet(opts.scopeKey or "default")
    if set[target] then return false end
    if IsEditBox(target) then return false end
    -- The live guard is checked on the target itself before installing:
    -- whatever the caller believes, a target that is not in scope right now
    -- gets neither a hook nor a repaint.
    local guard = opts.guard
    if guard then
        if not guard(target) then return false end
    elseif IsUnderEditBox(target) then
        return false
    end

    local afterApply = opts.afterApply
    local asciiToo = opts.asciiToo == true

    local function OnSetText(self, value)
        if _suppress[self] then return end
        if InCombat() then return end
        if IsSecret(value) then return end
        if type(value) ~= "string" or value == "" then return end
        if not asciiToo and not HasHighByte(value) then
            _lastText[self] = value
            return
        end
        if guard and not guard(self) then return end
        local out = TranslatePlain(translateFn, value)
        if out then ApplyText(self, out, afterApply) else _lastText[self] = value end
    end

    local ok = pcall(hooksecurefunc, target, "SetText", function(self, value)
        -- Fail open: an error here must never surface in upstream's caller.
        pcall(OnSetText, self, value)
    end)
    if not ok then return false end
    set[target] = true

    if opts.repaintNow ~= false then
        Scope.Repaint(target, translateFn, afterApply)
    end
    return true
end

function ns.UI.HasWatchSetText(target, scopeKey)
    if type(target) ~= "table" then return false end
    local set = _watched[scopeKey or "default"]
    return set ~= nil and set[target] == true
end
