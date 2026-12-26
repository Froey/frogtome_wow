local _, Frogtome = ...
if not Frogtome.UI then
	Frogtome.UI = {}
end
if not Frogtome.UI.Pages then
	Frogtome.UI.Pages = {}
end
Frogtome.UI.Pages.SettingsPage = {}

local Log = Frogtome.Root.Log
local Settings = Frogtome.Settings.Settings
local SettingsPage = Frogtome.UI.Pages.SettingsPage
local Strings = Frogtome.UI.Strings
local UI = Frogtome.UI.UI
local UIConfig = Frogtome.UI.UIConfig

----------------------------
-- Display Update Process --
----------------------------

function SettingsPage:UpdateSettingFields(settingFields)
	for setting, field in pairs(settingFields) do
		-- Update the current values of the fields
		if field.Account then
			local accountValue = Settings:GetAccountValue(setting)
			if accountValue == true or accountValue == false then
				field.Account:SetChecked(accountValue)
			end
		end
		if field.Character then
			local characterValue = Settings:GetCharacterValue(setting)
			if characterValue == true or characterValue == false then
				field.Character:SetChecked(characterValue)
			end
		end
		
		-- Update usability of the fields
		if field.Account and field.Account.SetEnabled then
			if Settings:CanEditSettingAtAccountLevel(setting) then
				field.Account:SetEnabled(true)
				field.Account:SetAlpha(1)
			else
				field.Account:SetEnabled(false)
				field.Account:SetAlpha(UIConfig.SETTINGS_PAGE_DISABLED_CONTROL_ALPHA)
			end
		end
		if field.Character and field.Character.SetEnabled then
			if Settings:CanEditSettingAtCharacterLevel(setting) then
				field.Character:SetEnabled(true)
				field.Character:SetAlpha(1)
			else
				field.Character:SetEnabled(false)
				field.Character:SetAlpha(UIConfig.SETTINGS_PAGE_DISABLED_CONTROL_ALPHA)
			end
		end
		
		-- Update whether a reload is necessary
		if SettingsPage.SettingsOnBuild then
			local currentValue = Settings:Get(setting)
			local buildValue = SettingsPage.SettingsOnBuild[setting]
			
			if buildValue ~= nil and currentValue ~= buildValue then
				field.ReloadIndicator:SetShown(true)
				UI:ApplyTextWidgetFont(field.Label, UIConfig.SETTINGS_PAGE_RELOAD_INDICATOR_COLOR)
			else
				field.ReloadIndicator:SetShown(false)
				UI:ApplyTextWidgetFont(field.Label, UIConfig.GLOBAL_LABEL_TEXT_COLOR)
			end
		end
	end
end

function SettingsPage:UpdateExpandedFrameView()
	SettingsPage:UpdateSettingFields(SettingsPage.Page.ExpandedFrameView.SettingFields)
end

function SettingsPage:UpdateCondensedFrameView()
	SettingsPage:UpdateSettingFields(SettingsPage.Page.CondensedFrameView.SettingFields)
end

function SettingsPage:UpdateDisplay(force)
	if not force and not SettingsPage.Page:IsVisible() then
		return
	end
	
	if force or SettingsPage.Page.ExpandedFrameView:IsVisible() then
		SettingsPage:UpdateExpandedFrameView()
	end
	if force or SettingsPage.Page.CondensedFrameView:IsVisible() then
		SettingsPage:UpdateCondensedFrameView()
	end
end

----------------------------------
-- Display Update Functionality --
----------------------------------

------------------------
-- Listener Functions --
------------------------

function SettingsPage:OnExpandedFrameViewShown()
	SettingsPage:UpdateDisplay(true)
end

function SettingsPage:OnCondensedFrameViewShown()
	SettingsPage:UpdateDisplay(true)
end

function SettingsPage:OnPageShown()
	SettingsPage:UpdateDisplay(true)
end

function SettingsPage:OnPageHidden()
	-- TODO
