---@diagnostic disable: undefined-global
-- Display-side translation helpers. Nothing here writes upstream data or
-- saved variables; callers decide where a result is shown.
--
--   IsSecret                  12.x secret-value guard (fails closed: an
--                             erroring probe counts as secret).
--   StashOriginal/GetOriginal originals of the few upstream display fields
--                             we rewrite, kept in a weak-keyed side table.
--   MobName(npcID, zh)        upstream EXBOSS_TRASH_CD_LOCALE by npcID
--                             first, then our curated zh -> en mob names.
--   DisplayText(text)         whole-string / substring rewrite of visible
--                             zh text against our curated tables, then
--                             upstream's own enUS locale stores.
-- Lookups return nil when nothing matches, so callers can tell "no
-- translation" apart from "translation == input".

local _, ns = ...

ns.Resolver = ns.Resolver or {}
local R = ns.Resolver

local function NonEmptyString(s)
    if type(s) ~= "string" then return nil end
    if s == "" then return nil end
    return s
end

-- 12.x secret values report type "string" but taint any compare, length or
-- pattern op; callers must bail out before touching them.
local function IsSecret(v)
    local probe = rawget(_G, "issecretvalue")
    if type(probe) ~= "function" then return false end
    local ok, secret = pcall(probe, v)
    return (not ok) or secret == true
end
R.IsSecret = IsSecret

-- ── Originals of upstream rows we rewrite ──────────────────────────────
-- Weak-keyed side table: foreign fields on upstream rows would leak into
-- any upstream pairs() walk (copies, exports, hashes).
local _originals = setmetatable({}, { __mode = "k" })

function R.StashOriginal(row, field)
    if type(row) ~= "table" or type(field) ~= "string" then return end
    local bucket = _originals[row]
    if not bucket then
        bucket = {}
        _originals[row] = bucket
    end
    if bucket[field] == nil and row[field] ~= nil then
        bucket[field] = row[field]
    end
end

function R.GetOriginal(row, field)
    local bucket = type(row) == "table" and _originals[row] or nil
    return bucket and bucket[field] or nil
end

-- ── NPC / mob names ─────────────────────────────────────────────────────
-- Upstream ships EXBOSS_TRASH_CD_LOCALE (npcID -> per-locale name); it is
-- author-maintained English, so it outranks our curated zh map.
function R.MobNameByID(npcID)
    npcID = tonumber(npcID)
    if not npcID then return nil end

    local store = rawget(_G, "EXBOSS_TRASH_CD_LOCALE")
    local row = type(store) == "table" and store[npcID] or nil
    if type(row) == "table" then
        local en = NonEmptyString(row.enUS)
        if en then return en end
    end
    return nil
end

function R.MobNameByZh(zh)
    zh = NonEmptyString(zh)
    if not zh then return nil end
    local mobSpells = ns.Translations.MobSpells
    local names = mobSpells and mobSpells.MobNames
    return names and names[zh] or nil
end

function R.MobName(npcID, fallbackZh)
    return R.MobNameByID(npcID) or R.MobNameByZh(fallbackZh)
end


-- ── Generic display strings ───────────────────────────────────────────
-- Display-only: rewrites visible UI text that bypassed the locale proxies.
-- Never feeds translated values back into addon storage.
--
-- Dictionary = our curated tables first (they win), then upstream's own
-- enUS locale stores as a read-only fallback, so text upstream captured
-- before a locale switch still has an English source.
--
-- Whole-string matches may use any key. Substring rewriting is limited to
-- keys long enough to be unambiguous: a short key inside a longer phrase
-- is usually a fragment of a different word, and rewriting it produces
-- half-English text. Upstream keys need a longer minimum than curated ones
-- because nobody reviewed them as fragments.
--
-- Hot path: a single panel show can visit hundreds of FontStrings. Results
-- are memoized; misses only test keys whose lead character occurs in the
-- text.

-- Minimum UTF-8 code points for a key to take part in substring rewriting.
-- Read at dictionary build; exposed so tooling can measure alternatives.
-- Evidence (Tools/_resolver_corpus.lua, 8038 distinct upstream zh strings):
-- upstream keys at >=3 glyphs add 83 more half-translated outputs than >=4
-- and no extra fully-English one; >=5 drops the 1130 four-glyph phrases.
R.SubstringMinGlyphs = { curated = 3, upstream = 4 }

