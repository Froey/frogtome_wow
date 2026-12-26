local _, Frogtome = ...
if not Frogtome.Settings then
	Frogtome.Settings = {}
end
Frogtome.Settings.Settings = {}

local SavedData = Frogtome.Data.SavedData
local Settings = Frogtome.Settings.Settings

---------------------------------
-- Settings and Default Values --
---------------------------------

Settings.Keys = {}
Settings.CharSettingFlags = {}
Settings.ReloadFlags = {}
Settings.Defaults = {}

-- General Settings

Settings.LANGUAGE = "Language"
Settings.CharSettingFlags[Settings.LANGUAGE] = false
Settings.ReloadFlags[Settings.LANGUAGE] = true
Settings.Defaults[Settings.LANGUAGE] = "EN"

Settings.SHOW_WELCOME_MESSAGE = "ShowWelcomeMessage"
Settings.CharSettingFlags[Settings.SHOW_WELCOME_MESSAGE] = false
Settings.ReloadFlags[Settings.SHOW_WELCOME_MESSAGE] = false
Settings.Defaults[Settings.SHOW_WELCOME_MESSAGE] = true

Settings.SHOW_FUN_FACTS = "ShowFunFacts"
Settings.CharSettingFlags[Settings.SHOW_FUN_FACTS] = false
Settings.ReloadFlags[Settings.SHOW_FUN_FACTS] = false
Settings.Defaults[Settings.SHOW_FUN_FACTS] = false

Settings.TRUNCATE_MONEY = "TruncateMoney"
Settings.CharSettingFlags[Settings.TRUNCATE_MONEY] = false
Settings.ReloadFlags[Settings.TRUNCATE_MONEY] = false
Settings.Defaults[Settings.TRUNCATE_MONEY] = true

-- Interface Settings - Character-Specific

Settings.CHAR_SPECIFIC_SETTINGS = "CharSpecificSettings"
Settings.CharSettingFlags[Settings.CHAR_SPECIFIC_SETTINGS] = true
Settings.ReloadFlags[Settings.CHAR_SPECIFIC_SETTINGS] = false
Settings.Defaults[Settings.CHAR_SPECIFIC_SETTINGS] = false

-- Interface Settings - General

Settings.SHOW_ON_LOAD = "ShowOnLoad"
Settings.CharSettingFlags[Settings.SHOW_ON_LOAD] = true
Settings.ReloadFlags[Settings.SHOW_ON_LOAD] = false
Settings.Defaults[Settings.SHOW_ON_LOAD] = false

Settings.HIDE_ON_ESCAPE = "HideOnEscape"
Settings.CharSettingFlags[Settings.HIDE_ON_ESCAPE] = true
Settings.ReloadFlags[Settings.HIDE_ON_ESCAPE] = true
Settings.Defaults[Settings.HIDE_ON_ESCAPE] = true

Settings.SHOW_MINIMAP_ICON = "ShowMinimapIcon"
Settings.CharSettingFlags[Settings.SHOW_MINIMAP_ICON] = true
Settings.ReloadFlags[Settings.SHOW_MINIMAP_ICON] = true
Settings.Defaults[Settings.SHOW_MINIMAP_ICON] = true

Settings.SHOW_CONDENSED_VIEW = "ShowCondensedView"
Settings.CharSettingFlags[Settings.SHOW_CONDENSED_VIEW] = true
Settings.ReloadFlags[Settings.SHOW_CONDENSED_VIEW] = false
Settings.Defaults[Settings.SHOW_CONDENSED_VIEW] = false

-- Interface Settings - Characters Page

Settings.SHOW_CHARACTERS_PAGE = "ShowCharactersPage"
Settings.CharSettingFlags[Settings.SHOW_CHARACTERS_PAGE] = true
Settings.ReloadFlags[Settings.SHOW_CHARACTERS_PAGE] = true
Settings.Defaults[Settings.SHOW_CHARACTERS_PAGE] = true

Settings.CHARACTERS_PAGE_SHOW_SAME_REALM_CHARACTERS_ONLY = "CharactersPageShowSameRealmCharactersOnly"
Settings.CharSettingFlags[Settings.CHARACTERS_PAGE_SHOW_SAME_REALM_CHARACTERS_ONLY] = true
Settings.ReloadFlags[Settings.CHARACTERS_PAGE_SHOW_SAME_REALM_CHARACTERS_ONLY] = false
Settings.Defaults[Settings.CHARACTERS_PAGE_SHOW_SAME_REALM_CHARACTERS_ONLY] = true

