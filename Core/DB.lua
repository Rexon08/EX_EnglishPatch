---@diagnostic disable: undefined-global
-- Owns EX_EnglishPatchDB: master enable, a few toggles, schema version, and
-- a one-shot migration flag. Translation state is never persisted; the
-- locale overlay lives in memory only.

local _, ns = ...

local CURRENT_SCHEMA = ns.SCHEMA

local DEFAULTS = {
    schema               = CURRENT_SCHEMA,
    enabled              = true,
    forceLatinFont       = false,
    migratedFromOldPatch = false,
}

-- Keys whose consumers are gone. Pruned so the file does not suggest a
-- live setting; every other stored choice is left as the user set it.
local RETIRED = { "fitWidths", "voiceLabelsEnglish" }

local function ApplyDefaults(db)
    for key, value in pairs(DEFAULTS) do
        if db[key] == nil then
            db[key] = value
        end
    end
    return db
end

local function PruneRetired(db)
    for i = 1, #RETIRED do
        db[RETIRED[i]] = nil
    end
end

local function MigrateFromOldPatch(db)
    if db.migratedFromOldPatch == true then return end
    local old = rawget(_G, "EXEnglishPatchDB")
    if type(old) == "table" then
        -- Old DB only had `language`; treat anything other than enUS/nil
        -- as "user disabled the patch". The old DB is left in place.
        db.enabled = old.language == nil or tostring(old.language) == "enUS"
    end
    db.migratedFromOldPatch = true
end

-- Saved variables are assigned after our files run and before our
-- ADDON_LOADED, so only the event bus calls this. Initialising earlier
-- would read a nil global, report defaults (enabled = true even for a user
-- who turned the patch off) and write a table the client then replaces.
function ns.InitDB()
    EX_EnglishPatchDB = type(EX_EnglishPatchDB) == "table" and EX_EnglishPatchDB or {}
    ApplyDefaults(EX_EnglishPatchDB)
    PruneRetired(EX_EnglishPatchDB)
    if tonumber(EX_EnglishPatchDB.schema) ~= CURRENT_SCHEMA then
        EX_EnglishPatchDB.schema = CURRENT_SCHEMA
    end
    MigrateFromOldPatch(EX_EnglishPatchDB)
    ns.db = EX_EnglishPatchDB
    return ns.db
end

-- Before ADDON_LOADED callers get an in-memory defaults view; it is never
-- assigned to the saved-variable global.
local preload

function ns.GetDB()
    if ns.db then return ns.db end
    if not preload then preload = ApplyDefaults({}) end
    return preload
end

function ns.IsDBReady()
    return ns.db ~= nil
end

function ns.IsEnabled()
    local db = ns.GetDB()
    return db.enabled == true
end