end

function SettingsPage:OnResetToDefaultSettingsButtonClicked()
	Settings:ResetAllSettings()
	SettingsPage:UpdateDisplay(true)
end

-----------------------
-- Page Construction --
-----------------------

function SettingsPage:CreateSettingsSectionWidgets(tableFrame, tableParams, sectionStringKey, rowIndex, y)
	UI:SetTableRowParameters(tableParams, rowIndex, y, nil, UIConfig.SETTINGS_PAGE_SECTION_FONT_SIZE)
	UI:CreateTableText(tableParams, tableFrame, Strings:Get(sectionStringKey), UIConfig.GLOBAL_SECTION_TEXT_COLOR, 1, rowIndex)
	UI:SetTableRowParameters(tableParams, rowIndex, y, nil, UIConfig.SETTINGS_PAGE_COLUMN_HEADER_FONT_SIZE)
	UI:CreateTableText(tableParams, tableFrame, Strings:Get("SETTINGS_PAGE_ACCOUNT_HEADER"), UIConfig.GLOBAL_COLUMN_HEADER_COLOR, 3, rowIndex)
	UI:CreateTableText(tableParams, tableFrame, Strings:Get("SETTINGS_PAGE_CHARACTER_HEADER"), UIConfig.GLOBAL_COLUMN_HEADER_COLOR, 5, rowIndex)
	
	y = y - UIConfig.SETTINGS_PAGE_SECTION_FONT_SIZE - UIConfig.SETTINGS_PAGE_SECTION_START_SPACING
	rowIndex = rowIndex + 1
	
	return rowIndex, y
end

function SettingsPage:CreateSettingWidgets(view, tableFrame, tableParams, setting, settingStringKey, rowIndex, y)
	UI:SetTableRowParameters(tableParams, rowIndex, y, nil, UIConfig.SETTINGS_PAGE_LINE_FONT_SIZE)
	view.SettingFields[setting] = {}
	view.SettingFields[setting].Label = UI:CreateTableText(tableParams, tableFrame, Strings:Get(settingStringKey), UIConfig.GLOBAL_LABEL_TEXT_COLOR, 2, rowIndex)
	
	if not (setting == Settings.CHAR_SPECIFIC_SETTINGS) then
		view.SettingFields[setting].Account = UI:CreateTableCheckbox(tableParams, tableFrame, false, function(value)
			Settings:SetAccountValue(setting, value)
		end, 3, rowIndex, 0, math.ceil(UIConfig.SETTINGS_PAGE_LINE_FONT_SIZE / 2) + 2)
	end
	
	view.SettingFields[setting].ReloadIndicator = UI:CreateTableText(tableParams, tableFrame, Strings:Get("SETTINGS_PAGE_RELOAD_INDICATOR"), UIConfig.SETTINGS_PAGE_RELOAD_INDICATOR_COLOR, 4, rowIndex, 0, UIConfig.SETTINGS_PAGE_RELOAD_INDICATOR_OFFSET_Y)
	
	if Settings.CharSettingFlags[setting] then
		view.SettingFields[setting].Character = UI:CreateTableCheckbox(tableParams, tableFrame, false, function(value)
			Settings:SetCharacterValue(setting, value)
		end, 5, rowIndex, 0, math.ceil(UIConfig.SETTINGS_PAGE_LINE_FONT_SIZE / 2) + 2)
	end
	
	y = y - UIConfig.SETTINGS_PAGE_LINE_FONT_SIZE - UIConfig.SETTINGS_PAGE_LINE_SPACING
	rowIndex = rowIndex + 1
	
	return rowIndex, y
end

function SettingsPage:CreateSettingWidgetsAtGroupEnd(view, tableFrame, tableParams, setting, settingStringKey, rowIndex, y)
	local newRowIndex, newY = SettingsPage:CreateSettingWidgets(view, tableFrame, tableParams, setting, settingStringKey, rowIndex, y)
	
	newY = newY + UIConfig.SETTINGS_PAGE_LINE_SPACING - UIConfig.SETTINGS_PAGE_LINE_GROUP_SPACING
	
	return newRowIndex, newY
