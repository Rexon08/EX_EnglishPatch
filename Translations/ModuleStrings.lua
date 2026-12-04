---@diagnostic disable: undefined-global
-- Last-resort literal-string replacements for code paths that bypass
-- L[...]. Real UTF-8 zh keys only.

local _, ns = ...

ns.Translations.ModuleStrings = {
    -- Hardcoded fallback inside the spell-info module; bypasses L[].
    ["技能 "] = "Spell ",
    ["事件 "] = "Event ",
}

-- Visible UI strings that never pass through a locale lookup (raw literals,
-- composed fragments) or that a Chinese client still shows in Chinese.
-- Display-only — owner DB tables keep originals.
ns.Translations.ModuleStrings.DisplayText = {
    -- Upstream placeholder for an event whose spell has no name in the
    -- client database yet; it reaches the timeline as-is.
    ["事件371"] = "Event 371",

    -- Shared controls / dropdown values
    ["首页"] = "Home",
    ["语音/配置"] = "Voice / Config",
    ["副本(首领)"] = "Dungeons (Boss)",
    ["小怪CD"] = "Trash CD",
    ["设置"] = "Settings",
    ["导入导出"] = "Import / Export",
    ["更新日志"] = "Changelog",
    ["开启编辑模式"] = "Enable Edit Mode",
    ["关闭编辑模式"] = "Disable Edit Mode",
    ["重置当前模块设置"] = "Reset Module Settings",
    ["请选择配置"] = "Select a profile",
    ["12.0大秘境"] = "12.0 Mythic+",
    ["其他"] = "Other",
    ["其他方案"] = "Other Scheme",
    ["提前5秒"] = "5 sec early",
    ["姓名版"] = "Nameplate",
    ["圆环"] = "Ring",
    ["竖条"] = "Bun Bar",
    ["计时条"] = "Timer Bar",
    ["施法检测"] = "Cast Detection",
    ["语音包标签"] = "Voice Pack Label",
    ["控断钢条"] = "CC / Kick Bar",
    ["延迟"] = "Delay",
    ["提前"] = "Early",
    ["秒"] = "sec",
    ["施法进度条"] = "Cast Progress Bar",
    ["中央圆环"] = "Center Ring",
    ["开启暴雪中央文字预警（注意：如果关闭会导致语音不工作）"] =
        "Enable Blizzard center-screen alerts (voice may stop if disabled)",

    -- EXSP M+ Spell Details slider: source uses literal strings and a
    -- "|cffffd100%d|r 层" formatter, bypassing the source's enUS L entry.
    ["模拟层数"] = "Simulated Level",

    -- Anchor / position values
    ["左下"] = "Bottom Left",
    ["左上"] = "Top Left",
    ["右下"] = "Bottom Right",
    ["右上"] = "Top Right",
    ["中下"] = "Bottom Center",
    ["上方"] = "Above",
    ["下方"] = "Below",
    ["战斗中显示"] = "Show in Combat",
    ["战斗外显示"] = "Show out of Combat",
    ["仅副本内"] = "Instances only",

    -- Player Position page
    ["玩家角色定位标记"] = "Player Position Marker",
    ["启用指示器"] = "Enable Marker",
    ["图形样式"] = "Shape Style",
    ["方块 (Square)"] = "Square",
    ["十字 (Cross)"] = "Cross",
    ["圆形 (Circle)"] = "Circle",
    ["圆环 (Ring)"] = "Ring",
    ["菱形 (Diamond)"] = "Diamond",
    ["缩放"] = "Scale",
    ["X 轴偏移"] = "X Offset",
    ["Y 轴偏移"] = "Y Offset",
    ["距离监控"] = "Range Monitor",
    ["距离判定法术(ID)"] = "Range Spell (ID)",
    ["超距颜色"] = "Out-of-Range Color",
    ["触发场景"] = "Visibility",
    ["启用专精"] = "Enabled Specs",

    -- Entry/status notices via ExBoss.Print.Say (bypasses locale lookup).
    ["进入 |cffffd100萨隆矿坑|r 小怪内置CD已载入,该功能测试中 如遇到问题请反馈给我 谢谢!"] =
        "Entered |cffffd100Pit of Saron|r; trash built-in CDs loaded. This feature is in testing; please report any issues.",
    ["已关闭"] = "disabled",

    -- Voice/profile text captured at file load
    ["团本坦克"] = "Raid Tank",
    ["团本DPS"] = "Raid DPS",
    ["团本治疗"] = "Raid Healer",
    ["大米坦克"] = "M+ Tank",
    ["大米DPS"] = "M+ DPS",
    ["大米治疗"] = "M+ Healer",
    ["配置方案"] = "Profiles",

    -- Class/spec names (ExwindDB, CombatMobDebuffGrid, SpellQueue …).
    -- Upstream reads them through ExwindTools.L, but tables built at file
    -- load on a zh client capture zh before the locale is forced.
    ["战士"] = "Warrior",
    ["圣骑士"] = "Paladin",
    ["猎人"] = "Hunter",
    ["潜行者"] = "Rogue",
    ["牧师"] = "Priest",
    ["死亡骑士"] = "Death Knight",
    ["萨满祭司"] = "Shaman",
    ["法师"] = "Mage",
    ["术士"] = "Warlock",
    ["武僧"] = "Monk",
    ["德鲁伊"] = "Druid",
    ["恶魔猎手"] = "Demon Hunter",
    ["唤魔师"] = "Evoker",
    ["武器"] = "Arms",
    ["狂怒"] = "Fury",
    ["防护"] = "Protection",
    ["神圣"] = "Holy",
    ["惩戒"] = "Retribution",
    ["野兽控制"] = "Beast Mastery",
    ["射击"] = "Marksmanship",
    ["生存"] = "Survival",
    ["奇袭"] = "Assassination",
    ["狂徒"] = "Outlaw",
    ["敏锐"] = "Subtlety",
    ["戒律"] = "Discipline",
    ["暗影"] = "Shadow",
    ["鲜血"] = "Blood",
    ["冰霜"] = "Frost",
    ["邪恶"] = "Unholy",
    ["元素"] = "Elemental",
    ["增强"] = "Enhancement",
    ["恢复"] = "Restoration",
    ["奥术"] = "Arcane",
    ["火焰"] = "Fire",
    ["痛苦"] = "Affliction",
    ["恶魔学识"] = "Demonology",
    ["毁灭"] = "Destruction",
    ["酒仙"] = "Brewmaster",
    ["踏风"] = "Windwalker",
    ["织雾"] = "Mistweaver",
    ["平衡"] = "Balance",
    ["野性"] = "Feral",
    ["守护"] = "Guardian",
    ["浩劫"] = "Havoc",
    ["复仇"] = "Vengeance",
    ["湮灭"] = "Devastation",
    ["恩护"] = "Preservation",
    ["增辉"] = "Augmentation",
    ["噬灭"] = "Devourer",

    -- 12.1 Appearance Profiles: profile names are raw literals written into
    -- ExBoss's own DB, so they can only be fixed at the display seam.
    ["默认外观"]   = "Default Appearance",
    ["导入的外观"] = "Imported Appearance",

    -- ImportExportPage builds two row titles by concatenation, so the zh
    -- tail never reaches L[...]:
    --   category .. " Author 配置"
    --   scene .. " Author（" .. roles .. "）"
    [" Author 配置"] = " Author Config",
    [" Author（"]    = " Author (",
    ["）"]           = ")",

    -- v26.9.13 TemporaryBossPreview: the Boss page's test-start button
    -- prints the refusal reason via global print(); Patches/BossPreviewText
    -- translates the returned reason before it gets there.
    ["真实首领战进行中"]         = "A real boss encounter is in progress",
    ["当前首领没有可测试技能"]     = "The current boss has no abilities to test",
    ["当前配置没有启用的测试技能"]  = "No enabled abilities to test in the current configuration",

    -- v26.9.13 /exewtest (TargetAlert test command) chat output via
    -- ExBoss.Print.Say — concatenated fragments, so each piece is a key.
    ["用法：/exewtest [eventID] [severity]；未填参数会测试声明表的第一条规则。"]
        = "Usage: /exewtest [eventID] [severity]; with no arguments the first rule in the declaration table is tested.",
    ["用法：/exewtest [eventID] [severity]"] = "Usage: /exewtest [eventID] [severity]",
    ["测试未执行：声明表没有 eventID="]     = "Test not run: the declaration table has no rule for eventID=",
    [" 的规则。"]                          = ".",
    ["测试未执行：规则没有有效 severity。"]  = "Test not run: the rule has no valid severity.",
    ["测试没有命中：eventID="]             = "Test did not match: eventID=",
    ["，注入 severity="]                   = ", injected severity=",
    ["；请检查声明的 severity。"]           = "; check the declared severity.",
    ["测试命中声明，但没有建立显示；请检查 Boss 页被点名提示及其显示/语音勾选。"]
        = "Test matched a declaration but created no display; check the Boss page's targeted-alert settings and their display/voice checkboxes.",
    ["测试已触发 "]                        = "Test fired ",
    [" 个显示动作（eventID="]              = " display action(s) (eventID=",
    ["，severity="]                        = ", severity=",
    ["）。"]                               = ").",

    -- Boss-page "extras" card (Murder Row / Xathuux). Encounter files read
    -- L[...] at EXBoss load, so on a Chinese client they hold zh text;
    -- whole-phrase rows keep the substring pass from leaving half-translated
    -- text ("Vulnerability提示" via the 2-glyph voice label). Wording =
    -- upstream EXBOSS-Locale enUS, so both client locales read the same.
    ["易伤提示"]     = "Vulnerability Alerts",
    ["启用易伤提示"] = "Enable Vulnerability Alerts",
    ["提前 4 秒提示易伤，随后显示持续 15 秒的 30% 易伤阶段倒数。"]
        = "Warns 4 seconds before vulnerability, then shows a 15-second countdown for the 30% vulnerability phase.",
    ["配置不可用"]   = "Profile Unavailable",

    -- v26.12.3 ExwindCore texture browser (/extextures, EXUI:OpenTexturePicker):
    -- every caption is a raw SetText / CreateEditBox literal, never L[...].
    -- No upstream key exists in either domain. Needs a display seam on the
    -- browser window (ExwindTextureBrowser.lua EnsureWindow) to take effect.
    -- The two format strings ("显示 %d / %d · 每行 %d 个", "全部 (%d)") are
    -- formatted before display and cannot be matched from here.
    ["EXWIND 材质浏览器"]                 = "EXWIND Texture Browser",
    ["分类分页 · 小图网格预览 · 只读会话选择"] = "Category pages · thumbnail grid · read-only picker",
    ["搜索文件名 / 路径"]                 = "Search file name / path",
    ["输入关键字即时过滤当前分类"]         = "Type to filter the current category",
    ["材质路径"]                          = "Texture Path",
    ["点击小图后显示完整 WoW 路径"]        = "Click a thumbnail to show its full WoW path",
    ["没有匹配的材质"]                    = "No matching textures",
    ["请切换上方分类或修改搜索条件。"]     = "Switch the category above or change the search.",
    ["选中路径"]                          = "Select Path",
    ["使用材质"]                          = "Use Texture",
    -- Catalog category shown as "根目录 (24)" in the category strip.
    ["根目录"]                            = "Root",
}