Settings.CHARACTERS_PAGE_SHOW_FACTION_COLORS_BY_ALLEGIANCE = "CharactersPageShowFactionColorsByAllegiance"
Settings.CharSettingFlags[Settings.CHARACTERS_PAGE_SHOW_FACTION_COLORS_BY_ALLEGIANCE] = false
Settings.ReloadFlags[Settings.CHARACTERS_PAGE_SHOW_FACTION_COLORS_BY_ALLEGIANCE] = false
Settings.Defaults[Settings.CHARACTERS_PAGE_SHOW_FACTION_COLORS_BY_ALLEGIANCE] = false

-- Interface Settings - Farming Page

Settings.SHOW_FARMING_PAGE = "ShowFarmingPage"
Settings.CharSettingFlags[Settings.SHOW_FARMING_PAGE] = true
Settings.ReloadFlags[Settings.SHOW_FARMING_PAGE] = true
Settings.Defaults[Settings.SHOW_FARMING_PAGE] = true

Settings.FARMING_PAGE_RATE_METRIC_INDEX = "FarmingPageRateMetricIndex"
Settings.CharSettingFlags[Settings.FARMING_PAGE_RATE_METRIC_INDEX] = false
Settings.ReloadFlags[Settings.FARMING_PAGE_RATE_METRIC_INDEX] = false
Settings.Defaults[Settings.FARMING_PAGE_RATE_METRIC_INDEX] = 3

Settings.FARMING_PAGE_RATE_METRIC_UPDATE_TICK = "FarmingPageRateMetricUpdateTick"
Settings.CharSettingFlags[Settings.FARMING_PAGE_RATE_METRIC_UPDATE_TICK] = false
Settings.ReloadFlags[Settings.FARMING_PAGE_RATE_METRIC_UPDATE_TICK] = true
Settings.Defaults[Settings.FARMING_PAGE_RATE_METRIC_UPDATE_TICK] = 250

Settings.FARMING_PAGE_TRACKED_QUESTS_ONLY = "FarmingPageTrackedQuestsOnly"
Settings.CharSettingFlags[Settings.FARMING_PAGE_TRACKED_QUESTS_ONLY] = true
Settings.ReloadFlags[Settings.FARMING_PAGE_TRACKED_QUESTS_ONLY] = false
Settings.Defaults[Settings.FARMING_PAGE_TRACKED_QUESTS_ONLY] = true

-- Interface Settings - Questing Page

Settings.SHOW_QUESTING_PAGE = "ShowQuestingPage"
Settings.CharSettingFlags[Settings.SHOW_QUESTING_PAGE] = true
Settings.ReloadFlags[Settings.SHOW_QUESTING_PAGE] = true
Settings.Defaults[Settings.SHOW_QUESTING_PAGE] = false

Settings.QUESTING_PAGE_HIDE_COMPLETED_ZONES = "QuestingPageHideCompletedZones"
Settings.CharSettingFlags[Settings.QUESTING_PAGE_HIDE_COMPLETED_ZONES] = true
Settings.ReloadFlags[Settings.QUESTING_PAGE_HIDE_COMPLETED_ZONES] = false
Settings.Defaults[Settings.QUESTING_PAGE_HIDE_COMPLETED_ZONES] = false

Settings.QUESTING_PAGE_ZONE_QUEST_COUNT = "QuestingPageZoneQuestCount"
Settings.CharSettingFlags[Settings.QUESTING_PAGE_ZONE_QUEST_COUNT] = false
Settings.ReloadFlags[Settings.QUESTING_PAGE_ZONE_QUEST_COUNT] = false
Settings.Defaults[Settings.QUESTING_PAGE_ZONE_QUEST_COUNT] = false

Settings.QUESTING_PAGE_HIDE_COMPLETED_DUNGEONS = "QuestingPageHideCompletedDungeons"
Settings.CharSettingFlags[Settings.QUESTING_PAGE_HIDE_COMPLETED_DUNGEONS] = true
Settings.ReloadFlags[Settings.QUESTING_PAGE_HIDE_COMPLETED_DUNGEONS] = false
Settings.Defaults[Settings.QUESTING_PAGE_HIDE_COMPLETED_DUNGEONS] = false

Settings.QUESTING_PAGE_DUNGEON_PRE_QUEST_COUNT = "QuestingPageDungeonPreQuestCount"
Settings.CharSettingFlags[Settings.QUESTING_PAGE_DUNGEON_PRE_QUEST_COUNT] = false
Settings.ReloadFlags[Settings.QUESTING_PAGE_DUNGEON_PRE_QUEST_COUNT] = false
Settings.Defaults[Settings.QUESTING_PAGE_DUNGEON_PRE_QUEST_COUNT] = false

