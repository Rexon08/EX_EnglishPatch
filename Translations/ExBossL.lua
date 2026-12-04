---@diagnostic disable: undefined-global
-- EXBoss-domain (ExBoss.L) gap-fillers. Upstream's EXBOSS-Locale/enUS.lua
-- is the primary English source; rows here exist only where it has no key.
-- The domain does NOT chain to ExwindLocale: a key only counts as covered
-- when EXBOSS-Locale/enUS.lua (or a page file's own NewLocale("enUS")
-- block) defines it. Keys are real UTF-8 zh; values must keep every
-- format token (%s %d %.1f |cff…|r \n) of the key.
--
-- 2026-12-04 (upstream v26.12.3): 882 rows that upstream enUS already
-- covers (662 identical, 220 reworded — mostly old Grid-width wordings)
-- and 44 rows whose keys upstream no longer uses were removed.

local _, ns = ...

-- Merged fill-only into ExBoss.Locale._stores.enUS. Currently empty:
-- upstream's enUS covers every L[...] key EXBoss/EXBossData read.
ns.Translations.ExBossL = {
}

-- Keys whose English must win over upstream's enUS even though upstream
-- defines them. Shared by both domains (ExwindCoreL.lua adds its own
-- rows). Every row needs a one-line `-- WHY:`. Empty: no upstream enUS
-- string reviewed on 2026-12-04 was wrong or misleading enough to override.
ns.Translations.ForceOverride = ns.Translations.ForceOverride or {}