end

function SettingsPage:CreateSettingWidgetsAtSectionEnd(view, tableFrame, tableParams, setting, settingStringKey, rowIndex, y)
	local newRowIndex, newY = SettingsPage:CreateSettingWidgets(view, tableFrame, tableParams, setting, settingStringKey, rowIndex, y)
	
	newY = newY + UIConfig.SETTINGS_PAGE_LINE_SPACING - UIConfig.SETTINGS_PAGE_SECTION_END_SPACING
	
	return newRowIndex, newY
end

function SettingsPage:BuildExpandedFrameView(page)
	local view = UI:CreateExpandedView(page)
	local widget
	
	-- Scroll Frame Setup
	
	local tableScrollFrame = CreateFrame("ScrollFrame", nil, view, "UIPanelScrollFrameTemplate")
	tableScrollFrame:SetPoint("TOPLEFT", view, "TOPLEFT", UIConfig.SETTINGS_PAGE_SCROLL_FRAME_INSET_LEFT, -UIConfig.SETTINGS_PAGE_SCROLL_FRAME_INSET_TOP)
	tableScrollFrame:SetPoint("BOTTOMRIGHT", view, "BOTTOMRIGHT", -UIConfig.SETTINGS_PAGE_SCROLL_FRAME_INSET_RIGHT, UIConfig.SETTINGS_PAGE_SCROLL_FRAME_INSET_BOTTOM)
	view.TableScrollFrame = tableScrollFrame
	
	local tableFrame = CreateFrame("Frame", nil, tableScrollFrame)
	tableFrame:SetSize(UIConfig.MAIN_FRAME_CONTENT_WIDTH - UIConfig.FARMING_PAGE_LINE_START_OFFSET_X, 200)
	tableFrame:SetPoint("TOP", tableScrollFrame, "TOP", 0, 0)
	tableScrollFrame:SetScrollChild(tableFrame)
	view.TableFrame = tableFrame
	
	-- Settings Table Setup
	
	local settingsTableParams = UI:CreateTableParameters("TOPLEFT")
	UI:SetTableColumnParameters(settingsTableParams, 1, UIConfig.SETTINGS_PAGE_TABLE_START_OFFSET_X, "TOPLEFT", nil)
	UI:SetTableColumnParameters(settingsTableParams, 2, UIConfig.SETTINGS_PAGE_LINE_START_OFFSET_X, "TOPLEFT", nil)
	UI:SetTableColumnParameters(settingsTableParams, 3, UIConfig.SETTINGS_PAGE_ACCOUNT_VALUE_COL_X, "TOP", nil)
	UI:SetTableColumnParameters(settingsTableParams, 4, UIConfig.SETTINGS_PAGE_RELOAD_INDICATOR_COL_X, "TOP", UIConfig.SETTIGNS_PAGE_RELOAD_INDICATOR_FONT_SIZE)
	UI:SetTableColumnParameters(settingsTableParams, 5, UIConfig.SETTINGS_PAGE_CHARACTER_VALUE_COL_X, "TOP", nil)
	
	local y = UIConfig.SETTINGS_PAGE_TABLE_START_OFFSET_Y
	local rowIndex = 1
	
	view.SettingFields = {}
	
	-- General Settings
	
	rowIndex, y = SettingsPage:CreateSettingsSectionWidgets(tableFrame, settingsTableParams, "SETTINGS_PAGE_GENERAL_SECTION", rowIndex, y)
	
	rowIndex, y = SettingsPage:CreateSettingWidgets(view, tableFrame, settingsTableParams, Settings.SHOW_WELCOME_MESSAGE, "SETTINGS_PAGE_GENERAL_WELCOME_MESSAGE", rowIndex, y)
	rowIndex, y = SettingsPage:CreateSettingWidgetsAtGroupEnd(view, tableFrame, settingsTableParams, Settings.SHOW_FUN_FACTS, "SETTINGS_PAGE_GENERAL_FUN_FACTS", rowIndex, y)
	
	rowIndex, y = SettingsPage:CreateSettingWidgetsAtSectionEnd(view, tableFrame, settingsTableParams, Settings.TRUNCATE_MONEY, "SETTINGS_PAGE_GENERAL_TRUNCATE_MONEY", rowIndex, y)
	
	-- Character-Specific Settings
	
	rowIndex, y = SettingsPage:CreateSettingsSectionWidgets(tableFrame, settingsTableParams, "SETTINGS_PAGE_CHAR_SPECIFIC_SECTION", rowIndex, y)
	
	rowIndex, y = SettingsPage:CreateSettingWidgetsAtSectionEnd(view, tableFrame, settingsTableParams, Settings.CHAR_SPECIFIC_SETTINGS, "SETTINGS_PAGE_CHAR_SPECIFIC_ENABLE", rowIndex, y)
	
	-- Interface Settings
	
	rowIndex, y = SettingsPage:CreateSettingsSectionWidgets(tableFrame, settingsTableParams, "SETTINGS_PAGE_INTERFACE_SECTION", rowIndex, y)
	
	rowIndex, y = SettingsPage:CreateSettingWidgets(view, tableFrame, settingsTableParams, Settings.SHOW_ON_LOAD, "SETTINGS_PAGE_INTERFACE_SHOW_ON_LOAD", rowIndex, y)
	rowIndex, y = SettingsPage:CreateSettingWidgets(view, tableFrame, settingsTableParams, Settings.HIDE_ON_ESCAPE, "SETTINGS_PAGE_INTERFACE_HIDE_ON_ESCAPE", rowIndex, y)
	rowIndex, y = SettingsPage:CreateSettingWidgetsAtGroupEnd(view, tableFrame, settingsTableParams, Settings.SHOW_MINIMAP_ICON, "SETTINGS_PAGE_INTERFACE_MINIMAP_ICON", rowIndex, y)
	
	rowIndex, y = SettingsPage:CreateSettingWidgetsAtSectionEnd(view, tableFrame, settingsTableParams, Settings.SHOW_CONDENSED_VIEW, "SETTINGS_PAGE_INTERFACE_CONDENSED_VIEW", rowIndex, y)
	
	-- Characters Page
	
	rowIndex, y = SettingsPage:CreateSettingsSectionWidgets(tableFrame, settingsTableParams, "SETTINGS_PAGE_CHARPAGE_SECTION", rowIndex, y)
	
	rowIndex, y = SettingsPage:CreateSettingWidgetsAtGroupEnd(view, tableFrame, settingsTableParams, Settings.SHOW_CHARACTERS_PAGE, "SETTINGS_PAGE_CHARPAGE_ENABLED", rowIndex, y)
	
	rowIndex, y = SettingsPage:CreateSettingWidgets(view, tableFrame, settingsTableParams, Settings.CHARACTERS_PAGE_SHOW_SAME_REALM_CHARACTERS_ONLY, "SETTINGS_PAGE_CHARPAGE_SAME_REALM_ONLY", rowIndex, y)
	rowIndex, y = SettingsPage:CreateSettingWidgetsAtSectionEnd(view, tableFrame, settingsTableParams, Settings.CHARACTERS_PAGE_SHOW_FACTION_COLORS_BY_ALLEGIANCE, "SETTINGS_PAGE_CHARPAGE_RELATIVE_FACTION_COLORS", rowIndex, y)
	
	-- Farming Page
	
	rowIndex, y = SettingsPage:CreateSettingsSectionWidgets(tableFrame, settingsTableParams, "SETTINGS_PAGE_FARMPAGE_SECTION", rowIndex, y)
	
	rowIndex, y = SettingsPage:CreateSettingWidgetsAtGroupEnd(view, tableFrame, settingsTableParams, Settings.SHOW_FARMING_PAGE, "SETTINGS_PAGE_FARMPAGE_ENABLED", rowIndex, y)
	
	rowIndex, y = SettingsPage:CreateSettingWidgetsAtSectionEnd(view, tableFrame, settingsTableParams, Settings.FARMING_PAGE_TRACKED_QUESTS_ONLY, "SETTINGS_PAGE_FARMPAGE_TRACKED_QUESTS_ONLY", rowIndex, y)
	
	-- Zones Page
	
	rowIndex, y = SettingsPage:CreateSettingsSectionWidgets(tableFrame, settingsTableParams, "SETTINGS_PAGE_ZONEPAGE_SECTION", rowIndex, y)
	
	rowIndex, y = SettingsPage:CreateSettingWidgetsAtSectionEnd(view, tableFrame, settingsTableParams, Settings.SHOW_ZONES_PAGE, "SETTINGS_PAGE_ZONEPAGE_ENABLED", rowIndex, y)
	
	-- Dungeons Page
	
	rowIndex, y = SettingsPage:CreateSettingsSectionWidgets(tableFrame, settingsTableParams, "SETTINGS_PAGE_DUNGEONPAGE_SECTION", rowIndex, y)
	
	rowIndex, y = SettingsPage:CreateSettingWidgetsAtGroupEnd(view, tableFrame, settingsTableParams, Settings.SHOW_DUNGEONS_PAGE, "SETTINGS_PAGE_DUNGEONPAGE_ENABLED", rowIndex, y)
	
	rowIndex, y = SettingsPage:CreateSettingWidgets(view, tableFrame, settingsTableParams, Settings.DUNGEONS_PAGE_SHOW_LOW_DUNGEONS, "SETTINGS_PAGE_DUNGEONPAGE_SHOW_LOW_DUNGEONS", rowIndex, y)
	rowIndex, y = SettingsPage:CreateSettingWidgets(view, tableFrame, settingsTableParams, Settings.DUNGEONS_PAGE_SHOW_HIGH_DUNGEONS, "SETTINGS_PAGE_DUNGEONPAGE_SHOW_HIGH_DUNGEONS", rowIndex, y)
	rowIndex, y = SettingsPage:CreateSettingWidgets(view, tableFrame, settingsTableParams, Settings.DUNGEONS_PAGE_SHOW_COMPLETED_DUNGEONS, "SETTINGS_PAGE_DUNGEONPAGE_SHOW_COMPLETED_DUNGEONS", rowIndex, y)
	rowIndex, y = SettingsPage:CreateSettingWidgetsAtGroupEnd(view, tableFrame, settingsTableParams, Settings.DUNGEONS_PAGE_ALWAYS_SHOW_ATTUNEMENT_DUNGEONS, "SETTINGS_PAGE_DUNGEONPAGE_ALWAYS_SHOW_ATTUNEMENT_DUNGEONS", rowIndex, y)
	
	rowIndex, y = SettingsPage:CreateSettingWidgets(view, tableFrame, settingsTableParams, Settings.DUNGEONS_PAGE_SHOW_ATTUNEMENT_COUNT, "SETTINGS_PAGE_DUNGEONPAGE_SHOW_ATTUNEMENT_COUNT", rowIndex, y)
	rowIndex, y = SettingsPage:CreateSettingWidgets(view, tableFrame, settingsTableParams, Settings.DUNGEONS_PAGE_SHOW_PRE_QUEST_COUNT, "SETTINGS_PAGE_DUNGEONPAGE_SHOW_PRE_QUEST_COUNT", rowIndex, y)
	rowIndex, y = SettingsPage:CreateSettingWidgets(view, tableFrame, settingsTableParams, Settings.DUNGEONS_PAGE_SHOW_QUEST_TO_BRING_COUNT, "SETTINGS_PAGE_DUNGEONPAGE_SHOW_QUEST_TO_BRING_COUNT", rowIndex, y)
	rowIndex, y = SettingsPage:CreateSettingWidgetsAtSectionEnd(view, tableFrame, settingsTableParams, Settings.DUNGEONS_PAGE_SHOW_QUEST_COMPLETION_COUNT, "SETTINGS_PAGE_DUNGEONPAGE_SHOW_QUEST_COMPLETION_COUNT", rowIndex, y)
	
	rowIndex, y = SettingsPage:CreateSettingWidgets(view, tableFrame, settingsTableParams, Settings.DUNGEONS_PAGE_SHOW_COMPLETED_ATTUNEMENT_STEPS, "SETTINGS_PAGE_DUNGEONPAGE_SHOW_COMPLETED_ATTUNEMENT_STEPS", rowIndex, y)
	rowIndex, y = SettingsPage:CreateSettingWidgets(view, tableFrame, settingsTableParams, Settings.DUNGEONS_PAGE_SHOW_COMPLETED_QUESTS, "SETTINGS_PAGE_DUNGEONPAGE_SHOW_COMPLETED_QUESTS", rowIndex, y)
	rowIndex, y = SettingsPage:CreateSettingWidgetsAtGroupEnd(view, tableFrame, settingsTableParams, Settings.DUNGEONS_PAGE_SHOW_COMPLETED_PRE_QUESTS, "SETTINGS_PAGE_DUNGEONPAGE_SHOW_COMPLETED_PRE_QUESTS", rowIndex, y)
	
	-- Notes Page
	
	rowIndex, y = SettingsPage:CreateSettingsSectionWidgets(tableFrame, settingsTableParams, "SETTINGS_PAGE_NOTESPAGE_SECTION", rowIndex, y)
	
	rowIndex, y = SettingsPage:CreateSettingWidgetsAtSectionEnd(view, tableFrame, settingsTableParams, Settings.SHOW_NOTES_PAGE, "SETTINGS_PAGE_NOTESPAGE_ENABLED", rowIndex, y)
	
	-- Default Settings Button
	
	UI:CreateButton(tableFrame, Strings:Get("SETTINGS_PAGE_RESET_SETTINGS_BUTTON"), UIConfig.SETTINGS_PAGE_RESET_SETTINGS_BUTTON_WIDTH, UIConfig.SETTINGS_PAGE_RESET_SETTINGS_BUTTON_HEIGHT, "TOP", "TOP", 0, y, SettingsPage.OnResetToDefaultSettingsButtonClicked)
	
	return view