Settings.QUESTING_PAGE_DUNGEON_QUEST_TO_BRING_COUNT = "QuestingPageDungeonQuestToBringCount"
Settings.CharSettingFlags[Settings.QUESTING_PAGE_DUNGEON_QUEST_TO_BRING_COUNT] = false
Settings.ReloadFlags[Settings.QUESTING_PAGE_DUNGEON_QUEST_TO_BRING_COUNT] = false
Settings.Defaults[Settings.QUESTING_PAGE_DUNGEON_QUEST_TO_BRING_COUNT] = true

Settings.QUESTING_PAGE_DUNGEON_QUEST_COUNT = "QuestingPageDungeonQuestCount"
Settings.CharSettingFlags[Settings.QUESTING_PAGE_DUNGEON_QUEST_COUNT] = false
Settings.ReloadFlags[Settings.QUESTING_PAGE_DUNGEON_QUEST_COUNT] = false
Settings.Defaults[Settings.QUESTING_PAGE_DUNGEON_QUEST_COUNT] = true

-- Interface Settings - Zones Page

Settings.SHOW_ZONES_PAGE = "ShowZonesPage"
Settings.CharSettingFlags[Settings.SHOW_ZONES_PAGE] = true
Settings.ReloadFlags[Settings.SHOW_ZONES_PAGE] = true
Settings.Defaults[Settings.SHOW_ZONES_PAGE] = true

Settings.ZONES_PAGE_SHOW_COMPLETED_ZONES = "ZonesPageShowCompletedZones"
Settings.CharSettingFlags[Settings.ZONES_PAGE_SHOW_COMPLETED_ZONES] = true
Settings.ReloadFlags[Settings.ZONES_PAGE_SHOW_COMPLETED_ZONES] = false
Settings.Defaults[Settings.ZONES_PAGE_SHOW_COMPLETED_ZONES] = true

Settings.ZONES_PAGE_SHOW_QUEST_COMPLETION_COUNT = "ZonesPageShowQuestCompletionCount"
Settings.CharSettingFlags[Settings.ZONES_PAGE_SHOW_QUEST_COMPLETION_COUNT] = false
Settings.ReloadFlags[Settings.ZONES_PAGE_SHOW_QUEST_COMPLETION_COUNT] = false
Settings.Defaults[Settings.ZONES_PAGE_SHOW_QUEST_COMPLETION_COUNT] = false

-- Interface Settings - Dungeons Page

Settings.SHOW_DUNGEONS_PAGE = "ShowDungeonsPage"
Settings.CharSettingFlags[Settings.SHOW_DUNGEONS_PAGE] = true
Settings.ReloadFlags[Settings.SHOW_DUNGEONS_PAGE] = true
Settings.Defaults[Settings.SHOW_DUNGEONS_PAGE] = true

Settings.DUNGEONS_PAGE_SHOW_LOW_DUNGEONS = "DungeonsPageShowLowDungeons"
Settings.CharSettingFlags[Settings.DUNGEONS_PAGE_SHOW_LOW_DUNGEONS] = true
Settings.ReloadFlags[Settings.DUNGEONS_PAGE_SHOW_LOW_DUNGEONS] = false
Settings.Defaults[Settings.DUNGEONS_PAGE_SHOW_LOW_DUNGEONS] = false

Settings.DUNGEONS_PAGE_SHOW_HIGH_DUNGEONS = "DungeonsPageShowHighDungeons"
Settings.CharSettingFlags[Settings.DUNGEONS_PAGE_SHOW_HIGH_DUNGEONS] = true
Settings.ReloadFlags[Settings.DUNGEONS_PAGE_SHOW_HIGH_DUNGEONS] = false
Settings.Defaults[Settings.DUNGEONS_PAGE_SHOW_HIGH_DUNGEONS] = true

Settings.DUNGEONS_PAGE_SHOW_COMPLETED_DUNGEONS = "DungeonsPageShowCompletedDungeons"
Settings.CharSettingFlags[Settings.DUNGEONS_PAGE_SHOW_COMPLETED_DUNGEONS] = true
Settings.ReloadFlags[Settings.DUNGEONS_PAGE_SHOW_COMPLETED_DUNGEONS] = false
Settings.Defaults[Settings.DUNGEONS_PAGE_SHOW_COMPLETED_DUNGEONS] = true