-- Boss-timeline event names (EXBossData/EncounterData.lua `eventName`).
-- Upstream shows them through Locale.TranslateBossDynamicText, an EXACT
-- ExBoss.L[key] lookup, and its enUS covers 2 of the 225 distinct names.
-- Kept out of ExBossL on purpose: ExBossL feeds Resolver.DisplayText's
-- substring pass, where short spell names would rewrite fragments of
-- longer text. Merged fill-only into the ExBoss enUS store as exact keys.
-- English = live SpellName DB2 (12.1.7.71263, wago.tools) for the event's
-- spellID; zh verified against the zhCN SpellName of the same ID except
-- where noted.
ns.Translations.ExBossEventNames = {
    ["军团打击"] = "Legion Strike", -- event 30, spell 473898
    ["魔化狂怒"] = "Demonic Rage", -- event 32, spell 474197
    ["古尔丹之指"] = "Fingers of Gul'dan", -- event 37, spell 474462
    ["召唤邪犬"] = "Summon Vilefiend", -- event 38, spell 474408
    ["虚空冲击"] = "Void Blast", -- event 39, spell 1297017
    ["聚集暗影"] = "Gather Shadows", -- event 40, spell 1262901
    ["黑暗绽放"] = "Dark Bloom", -- event 41, spell 1300259
    ["虚灵碎片"] = "Ethereal Shards", -- event 42, spell 1225011
    ["激怒蠕行者"] = "Provoke Creeper", -- event 46, spell 1222371
    ["巨型爪击"] = "Hulking Claw", -- event 47, spell 1222642
    ["毒性吐息"] = "Noxious Breath", -- event 54, spell 1222721
    ["毒液喷溅"] = "Poison Splash", -- event 55, spell 1226120
    ["不稳定的奇点"] = "Unstable Singularity", -- event 56, spell 1248112
    ["星辰坠击"] = "Cosmic Crash", -- event 57, spell 1227197
    ["引力宝珠"] = "Gravitic Orbs", -- event 58, spell 1310025
    ["冰川折磨"] = "Glacial Torment", -- event 67, spell 1235548
    ["狂怒的飑风"] = "Raging Squall", -- event 68, spell 1235623
    ["粉碎冰刺"] = "Shattering Frostspike", -- event 69, spell 1235783
    ["寒冰暴雨"] = "Frozen Tempest", -- event 70, spell 1235656
    ["腐坏补给"] = "Spoiled Supplies", -- event 86, spell 1234233
    ["裂地强击"] = "Earthshatter Slam", -- event 87, spell 1234021
    ["贪婪咆哮"] = "Ravenous Bellow", -- event 88, spell 1234681
    ["强力咆哮"] = "Forceful Roar", -- event 89, spell 1255385
    ["回响重击"] = "Echoing Maul", -- event 90, spell 1242860
    ["战神之怒"] = "Fury of the War God", -- event 91, spell 1243273
    ["压制强攻"] = "Overwhelming Onslaught", -- event 92, spell 1297792
    ["镜像"] = "Mirror Images", -- event 120, spell 1264095
    ["邪能飞溅"] = "Fel Spray", -- event 122, spell 1253811
    ["火焰炸弹"] = "Fire Bomb", -- event 123, spell 1214357
    ["当日送达"] = "Same-Day Delivery", -- event 124, spell 474765
    ["绝命凶径"] = "Murder in a Row", -- event 125, spell 1218347
    ["影舞步"] = "Killing Spree", -- event 127, spell 474478
    ["灵魂鞭挞"] = "Spirit Thrash", -- event 163, spell 1262846
    ["虚空奔涌"] = "Void Cascade", -- event 171, spell 1227247
    ["基岩猛击"] = "Bedrock Slam", -- event 173, spell 1234753
    ["播光急奔"] = "Lightsower Dash", -- event 174, spell 1234850
    ["荆棘之刃"] = "Thornblade", -- event 175, spell 1235640
    ["光明之花射线"] = "Lightblossom Beam", -- event 177, spell 1235564
    ["青翠践踏"] = "Verdant Stomp", -- event 178, spell 1236746
    ["唤棘者咆哮"] = "Thorncaller Roar", -- event 179, spell 1236709
    ["嗜血注视"] = "Bloodthirsty Gaze", -- event 180, spell 1253410
    ["光明之火"] = "Lightfire", -- event 181, spell 1239824
    ["光明坠落"] = "Lightfall", -- event 182, spell 1240098
    ["粉碎打击"] = "Pulverizing Strikes", -- event 183, spell 1240210
    ["凶残痛击"] = "Grievous Thrash", -- event 184, spell 1241058
    ["变形：熊"] = "Shapeshift: Bear", -- event 185, spell 1239885
    ["变形：枭兽"] = "Shapeshift: Moonkin", -- event 186, spell 1239882
    ["变形：哈籁尼尔"] = "Shapeshift: Haranir", -- event 187, spell 1239883
    ["峡谷之灵"] = "Spirits of the Vale", -- event 188, spell 1241067
    ["唤醒光绽"] = "Awaken the Lightbloom", -- event 189, spell 1246372
    ["棘刺"] = "Thornspike", -- event 190, spell 1247685
    ["凝聚光线"] = "Concentrated Lightbeam", -- event 191, spell 1246607
    ["光绽精华"] = "Lightbloom's Essence", -- event 192, spell 1246858
    ["毒伤"] = "Envenom", -- event 193, spell 1222795
    ["邪能新星"] = "Fel Nova", -- event 202, spell 1223906
    ["灾厄浪潮"] = "Malefic Wave", -- event 207, spell 1217345
    ["巨响咆哮"] = "Monstrous Roar", -- event 297, spell 1262497
    ["水流喷射"] = "Water Jet", -- event 366, spell 1268562
    ["诱人水泡"] = "Alluring Bubble", -- event 367, spell 1257717
    ["冰霜弹幕"] = "Frost Barrage", -- event 368, spell 1257608
    ["激荡漩涡"] = "Swirling Whirlpools", -- event 369, spell 1258668
    ["深渊之雨"] = "Abyssal Rain", -- event 370, spell 1260837
    ["空灵冲刺"] = "Nether Dash", -- event 558, spell 1222098
    ["利斧投掷"] = "Axe Toss", -- event 559, spell 1214641
    ["光明灌注"] = "Light Infusion", -- event 610, spell 1230304
    ["逃脱"] = "Escape", -- event 613, spell 1248184
    ["服务员"] = "Server", -- event 615, spell 1218465
    ["清洁工"] = "Cleaner", -- event 616, spell 1218466
    ["毒液凝块"] = "Venom Coagulation", -- event 637, spell 1284251
    ["剧毒水滴"] = "Toxic Droplets", -- event 638, spell 1284434
    ["强化猛击"] = "Empowering Slam", -- event 639, spell 1284458
    ["鲜血毒液注射"] = "Bloodvenom Injection", -- event 640, spell 1284487
    ["凋零之血"] = "Blighted Blood", -- event 641, spell 1284483
    ["衰弱瘴气"] = "Debilitating Miasma", -- event 642, spell 1284485
    ["强酸静滞"] = "Vitriolic Stasis", -- event 643, spell 1284588
    ["狂怒侧风"] = "Raging Crosswinds", -- event 652, spell 1285425
    ["剧毒涌动"] = "Venomous Surge", -- event 653, spell 1305959
    ["顶级掠食者"] = "Apex Predator", -- event 664, spell 1277025
    ["呼啸旋涡"] = "Howling Maelstrom", -- event 665, spell 1285732
    ["令人不安的凝视"] = "Unnerving Fixation", -- event 667, spell 1285911
    ["狂暴"] = "Berserk", -- event 668, spell 26662
    ["凋零毒素"] = "Blighted Toxin", -- event 669, spell 1287227
    ["不稳定的瘴气"] = "Unstable Miasma", -- event 673, spell 1288232
    ["精华撕裂"] = "Essence Rend", -- event 675, spell 1287426
    ["盘魂点燃"] = "Soulcoil Ignition", -- event 676, spell 1285681
    ["盘卷祭坛之牙"] = "Fangs of the Coiled Altar", -- event 677, spell 1282487
    ["处斩"] = "Guillotine", -- event 678, spell 1283485
    ["碎斧"] = "Axegrinder", -- event 680, spell 1283832
    ["永恒夜幕"] = "Eternal Nightfall", -- event 682, spell 1286918
    ["影牙"] = "Shadowfang", -- event 683, spell 1286308
    ["幽暗炸弹"] = "Gloombomb", -- event 684, spell 1310882
    ["恐惧行军"] = "Dreadmarch", -- event 685, spell 1289900
    ["灵魂撕裂"] = "Soul Sever", -- event 686, spell 1286573
    ["精魂狂笑"] = "Spiritcackle", -- event 687, spell 1286441
    ["电闪雷鸣"] = "Thunder and Lightning", -- event 689, spell 1288235
    ["过载"] = "Overload", -- event 690, spell 1288428
    ["暴风"] = "Tempest Winds", -- event 691, spell 1288864
    ["狂风之力"] = "Gale Force", -- event 692, spell 1289062
    ["交织步"] = "Entwined Step", -- event 693, spell 1293497
    ["虔诚呼唤"] = "Call of Devotion", -- event 694, spell 1289923
    ["无眠的阿曼尼"] = "Restless Amani", -- event 695, spell 1295397
    ["复仇嘶鸣"] = "Vengeful Hiss", -- event 696, spell 1290679
    ["诱导"] = "Induction", -- event 697, spell 1290531
    ["闪电尖塔"] = "Lightning Spire", -- event 698, spell 1291618
    ["蛇母之怒"] = "Mother's Wrath", -- event 699, spell 1298367
    ["被缚之怒"] = "Rage of the Shackled", -- event 700, spell 1286860
    ["钻地"] = "Burrow", -- event 701, spell 264172
    ["缠绕蛇群"] = "A Knot of Snakes", -- event 702, spell 1290031
    ["雷霆喷吐"] = "Thunder Spit", -- event 703, spell 1289602
    ["孵化"] = "Hatch", -- event 704, spell 1289205
    ["闪电撕咬"] = "Lightning Bite", -- event 705, spell 1290797
    ["毒蛇风暴"] = "Serpentstorm", -- event 706, spell 1293048
    ["附身弹幕"] = "Possession Barrage", -- event 710, spell 1292036
    ["腐蚀洪流"] = "Caustic Deluge", -- event 711, spell 1289192
    ["解除盘卷"] = "Uncoiling", -- event 712, spell 1290001
    ["腐蚀浪潮"] = "Caustic Waves", -- event 719, spell 1292188
    ["灾变祈求"] = "Cataclysmic Invocation", -- event 721, spell 1291390
    ["冰封烈焰"] = "Icebound Flames", -- event 722, spell 1286921
    ["闪现新星"] = "Blink Nova", -- event 723, spell 1296025
    ["巨力重击"] = "Mighty Thud", -- event 725, spell 1296092
    ["旋壳"] = "Shell Spin", -- event 726, spell 1296061
    ["投掷垃圾"] = "Throw Junk", -- event 727, spell 1291933
    ["抛鱼"] = "Fling Fish", -- event 728, spell 1295817
    ["蘑菇投掷"] = "Mushroom Toss", -- event 729, spell 1292104
    ["风暴吐息"] = "Tempest Breath", -- event 730, spell 1293154
    ["紧攫深渊"] = "Grasping Depths", -- event 731, spell 1293212
    ["碎石击"] = "Stone Breaker", -- event 739, spell 1288484
    ["邪恶洪流"] = "Vile Flood", -- event 740, spell 1294293
    ["洪流"] = "Flood", -- event 741, spell 1294921
    ["搅动深渊"] = "Stir the Depths", -- event 742, spell 1290956
    ["盘卷脓液"] = "Coiling Ichor", -- event 743, spell 1290809
    ["剧毒涌现"] = "Venomous Emergence", -- event 744, spell 1291404
    ["怒火释放"] = "Fury Unleashed", -- event 746, spell 1286905
    ["贪婪盛宴"] = "Ravenous Feast", -- event 751, spell 1290516
    ["地狱火碾压"] = "Infernal Crush", -- event 752, spell 1295453
    ["腐蚀唾液"] = "Corrosive Spit", -- event 753, spell 1291478
    ["滴毒之牙"] = "Dripping Fangs", -- event 754, spell 1280935
    ["吐金"] = "Spit Gold", -- event 767, spell 265773
    ["撕裂碎片"] = "Shredding Shards", -- event 768, spell 1295854
    ["霜火连射"] = "Frostfire Volley", -- event 776, spell 1295886
    ["能量涌动"] = "Power Surge", -- event 780, spell 1296871
    ["爆炸惊喜"] = "Explosive Surprise", -- event 781, spell 1297625
    ["幽影破裂"] = "Umbral Rupture", -- event 782, spell 1296963
    ["最终扬升"] = "Final Ascension", -- event 783, spell 1292779
    ["变幻的原型毒液"] = "Shifting Protovenom", -- event 788, spell 1296878
    ["盘卷祭坛亵渎"] = "Defilement of the Coiled Altar", -- event 794, spell 1298381
    ["恶臭咆哮"] = "Fetid Roar", -- event 796, spell 1296219
    ["三重喷吐"] = "Triple Shot", -- event 797, spell 1296220
    ["反刍"] = "Regurgitate", -- event 798, spell 1296058
    ["血腥响尾"] = "Gore Rattle", -- event 799, spell 1298559
    ["毒蛇之咬"] = "Serpent's Bite", -- event 800, spell 1295905
    ["冷酷处斩"] = "Grim Guillotine", -- event 803, spell 1299266
    ["祈求"] = "Invoke", -- event 804, spell 1299673
    ["剧毒孵化"] = "Toxic Incubation", -- event 806, spell 1299757
    ["幽魂盘卷"] = "Spectral Coils", -- event 807, spell 1300530
    ["撕裂"] = "Sever", -- event 811, spell 1299680
    ["剧毒洪流"] = "Toxic Deluge", -- event 812, spell 1299960
    ["同步毒液"] = "Synchronized Venom", -- event 813, spell 1299154
    ["镰尾"] = "Tail Scythe", -- event 814, spell 1298949
    ["濒死喘息"] = "Death Rattle", -- event 816, spell 1299053
    ["怨毒狩猎"] = "Spiteful Hunt", -- event 817, spell 1300503
    ["同化"] = "Assimilation", -- event 818, spell 1300686
    ["切骨者"] = "Boneslicer", -- event 821, spell 1301413
    ["毒牙仪式"] = "Ritual of the Fang", -- event 822, spell 1300876
    ["砍倒"] = "Chop Down", -- event 824, spell 1301350
    ["毒蛇呼唤"] = "Call of the Serpent", -- event 825, spell 1300751
    ["盘绕猎物"] = "Circling Prey", -- event 826, spell 1301510
    ["净化"] = "Cleansed", -- event 827, spell 1301963
    ["污染之秽"] = "Defiling Taint", -- event 828, spell 1301202
    ["剧毒喷吐"] = "Virulent Spit", -- event 830, spell 1302982
    ["凌空猛击"] = "Aerial Smash", -- event 831, spell 1303105
    ["剑刃连击"] = "Blade Combo", -- event 832, spell 268586
    ["镀金毁灭"] = "Gilded Destruction", -- event 833, spell 1303267
    ["狩猎跃击"] = "Hunting Leap", -- event 834, spell 269232
    ["致命咆哮"] = "Deathly Roar", -- event 835, spell 269369
    ["震地之跃"] = "Quaking Leap", -- event 836, spell 1303327
    ["野蛮槌击"] = "Savage Maul", -- event 837, spell 1303488
    ["腐蚀利爪"] = "Caustic Claws", -- event 851, spell 1296310
    ["怒不可遏"] = "Unbound Ferocity", -- event 863, spell 1296898
    ["噬灭烈焰"] = "Hungering Pyre", -- event 865, spell 1305421
    ["冰雹爆裂"] = "Hailburst", -- event 866, spell 396044
    ["霜风"] = "Chillstorm", -- event 867, spell 372851
    ["冰霜过载"] = "Frost Overload", -- event 868, spell 373680
    ["唤醒雏龙"] = "Awaken Whelps", -- event 869, spell 373046
    ["旋转利斧"] = "Whirling Axes", -- event 870, spell 266206
    ["斩首之斧"] = "Severing Axe", -- event 871, spell 266231
    ["翻滚"] = "Barrel Through", -- event 872, spell 266951
    ["衰弱抽击"] = "Debilitating Backhand", -- event 873, spell 266237
    ["电弧"] = "Arc Lightning", -- event 874, spell 1305810
    ["毒性新星"] = "Poison Nova", -- event 875, spell 267273
    ["元素的召唤"] = "Call of the Elements", -- event 876, spell 267060
    ["残余丧钟"] = "Residual Toll", -- event 877, spell 1305993
    ["燃烧腐蚀"] = "Burn Corruption", -- event 878, spell 267639
    ["埋葬"] = "Entomb", -- event 879, spell 267702
    ["排干体液"] = "Drain Fluids", -- event 880, spell 267618
    ["缚焰仪式"] = "Ritual of Blazebinding", -- event 882, spell 372863
    ["熔火巨石"] = "Molten Boulder", -- event 883, spell 372107
    ["灼热打击"] = "Searing Blows", -- event 884, spell 372858
    ["阻断暴雨"] = "Interrupting Cloudburst", -- event 885, spell 381516
    ["变迁之风"] = "Winds of Change", -- event 887, spell 381517
    ["风暴猛击"] = "Stormslam", -- event 888, spell 381512
    ["烈焰喷吐"] = "Inferno Spit", -- event 889, spell 381602
    ["怒吼火息"] = "Roaring Firebreath", -- event 890, spell 381525
    ["甩尾"] = "Tail Thrash", -- event 891, spell 265910
    ["蛇之风"] = "Serpentine Gust", -- event 892, spell 1311987
    ["卢彻的召唤"] = "Lucre's Call", -- event 893, spell 265923
    ["鲜血洪流"] = "Blood Torrent", -- event 896, spell 1303230
    ["血色风暴"] = "Sanguine Storm", -- event 897, spell 1306872
    ["凋零撕裂"] = "Blighted Sever", -- event 898, spell 1307279
    ["贪婪践踏"] = "Ravenous Stomp", -- event 899, spell 1307894
    ["唤醒子嗣"] = "Rouse the Brood", -- event 900, spell 1308356
    ["鲜肉"] = "Fresh Meat", -- event 901, spell 1307921
    ["进食狂热"] = "Feeding Frenzy", -- event 902, spell 1307768
    ["恶臭痛击"] = "Mephitic Thrash", -- event 912, spell 1296301
    ["剧毒弹幕"] = "Toxic Barrage", -- event 938, spell 1310357
    ["剧毒萎缩"] = "Toxic Atrophy", -- event 939, spell 1310547
    ["下潜"] = "Submerge", -- event 949, spell 1292999
    ["暗影浪潮"] = "Dark Waves", -- event 961, spell 1311923
    ["觉醒猛击"] = "Awakening Slam", -- event 973, spell 1312146
    ["刺骨寒霜"] = "Chilling Frost", -- event 976, spell 1313393
    ["光狂疯乱"] = "Lightcrazed Frenzy", -- event 1001, spell 1237073

    -- Upstream pins this name to spell 1299130 (Burrowing Charge); the zh text
    -- is the zhCN name of 1299940/1300326, so translate what is displayed.
    ["复仇猛攻"] = "Vindictive Onslaught", -- event 815, spell 1299130
    -- Upstream placeholder; spell 1273013 does not exist on live.
    ["事件371"] = "Event 371", -- event 371, spell 1273013
}
