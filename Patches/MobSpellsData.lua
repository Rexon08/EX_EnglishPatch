---@diagnostic disable: undefined-global
-- Translates the one display-only string in the M+ Spell Info store _G.EXSP:
-- EXSP.TagDefs[*].name, read only as pill/footer label text.
--
-- TagDefs names are captured from ExwindTools' L[] at file load, so on an
-- English client they are already English; only still-zh values (a
-- Chinese client) are touched.
--
-- Left zh on purpose:
--   EXSP.Database[d][m].type — lookup key into the module-local creature
--       type table (SpellInfo right panel); a translated value misses it
--       and renders "unknown creature".
--   EXSP.DungeonAbbr         — no upstream reader; the tab labels come
--       from EXDB-localized instance names.
--   EXSP.Database keys       — dungeon/mob lookup indices (EXDB name lookups,
--       search box).

local _, ns = ...

local R = ns.Resolver

local function HasHighByte(s)
    return type(s) == "string" and s:find("[\128-\255]") ~= nil
end

local function PatchMobSpells()
    if ns.IsMarked("MobSpellsData") then return end
    local EXSP = _G.EXSP
    if type(EXSP) ~= "table" or type(EXSP.TagDefs) ~= "table" then return end

    local map = ns.Translations.MobSpells and ns.Translations.MobSpells.TagNames or {}
    local translated = 0
    for _, def in pairs(EXSP.TagDefs) do
        if type(def) == "table" and HasHighByte(def.name) then
            local en = map[def.name]
            if type(en) == "string" and en ~= "" and en ~= def.name then
                R.StashOriginal(def, "name")
                def.name = en
                translated = translated + 1
            end
        end
    end

    ns.Mark("MobSpellsData")
    ns.Log("MobSpellsData: tag names " .. translated)
end

-- EXSP is filled by an ExwindTools submodule; tables exist by ADDON_LOADED.
ns.Patches.RegisterPostInit {
    deps  = "exwindtools",
    login = true,
    apply = PatchMobSpells,
}
