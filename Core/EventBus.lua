---@diagnostic disable: undefined-global
-- Central event dispatcher. Modules register via OnAddonLoaded / OnPlayerLogin
-- / OnPlayerEnteringWorld / OnRegenEnabled instead of each creating its own
-- frame. Every handler except OnPlayerLoginAlways is gated on the master
-- enable switch, so a disabled patch installs nothing in upstream's path.

local _, ns = ...

-- Unnamed: a frame name would become a global outside our allowlist.
local frame = CreateFrame("Frame")

ns._handlers = ns._handlers or {
    addon = {},        -- { target = lower name, name = real name, fn }
    login = {},
    loginAlways = {},
    pew = {},
    regen = {},
}

local function PushHandler(bucket, entry)
    bucket[#bucket + 1] = entry
end

-- 12.0 prefers C_AddOns.IsAddOnLoaded; the bare global remains as an alias.
local function IsAddOnLoaded(addonName)
    if type(C_AddOns) == "table" and type(C_AddOns.IsAddOnLoaded) == "function" then
        local ok, loaded = pcall(C_AddOns.IsAddOnLoaded, addonName)
        if ok then return loaded == true end
    end
    if type(_G.IsAddOnLoaded) == "function" then
        local ok, loaded = pcall(_G.IsAddOnLoaded, addonName)
        if ok then return loaded == true end
    end
    return false
end

ns.IsAddOnLoaded = IsAddOnLoaded

local ADDON_NAME_BY_LOWER = {
    ["exwindcore"]    = "ExwindCore",
    ["exwindtools"]   = "ExwindTools",
    ["exbossdata"]    = "EXBossData",
    ["exboss"]        = "EXBoss",
    ["exboss-exwind"] = "EXBOSS-EXWIND",
}

local _bridgeInited = false

local function SafeCall(what, fn, ...)
    local ok, err = pcall(fn, ...)
    if not ok then ns.Warn(what .. ": " .. ns.SafeText(err)) end
end

-- Enabled OptionalDeps load before us, so their ADDON_LOADED has already
-- fired by the time our files run. Those handlers run from our own
-- ADDON_LOADED instead: only then is EX_EnglishPatchDB loaded (a disabled
-- patch must install nothing), and it is still before PLAYER_LOGIN, so
-- locale rows are in place before upstream's login-time reads. A
-- dependency that loads after us dispatches on its own ADDON_LOADED.
-- Markers make any re-fire a no-op.
function ns.OnAddonLoaded(targetAddonLower, fn)
    if type(targetAddonLower) ~= "string" or type(fn) ~= "function" then return end
    targetAddonLower = targetAddonLower:lower()
    local realName = ADDON_NAME_BY_LOWER[targetAddonLower] or targetAddonLower
    PushHandler(ns._handlers.addon, { target = targetAddonLower, name = realName, fn = fn })
    if _bridgeInited and ns.IsEnabled() and IsAddOnLoaded(realName) then
        SafeCall("OnAddonLoaded immediate dispatch", fn, realName)
    end
end

local function PushFn(bucket, fn)
    if type(fn) == "function" then PushHandler(bucket, fn) end
end

function ns.OnPlayerLogin(fn)         PushFn(ns._handlers.login, fn) end
function ns.OnPlayerEnteringWorld(fn) PushFn(ns._handlers.pew, fn) end
function ns.OnRegenEnabled(fn)        PushFn(ns._handlers.regen, fn) end

-- Ungated: only for our own options UI, so a disabled patch can still be
-- switched back on. Never use it for anything that touches upstream.
function ns.OnPlayerLoginAlways(fn)   PushFn(ns._handlers.loginAlways, fn) end

local function Dispatch(bucket, ...)
    for i = 1, #bucket do
        SafeCall("dispatch", bucket[i], ...)
    end
end

local function DispatchAddon(addonName)
    local lower = tostring(addonName or ""):lower()
    local bucket = ns._handlers.addon
    for i = 1, #bucket do
        local h = bucket[i]
        if h.target == lower then SafeCall("dispatch " .. h.name, h.fn, h.name) end
    end
end

local function DispatchAlreadyLoaded()
    local bucket = ns._handlers.addon
    for i = 1, #bucket do
        local h = bucket[i]
        if IsAddOnLoaded(h.name) then SafeCall("dispatch " .. h.name, h.fn, h.name) end
    end
end

frame:RegisterEvent("ADDON_LOADED")
frame:RegisterEvent("PLAYER_LOGIN")
frame:RegisterEvent("PLAYER_ENTERING_WORLD")
frame:RegisterEvent("PLAYER_REGEN_ENABLED")

local _firstPEW = true

frame:SetScript("OnEvent", function(_, event, arg1)
    if event == "ADDON_LOADED" then
        if not _bridgeInited then
            if tostring(arg1 or ""):lower() ~= ns.NAME:lower() then return end
            _bridgeInited = true
            ns.InitDB()
            ns.Log("DB initialized, schema=" .. tostring(ns.GetDB().schema)
                .. ", enabled=" .. tostring(ns.IsEnabled()))
            if ns.IsEnabled() then DispatchAlreadyLoaded() end
            return
        end
        if not ns.IsEnabled() then return end
        DispatchAddon(arg1)
    elseif event == "PLAYER_LOGIN" then
        Dispatch(ns._handlers.loginAlways)
        if not ns.IsEnabled() then return end
        Dispatch(ns._handlers.login)
    elseif event == "PLAYER_ENTERING_WORLD" then
        if not ns.IsEnabled() then return end
        Dispatch(ns._handlers.pew, _firstPEW)
        _firstPEW = false
    elseif event == "PLAYER_REGEN_ENABLED" then
        ns.FlushCombatQueue()
        if not ns.IsEnabled() then return end
        Dispatch(ns._handlers.regen)
    end
end)

ns._eventFrame = frame
