---@diagnostic disable: undefined-global
-- Translates the one display-only string in _G.EXBOSS_TRASH_CD_DATA: the
-- mob row `name`. Upstream reads it only as label text (BatchEditPage trash
-- index, TrashCDPage fallback when EXDB has no NPC name); identity always
-- goes through npcID.
--
-- Left zh on purpose:
--   mapName     — dungeon join key (TrashCD Data.BuildTrashMapIDByNameKey,
--                 Layer1Filter.GetCanonicalDungeonKey vs. trait rows).
--   spell name  — fallback display name that becomes the voice label when a
--                 spell has no voice1Label (RuntimeConfig BuildVoicePlan);
--                 on non-zhCN clients upstream shows C_Spell names anyway.
--
-- Only still-zh values are touched, so a client whose upstream data is
-- already English is left alone.

local _, ns = ...

local R = ns.Resolver

local function HasHighByte(s)
    return type(s) == "string" and s:find("[\128-\255]") ~= nil
end

local function TranslateMobRow(mobRow)
    if type(mobRow) ~= "table" or not HasHighByte(mobRow.name) then return false end
    local en = R.MobName(mobRow.npcID, mobRow.name)
    if type(en) ~= "string" or en == "" or en == mobRow.name then return false end
    R.StashOriginal(mobRow, "name")
    mobRow.name = en
    return true
end

local function PatchTrashCDData()
    if ns.IsMarked("TrashCDData") then return end
    local data = _G.EXBOSS_TRASH_CD_DATA
    if type(data) ~= "table" then return end

    local mobs, translated = 0, 0
    for _, mapRow in pairs(data) do
        if type(mapRow) == "table" and type(mapRow.mobs) == "table" then
            for _, mobRow in pairs(mapRow.mobs) do
                mobs = mobs + 1
                if TranslateMobRow(mobRow) then translated = translated + 1 end
            end
        end
    end

    ns.Mark("TrashCDData")
    ns.Log(string.format("TrashCDData: mob names %d/%d", translated, mobs))
end

ns.Patches.RegisterPostInit { deps = "exbossdata", apply = PatchTrashCDData }