Settings.DUNGEONS_PAGE_ALWAYS_SHOW_ATTUNEMENT_DUNGEONS = "DungeonsPageAlwaysShowAttunementDungeons"
Settings.CharSettingFlags[Settings.DUNGEONS_PAGE_ALWAYS_SHOW_ATTUNEMENT_DUNGEONS] = true
Settings.ReloadFlags[Settings.DUNGEONS_PAGE_ALWAYS_SHOW_ATTUNEMENT_DUNGEONS] = false
Settings.Defaults[Settings.DUNGEONS_PAGE_ALWAYS_SHOW_ATTUNEMENT_DUNGEONS] = false

Settings.DUNGEONS_PAGE_SHOW_ATTUNEMENT_COUNT = "DungeonsPageShowAttunementCount"
Settings.CharSettingFlags[Settings.DUNGEONS_PAGE_SHOW_ATTUNEMENT_COUNT] = false
Settings.ReloadFlags[Settings.DUNGEONS_PAGE_SHOW_ATTUNEMENT_COUNT] = false
Settings.Defaults[Settings.DUNGEONS_PAGE_SHOW_ATTUNEMENT_COUNT] = true

Settings.DUNGEONS_PAGE_SHOW_PRE_QUEST_COUNT = "DungeonsPageShowPreQuestCount"
Settings.CharSettingFlags[Settings.DUNGEONS_PAGE_SHOW_PRE_QUEST_COUNT] = false
Settings.ReloadFlags[Settings.DUNGEONS_PAGE_SHOW_PRE_QUEST_COUNT] = false
Settings.Defaults[Settings.DUNGEONS_PAGE_SHOW_PRE_QUEST_COUNT] = false

Settings.DUNGEONS_PAGE_SHOW_QUEST_TO_BRING_COUNT = "DungeonsPageShowQuestToBringCount"
Settings.CharSettingFlags[Settings.DUNGEONS_PAGE_SHOW_QUEST_TO_BRING_COUNT] = false
Settings.ReloadFlags[Settings.DUNGEONS_PAGE_SHOW_QUEST_TO_BRING_COUNT] = false
Settings.Defaults[Settings.DUNGEONS_PAGE_SHOW_QUEST_TO_BRING_COUNT] = true

Settings.DUNGEONS_PAGE_SHOW_QUEST_COMPLETION_COUNT = "DungeonsPageShowQuestCompletionCount"
Settings.CharSettingFlags[Settings.DUNGEONS_PAGE_SHOW_QUEST_COMPLETION_COUNT] = false
Settings.ReloadFlags[Settings.DUNGEONS_PAGE_SHOW_QUEST_COMPLETION_COUNT] = false
Settings.Defaults[Settings.DUNGEONS_PAGE_SHOW_QUEST_COMPLETION_COUNT] = true

Settings.DUNGEONS_PAGE_SHOW_COMPLETED_ATTUNEMENT_STEPS = "DungeonsPageShowCompletedAttunementSteps"
Settings.CharSettingFlags[Settings.DUNGEONS_PAGE_SHOW_COMPLETED_ATTUNEMENT_STEPS] = true
Settings.ReloadFlags[Settings.DUNGEONS_PAGE_SHOW_COMPLETED_ATTUNEMENT_STEPS] = false
Settings.Defaults[Settings.DUNGEONS_PAGE_SHOW_COMPLETED_ATTUNEMENT_STEPS] = false

Settings.DUNGEONS_PAGE_SHOW_COMPLETED_QUESTS = "DungeonsPageShowCompletedQuests"
Settings.CharSettingFlags[Settings.DUNGEONS_PAGE_SHOW_COMPLETED_QUESTS] = true
Settings.ReloadFlags[Settings.DUNGEONS_PAGE_SHOW_COMPLETED_QUESTS] = false
Settings.Defaults[Settings.DUNGEONS_PAGE_SHOW_COMPLETED_QUESTS] = false

Settings.DUNGEONS_PAGE_SHOW_COMPLETED_PRE_QUESTS = "DungeonsPageShowCompletedPreQuests"
Settings.CharSettingFlags[Settings.DUNGEONS_PAGE_SHOW_COMPLETED_PRE_QUESTS] = true
Settings.ReloadFlags[Settings.DUNGEONS_PAGE_SHOW_COMPLETED_PRE_QUESTS] = false
Settings.Defaults[Settings.DUNGEONS_PAGE_SHOW_COMPLETED_PRE_QUESTS] = false

-- Interface Settings - Notes Page