-- M+ Spell Info (ExwindTools EXSP). Since v26.12.3 upstream localizes
-- the window itself (EXDB instance/NPC names, L[] creature types and
-- title), so the old CreatureTypes / DungeonNames / DungeonAbbr /
-- MainTitle / LevelSuffix maps were dropped with their retired paints.
ns.Translations.MobSpells = {}

-- EXSP.TagDefs[<key>].name only (Patches/MobSpellsData); tag keys stay zh.
-- Upstream fills these from ExwindTools.L at file load, so this only
-- matters on a Chinese client (an English client already has English).
ns.Translations.MobSpells.TagNames = {
    ["范围伤害"]         = "AoE",
    ["卡视野规避"]       = "LoS-able",
    ["可打断"]           = "Interruptible",
    ["无法盾反"]         = "No Reflect",
    ["总是命中(无法闪招)"] = "Cannot Miss",
    ["无法格挡"]         = "No Block",
    ["无法躲闪"]         = "No Dodge",
    ["无法招架"]         = "No Parry",
    ["盾反仅免疫伤害"]   = "Reflect: dmg only",
    ["流血"]             = "Bleed",
    ["诅咒"]             = "Curse",
    ["疾病"]             = "Disease",
    ["激怒"]             = "Enrage",
    ["魔法"]             = "Magic",
    ["中毒"]             = "Poison",
    ["沉睡"]             = "Sleep",
    ["迷惑"]             = "Disorient",
    ["冻结"]             = "Freeze",
    ["变形"]             = "Polymorph",
    ["定身"]             = "Root",
    ["诱捕"]             = "Snare",
    ["昏迷"]             = "Stun",
}