end

function SettingsPage:BuildCondensedFrameView(page)
	local view = UI:CreateCondensedView(page)
	
	local settingsTableParams = UI:CreateTableParameters("TOPLEFT")
	UI:SetTableColumnParameters(settingsTableParams, 1, UIConfig.SETTINGS_PAGE_TABLE_START_OFFSET_X, "TOPLEFT", nil)
	UI:SetTableColumnParameters(settingsTableParams, 2, UIConfig.SETTINGS_PAGE_LINE_START_OFFSET_X, "TOPLEFT", nil)
	UI:SetTableColumnParameters(settingsTableParams, 3, UIConfig.SETTINGS_PAGE_ACCOUNT_VALUE_COL_X, "TOP", nil)
	UI:SetTableColumnParameters(settingsTableParams, 4, UIConfig.SETTINGS_PAGE_RELOAD_INDICATOR_COL_X, "TOP", UIConfig.SETTIGNS_PAGE_RELOAD_INDICATOR_FONT_SIZE)
	UI:SetTableColumnParameters(settingsTableParams, 5, UIConfig.SETTINGS_PAGE_CHARACTER_VALUE_COL_X, "TOP", nil)
	
	local y = UIConfig.SETTINGS_PAGE_TABLE_START_OFFSET_Y
	local rowIndex = 1
	
	view.SettingFields = {}
	
	UI:SetTableRowParameters(settingsTableParams, rowIndex, y, nil, UIConfig.SETTINGS_PAGE_SECTION_FONT_SIZE)
	UI:CreateTableText(settingsTableParams, view, "Interface Settings", UIConfig.GLOBAL_SECTION_TEXT_COLOR, 1, rowIndex)
	UI:SetTableRowParameters(settingsTableParams, rowIndex, y, nil, UIConfig.SETTINGS_PAGE_COLUMN_HEADER_FONT_SIZE)
	UI:CreateTableText(settingsTableParams, view, Strings:Get("SETTINGS_PAGE_ACCOUNT_HEADER"), UIConfig.GLOBAL_COLUMN_HEADER_COLOR, 3, rowIndex)
	UI:CreateTableText(settingsTableParams, view, Strings:Get("SETTINGS_PAGE_CHARACTER_HEADER"), UIConfig.GLOBAL_COLUMN_HEADER_COLOR, 5, rowIndex)
	y = y - UIConfig.SETTINGS_PAGE_SECTION_FONT_SIZE - UIConfig.SETTINGS_PAGE_CONDENSED_VIEW_SECTION_START_SPACING
	rowIndex = rowIndex + 1
	
	UI:SetTableRowParameters(settingsTableParams, rowIndex, y, nil, UIConfig.SETTINGS_PAGE_LINE_FONT_SIZE)
	view.SettingFields[Settings.SHOW_CONDENSED_VIEW] = {}
	view.SettingFields[Settings.SHOW_CONDENSED_VIEW].Label = UI:CreateTableText(settingsTableParams, view, Strings:Get("SETTINGS_PAGE_INTERFACE_CONDENSED_VIEW"), UIConfig.GLOBAL_LABEL_TEXT_COLOR, 2, rowIndex)
	view.SettingFields[Settings.SHOW_CONDENSED_VIEW].Account = UI:CreateTableCheckbox(settingsTableParams, view, false, function(value)
		Settings:SetAccountValue(Settings.SHOW_CONDENSED_VIEW, value)
	end, 3, rowIndex, 0, math.ceil(UIConfig.SETTINGS_PAGE_LINE_FONT_SIZE / 2) + 2)
	view.SettingFields[Settings.SHOW_CONDENSED_VIEW].ReloadIndicator = UI:CreateTableText(settingsTableParams, view, Strings:Get("SETTINGS_PAGE_RELOAD_INDICATOR"), UIConfig.SETTINGS_PAGE_RELOAD_INDICATOR_COLOR, 4, rowIndex, 0, UIConfig.SETTINGS_PAGE_RELOAD_INDICATOR_OFFSET_Y)
	view.SettingFields[Settings.SHOW_CONDENSED_VIEW].Character = UI:CreateTableCheckbox(settingsTableParams, view, false, function(value)
		Settings:SetCharacterValue(Settings.SHOW_CONDENSED_VIEW, value)
	end, 5, rowIndex, 0, math.ceil(UIConfig.SETTINGS_PAGE_LINE_FONT_SIZE / 2) + 2)
	
	return view
end

function SettingsPage:Build(parent)
	Log:Debug("Creating Settings page...")
	
	local page = UI:CreatePage(parent, "Session")
	SettingsPage.Page = page
	
	local expandedView = SettingsPage:BuildExpandedFrameView(page)
	page.ExpandedFrameView = expandedView
	
	local condensedView = SettingsPage:BuildCondensedFrameView(page)
	page.CondensedFrameView = condensedView
	
	-- Event Listeners
	
	Settings:SetUniversalSettingsListener(SettingsPage.UpdateDisplay)
	
	-- Reload Indicator Tracking
	
	SettingsPage.SettingsOnBuild = {}
	for setting, flag in pairs(Settings.ReloadFlags) do
		if flag then
			SettingsPage.SettingsOnBuild[setting] = Settings:Get(setting)
		end
	end
	
	return page
end