Settings.SHOW_NOTES_PAGE = "ShowNotesPage"
Settings.CharSettingFlags[Settings.SHOW_NOTES_PAGE] = true
Settings.ReloadFlags[Settings.SHOW_NOTES_PAGE] = true
Settings.Defaults[Settings.SHOW_NOTES_PAGE] = true

-- Advanced Settings

Settings.LOG_LEVEL = "LogLevel"
Settings.CharSettingFlags[Settings.LOG_LEVEL] = true
Settings.ReloadFlags[Settings.LOG_LEVEL] = false
Settings.Defaults[Settings.LOG_LEVEL] = 3

-----------------------------
-- Core Settings Functions --
-----------------------------

-- Initializes the saved settings data if necessary.
function Settings:InitializeSettings()
	SavedData:InitializeSavedData()
	if not SavedData:GetGlobalSavedData().Settings then
		SavedData:GetGlobalSavedData().Settings = {}
	end
	if not SavedData:GetCharacterSavedData().Settings then
		SavedData:GetCharacterSavedData().Settings = {}
	end
end

-- Resets all settings, removing their stored values and effectively reverting them to their default values.
function Settings:ResetAllSettings()
	Settings:InitializeSettings()
	SavedData:GetGlobalSavedData().Settings = {}
	SavedData:GetCharacterSavedData().Settings = {}
end

-- Returns whether or not character-specific settings are being used.
function Settings:IsUsingCharSpecificSettings()
	Settings:InitializeSettings()
	
	local value = SavedData:GetCharacterSavedData().Settings[Settings.CHAR_SPECIFIC_SETTINGS]
	if value == nil then
		value = Settings.Defaults[Settings.CHAR_SPECIFIC_SETTINGS]
		SavedData:GetCharacterSavedData().Settings[Settings.CHAR_SPECIFIC_SETTINGS] = value
	end
	
	return value
end

-- Returns the effective, in-use value of the provided setting.
function Settings:Get(setting)
	Settings:InitializeSettings()
	
	if setting == Settings.CHAR_SPECIFIC_SETTINGS then
		return Settings:IsUsingCharSpecificSettings()
	end
	
	local value = nil
	if Settings:IsUsingCharSpecificSettings() and Settings.CharSettingFlags[setting] then
		value = SavedData:GetCharacterSavedData().Settings[setting]
	else
		value = SavedData:GetGlobalSavedData().Settings[setting]
	end
	
	if value == nil then
		value = Settings.Defaults[setting]
		if Settings:IsUsingCharSpecificSettings() and Settings.CharSettingFlags[setting] then
			SavedData:GetCharacterSavedData().Settings[setting] = value
		else
			SavedData:GetGlobalSavedData().Settings[setting] = value
		end
	end
	
	return value
end

-- Returns the account-level value of the provided setting.
function Settings:GetAccountValue(setting)
	Settings:InitializeSettings()
	
	local value = SavedData:GetGlobalSavedData().Settings[setting]
	if value == nil then
		value = Settings.Defaults[setting]
		SavedData:GetGlobalSavedData().Settings[setting] = value
	end
	
	return value
end

-- Returns the character-level value of the provided setting.
function Settings:GetCharacterValue(setting)
	Settings:InitializeSettings()
	
	local value = SavedData:GetCharacterSavedData().Settings[setting]
	if value == nil then
		value = Settings.Defaults[setting]
		SavedData:GetCharacterSavedData().Settings[setting] = value
	end
	
	return value
end

-- Sets the value of the provided setting, adhering to whether or not character-specific settings are in use.
function Settings:Set(setting, value, listener)
	local oldValue = Settings:Get(setting)
	
	if value == nil then
		value = oldValue
	end
	
	if setting == Settings.CHAR_SPECIFIC_SETTINGS or (Settings:IsUsingCharSpecificSettings() and Settings.CharSettingFlags[setting]) then
		SavedData:GetCharacterSavedData().Settings[setting] = value
	else
		SavedData:GetGlobalSavedData().Settings[setting] = value
	end
	
	if value ~= oldValue then
		Settings:OnSettingChanged(setting, value, listener)
	end
end

-- Sets the account-level value of the provided setting.
function Settings:SetAccountValue(setting, value, listener)
	local oldValue = Settings:GetAccountValue(setting)
	
	if value == nil then
		value = oldValue
	end
	
	SavedData:GetGlobalSavedData().Settings[setting] = value
	
	if value ~= oldValue then
		Settings:OnSettingChanged(setting, value, listener)
	end
end