-- A substring rewrite that still leaves Han in the text is discarded and
-- the original returned: "Nalorakk" + a leftover zh suffix reads worse than
-- untouched zh, and is how fragment matches corrupt phrases.
R.SubstringAllOrNothing = true

-- Memo entries live for the whole session; without a cap, dynamic
-- high-byte strings (chat lines, zh player names) grow the table without
-- bound. Wiping is cheap — entries re-memoize on demand.
local MAX_RESULT_CACHE = 4000

local function GlyphCount(s)
    local _, n = s:gsub("[^\128-\191]", "")
    return n
end

-- CJK Unified Ideographs (incl. Extension A): U+3400..U+9FFF. CJK
-- punctuation (U+3000..U+33FF) and fullwidth forms are not Han.
local function HasHan(s)
    return s:find("\227[\144-\191]") ~= nil or s:find("[\228-\233]") ~= nil
end
R.HasHan = HasHan

-- All zh keys contain a byte >= 0x80, so pure-ASCII text never matches.
local function HasHighByte(s)
    return s:find("[\128-\255]") ~= nil
end

local UTF8_CHAR = "[%z\1-\127\194-\244][\128-\191]*"

local function LeadChar(s)
    return s:match("^" .. UTF8_CHAR)
end

local function SortKeysByLengthDesc(a, b)
    if #a == #b then return a < b end
    return #a > #b
end

