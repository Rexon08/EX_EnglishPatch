---@diagnostic disable: undefined-global
-- Corrects a unit error in upstream's English output, not a translation.
-- EXMD.ProcessDamageText (ExwindTools ExM+.MythicDamage.lua) abbreviates
-- with zh wan (10^4) / yi (10^8) math, and upstream's enUS only renames the
-- units ("%dW", "%.2fB"), so "10W" is really 100K and "1.50B" is really
-- 150M. We rewrite those spans into honest K/M/B:
--   <int>W        -> (n * 10) K        (10W   -> 100K)
--   <int>.<dd>B   -> (n * 100) M       (1.50B -> 150M, 12.50B -> 1.25B)
-- Only the exact shapes FormatLargeNumber emits are touched: a number that
-- is not glued to a preceding letter/digit/dot, then the unit, then a
-- non-alphanumeric (end, space, punctuation, |r). Spans already present
-- in the input text are upstream's literal description text, not
-- formatter output, and are left alone. ProcessDamageText returns
-- text:gsub(...)'s string and count; both come back.
-- Numbers are coloured by default (|cff02ffc9...): the hex code is masked
-- first, or its trailing digits (or a hex "B") would fuse with the number.

local _, ns = ...

local SPAN_W = "%f[%w%.](%d+)W%f[^%w]"
local SPAN_B = "%f[%w%.](%d+%.%d%d)B%f[^%w]"

local masked = {}
local function MaskColor(code)
    masked[#masked + 1] = code
    return "\001" .. #masked .. "\002"
end
local function UnmaskColor(index)
    return masked[tonumber(index)] or ""
end

local function Mask(text)
    for i = #masked, 1, -1 do masked[i] = nil end
    return (text:gsub("|c%x%x%x%x%x%x%x%x", MaskColor))
end

-- Spans that already exist in the caller's text (set of "10W" / "1.50B").
local literal = {}
local function CollectLiteral(text)
    for k in pairs(literal) do literal[k] = nil end
    if type(text) ~= "string" or not text:find("[WB]") then return end
    local m = text:gsub("|c%x%x%x%x%x%x%x%x", "\001")
    for n in m:gmatch(SPAN_W) do literal[n .. "W"] = true end
    for n in m:gmatch(SPAN_B) do literal[n .. "B"] = true end
end

local function FormatWan(n)
    if literal[n .. "W"] then return nil end
    local v = tonumber(n)
    if not v then return nil end
    return tostring(v * 10) .. "K"
end

local function FormatYi(n)
    if literal[n .. "B"] then return nil end
    local v = tonumber(n)
    if not v then return nil end
    local m = v * 100
    if m >= 1000 then
        local b = m / 1000
        if b == math.floor(b) then return string.format("%dB", b) end
        return string.format("%.2fB", b)
    end
    if m == math.floor(m) then return string.format("%dM", m) end
    return string.format("%.1fM", m)
end

-- `input` is the text upstream was given (nil when unknown).
local function ConvertWesternUnits(text, input)
    if type(text) ~= "string" or text == "" then return text end
    if not text:find("[WB]") then return text end
    CollectLiteral(input)
    local out = Mask(text)
    out = out:gsub(SPAN_W, FormatWan)
    out = out:gsub(SPAN_B, FormatYi)
    if #masked > 0 then out = out:gsub("\001(%d+)\002", UnmaskColor) end
    return out
end

local function RewriteReturns(callArgs, text, ...)
    if ns.IsSecret(text) or type(text) ~= "string" then return false end
    local input = callArgs[1]
    if ns.IsSecret(input) or type(input) ~= "string" then input = nil end
    local out = ConvertWesternUnits(text, input)
    if out == text then return false end
    return true, out, ...
end

local function WrapProcessDamageText()
    if ns.WrapMethodReturns("Format:EXMD.ProcessDamageText", _G.EXMD, "ProcessDamageText", RewriteReturns) then
        ns.Log("Format: wrapped EXMD.ProcessDamageText for K/M output")
    end
end

ns.OnAddonLoaded("exwindtools", WrapProcessDamageText)
ns.OnPlayerLogin(WrapProcessDamageText)

ns.UI = ns.UI or {}
ns.UI.MythicDamageFormat = { ConvertWesternUnits = ConvertWesternUnits }
