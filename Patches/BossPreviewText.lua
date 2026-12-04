---@diagnostic disable: undefined-global
-- ExBoss.TemporaryBossPreview:Start(boss) returns (false, reason) with a
-- raw zh literal reason (ExBossTest/TemporaryBossPreview.lua) that BossPage
-- prints through global print() — a chat path no other seam sees.
-- Translate the reason on the way out; every other return passes through.

local _, ns = ...

local function RewriteStartReturns(_, ok, reason, ...)
    if type(ok) ~= "boolean" or ns.IsSecret(ok) or ok ~= false then return false end
    local t = ns.TranslateIfNeeded(reason)
    if t == nil then return false end
    return true, ok, t, ...
end

local function WrapStart()
    local preview = _G.ExBoss and _G.ExBoss.TemporaryBossPreview
    if ns.WrapMethodReturns("BossPreviewText:Start", preview, "Start", RewriteStartReturns) then
        ns.Log("BossPreviewText: wrapped ExBoss.TemporaryBossPreview.Start")
    end
end

ns.OnAddonLoaded("exboss", WrapStart)
ns.OnPlayerLogin(WrapStart)