-- Sets the character-level value of the provided setting.
function Settings:SetCharacterValue(setting, value, listener)
	local oldValue = Settings:GetCharacterValue(setting)
	
	if value == nil then
		value = oldValue
	end
	
	SavedData:GetCharacterSavedData().Settings[setting] = value
	
	if value ~= oldValue then
		Settings:OnSettingChanged(setting, value, listener)
	end
end

-- Returns whether or not the provided setting should be editable at an account level.
function Settings:CanEditSettingAtAccountLevel(setting)
	-- This is really just the inverse of Settings:CanEditSettingAtCharacterLevel()
	return not Settings.CharSettingFlags[setting] or not Settings:IsUsingCharSpecificSettings()
end

-- Returns whether or not the provided setting should be editable at a character level.
function Settings:CanEditSettingAtCharacterLevel(setting)
	-- This is really just the inverse of Settings:CanEditSettingAtAccountLevel()
	return setting == Settings.CHAR_SPECIFIC_SETTINGS or (Settings.CharSettingFlags[setting] and Settings:IsUsingCharSpecificSettings())
end

-----------------------------------
-- Individual Settings Functions --
-----------------------------------

-- General Settings

function Settings:GetLanguage()
	return Settings:Get(Settings.LANGUAGE)
end

function Settings:SetLanguage(value, listener)
	Settings:Set(Settings.LANGUAGE, value, listener)
end

function Settings:IsShowingWelcomeMessage()
	return Settings:Get(Settings.SHOW_WELCOME_MESSAGE)
end

function Settings:SetShowingWelcomeMessage(value, listener)
	Settings:Set(Settings.SHOW_WELCOME_MESSAGE, value, listener)
end

function Settings:IsShowingFunFacts()
	return Settings:Get(Settings.SHOW_FUN_FACTS)
end

function Settings:SetShowingFunFacts(value, listener)
	Settings:Set(Settings.SHOW_FUN_FACTS, value, listener)
end

function Settings:IsTruncatingMoney()
	return Settings:Get(Settings.TRUNCATE_MONEY)
end

function Settings:SetTruncatingMoney(value, listener)
	Settings:Set(Settings.TRUNCATE_MONEY, value, listener)
end

-- Interface Settings - Character-Specific

function Settings:SetUsingCharSpecificSettings(value, listener)
	Settings:Set(true, Settings.CHAR_SPECIFIC_SETTINGS, value, listener)
end

-- Interface Settings

function Settings:IsShowingOnLoad()
	return Settings:Get(Settings.SHOW_ON_LOAD)
end

function Settings:SetShowingOnLoad(value, listener)
	Settings:Set(Settings.SHOW_ON_LOAD, value, listener)
end

function Settings:IsHidingOnEscape()
	return Settings:Get(Settings.HIDE_ON_ESCAPE)
end

function Settings:SetHidingOnEscape(value, listener)
	Settings:Set(Settings.HIDE_ON_ESCAPE, value, listener)
end

function Settings:IsShowingMinimapIcon()
	return Settings:Get(Settings.SHOW_MINIMAP_ICON)
end

function Settings:SetShowingMinimapIcon(value, listener)
	Settings:Set(Settings.SHOW_MINIMAP_ICON, value, listener)
end

function Settings:IsShowingCondensedView()
	return Settings:Get(Settings.SHOW_CONDENSED_VIEW)
end

function Settings:SetShowingCondensedView(value, listener)
	Settings:Set(Settings.SHOW_CONDENSED_VIEW, value, listener)
end

-- Characters Page

function Settings:IsShowingCharactersPage()
	return Settings:Get(Settings.SHOW_CHARACTERS_PAGE)
end

function Settings:SetShowingCharactersPage(value, listener)
	Settings:Set(Settings.SHOW_CHARACTERS_PAGE, value, listener)
end

function Settings:IsShowingRealmCharactersOnlyInCharactersPage()
	return Settings:Get(Settings.CHARACTERS_PAGE_SHOW_SAME_REALM_CHARACTERS_ONLY)
end

function Settings:SetShowingRealmCharactersOnlyInCharactersPage(value, listener)
	Settings:Set(Settings.CHARACTERS_PAGE_SHOW_SAME_REALM_CHARACTERS_ONLY, value, listener)
end

function Settings:IsShowingFactionColorsByAllegianceInCharactersPage()
	return Settings:Get(Settings.CHARACTERS_PAGE_SHOW_FACTION_COLORS_BY_ALLEGIANCE)
end

function Settings:SetShowingFactionColorsByAllegianceInCharactersPage(value, listener)
	Settings:Set(Settings.CHARACTERS_PAGE_SHOW_FACTION_COLORS_BY_ALLEGIANCE, value, listener)
