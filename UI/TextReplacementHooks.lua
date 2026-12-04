---@diagnostic disable: undefined-global
-- Display-layer safety net for settings-panel text that upstream leaves in
-- Chinese: raw literals that bypass L[...], and on a zh client every string
-- upstream resolved in the client language (module browser, tab labels,
-- page captions). On an enUS client upstream's own locale already yields
-- English for almost everything, so this pass usually changes nothing and
-- pure-ASCII text is skipped before any translation call.
--
-- Scope rules live in UI/WatchSetText.lua (ns.UI.Scope): settings roots
-- only, renderer/runtime pools pruned, EditBoxes skipped, secrets never
-- inspected, nothing in combat.
--
--   * Non-pooled settings FontStrings get a SetText watcher so text that
--     upstream sets later (status lines, selection captions) is translated
--     before upstream measures it. The watcher re-checks scope on every
--     fire, so a FontString that leaves the panel tree is left alone.
--   * FontStrings inside settings-widget pool leases are repainted once per
--     walk and never hooked: the lease ends and the object is re-dressed by
--     upstream on its next acquire.
--
-- Walks are triggered by navigation entry points (post-wrapped with
-- ns.HookMethodPost — renders can run inside ExwindFrameTask coroutines),
-- by Page:RelayoutPrototype (the tail of BossPage/TrashCDPage background
-- builds) and by a short settle schedule for builds that end in private
-- functions. A walk is chunked across frames, coalesced (one job at a
-- time) and aborted on entering combat.

local _, ns = ...

local Scope = ns.UI.Scope

local MAX_DEPTH = 24
-- Background builds (ExwindFrameTask, 6 ms/frame) can finish after the
-- navigation call returns; one tail pass catches early finishers and one
-- catches long lists. Deterministic build-tail hooks cover the big pages.
local SETTLE_DELAYS = { 0.5, 2.0 }
-- A walk is chunked so a page with thousands of regions never costs one
-- frame more than this; upstream renders with its own 6 ms budget.
local STEP_UNITS = 400
local STEP_BUDGET_MS = 1.5

local function Translate(text)
    if type(ns.TranslateDisplayText) ~= "function" then return text, false end
    return ns.TranslateDisplayText(text)
end

local function IsSettingsOwned(obj)
    return Scope.Classify(obj) == "settings"
end

local function FontPass(fs)
    local visitor = ns.UI.SettingsFontVisitor
    if type(visitor) == "function" then pcall(visitor, fs) end
end

local WATCH_OPTS = {
    scopeKey   = "TextReplacement",
    guard      = IsSettingsOwned,
    afterApply = FontPass,
}

-- pooled: inside a settings-widget pool lease. Those objects are repainted
-- once per visit and get no hook and no font change — the lease ends and
-- upstream re-dresses the object on its next Acquire.
local function VisitText(fs, pooled)
    if pooled then
        Scope.Repaint(fs, Translate)
        return
    end
    if ns.UI.WatchSetText(fs, Translate, WATCH_OPTS) then
        -- installed; the watcher repainted after its own scope check
    elseif ns.UI.HasWatchSetText(fs, "TextReplacement") then
        -- Already watched: SetFormattedText bypasses the SetText hook, so
        -- the walk still repaints — after the same live scope check.
        Scope.Repaint(fs, Translate, FontPass, IsSettingsOwned)
    end
    if ns.UI.SettingsFontActive and ns.UI.SettingsFontActive() then FontPass(fs) end
end

local function IsShown(frame)
    local shown = Scope.SafeMethod(frame, "IsVisible")
    if shown == nil then shown = Scope.SafeMethod(frame, "IsShown") end
    return shown == true
end

local _deferredByCombat = false
local HookTextureBrowser -- defined with the other triggers below

