---@diagnostic disable: undefined-global
-- Pins center-screen notification text to English at the last possible
-- moment, after upstream's presentation chain (Dispatcher
-- ResolveCentralDisplayText / ResolveSafeTimerName / FormatText) has
-- pulled from saved per-spell text, CN preset rule text or
-- timer.displayName. Locale stores can't reach those sources; this is the
-- catch-all display seam.
--
-- In instances the Blizzard encounter-timeline path hands these entry
-- points secret spell names (Countdown:Show spec.displayName,
-- FlashTextMedium:Show text). Those must reach upstream untouched, so
-- every rewrite goes through ns.IsTranslatable (secret/ASCII → no-op)
-- and the ns.WrapMethodArgs contract (fail-open, original always called).

local _, ns = ...

local Copy = ns.Patches.ShallowCopy

-- EXBoss's full instruction takes precedence over terse picker labels.
-- An exact hit also skips the general dictionary and its substring pass.
local function TranslateAlert(text)
    if not ns.IsTranslatable(text) then return nil end
    local locale = _G.ExBoss and _G.ExBoss.Locale
    local stores = locale and locale._stores
    local en = stores and stores.enUS
    if type(en) == "table" then
        local wording = rawget(en, text)
        if not ns.IsSecret(wording) and type(wording) == "string" and wording ~= ""
           and wording ~= text and not ns.Resolver.HasHan(wording) then
            return wording
        end
    end
    return ns.TranslateIfNeeded(text)
end

-- FlashTextMedium:Show(payload, text, duration): an explicit `text` wins
-- and payload is then only read for colour/animation flags (and is often
-- the live timer object), so it is passed by identity; payload.text is
-- read only when text is nil.
local function RewriteShow(self, payload, text, duration)
    if type(text) ~= "nil" then
        local t = TranslateAlert(text)
        if t == nil then return false end
        return true, self, payload, t, duration
    end
    if not ns.CanReadTable(payload) then return false end
    local t = TranslateAlert(payload.text)
    if t == nil then return false end
    local clone = Copy(payload)
    clone.text = t
    return true, self, clone, text, duration
end

-- ShowCountdown(payload) builds "<label>{}<suffix>" once; Blizzard's
-- duration binding repaints the number afterwards.
local function RewriteShowCountdown(self, payload)
    if not ns.CanReadTable(payload) then return false end
    local label = TranslateAlert(payload.label)
    local suffix = TranslateAlert(payload.suffix)
    if label == nil and suffix == nil then return false end
    local clone = Copy(payload)
    if label ~= nil then clone.label = label end
    if suffix ~= nil then clone.suffix = suffix end
    return true, self, clone
end

-- ShowHealthEntries(source) keeps `source` as its live entry list; the
-- caller rebuilds it every tick, so a lazily cloned list is equivalent.
local function RewriteShowHealthEntries(self, source)
    if not ns.CanReadTable(source) then return false end
    local cloned
    for i = 1, #source do
        local entry = source[i]
        if ns.CanReadTable(entry) then
            local t = TranslateAlert(entry.text)
            if t ~= nil then
                if not cloned then cloned = Copy(source) end
                local copy = Copy(entry)
                copy.text = t
                cloned[i] = copy
            end
        end
    end
    if not cloned then return false end
    return true, self, cloned
end

-- Countdown:Show(spec): spec.displayName is the row label.
local function RewriteCountdownShow(self, spec)
    if not ns.CanReadTable(spec) then return false end
    local t = TranslateAlert(spec.displayName)
    if t == nil then return false end
    local clone = Copy(spec)
    clone.displayName = t
    return true, self, clone
end

local function ApplyWraps()
    local UI = _G.ExBoss and _G.ExBoss.UI
    if type(UI) ~= "table" then return end
    local n = 0
    local medium = UI.FlashTextMedium
    if type(medium) == "table" then
        if ns.WrapMethodArgs("CenterAlert:FlashTextMedium.Show", medium, "Show", RewriteShow) then n = n + 1 end
        if ns.WrapMethodArgs("CenterAlert:FlashTextMedium.ShowCountdown", medium, "ShowCountdown", RewriteShowCountdown) then n = n + 1 end
        if ns.WrapMethodArgs("CenterAlert:FlashTextMedium.ShowHealthEntries", medium, "ShowHealthEntries", RewriteShowHealthEntries) then n = n + 1 end
    end
    if type(UI.Countdown) == "table" then
        if ns.WrapMethodArgs("CenterAlert:Countdown.Show", UI.Countdown, "Show", RewriteCountdownShow) then n = n + 1 end
    end
    if n > 0 then ns.Log("CenterAlert: wrapped " .. n .. " FlashTextMedium / Countdown display entry points") end
end

ns.OnAddonLoaded("exboss", ApplyWraps)
ns.OnPlayerEnteringWorld(function(firstPEW)
    if firstPEW then ApplyWraps() end
end)