end

-- Farming Page

function Settings:IsShowingFarmingPage()
	return Settings:Get(Settings.SHOW_FARMING_PAGE)
end

function Settings:SetShowingFarmingPage(value, listener)
	Settings:Set(Settings.SHOW_FARMING_PAGE, value, listener)
end

function Settings:GetRateMetricIndexInFarmingPage()
	return Settings:Get(Settings.FARMING_PAGE_RATE_METRIC_INDEX)
end

function Settings:SetRateMetricIndexInFarmingPage(value, listener)
	Settings:Set(Settings.FARMING_PAGE_RATE_METRIC_INDEX, value, listener)
end

function Settings:GetRateMetricUpdateTickInFarmingPage()
	return Settings:Get(Settings.FARMING_PAGE_RATE_METRIC_UPDATE_TICK)
end

function Settings:SetRateMetricUpdateTickInFarmingPage(value, listener)
	Settings:Set(Settings.FARMING_PAGE_RATE_METRIC_UPDATE_TICK, value, listener)
end

function Settings:IsShowingDataForTrackedQuestOnlyInFarmingPage()
	return Settings:Get(Settings.FARMING_PAGE_TRACKED_QUESTS_ONLY)
end

function Settings:SetShowingDataForTrackedQuestOnlyInFarmingPage(value, listener)
	Settings:Set(Settings.FARMING_PAGE_TRACKED_QUESTS_ONLY, value, listener)
end

-- Zones Page

function Settings:IsShowingZonesPage()
	return Settings:Get(Settings.SHOW_ZONES_PAGE)
end

function Settings:SetShowingZonesPage(value, listener)
	Settings:Set(Settings.SHOW_ZONES_PAGE, value, listener)
end

function Settings:IsShowingCompletedZonesInZonesPage()
	return Settings:Get(Settings.ZONES_PAGE_SHOW_COMPLETED_ZONES)
end

function Settings:SetShowingCompletedZonesInZonesPage(value, listener)
	Settings:Set(Settings.ZONES_PAGE_SHOW_COMPLETED_ZONES, value, listener)
end

function Settings:IsShowingQuestCompletionCountInZonesPage()
	return Settings:Get(Settings.ZONES_PAGE_SHOW_QUEST_COMPLETION_COUNT)
end

function Settings:SetShowingQuestCompletionCountInZonesPage(value, listener)
	Settings:Set(Settings.ZONES_PAGE_SHOW_QUEST_COMPLETION_COUNT, value, listener)
end

-- Dungeons Page

function Settings:IsShowingDungeonsPage()
	return Settings:Get(Settings.SHOW_DUNGEONS_PAGE)
end

function Settings:SetShowingDungeonsPage(value, listener)
	Settings:Set(Settings.SHOW_DUNGEONS_PAGE, value, listener)
end

function Settings:IsShowingLowDungeonsInDungeonsPage()
	return Settings:Get(Settings.DUNGEONS_PAGE_SHOW_LOW_DUNGEONS)
end

function Settings:SetShowingLowDungeonsInDungeonsPage(value, listener)
	Settings:Set(Settings.DUNGEONS_PAGE_SHOW_LOW_DUNGEONS, value, listener)
end

function Settings:IsShowingHighDungeonsInDungeonsPage()
	return Settings:Get(Settings.DUNGEONS_PAGE_SHOW_HIGH_DUNGEONS)
end

function Settings:SetShowingHighDungeonsInDungeonsPage(value, listener)
	Settings:Set(Settings.DUNGEONS_PAGE_SHOW_HIGH_DUNGEONS, value, listener)
end

function Settings:IsShowingCompletedDungeonsInDungeonsPage()
	return Settings:Get(Settings.DUNGEONS_PAGE_SHOW_COMPLETED_DUNGEONS)
end

function Settings:SetShowingCompletedDungeonsInDungeonsPage(value, listener)
	Settings:Set(Settings.DUNGEONS_PAGE_SHOW_COMPLETED_DUNGEONS, value, listener)
end

function Settings:IsAlwaysShowingAttunementDungeonsInDungeonsPage()
	return Settings:Get(Settings.DUNGEONS_PAGE_ALWAYS_SHOW_ATTUNEMENT_DUNGEONS)
end

function Settings:SetAlwaysShowingAttunementDungeonsInDungeonsPage(value, listener)
	Settings:Set(Settings.DUNGEONS_PAGE_ALWAYS_SHOW_ATTUNEMENT_DUNGEONS, value, listener)
end

