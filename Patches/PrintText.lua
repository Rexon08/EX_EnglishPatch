---@diagnostic disable: undefined-global
-- ExBoss.Print.Say is EXBoss's chat facade. Most callers pass L[...] text
-- (English via upstream enUS + our fill-only merge), but several forward
-- raw upstream strings — BossConfig:SetExtraValue failure reasons, voice
-- import/export status lines, TargetAlert messages — that no locale store
-- covers. Translate only those (non-ASCII, non-secret); global print() is
-- untouched.
--
-- ExwindTools:Print is deliberately not wrapped any more: every upstream
-- caller passes L[...] text, and its `msg, ...` string.format path would
-- break if a translation changed the format specifiers.

local _, ns = ...

local function RewriteSay(msg)
    local t = ns.TranslateIfNeeded(msg)
    if t == nil then return false end
    return true, t
end

local function WrapExBossPrint()
    local printer = _G.ExBoss and _G.ExBoss.Print or nil
    if ns.WrapMethodArgs("PrintText:ExBoss.Print.Say", printer, "Say", RewriteSay) then
        ns.Log("PrintText: wrapped ExBoss.Print.Say")
    end
end

ns.OnAddonLoaded("exboss", WrapExBossPrint)
ns.OnPlayerLogin(WrapExBossPrint)