-- zh mob name -> English, for Resolver.MobNameByZh (trash health bars and
-- other npc labels whose npcID is not in EXBOSS_TRASH_CD_LOCALE) and the
-- display pass. Rows whose zh no longer appears in any loaded upstream file
-- were pruned 2026-12-04. Originally crawler-generated (KnowledgeCrawler).
ns.Translations.MobSpells.MobNames = {
    -- ─ Seat of the Triumvirate ─────────────────────────────────────────────
    ["暗影战争精锐"]   = "Umbral War-Adept",
    ["残忍征服者"]    = "Merciless Subjugator",
    ["大织影者"]     = "Grand Shadow-Weaver",
    ["晋升者祖拉尔"]   = "Zuraal the Ascended",
    ["裂隙守护者"]    = "Rift Warden",
    ["鲁拉"]       = "L'ura",
    ["萨普瑞什"]     = "Saprish",
    ["注虚毁灭者"]    = "Void-Infused Destroyer",
    ["总督奈扎尔"]    = "Viceroy Nezhar",

    -- ─ Algeth'ar Academy ─────────────────────────────────────────────
    ["艾杰斯亚回声骑士"]  = "Algeth'ar Echoknight",
    ["多拉苟萨的回响"]   = "Echo of Doragosa",
    ["恶毒的鞭笞者"]    = "Vile Lasher",
    ["恶毒掠食者"]     = "Vicious Ravager",
    ["克罗兹"]       = "Crawth",
    ["茂林古树"]      = "Overgrown Ancient",
    ["守护者哨兵"]     = "Guardian Sentry",
    ["头领鹰隼"]      = "Alpha Eagle",
    ["维克萨姆斯"]     = "Vexamus",

    -- ─ Nexus-Point Xenas ─────────────────────────────────────────────
    -- skipped (DNT/unreleased): [[DNT] Conduit Stalker] = [DNT] Conduit Stalker
    ["残存镜像"]                   = "Lingering Image",
    ["光诞"]                     = "Lightwrought",
    ["核心守卫奈萨拉"]                = "Corewarden Nysarra",
    ["回路先知"]                   = "Circuit Seer",
    ["卡斯雷瑟"]                   = "Kasreth",
    ["恐惧连枷"]                   = "Dreadflail",
    ["洛萨克森"]                   = "Lothraxion",
    ["暮恐传令官"]                  = "Duskfright Herald",
    ["虚无哨兵"]                   = "Null Sentinel",

    -- ─ Pit of Saron ─────────────────────────────────────────────
    ["冰魂始祖龙"]     = "Iceborn Proto-Drake",
    ["冰煞"]        = "Glacieth",
    ["科瑞克"]       = "Krick",
    ["恐惧脉冲巫妖"]    = "Dreadpulse Lich",
    ["落爪石像鬼"]     = "Plungetalon Gargoyle",
    ["熔炉之主加弗斯特"]  = "Forgemaster Garfrost",
    ["霜牙"]        = "Rimefang",
    ["天灾领主泰兰努斯"]  = "Scourgelord Tyrannus",
    ["伊克"]        = "Ick",
    ["伊米亚墓刃"]     = "Ymirjar Graveblade",

    -- ─ Maisara Caverns ─────────────────────────────────────────────
    ["被缚的防御者"]        = "Bound Defender",
    ["不安的纳拉丁"]        = "Restless Gnarldin",
    ["空洞的裂魂者"]        = "Hollow Soulrender",
    ["恐怖食魂者"]         = "Dread Souleater",
    ["魁梧主宰"]          = "Hulking Juggernaut",
    ["拉克图尔"]          = "Rak'tul",
    ["洛克扎尔"]          = "Rokh'zal",
    ["姆罗金"]           = "Muro'jin",
    ["内克拉克斯"]         = "Nekraxx",
    ["沃达扎"]           = "Vordaza",
    ["妖缚飞鹰"]          = "Hexbound Eagle",
    ["妖术守护者"]         = "Hex Guardian",

    -- ─ Skyreach ─────────────────────────────────────────────
    ["阿拉卡纳斯"]       = "Araknath",
    ["高阶贤者维里克斯"]    = "High Sage Viryx",
    ["华胄锐爪战士"]      = "Adorned Bladetalon",
    ["恐惧渡鸦"]        = "Dread Raven",
    ["狂怒的飑风"]       = "Raging Squall",
    ["兰吉特"]         = "Ranjit",
    ["烈日构装体"]       = "Solar Construct",
    ["鲁克兰"]         = "Rukhran",
    ["日爪"]          = "Suntalon",
    ["日爪驯服者"]       = "Suntalon Tamer",
    ["太阳元素"]        = "Solar Elemental",

    -- ─ Windrunner Spire ─────────────────────────────────────────────
    ["护法魔导师"]          = "Spellguard Magus",
    ["幻形秘术师"]          = "Phantasmal Mystic",
    ["烬晓"]             = "Emberdawn",
    ["领地龙鹰"]           = "Territorial Dragonhawk",
    ["破阵铁骑"]           = "Phalanx Breaker",
    ["虔诚的哀难使者"]        = "Devoted Woebringer",
    ["山猫首领"]           = "Apex Lynx",
    ["无眠之心"]           = "Restless Heart",
    ["血肉巨兽"]           = "Flesh Behemoth",
    ["臃肿的鞭笞者"]         = "Bloated Lasher",
    ["指挥官克罗鲁科"]        = "Commander Kroluk",

    -- ─ Magisters' Terrace ─────────────────────────────────────────────
    ["奥能金刚库斯托斯"]         = "Arcanotron Custos",
    ["奥术哨兵"]             = "Arcane Sentry",
    ["炽热炎术士"]            = "Blazing Pyromancer",
    ["迪詹崔乌斯"]            = "Degentrius",
    ["符文破法者"]            = "Runed Spellbreaker",
    ["吉美尔鲁斯"]            = "Gemellus",
    ["瑟拉奈尔·日鞭"]          = "Seranel Sunlash",
    ["吞噬暴君"]             = "Devouring Tyrant",
    ["影卫虚空召唤师"]          = "Shadowrift Voidcaller",

    -- ─ Kings' Rest ─────────────────────────────────────────────
    ["阿库尔大王"]    = "King A'akul",
    ["复活的妖术师"]   = "Risen Hexer",
    ["鬼魂蛮兵"]     = "Ghostly Brute",
    ["骸骨狩猎迅猛龙"]  = "Skeletal Hunting Raptor",
    ["皇家狂战士"]    = "Royal Berserker",
    ["活化守卫"]     = "Animated Guardian",
    ["净化构造体"]    = "Purification Construct",
    ["拉胡艾大王"]    = "King Rahu'ai",
    ["帕特拉女王"]    = "Queen Patlaa",
    ["荣耀迅猛龙"]    = "Honored Raptor",
    ["守卫队长阿图"]   = "Guard Captain Atu",
    ["提玛吉大王"]    = "King Timalji",
    ["沃希女王"]     = "Queen Wasi",
    ["影裔勇士"]     = "Shadow-Borne Champion",
    ["葬礼构造体"]    = "Interment Construct",
    ["总管姆巴拉"]    = "Seneschal M'bara",
    ["祖尔之影"]     = "Shadow of Zul",

    -- ─ Temple of Sethraliss ─────────────────────────────────────────────
    ["宝珠守望者"]   = "Orb Watcher",
    ["暴怒云气"]    = "Agitated Nimbus",
    ["堕落的守护者"]  = "Corrupted Guardian",
    -- review: 风暴飞蛇 (CN name mismatch: 沙鳞突击者)
    ["风暴飞蛇"]    = "Storm Serpent",
    ["流沙猎手"]    = "Sandswept Hunter",
    ["扭曲的妖术师"]  = "Twisted Hexxer",
    ["三叶虫主母"]   = "Krolusk Matriarch",
    ["沙怒石拳战士"]  = "Sandfury Stonefist",
    ["砂誓骑兵"]    = "Sand-Sworn Rider",

    -- ─ Ruby Life Pools ─────────────────────────────────────────────
    ["暴风引导者"]      = "Tempest Channeler",
    ["大引导者莱瓦迪"]    = "High Channeler Ryvati",
    ["灰烬先知烈焰鞭笞者"]  = "Ashseer Flamelasher",
    ["毁灭唤风者"]      = "Ruinous Stormbringer",
    ["雷霆之颅"]       = "Thunderhead",
    ["烈焰之咽"]       = "Flamegullet",
    ["闪霜织寒者"]      = "Flashfrost Chillweaver",
    ["亵渎者德拉加尔"]    = "Defier Draghar",
    ["炎缚毁灭者"]      = "Blazebound Destroyer",
    ["炎缚火焰风暴"]     = "Blazebound Firestorm",
    ["原始主宰"]       = "Primal Juggernaut",

    -- ─ Murder Row ─────────────────────────────────────────────
    ["被买通的守卫"]   = "Bribed Guard",
    ["腐化的术士"]    = "Corrupted Warlock",
    ["巨大的邪能浮龙"]  = "Massive Felwyrm",
    ["破坏魔惩罚者"]   = "Shivan Punisher",
    ["邪能主宰鲁科西"]  = "Felmaster Lucsei",
    ["亵渎傀儡"]     = "Defiled Golem",

    -- ─ Den of Nalorakk ─────────────────────────────────────────────
    ["寒冬暴风雪"]     = "The Winter Squall",
    ["饥渴之灵"]      = "Spirit of Hunger",
    ["决意化身"]      = "Avatar of Determination",
    ["老练的战争使者"]   = "Grizzled Warbringer",
    ["神灵代言人纳尼亚"]  = "Loa Speaker Nanea",

    -- ─ The Blinding Vale ─────────────────────────────────────────────
    ["孢荒喷射者"]     = "Sporeblight Belcher",
    ["翠绿林地守护者"]   = "Virid Grovekeeper",
    ["发光的棘喉兽"]    = "Luminous Thornmaw",
    ["薯身蟾主母"]     = "Potatoad Matriarch",
    ["长得过大的多头花"]  = "Overgrown Hydra",

    -- ─ Voidscar Arena ─────────────────────────────────────────────
    ["不屈的埃吉拉"]    = "Aegyra the Unyielding",
    ["布鲁托克"]      = "Brutok",
    ["法术风暴拉杰克斯"]  = "Raj'kess the Spellstorm",
    ["几丁高斯"]      = "Chitigoth",
    ["焦躁的虚镰"]     = "Agitated Voidscythe",
    ["警惕的掠心者"]    = "Watchful Harrower",
    ["鲁莽监督者"]     = "Brutal Overseer",
    ["贪噬残虐者"]     = "Devouring Brutalizer",
    ["虚触法师"]      = "Voidtouched Magi",

    -- ─ Altar of Fangs ─────────────────────────────────────────────
    ["高阶进化者"]    = "High Evolutionist",
    ["晋升之蛇"]     = "Ascendant Serpent",
    ["双牙蹂躏者"]    = "Twinfang Harrower",
    ["乌拉特克神选者"]  = "Ula'tek's Chosen",
    ["仪式首领"]     = "Ritual Chieftain",
    ["振响的扭缠蛇"]   = "Rattling Writhe",
    -- TrashMobTraits-only rows (v26.9.13): the Altar of Fangs trash-health
    -- bars label units with the trait name via Trash.State.lastResolvedName.
    ["毒液水蛭"]     = "Venom Leech",
    ["活体毒液"]     = "Living Venom",
    ["原始毒蛇"]     = "Primal Serpent",
    -- Remaining TrashMobTraits-only names (wowhead EN/zhCN round-trip), so
    -- any future Dungeon Extras producer labels its bars in English.
    -- Temple of Sethraliss
    -- v26.12.3: npc 134388 (TrashMobTraits); not in EXBOSS_TRASH_CD_LOCALE.
    -- English from upstream EXDB.NPCNameSource[134388].enUS.
    ["缠绕的蛇群"]   = "A Knot of Snakes",
    ["无信征服者"]   = "Faithless Subjugator",
    ["剧毒蝰蛇"]     = "Toxic Viper",
    ["灌注能量的唤雷者"] = "Imbued Stormcaller",
    ["隐秘之牙"]     = "Shrouded Fang",
    ["倒刺三叶虫"]   = "Barbed Krolusk",
    ["静电异常体"]   = "Static Anomaly",
    ["风暴能手"]     = "Storm Adept",
    ["闪电毒蛇"]     = "Lightning Serpent",
    ["火花引导者"]   = "Spark Channeler",
    ["尽职的驯兽师"] = "Dutiful Tamer",
    ["育巢者"]       = "Brood Tender",
    ["无信折磨者"]   = "Faithless Tormentor",
    ["精华污染者"]   = "Essence Defiler",
    -- Ruby Life Pools
    ["注能龙崽"]     = "Infused Whelp",
    ["深石塑地者"]   = "Deepstone Earthshaper",
    ["缚地守护者"]   = "Earthbound Guardian",
    ["灼烧元素"]     = "Scorchling",
    ["拜荒织烬者"]   = "Primalist Cinderweaver",
    ["原始雷云"]     = "Primal Thundercloud",
    ["风暴战士"]     = "Storm Warrior",
    -- Kings' Rest
    ["祖尔的爪牙"]   = "Minion of Zul",
    ["黯影战士"]     = "Umbral Warrior",
    ["幻影妖术祭司"] = "Phantom Hex Priest",
    ["幻影萨满祭司"] = "Spectral Shaman",
    ["活性黄金"]     = "Animated Gold",
    ["爆裂图腾"]     = "Explosive Totem",
    ["洪流图腾"]     = "Torrent Totem",
    ["血誓刺客"]     = "Bloodsworn Assassin",
    ["防腐液"]       = "Embalming Fluid",
    ["未完成的木乃伊"] = "Half-Finished Mummy",
}

-- Exact-match-only display strings. These keys are too short to join the
-- substring pass (a bare 2-glyph key would substitute inside longer
-- untranslated strings and player names), but as whole-string dropdown /
-- toggle values they are safe: Resolver.DisplayText consults this table
-- only when the entire FontString text equals the key.
ns.Translations.ModuleStrings.ExactOnly = {
    ["默认"] = "Default",   -- font-style dropdown stored value
}
