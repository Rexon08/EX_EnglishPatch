---@diagnostic disable: undefined-global
-- (1) Fill gaps in upstream's enUS stores (ExwindLocale for ExwindCore/
--     ExwindTools, ExBoss.Locale for EXBoss) from Translations.ExwindCoreL /
--     ExBossL. Upstream ships an official enUS for both; its value always
--     wins. We only add keys it lacks (or keeps as the untranslated zh key
--     itself). Translations.ForceOverride = { [zhKey] = true } (optional,
--     one table shared by both domains) names the few keys where our value
--     from ExBossL / ExwindCoreL must replace upstream's, in whichever store
--     our table carries that key. Translations.ExBossEventNames (optional)
--     is merged fill-only (never forced) into the ExBoss enUS store.
-- (2) Locale choice is upstream's alone. The bridge never changes either
--     locale system's current locale or mode, on any client: EXBoss's
--     voice engine derives the voice pack from the current locale and
--     writes it into the user's saved variables (ExBossVoice/Engine.lua
--     EnsureDB), and ExwindState compares stored stat names against L[...].
--     An English client already resolves to enUS; on any other client the
--     enUS rows only surface where upstream's own fallback chain reaches
--     the enUS store for a key the current locale lacks.

local _, ns = ...

local function HasHighByte(s)
    return s:find("[\128-\255]") ~= nil
end

-- upstream NewLocale stores `L[k] = true` as k; for a zh key that is a
-- placeholder, not a translation.
local function UpstreamLacks(store, key)
    local current = store[key]
    if current == nil then return true end
    return current == key and HasHighByte(key)
end

local function MergeStore(store, additions, force)
    if type(store) ~= "table" or type(additions) ~= "table" then return 0, 0 end
    if type(force) ~= "table" then force = nil end
    local filled, forced = 0, 0
    for key, value in pairs(additions) do
        if type(key) == "string" and key ~= ""
           and (type(value) == "string" or type(value) == "number") then
            -- Upstream's proxy hands values straight to string code.
            value = tostring(value)
            if UpstreamLacks(store, key) then
                if store[key] ~= value then
                    store[key] = value
                    filled = filled + 1
                end
            elseif force and force[key] and store[key] ~= value then
                store[key] = value
                forced = forced + 1
            end
        end
    end
    return filled, forced
end

local function ForceTable()
    local fo = ns.Translations and ns.Translations.ForceOverride
    return type(fo) == "table" and fo or nil
end

-- ExwindCore + ExwindTools share ExwindLocale.
local function PatchExwindLocale()
    if ns.IsMarked("Locale", "Exwind") then return end
    if type(_G.ExwindLocale) ~= "table" then return end
    local stores = _G.ExwindLocale._stores
    if type(stores) ~= "table" then return end
    stores.enUS = type(stores.enUS) == "table" and stores.enUS or {}
    local filled, forced = MergeStore(stores.enUS, ns.Translations.ExwindCoreL, ForceTable())
    ns.Mark("Locale", "Exwind")
    ns.Log("Locale: filled " .. filled .. " (forced " .. forced .. ") enUS entries into ExwindLocale")
end

-- EXBoss has its own locale root.
local function PatchExBossLocale()
    if ns.IsMarked("Locale", "EXBoss") then return end
    if type(_G.ExBoss) ~= "table" or type(_G.ExBoss.Locale) ~= "table" then return end
    local stores = _G.ExBoss.Locale._stores
    if type(stores) ~= "table" then return end
    stores.enUS = type(stores.enUS) == "table" and stores.enUS or {}
    local filled, forced = MergeStore(stores.enUS, ns.Translations.ExBossL, ForceTable())
    -- Boss event names: upstream's Locale.TranslateBossDynamicText
    -- (EXBOSS-Locale/DynamicTextMap.lua) is an exact-key ExBoss.L lookup,
    -- so filling the store makes upstream's own path emit English.
    local events = MergeStore(stores.enUS, ns.Translations.ExBossEventNames, nil)
    ns.Mark("Locale", "EXBoss")
    ns.Log("Locale: filled " .. filled .. " (forced " .. forced .. ") enUS entries + "
        .. events .. " event names into ExBoss.Locale")
end

ns.OnAddonLoaded("exwindcore", PatchExwindLocale)
ns.OnAddonLoaded("exwindtools", PatchExwindLocale)
ns.OnAddonLoaded("exboss", PatchExBossLocale)

-- Normally done from our ADDON_LOADED; PLAYER_LOGIN is the backstop for a
-- dependency whose stores only exist later.
ns.OnPlayerLogin(function()
    PatchExwindLocale()
    PatchExBossLocale()
end)
