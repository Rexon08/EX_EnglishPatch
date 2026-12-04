---@diagnostic disable: undefined-global
-- Combat-deferred queue. Frame geometry mutations (SetWidth/SetSize/SetPoint)
-- taint during combat lockdown, so route them through RunSafe: if in combat,
-- queue and flush on PLAYER_REGEN_ENABLED; otherwise run immediately.

local _, ns = ...

-- Hooks that defer through here can fire every frame in a long fight
-- (SetText watchers, render hooks); everything queued is cosmetic and is
-- re-derived on the next out-of-combat render, so overflow is dropped
-- rather than letting the queue grow for the whole encounter.
local MAX_QUEUE = 256

ns._combatQueue = ns._combatQueue or {}
ns._combatDropped = ns._combatDropped or 0

local function InCombat()
    return type(InCombatLockdown) == "function" and InCombatLockdown() == true
end

-- Returns ran, queued: (true) ran now; (false, true) deferred;
-- (false, false) dropped because the queue is full.
function ns.RunSafe(label, fn)
    if type(fn) ~= "function" then return false, false end
    if InCombat() then
        local queue = ns._combatQueue
        if #queue >= MAX_QUEUE then
            ns._combatDropped = ns._combatDropped + 1
            return false, false
        end
        queue[#queue + 1] = { label = label, fn = fn }
        return false, true
    end
    local ok, err = pcall(fn)
    if not ok then
        ns.Warn("RunSafe(" .. ns.SafeText(label) .. "): " .. ns.SafeText(err))
    end
    return true
end

function ns.FlushCombatQueue()
    if InCombat() then return end
    local queue = ns._combatQueue
    ns._combatQueue = {}
    for i = 1, #queue do
        local entry = queue[i]
        local ok, err = pcall(entry.fn)
        if not ok then
            ns.Warn("FlushCombatQueue(" .. ns.SafeText(entry.label) .. "): " .. ns.SafeText(err))
        end
    end
    if ns._combatDropped > 0 then
        ns.Warn("combat queue overflow: dropped " .. ns._combatDropped .. " deferred calls")
        ns._combatDropped = 0
    end
end

function ns.InCombat()
    return InCombat()
end
