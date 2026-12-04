---@diagnostic disable: undefined-global
-- Registers the Settings category with the master enable + a few
-- translation-quality toggles, via the 11.0/12.0 Settings API (signatures
-- checked against the 12.1.7 Blizzard_Settings_Shared source).

local _, ns = ...

local CATEGORY_NAME = "EX English Patch"

local function HasSettingsAPI()
    return type(Settings) == "table"
        and type(Settings.RegisterVerticalLayoutCategory) == "function"
        and type(Settings.RegisterAddOnCategory) == "function"
        and type(Settings.RegisterAddOnSetting) == "function"
        and type(Settings.CreateCheckbox) == "function"
end

-- pcall-wrapped so any future API tweak downgrades to "no checkbox"
-- rather than a hard error.
local function RegisterCheckbox(category, label, tooltip, variableKey, defaultValue)
    local db = ns.GetDB()
    local setting
    local ok, err = pcall(function()
        setting = Settings.RegisterAddOnSetting(
            category,
            ns.NAME .. "_" .. variableKey, -- variable (unique id)
            variableKey,                   -- variableKey
            db,                            -- variableTbl
            type(defaultValue),            -- variableType
            label,                         -- name (display)
            defaultValue                   -- defaultValue
        )
    end)
    if not ok or not setting then
        ns.Warn("Settings.RegisterAddOnSetting failed for " .. variableKey
            .. ": " .. tostring(err))
        return nil
    end

    if type(Settings.CreateCheckbox) == "function" then
        Settings.CreateCheckbox(category, setting, tooltip)
    end

    setting:SetValueChangedCallback(function(_, value)
        db[variableKey] = value and true or false
    end)
    return setting
end

local function BuildPanel()
    if ns.IsMarked("UI", "SettingsPanel") then return end
    if not HasSettingsAPI() then
        ns.Warn("Settings API unavailable; skipping panel registration")
        return
    end
    ns.Mark("UI", "SettingsPanel")

    local category, layout = Settings.RegisterVerticalLayoutCategory(CATEGORY_NAME)

    -- Header / hint
    if type(layout) == "table" and type(layout.AddInitializer) == "function"
        and type(CreateSettingsListSectionHeaderInitializer) == "function" then
        layout:AddInitializer(CreateSettingsListSectionHeaderInitializer(
            "Translation"))
    end

    RegisterCheckbox(category,
        "Enable English overlay (requires /reload)",
        "Master switch for every translation this addon applies. Turning it on or off takes full effect only after /reload.",
        "enabled", true)

    local fontSetting = RegisterCheckbox(category,
        "Latin font in EX settings panels",
        "Render EXBoss / Exwind settings-panel text in a Latin font instead of the CJK face ExwindCore picks. Settings panels only; combat displays always keep their configured fonts. Turning it on applies the next time a settings page opens or refreshes; turning it off restores the original fonts right away (after combat ends, if you are in combat).",
        "forceLatinFont", false)
    if fontSetting then
        fontSetting:SetValueChangedCallback(function(_, value)
            ns.GetDB().forceLatinFont = value and true or false
            if not value and type(ns.Patches.RevertSettingsFonts) == "function" then
                ns.Patches.RevertSettingsFonts()
            end
        end)
    end

    Settings.RegisterAddOnCategory(category)
    ns._settingsCategory = category
end

-- Registered even when the patch is disabled: the master checkbox here is
-- the only way back on. The panel only touches EX_EnglishPatchDB.
ns.OnPlayerLoginAlways(BuildPanel)

function ns.OpenSettings()
    if type(Settings) ~= "table" then return false end
    if type(Settings.OpenToCategory) ~= "function" then return false end
    if not ns._settingsCategory then return false end
    -- 12.1.7 OpenToCategory takes the category ID only.
    if type(ns._settingsCategory.GetID) ~= "function" then return false end
    local id = ns._settingsCategory:GetID()
    if id == nil then return false end
    return (pcall(Settings.OpenToCategory, id))
end

-- Global entry point invoked by the TOC's AddonCompartmentFunc.
function _G.EX_EnglishPatch_OnCompartmentClick()
    if not ns.OpenSettings() then
        if DEFAULT_CHAT_FRAME and DEFAULT_CHAT_FRAME.AddMessage then
            DEFAULT_CHAT_FRAME:AddMessage(
                "|cff66ccff[EX-Patch]|r Open Interface > AddOns > EX English Patch.")
        end
    end
end