local function VisibleRoots()
    local roots, out = Scope.CollectRoots(), {}
    for i = 1, #roots do
        if IsShown(roots[i]) then out[#out + 1] = roots[i] end
    end
    return out
end

local function After(delay, fn)
    if type(C_Timer) == "table" and type(C_Timer.After) == "function" then
        C_Timer.After(delay, fn)
        return true
    end
    return false
end

local function Clock()
    return type(debugprofilestop) == "function" and debugprofilestop() or nil
end

-- At most one walk job at a time; requests arriving while it runs set
-- `_dirty` and are served by one follow-up walk.
local _job, _dirty = nil, false
local StepJob

local function StartJob()
    if not (ns.IsEnabled and ns.IsEnabled()) then return end
    if Scope.InCombat() then _deferredByCombat = true return end
    if _job then _dirty = true return end
    pcall(HookTextureBrowser)
    Scope.InvalidateRoots()
    local roots = VisibleRoots()
    if #roots == 0 then return end
    _job = Scope.NewWalk(roots, VisitText, MAX_DEPTH)
    StepJob()
end

StepJob = function()
    local job = _job
    if not job then return end
    if Scope.InCombat() then
        _job, _deferredByCombat = nil, true
        return
    end
    local t0, done = Clock(), false
    local ok, err = pcall(function()
        if not t0 then
            done = job:Step(STEP_UNITS)
            return
        end
        repeat
            done = job:Step(64)
        until done or (Clock() - t0) >= STEP_BUDGET_MS
    end)
    if not ok then
        ns.Warn("TextReplacement walk: " .. tostring(err))
        done = true
    end
    if not done and After(0, StepJob) then return end
    if not done then
        -- No timer API: finish synchronously rather than leave a half walk.
        pcall(job.Step, job, math.huge)
    end
    _job = nil
    if _dirty then
        _dirty = false
        StartJob()
    end
end

-- Synchronous full walk (tests, probes). Not used on the live path.
local function RunWalk()
    if not (ns.IsEnabled and ns.IsEnabled()) then return 0 end
    if Scope.InCombat() then _deferredByCombat = true return 0 end
    pcall(HookTextureBrowser)
    Scope.InvalidateRoots()
    local roots = VisibleRoots()
    local job = Scope.NewWalk(roots, VisitText, MAX_DEPTH)
    job:Step(math.huge)
    return #roots, job.visits
end

local _walkPending = false
local _settleGen = 0

local function RequestWalkNow()
    if _walkPending then return end
    _walkPending = true
    if not After(0, function()
        _walkPending = false
        StartJob()
    end) then
        _walkPending = false
        StartJob()
    end
end

-- Navigation trigger: next-frame walk plus a settle tail; a newer request
-- supersedes the tail of an older one.
local function RequestWalk()
    Scope.InvalidateRoots()
    _settleGen = _settleGen + 1
    local gen = _settleGen
    RequestWalkNow()
    for i = 1, #SETTLE_DELAYS do
        After(SETTLE_DELAYS[i], function()
            if gen == _settleGen then StartJob() end
        end)
    end
end

-- Completion signal from a background build: one coalesced walk, no
-- settle tail. Relayout methods also fire on resize, so this is debounced.
local _quickPending = false
local function RequestQuickWalk()
    if _quickPending then return end
    _quickPending = true
    if not After(0.05, function()
        _quickPending = false
        StartJob()
    end) then
        _quickPending = false
        StartJob()
    end
end

local function HookMethod(scope, owner, method, callback)
    if type(owner) ~= "table" or type(owner[method]) ~= "function" then return 0 end
    local markKey = tostring(scope) .. "." .. tostring(method)
    if ns.IsMarked("TextReplacement", markKey) then return 0 end
    if not ns.HookMethodPost("TextReplacement:" .. markKey, owner, method, callback or RequestWalk) then
        return 0
    end
    ns.Mark("TextReplacement", markKey)
    return 1
end

-- Navigation entry points: they may only start an ExwindFrameTask and
-- return before it draws, hence the settle tail of RequestWalk.
local PAGE_METHODS = {
    "Render",
    "RefreshSpellUI",
    "RefreshSelectedSpell",
    "RefreshSpellList",
    "SetSelectedKey",
}

-- Called through the page table at the end of a background build
-- (BossPage spell cards, TrashCDPage spell list Finalize). ExwindFrameTask
-- itself exposes no completion callback, so this is the only deterministic
-- "build finished" signal upstream offers.
local PAGE_BUILD_TAILS = {
    "RelayoutPrototype",
}

-- The texture browser is a standalone settings window built lazily on
-- first open; once it exists, its own OnShow is the trigger. HookScript
-- appends to an addon-owned, settings-only frame and replaces nothing.
local _browserHooked = false
HookTextureBrowser = function()
    if _browserHooked then return 0 end
    local window = rawget(_G, "ExwindTextureBrowserWindow")
    if type(window) ~= "table" or type(window.HookScript) ~= "function" then return 0 end
    if not pcall(window.HookScript, window, "OnShow", RequestWalk) then return 0 end
    _browserHooked = true
    return 1
end

local function HookExwind()
    local ET = _G.ExwindTools
    if type(ET) ~= "table" then return 0 end
    local count = 0
    local EXUI = ET.UI
    if type(EXUI) == "table" then
        count = count + HookMethod("ExwindTools.UI", EXUI, "RefreshContent")
        count = count + HookMethod("ExwindTools.UI", EXUI, "ShowModuleSettingsPage")
        count = count + HookMethod("ExwindTools.UI", EXUI, "OpenTexturePicker", function()
            HookTextureBrowser()
            RequestWalk()
        end)
    end
    count = count + HookTextureBrowser()
    local unified = ET.UnifiedPanel
    if type(unified) == "table" then
        count = count + HookMethod("ExwindTools.UnifiedPanel", unified, "Show")
        count = count + HookMethod("ExwindTools.UnifiedPanel", unified, "SelectProvider")
    end
    return count
end

-- Iterates the live page roster instead of a hard-coded list so pages
-- upstream adds or removes need no change here.
local function HookExBoss()
    local EB = _G.ExBoss
    local panel = type(EB) == "table" and type(EB.UI) == "table" and EB.UI.Panel or nil
    if type(panel) ~= "table" then return 0 end
    local count = 0
    count = count + HookMethod("ExBoss.Panel", panel, "Show")
    count = count + HookMethod("ExBoss.Panel", panel, "Toggle")
    count = count + HookMethod("ExBoss.Panel", panel, "SetTab")
    for key, page in pairs(panel) do
        if type(key) == "string" and key:find("Page$") and type(page) == "table" then
            for i = 1, #PAGE_METHODS do
                count = count + HookMethod("ExBoss." .. key, page, PAGE_METHODS[i])
            end
            for i = 1, #PAGE_BUILD_TAILS do
                count = count + HookMethod("ExBoss." .. key, page, PAGE_BUILD_TAILS[i], RequestQuickWalk)
            end
        end
    end
    return count
end

local function InstallHooks()
    if not (ns.IsEnabled and ns.IsEnabled()) then return end
    local count = HookExwind() + HookExBoss()
    if count > 0 then
        ns.Log("UI: text replacement triggers installed (" .. tostring(count) .. " methods)")
    end
    RequestWalk()
end

ns.OnAddonLoaded("exwindcore", InstallHooks)
ns.OnAddonLoaded("exboss", InstallHooks)
ns.OnPlayerLogin(InstallHooks)
ns.OnPlayerEnteringWorld(function(firstPEW)
    if firstPEW then InstallHooks() end
end)
ns.OnRegenEnabled(function()
    if _deferredByCombat or #VisibleRoots() > 0 then
        _deferredByCombat = false
        RequestWalk()
    end
end)

ns.UI.TextReplacementHooks = {
    InstallHooks = InstallHooks,
    RunWalk      = RunWalk,
    RequestWalk  = RequestWalk,
    VisitText    = VisitText,
}