function Settings:IsShowingAttunementCountInDungeonsPage()
	return Settings:Get(Settings.DUNGEONS_PAGE_SHOW_ATTUNEMENT_COUNT)
end

function Settings:SetShowingAttunementCountInDungeonsPage(value, listener)
	Settings:Set(Settings.DUNGEONS_PAGE_SHOW_ATTUNEMENT_COUNT, value, listener)
end

function Settings:IsShowingPrequestCountInDungeonsPage()
	return Settings:Get(Settings.DUNGEONS_PAGE_SHOW_PRE_QUEST_COUNT)
end

function Settings:SetShowingPrequestCountInDungeonsPage(value, listener)
	Settings:Set(Settings.DUNGEONS_PAGE_SHOW_PRE_QUEST_COUNT, value, listener)
end

function Settings:IsShowingQuestToBringCountInDungeonsPage()
	return Settings:Get(Settings.DUNGEONS_PAGE_SHOW_QUEST_TO_BRING_COUNT)
end

function Settings:SetShowingQuestToBringCountInDungeonsPage(value, listener)
	Settings:Set(Settings.DUNGEONS_PAGE_SHOW_QUEST_TO_BRING_COUNT, value, listener)
end

function Settings:IsShowingQuestCompletionCountInDungeonsPage()
	return Settings:Get(Settings.DUNGEONS_PAGE_SHOW_QUEST_COMPLETION_COUNT)
end

function Settings:SetShowingQuestCompletionCountInDungeonsPage(value, listener)
	Settings:Set(Settings.DUNGEONS_PAGE_SHOW_QUEST_COMPLETION_COUNT, value, listener)
end

function Settings:IsShowingCompletedAttunementStepsInDungeonsPage()
	return Settings:Get(Settings.DUNGEONS_PAGE_SHOW_COMPLETED_ATTUNEMENT_STEPS)
end

function Settings:SetShowingCompletedAttunementStepsInDungeonsPage(value, listener)
	Settings:Set(Settings.DUNGEONS_PAGE_SHOW_COMPLETED_ATTUNEMENT_STEPS, value, listener)
end

function Settings:IsShowingCompletedQuestsInDungeonsPage()
	return Settings:Get(Settings.DUNGEONS_PAGE_SHOW_COMPLETED_QUESTS)
end

function Settings:SetShowingCompletedQuestsInDungeonsPage(value, listener)
	Settings:Set(Settings.DUNGEONS_PAGE_SHOW_COMPLETED_QUESTS, value, listener)
end

function Settings:IsShowingCompletedPreQuestsInDungeonsPage()
	return Settings:Get(Settings.DUNGEONS_PAGE_SHOW_COMPLETED_PRE_QUESTS)
end

function Settings:SetShowingCompletedPreQuestsInDungeonsPage(value, listener)
	Settings:Set(Settings.DUNGEONS_PAGE_SHOW_COMPLETED_PRE_QUESTS, value, listener)
end

-- Notes Page

function Settings:IsShowingNotesPage()
	return Settings:Get(Settings.SHOW_NOTES_PAGE)
end

function Settings:SetShowingNotesPage(value, listener)
	Settings:Set(Settings.SHOW_NOTES_PAGE, value, listener)
end

-- Advanced Settings

function Settings:GetLogLevel()
	return Settings:Get(Settings.LOG_LEVEL)
end

function Settings:SetLogLevel(value, listener)
	Settings:Set(Settings.LOG_LEVEL, value, listener)
end

---------------------------------
-- Settings Listener Functions --
---------------------------------

-- Any Settings

function Settings:GetListener(setting)
	if not Settings.Listeners then
		Settings.Listeners = {}
	end
	
	return Settings.Listeners[setting]
end

function Settings:SetListener(setting, listener)
	if not Settings.Listeners then
		Settings.Listeners = {}
	end
	
	Settings.Listeners[setting] = listener
end

function Settings:OnSettingChanged(setting, value, listener)
	if not listener then
		listener = Settings:GetListener(setting)
	end
	
	if listener then
		listener(value)
	end
	
	Settings:OnUniversalSettingChange()
end

------------------------
-- Settings Listeners --
------------------------

-- Any Settings

function Settings:SetUniversalSettingsListener(listener)
	Settings.UniversalSettingsListener = listener
end

function Settings:OnUniversalSettingChange()
	if Settings.UniversalSettingsListener then
		Settings:UniversalSettingsListener()
	end
end

-- Interface Settings

function Settings:SetShowCondensedViewListener(listener)
	Settings:SetListener(Settings.SHOW_CONDENSED_VIEW, listener)
end
