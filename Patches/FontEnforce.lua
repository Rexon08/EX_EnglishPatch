---@diagnostic disable: undefined-global
-- Optional cosmetic pass: render settings-panel text in the bundled Latin
-- font instead of the CJK face ExwindCore picks on enUS clients.
--
-- Off by default (EX_EnglishPatchDB.forceLatinFont). It used to replace
-- ExwindTools.MAIN_FONT, but that pointer is also the fallback font of
-- live displays — EXDB:ApplyFont uses it whenever a configured LSM font
-- (e.g. the shipped "default" entry) does not resolve, and TargetAlert,
-- MiniTools and the M+ frames read it directly — so the swap restyled
-- combat text and turned Chinese there into .notdef boxes. MAIN_FONT is
-- now never touched.
--
-- What remains runs only as a visitor of the settings-scope walk in
-- UI/TextReplacementHooks.lua and re-checks the scope itself: only
-- FontStrings owned outright by a settings panel (no pooled frame between
-- them and the root — a pooled lease can be re-dressed for another use),
-- never EditBoxes, nothing in combat. Text that still contains CJK after
-- translation keeps its original face.
-- Even in scope this restyles after upstream has laid the page out, which
-- is why it stays opt-in.

local _, ns = ...

local _origFont = setmetatable({}, { __mode = "k" })

local function Enabled()
    if not (ns.IsEnabled and ns.IsEnabled()) then return false end
    local db = ns.GetDB and ns.GetDB()
    return type(db) == "table" and db.forceLatinFont == true
end

local function TargetFont()
    if type(ns.GetUIFont) ~= "function" then return nil end
    local ok, path = pcall(ns.GetUIFont)
    if not ok or type(path) ~= "string" or path == "" then return nil end
    return path
end

-- A 3-byte UTF-8 lead covers CJK ideographs and CJK punctuation.
local function HasCJKByte(s)
    for i = 1, #s do
        local b = s:byte(i)
        if b >= 0xE0 and b <= 0xEF then return true end
    end
    return false
end

local function Visit(fs)
    if not Enabled() then return end
    local Scope = ns.UI and ns.UI.Scope
    if type(Scope) ~= "table" or Scope.InCombat() then return end
    if Scope.ObjectType(fs) ~= "FontString" then return end
    if Scope.Classify(fs) ~= "settings" then return end

    local font = TargetFont()
    if not font then return end
    local path, size, flags = Scope.SafeMethod(fs, "GetFont")
    if type(path) ~= "string" or Scope.IsSecret(path) then return end
    size = tonumber(size) or 12
    flags = type(flags) == "string" and flags or ""

    local text = Scope.PlainText(fs)
    if text and HasCJKByte(text) then
        local orig = _origFont[fs]
        if orig and path == font then pcall(fs.SetFont, fs, orig, size, flags) end
        return
    end
    if path ~= font then
        _origFont[fs] = path
        pcall(fs.SetFont, fs, font, size, flags)
    end
end

-- Restores every face this pass replaced (toggle switched off). SetFont
-- waits for combat to end: the request is remembered once and replayed on
-- PLAYER_REGEN_ENABLED, however often it was made in combat.
local _revertPending = false

local function RevertAll()
    local Scope = ns.UI and ns.UI.Scope
    if type(Scope) ~= "table" then return end
    if Scope.InCombat() then
        _revertPending = true
        return
    end
    _revertPending = false
    local font = TargetFont()
    for fs, orig in pairs(_origFont) do
        local path, size, flags = Scope.SafeMethod(fs, "GetFont")
        -- Only undo our own write; upstream may have re-dressed it since.
        if type(path) == "string" and not Scope.IsSecret(path) and path == font then
            pcall(fs.SetFont, fs, orig, tonumber(size) or 12, type(flags) == "string" and flags or "")
        end
        _origFont[fs] = nil
    end
end

ns.OnRegenEnabled(function()
    if _revertPending and not Enabled() then RevertAll() end
    _revertPending = false
end)

ns.UI = ns.UI or {}
ns.UI.SettingsFontVisitor = Visit
ns.UI.SettingsFontActive = Enabled
ns.Patches.RevertSettingsFonts = RevertAll
