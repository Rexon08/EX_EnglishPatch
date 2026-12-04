---@diagnostic disable: undefined-global
-- ExwindLocale-domain (ExwindCore + ExwindTools) gap-fillers. Upstream's
-- ExwindCore/Locale/enUS.lua is the primary English source; rows here
-- exist only where it has no key. The domain does NOT chain to ExBoss.L.
-- Keys are real UTF-8 zh; values keep every format token of the key.
--
-- 2026-12-04 (upstream v26.12.3): 189 rows upstream enUS already covers
-- (93 identical, 96 reworded — mostly old Grid-width wordings, which the
-- V2 settings renderer no longer needs) and 31 rows whose keys upstream no
-- longer reads in this domain were removed.

local _, ns = ...

-- Merged fill-only into ExwindLocale._stores.enUS.
ns.Translations.ExwindCoreL = {
    -- SettingsV2 clamped-text toggle: L[entry.open and "收起" or "展开"]
    -- (ExwindSettingsV2.lua:4034). Matches upstream's own "收起 ‹" = "Less ‹".
    ["收起"] = "Less",
    ["展开"] = "More",

    -- Class names read through L[class.class] / L[def.className]
    -- (ExClass.SpellQueue, ExClass.SpellEffectAlpha, ExTools.CombatMobDebuffGrid);
    -- upstream enUS has the other nine classes but not these four.
    ["死亡骑士"] = "Death Knight",
    ["猎人"]     = "Hunter",
    ["萨满祭司"] = "Shaman",
    ["德鲁伊"]   = "Druid",

    -- ExClass.NoMoveSkillAlert section headers, read through
    -- L[classConfig.header]; upstream enUS has only the Mage/Rogue ones.
    ["死亡骑士设置"] = "Death Knight Settings",
    ["圣骑士设置"]   = "Paladin Settings",
    ["恶魔猎手设置"] = "Demon Hunter Settings",
    ["唤魔师设置"]   = "Evoker Settings",

    -- ExTools.PlayerStats default row label; the settings row list shows it
    -- through L[row.label] (the on-screen row substitutes the stat name).
    ["%主属性"] = "%Primary Stat",
}

-- See ExBossL.lua. Shared table; ExwindCore-domain rows go here with a
-- one-line `-- WHY:`. Empty after the 2026-12-04 review.
ns.Translations.ForceOverride = ns.Translations.ForceOverride or {}
