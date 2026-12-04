---@diagnostic disable: undefined-global
-- ExBoss.UI.DungeonExtras:UpdateHealth(id, unit, name) draws per-unit
-- health bars for encounter producers such as AltarOfFangs/TrashHealth.
-- The bar label is Trash.State's lastResolvedName — the zh trait name from
-- EXBossData/TrashMobTraits, which no locale store covers. Translate at
-- the display seam: npcID-keyed first (upstream's own TrashCDLocale, then
-- MobNames), DisplayText as the catch-all. ASCII names (already English)
-- skip the lookup entirely; it runs on a refresh ticker per tracked unit.

local _, ns = ...

local function UnitNPCID(unit)
    if ns.IsSecret(unit) then return nil end
    local State = _G.ExBoss and _G.ExBoss.Trash and _G.ExBoss.Trash.State
    if type(State) ~= "table" or type(State.GetUnit) ~= "function" then return nil end
    local ok, row = pcall(State.GetUnit, unit)
    if not ok or not ns.CanReadTable(row) then return nil end
    local npcID = row.npcID
    if ns.IsSecret(npcID) then return nil end
    return tonumber(npcID)
end

local function MobName(npcID, name)
    local R = ns.Resolver
    if type(R) ~= "table" or type(R.MobName) ~= "function" then return nil end
    local ok, en = pcall(R.MobName, npcID, name)
    if ok and not ns.IsSecret(en) and type(en) == "string" and en ~= "" and en ~= name then return en end
    return nil
end

local function RewriteUpdateHealth(self, id, unit, name)
    if not ns.IsTranslatable(name) then return false end
    local en = MobName(UnitNPCID(unit), name) or ns.TranslateIfNeeded(name)
    if en == nil then return false end
    return true, self, id, unit, en
end

local function WrapUpdateHealth()
    local display = _G.ExBoss and _G.ExBoss.UI and _G.ExBoss.UI.DungeonExtras
    if ns.WrapMethodArgs("DungeonExtrasText:UpdateHealth", display, "UpdateHealth", RewriteUpdateHealth) then
        ns.Log("DungeonExtrasText: wrapped ExBoss.UI.DungeonExtras.UpdateHealth")
    end
end

ns.OnAddonLoaded("exboss", WrapUpdateHealth)
ns.OnPlayerLogin(WrapUpdateHealth)