local function ReplaceLiteral(text, needle, replacement)
    local startPos, endPos = text:find(needle, 1, true)
    if not startPos then return text, false end

    local out = {}
    local cursor = 1
    while startPos do
        out[#out + 1] = text:sub(cursor, startPos - 1)
        out[#out + 1] = replacement
        cursor = endPos + 1
        startPos, endPos = text:find(needle, cursor, true)
    end
    out[#out + 1] = text:sub(cursor)
    return table.concat(out), true
end

local _displayCache = nil
local _displayResultCache = nil
local _displayResultCount = 0
-- Store tables seen at the last build; nil once every store was present,
-- after which availability is never re-checked.
local _storeSignature = nil

local function MemoResult(text, value)
    if not _displayResultCache then return end
    if _displayResultCount >= MAX_RESULT_CACHE then
        _displayResultCache = {}
        _displayResultCount = 0
    end
    if _displayResultCache[text] == nil then
        _displayResultCount = _displayResultCount + 1
    end
    _displayResultCache[text] = value
end

local function SafeField(t, key)
    if type(t) ~= "table" then return nil end
    return rawget(t, key)
end

local function NonEmptyStore(store)
    return type(store) == "table" and next(store) ~= nil and store or nil
end

-- Upstream's enUS stores, read-only. Either may be absent (addon disabled)
-- or not yet filled when the dictionary is first built.
local function UpstreamStores()
    local exBoss = SafeField(SafeField(SafeField(rawget(_G, "ExBoss"), "Locale"), "_stores"), "enUS")
    local exwind = SafeField(SafeField(rawget(_G, "ExwindLocale"), "_stores"), "enUS")
    return NonEmptyStore(exBoss), NonEmptyStore(exwind)
end

local function StoresChanged()
    local sig = _storeSignature
    if not sig then return false end
    local a, b = UpstreamStores()
    return a ~= sig[1] or b ~= sig[2]
end

local function BuildDisplayCache()
    local T = ns.Translations
    local moduleStrings = T.ModuleStrings or {}
    local mobSpells = T.MobSpells or {}
    local minCurated = tonumber(R.SubstringMinGlyphs.curated) or 3
    local minUpstream = tonumber(R.SubstringMinGlyphs.upstream) or minCurated

    local exact = {}     -- every key, whole-string match
    -- CandidateKeys sorts the combined matches. Sorting individual
    -- buckets at login would do extra work for many keys never used.
    local buckets = {}   -- lead char -> substring-eligible keys

    local function Add(key, value, minGlyphs)
        if type(key) ~= "string" or key == "" or exact[key] ~= nil
           or type(value) ~= "string" or value == "" or value == key then
            return
        end
        exact[key] = value
        if minGlyphs and HasHighByte(key) and GlyphCount(key) >= minGlyphs then
            local lead = LeadChar(key)
            if lead then
                local bucket = buckets[lead]
                if not bucket then
                    bucket = {}
                    buckets[lead] = bucket
                end
                bucket[#bucket + 1] = key
            end
        end
    end

    local function Merge(map, minGlyphs)
        if type(map) ~= "table" then return end
        for key, value in pairs(map) do Add(key, value, minGlyphs) end
    end

    -- Curated, substring-eligible. First writer wins per key.
    Merge(T.ForceOverride, minCurated)
    Merge(moduleStrings.DisplayText, minCurated)
    Merge(moduleStrings, minCurated)
    Merge(mobSpells.MobNames, minCurated)
    Merge(T.VoicePackNames, minCurated)
    Merge(T.VoiceLabels, minCurated)
    Merge(T.ExBossL, minCurated)
    Merge(T.ExwindCoreL, minCurated)
    -- Raw data-table names (instance, boss) that some upstream pages print
    -- unlocalized; translated here because the data rows themselves are
    -- join keys and must stay zh.
    Merge(T.MapNamesByZh, minCurated)
    Merge(T.EncountersByZh, minCurated)

    -- Curated, whole-string only: spell and event names are common as
    -- fragments of longer labels.
    Merge(moduleStrings.ExactOnly, nil)
    -- An encounter can deliberately label an event differently from
    -- the spell attached to it. Match the words the player sees first.
    Merge(T.ExBossEventNames, nil)
    Merge(T.SpellNamesByZh, nil)

    -- Upstream fallback: only zh keys mapped to a real English string.
    local exBossStore, exwindStore = UpstreamStores()
    for _, store in ipairs({ exBossStore or {}, exwindStore or {} }) do
        for key, value in pairs(store) do
            if type(key) == "string" and HasHighByte(key)
               and type(value) == "string" and not HasHan(value) then
                Add(key, value, minUpstream)
            end
        end
    end

    if exBossStore and exwindStore then
        _storeSignature = nil
    else
        _storeSignature = { exBossStore, exwindStore }
    end
    _displayCache = { exact = exact, buckets = buckets }
    _displayResultCache = {}
    _displayResultCount = 0
    return _displayCache
end

-- Rebuild after runtime mutation of ns.Translations.* or the thresholds.
-- Mainly for probes; the addon itself never mutates them at runtime.
function R.InvalidateDisplayCache()
    _displayCache = nil
    _displayResultCache = nil
    _displayResultCount = 0
    _storeSignature = nil
end

-- Keys that could occur in `text`: those whose lead character does, longest
-- first so a long phrase wins over a fragment it contains.
local function CandidateKeys(text, buckets)
    local seen, out = {}, {}
    for ch in text:gmatch(UTF8_CHAR) do
        if not seen[ch] then
            seen[ch] = true
            local bucket = buckets[ch]
            if bucket then
                for i = 1, #bucket do out[#out + 1] = bucket[i] end
            end
        end
    end
    if #out > 1 then table.sort(out, SortKeysByLengthDesc) end
    return out
end

function R.DisplayText(text)
    if type(text) ~= "string" or IsSecret(text) or text == "" then return text, false end

    -- Pure-ASCII text can never match a zh key; the scan is cheaper than
    -- a permanent memo entry (timer/number strings are mostly unique).
    if not HasHighByte(text) then return text, false end

    if _displayCache and StoresChanged() then R.InvalidateDisplayCache() end

    local resultCache = _displayResultCache
    if resultCache then
        local memo = resultCache[text]
        if memo == false then return text, false end
        if memo ~= nil then return memo, true end
    end

    local cache = _displayCache or BuildDisplayCache()

    local exact = cache.exact[text]
    if exact then
        MemoResult(text, exact)
        return exact, true
    end

    local out = text
    local changed = false
    local keys = CandidateKeys(text, cache.buckets)
    local exactMap = cache.exact
    for i = 1, #keys do
        local key = keys[i]
        if out:find(key, 1, true) then
            local replaced, didReplace = ReplaceLiteral(out, key, exactMap[key])
            if didReplace then
                out = replaced
                changed = true
            end
        end
    end

    if changed and not (R.SubstringAllOrNothing and HasHan(out)) then
        MemoResult(text, out)
        return out, true
    end
    MemoResult(text, false)
    return text, false
end

function ns.TranslateDisplayText(text)
    return R.DisplayText(text)
end
