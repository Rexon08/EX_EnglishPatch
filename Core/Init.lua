---@diagnostic disable: undefined-global
-- Establishes the addon namespace. No side effects beyond table creation.

local ADDON_NAME, ns = ...

ns.NAME = ADDON_NAME
ns.SCHEMA = 1

-- The TOC is the single source of the version; C_AddOns.GetAddOnMetadata
-- raises on an unknown addon name, hence the pcall.
local function ReadTocVersion()
    local api = C_AddOns
    local fn = type(api) == "table" and api.GetAddOnMetadata or nil
    if type(fn) ~= "function" then return "?" end
    local ok, version = pcall(fn, ADDON_NAME, "Version")
    if ok and type(version) == "string" and version ~= "" then return version end
    return "?"
end
ns.VERSION = ReadTocVersion()

ns.Translations = {}
ns.Translations.Maps = {}
ns.Translations.Encounters = {}
ns.Translations.Spells = {}
ns.Translations.VoiceLabels = {}
ns.Translations.VoicePackNames = {}
ns.Translations.ExwindCoreL = {}
ns.Translations.ExBossL = {}
ns.Translations.ModuleStrings = {}

ns.Patches = {}
ns.UI = {}

-- 12.x secret values error on compare/len/concat/index/tostring from
-- tainted code, and type() still reports their real type, so this must be
-- the first test on anything that came from upstream's runtime path.
-- Looked up per call: the global is absent outside 12.x clients.
function ns.IsSecret(value)
    local probe = issecretvalue
    if type(probe) ~= "function" then return false end
    return probe(value) == true
end

_G.EX_EnglishPatch = ns
