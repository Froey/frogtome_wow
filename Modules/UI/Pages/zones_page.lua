local _, Frogtome = ...
if not Frogtome.UI then
	Frogtome.UI = {}
end
if not Frogtome.UI.Pages then
	Frogtome.UI.Pages = {}
end
Frogtome.UI.Pages.Zones = {}

local Log = Frogtome.Root.Log
local Quest = Frogtome.Core.Quest
local QuestLog = Frogtome.Features.QuestLog
local Settings = Frogtome.Settings.Settings
local Strings = Frogtome.UI.Strings
local UI = Frogtome.UI.UI
local UIConfig = Frogtome.UI.UIConfig
local Utils = Frogtome.Root.Utils
local XP = Frogtome.Core.XP
local Zone = Frogtome.Core.Zone
local ZonesPage = Frogtome.UI.Pages.Zones

----------------------------------
-- Display Update Functionality --
----------------------------------

function ZonesPage:CreateTerritoryColor(territory)
	if territory == "Alliance" then
		return UIConfig.GLOBAL_ALLIANCE_ISH_COLOR
	elseif territory == "Horde" then
		return UIConfig.GLOBAL_HORDE_ISH_COLOR
	elseif territory == "Contested" then
		return UIConfig.GLOBAL_CONTESTED_ISH_COLOR
	elseif territory == "Sanctuary" then
		return UIConfig.GLOBAL_SANCTUARY_ISH_COLOR
	else
		return UIConfig.GLOBAL_DATA_TEXT_COLOR
	end
end

function ZonesPage:CreateLevelRangeString(minLevel, maxLevel)
	if minLevel < maxLevel then
		local levelRangeString = tostring(minLevel) .. "-" .. tostring(maxLevel)
		
		local currentLevel = XP:GetCurrentLevel()
		local distanceFromMinLevel = currentLevel - minLevel
		local distanceFromMaxLevel = maxLevel - currentLevel
		
		if maxLevel - minLevel >= 5 then
			if distanceFromMinLevel <= 2 and minLevel > 1 then
				if distanceFromMinLevel == 0 then
					return levelRangeString, UIConfig.GLOBAL_DIFFICULTY_EXTREME_COLOR
				else
					return levelRangeString, UIConfig.GLOBAL_DIFFICULTY_HARD_COLOR
				end
			elseif distanceFromMaxLevel <= 2 and maxLevel < 60 then
				if distanceFromMaxLevel == 0 then
					return levelRangeString, UIConfig.GLOBAL_DIFFICULTY_NEGLIGIBLE_COLOR
				else
					return levelRangeString, UIConfig.GLOBAL_DIFFICULTY_EASY_COLOR
				end
			else
				return levelRangeString, UIConfig.GLOBAL_DIFFICULTY_NORMAL_COLOR
			end
		else
			return levelRangeString, UIConfig.GLOBAL_DIFFICULTY_NORMAL_COLOR
		end
	else
		return tostring(minLevel), UIConfig.GLOBAL_DIFFICULTY_NORMAL_COLOR
	end
end

function ZonesPage:CreateZoneQuestCompletionString(zone)
	local quests = Zone:GetZoneQuestsForFaction(zone)
	
	if #quests == 0 then
		return "N/A", UIConfig.GLOBAL_DISABLED_DATA_TEXT_COLOR
	end
	
	local completedQuests = 0
	for _, quest in ipairs(quests) do
		if Quest:HasCompletedQuest(quest.ID, true) then
			completedQuests = completedQuests + 1
		end
	end
	
	local color = UIConfig.GLOBAL_DATA_TEXT_COLOR
	if completedQuests == #quests then
		color = UIConfig.GLOBAL_POSITIVE_VALUE_COLOR
	end
	
	if Settings:IsShowingQuestCompletionCountInZonesPage() then
		return tostring(completedQuests) .. " / " .. tostring(#quests), color
	else
		return Utils:PercentageString(completedQuests, #quests, 0), color
	end
end

function ZonesPage:CreateZoneQuestXpString(zone)
	local quests = Zone:GetZoneQuestsForFaction(zone)
	
	if #quests == 0 then
		return "N/A", UIConfig.GLOBAL_DISABLED_DATA_TEXT_COLOR
	end
	
	local currentLevel = XP:GetCurrentLevel()
	
	local availableXp = 0
	for _, quest in ipairs(quests) do
		if not Quest:HasCompletedQuest(quest.ID, true) then
			availableXp = availableXp + quest.XP
		end
	end
	
	local color = UIConfig.GLOBAL_EXP_COLOR
	if availableXp == 0 then
		color = UIConfig.GLOBAL_NEGATIVE_VALUE_COLOR
	end
	
	return AbbreviateNumbers(availableXp), color
end

function ZonesPage:CreateZoneQuestCompletionTooltip(zone)
	if not zone then
		return {
			{
				["Text"] = "",
				["Color"] = UIConfig.GLOBAL_DISABLED_DATA_TEXT_COLOR
			}
		}
	end
	
	local quests = Zone:GetIncompleteZoneQuestsForFaction(zone, nil, true)
	if #quests == 0 then
		return {
			{
				["Text"] = Strings:Get("QUESTING_PAGE_ZONE_QUEST_TOOLTIP_NO_QUESTS") .. " " .. zone.Name .. ".",
				["Color"] = UIConfig.GLOBAL_DISABLED_DATA_TEXT_COLOR
			}
		}
	end
	
	local lines = {}
	
	local headerLine = {}
	headerLine.Text = Strings:Get("QUESTING_PAGE_ZONE_QUEST_TOOLTIP_QUESTS") .. " " .. zone.Name .. ":"
	headerLine.Color = UIConfig.GLOBAL_DATA_TEXT_COLOR
	table.insert(lines, headerLine)
	
	local bufferLine = {}
	bufferLine.Text = " "
	bufferLine.Color = UIConfig.GLOBAL_DATA_TEXT_COLOR
	table.insert(lines, bufferLine)
	
	-- Sort by level and, within each level, alphabetically
	local questsForTooltip = {}
	for _, quest in ipairs(quests) do
		table.insert(questsForTooltip, quest)
	end
	-- Sorting alphabetically first should keep them in alphabetical order when we then sort by level
	table.sort(questsForTooltip, function(q1, q2) return q1.Name:lower() < q2.Name:lower() end)
	table.sort(questsForTooltip, function(q1, q2) 
		if q1.Level == -1 then
			return false
		elseif q2.Level == -1 then
			return true
		else
			return q1.Level < q2.Level
		end
	end)
	
	local limitedQuestDisplay = false
	for index, quest in ipairs(questsForTooltip) do
		if index <= UIConfig.QUESTING_PAGE_QUEST_TOOLTIP_LIMIT then
			local lineColor = UIConfig.GLOBAL_DATA_TEXT_COLOR
			if Quest:HasCompletedQuest(quest.ID, true) then
				lineColor = UIConfig.GLOBAL_QUEST_COMPLETED_COLOR
			elseif Quest:CanTurnInQuest(quest.ID, true) then
				lineColor = UIConfig.GLOBAL_QUEST_READY_COLOR
			elseif QuestLog:IsOnQuest(quest.ID, true) then
				lineColor = UIConfig.GLOBAL_QUEST_IN_PROGRESS_COLOR
			elseif Quest:HasCompletedPrerequisiteQuests(quest.ID) then
				lineColor = UIConfig.GLOBAL_QUEST_AVAILABLE_COLOR
			else
				lineColor = UIConfig.GLOBAL_QUEST_LOCKED_COLOR
			end
			
			local text = "- "
			if quest.Level > 0 then
				text = text .. "(" .. tostring(quest.Level) .. ") "
			end
			text = text .. quest.Name
			
			local line = {}
			line.Text = text
			line.Color = lineColor
			table.insert(lines, line)
		else
			limitedQuestDisplay = true
		end
	end
	if limitedQuestDisplay then
		local ellipsesLine = {}
		ellipsesLine.Text = "..."
		ellipsesLine.Color = UIConfig.GLOBAL_DATA_TEXT_COLOR
		table.insert(lines, ellipsesLine)
	end
	
	return lines
end

----------------------------
-- Display Update Process --
----------------------------

function ZonesPage:UpdateExpandedFrameView()
	local zones
	if Settings:IsShowingCompletedZonesInZonesPage() then
		zones = Zone:GetZonesForFaction()
	else
		zones = Zone:GetIncompleteZonesForFaction()
	end
	
	local zoneRows = ZonesPage.Page.ZoneRows
	
	for zoneRowIndex, zoneRow in ipairs(zoneRows) do
		if zoneRowIndex <= #zones then
			local zone = zones[zoneRowIndex]
			
			local zoneLevelRangeText, zoneLevelRangeColor = ZonesPage:CreateLevelRangeString(zone.MinLevel, zone.MaxLevel)
			zoneRow.ZoneLevelRange:SetText(zoneLevelRangeText)
			UI:ApplyTextWidgetFont(zoneRow.ZoneLevelRange, zoneLevelRangeColor)
			
			local zoneColor = ZonesPage:CreateTerritoryColor(zone.Territory)
			zoneRow.ZoneName:SetText(zone.Name)
			UI:ApplyTextWidgetFont(zoneRow.ZoneName, zoneColor)
			
			local zoneQuestCompletionText, zoneQuestCompletionColor = ZonesPage:CreateZoneQuestCompletionString(zone)
			zoneRow.ZoneQuestCompletion:SetText(zoneQuestCompletionText)
			UI:ApplyTextWidgetFont(zoneRow.ZoneQuestCompletion, zoneQuestCompletionColor)
			
			local zoneQuestXpText, zoneQuestXpColor = ZonesPage:CreateZoneQuestXpString(zone)
			zoneRow.ZoneQuestXP:SetText(zoneQuestXpText)
			UI:ApplyTextWidgetFont(zoneRow.ZoneQuestXP, zoneQuestXpColor)
		else
			zoneRow.ZoneLevelRange:SetText("")
			zoneRow.ZoneName:SetText("")
			zoneRow.ZoneQuestCompletion:SetText("")
			zoneRow.ZoneQuestXP:SetText("")
		end
	end
end

function ZonesPage:UpdateCondensedFrameView()
	local zones
	if Settings:IsShowingCompletedZonesInZonesPage() then
		zones = Zone:GetZonesForFaction()
	else
		zones = Zone:GetIncompleteZonesForFaction()
	end
	
	if #zones > 0 then
		local zone = zones[1]
		
		local zoneLevelRangeText, zoneLevelRangeColor = ZonesPage:CreateLevelRangeString(zone.MinLevel, zone.MaxLevel)
		ZonesPage.Page.CondensedFrameView.ZoneLevelRange:SetText(zoneLevelRangeText)
		UI:ApplyTextWidgetFont(ZonesPage.Page.CondensedFrameView.ZoneLevelRange, zoneLevelRangeColor)
		
		local zoneColor = ZonesPage:CreateTerritoryColor(zone.Territory)
		ZonesPage.Page.CondensedFrameView.ZoneName:SetText(zone.Name)
		UI:ApplyTextWidgetFont(ZonesPage.Page.CondensedFrameView.ZoneName, zoneColor)
		
		local zoneQuestCompletionText, zoneQuestCompletionColor = ZonesPage:CreateZoneQuestCompletionString(zone)
		ZonesPage.Page.CondensedFrameView.ZoneQuestCompletion:SetText(zoneQuestCompletionText)
		UI:ApplyTextWidgetFont(ZonesPage.Page.CondensedFrameView.ZoneQuestCompletion, zoneQuestCompletionColor)
		
		local zoneQuestXpText, zoneQuestXpColor = ZonesPage:CreateZoneQuestXpString(zone)
		ZonesPage.Page.CondensedFrameView.ZoneQuestXP:SetText(zoneQuestXpText)
		UI:ApplyTextWidgetFont(ZonesPage.Page.CondensedFrameView.ZoneQuestXP, zoneQuestXpColor)
	else
		ZonesPage.Page.CondensedFrameView.ZoneLevelRange:SetText("")
		ZonesPage.Page.CondensedFrameView.ZoneName:SetText("")
		ZonesPage.Page.CondensedFrameView.ZoneQuestCompletion:SetText("")
		ZonesPage.Page.CondensedFrameView.ZoneQuestXP:SetText("")
	end
end

function ZonesPage:UpdateDisplay(force)
	if not force and not ZonesPage.Page:IsVisible() then
		return
	end
	
	if force or ZonesPage.Page.ExpandedFrameView:IsVisible() then
		ZonesPage:UpdateExpandedFrameView()
	end
	if force or ZonesPage.Page.CondensedFrameView:IsVisible() then
		ZonesPage:UpdateCondensedFrameView()
	end
end

------------------------
-- Listener Functions --
------------------------

function ZonesPage:OnExpandedFrameViewShown()
	ZonesPage:UpdateDisplay(true)
end

function ZonesPage:OnCondensedFrameViewShown()
	ZonesPage:UpdateDisplay(true)
end

function ZonesPage:OnPageShown()
	ZonesPage:UpdateDisplay(true)
end

function ZonesPage:OnPageHidden()
	-- TODO
end

-----------------------
-- Page Construction --
-----------------------

function ZonesPage:BuildExpandedFrameView(page)
	local view = UI:CreateExpandedView(page)
	
	local y = UIConfig.QUESTING_PAGE_TABLE_START_OFFSET_Y
	
	-- Zone Table
	
	local zoneTableParams = UI:CreateTableParameters("TOPLEFT")
	UI:SetTableColumnParameters(zoneTableParams, 1, UIConfig.QUESTING_PAGE_ZONE_TABLE_COLUMN_1_X, "TOPLEFT", nil)
	UI:SetTableColumnParameters(zoneTableParams, 2, UIConfig.QUESTING_PAGE_ZONE_TABLE_COLUMN_2_X, "TOP", nil)
	UI:SetTableColumnParameters(zoneTableParams, 3, UIConfig.QUESTING_PAGE_ZONE_TABLE_COLUMN_3_X, "TOP", nil)
	UI:SetTableColumnParameters(zoneTableParams, 4, UIConfig.QUESTING_PAGE_ZONE_TABLE_COLUMN_4_X, "TOPLEFT", nil)
	UI:SetTableColumnParameters(zoneTableParams, 5, UIConfig.QUESTING_PAGE_ZONE_TABLE_COLUMN_5_X, "TOP", nil)
	UI:SetTableColumnParameters(zoneTableParams, 6, UIConfig.QUESTING_PAGE_ZONE_TABLE_COLUMN_6_X, "TOP", nil)
	
	UI:SetTableRowParameters(zoneTableParams, 1, y, nil, UIConfig.QUESTING_PAGE_SECTION_FONT_SIZE)
	UI:CreateTableText(zoneTableParams, view, Strings:Get("QUESTING_PAGE_ZONE_SECTION"), UIConfig.GLOBAL_SECTION_TEXT_COLOR, 1, 1) -- TODO: Remove WIP when less WIP
	y = y - UIConfig.QUESTING_PAGE_SECTION_FONT_SIZE - UIConfig.QUESTING_PAGE_LINE_SECTION_START_SPACING
	
	UI:SetTableRowParameters(zoneTableParams, 2, y, nil, UIConfig.QUESTING_PAGE_COLUMN_HEADER_FONT_SIZE)
	UI:CreateTableText(zoneTableParams, view, Strings:Get("QUESTING_PAGE_ZONE_LEVEL_HEADER"), UIConfig.GLOBAL_COLUMN_HEADER_COLOR, 2, 2)
	UI:CreateTableText(zoneTableParams, view, Strings:Get("QUESTING_PAGE_ZONE_NAME_HEADER"), UIConfig.GLOBAL_COLUMN_HEADER_COLOR, 3, 2)
	UI:CreateTableText(zoneTableParams, view, Strings:Get("QUESTING_PAGE_ZONE_PROGRESS_HEADER"), UIConfig.GLOBAL_COLUMN_HEADER_COLOR, 5, 2)
	UI:CreateTableText(zoneTableParams, view, Strings:Get("QUESTING_PAGE_ZONE_XP_HEADER"), UIConfig.GLOBAL_COLUMN_HEADER_COLOR, 6, 2)
	y = y - UIConfig.QUESTING_PAGE_COLUMN_HEADER_FONT_SIZE - UIConfig.QUESTING_PAGE_LINE_BUFFER
	
	page.ZoneRows = {}
	for rowIndex = 3, UIConfig.QUESTING_PAGE_MAX_ITEMS_PER_TABLE + 2 do
		UI:SetTableRowParameters(zoneTableParams, rowIndex, y, nil, UIConfig.QUESTING_PAGE_DATA_FONT_SIZE)
		
		local zoneRow = {}
		zoneRow.ZoneIndex = rowIndex - 2
		page.ZoneRows[zoneRow.ZoneIndex] = zoneRow
		
		zoneRow.ZoneLevelRange = UI:CreateTableText(zoneTableParams, view, "", UIConfig.GLOBAL_DATA_TEXT_COLOR, 2, rowIndex)
		zoneRow.ZoneName = UI:CreateTableText(zoneTableParams, view, "", UIConfig.GLOBAL_DATA_TEXT_COLOR, 4, rowIndex)
		zoneRow.ZoneQuestCompletion = UI:CreateTableText(zoneTableParams, view, "", UIConfig.GLOBAL_DATA_TEXT_COLOR, 5, rowIndex)
		UI:ApplyMultiLineTooltipToWidget(zoneRow.ZoneQuestCompletion, "ANCHOR_RIGHT", function()
			local zones
			if Settings:IsShowingCompletedZonesInZonesPage() then
				zones = Zone:GetZonesForFaction()
			else
				zones = Zone:GetIncompleteZonesForFaction()
			end
			
			return ZonesPage:CreateZoneQuestCompletionTooltip(zones[zoneRow.ZoneIndex])
		end)
		zoneRow.ZoneQuestXP = UI:CreateTableText(zoneTableParams, view, "", UIConfig.GLOBAL_DATA_TEXT_COLOR, 6, rowIndex)
		
		if rowIndex < UIConfig.QUESTING_PAGE_MAX_ITEMS_PER_TABLE + 2 then
			y = y - UIConfig.QUESTING_PAGE_DATA_FONT_SIZE - UIConfig.QUESTING_PAGE_LINE_BUFFER
		end
	end
	
	return view
end

function ZonesPage:BuildCondensedFrameView(page)
	local view = UI:CreateCondensedView(page)
	
	local y = UIConfig.QUESTING_PAGE_TABLE_START_OFFSET_Y
	
	-- Zone Table
	
	local zoneTableParams = UI:CreateTableParameters("TOPLEFT")
	UI:SetTableColumnParameters(zoneTableParams, 1, UIConfig.QUESTING_PAGE_ZONE_TABLE_COLUMN_1_X, "TOPLEFT", nil)
	UI:SetTableColumnParameters(zoneTableParams, 2, UIConfig.QUESTING_PAGE_ZONE_TABLE_COLUMN_2_X, "TOP", nil)
	UI:SetTableColumnParameters(zoneTableParams, 3, UIConfig.QUESTING_PAGE_ZONE_TABLE_COLUMN_3_X, "TOP", nil)
	UI:SetTableColumnParameters(zoneTableParams, 4, UIConfig.QUESTING_PAGE_ZONE_TABLE_COLUMN_4_X, "TOPLEFT", nil)
	UI:SetTableColumnParameters(zoneTableParams, 5, UIConfig.QUESTING_PAGE_ZONE_TABLE_COLUMN_5_X, "TOP", nil)
	UI:SetTableColumnParameters(zoneTableParams, 6, UIConfig.QUESTING_PAGE_ZONE_TABLE_COLUMN_6_X, "TOP", nil)
	
	UI:SetTableRowParameters(zoneTableParams, 1, y, nil, UIConfig.QUESTING_PAGE_SECTION_FONT_SIZE)
	UI:CreateTableText(zoneTableParams, view, Strings:Get("QUESTING_PAGE_ZONE_SECTION"), UIConfig.GLOBAL_SECTION_TEXT_COLOR, 1, 1) -- TODO: Remove WIP when less WIP
	y = y - UIConfig.QUESTING_PAGE_SECTION_FONT_SIZE - UIConfig.QUESTING_PAGE_LINE_SECTION_START_SPACING
	
	UI:SetTableRowParameters(zoneTableParams, 2, y, nil, UIConfig.QUESTING_PAGE_COLUMN_HEADER_FONT_SIZE)
	UI:CreateTableText(zoneTableParams, view, Strings:Get("QUESTING_PAGE_ZONE_LEVEL_HEADER"), UIConfig.GLOBAL_COLUMN_HEADER_COLOR, 2, 2)
	UI:CreateTableText(zoneTableParams, view, Strings:Get("QUESTING_PAGE_ZONE_NAME_HEADER"), UIConfig.GLOBAL_COLUMN_HEADER_COLOR, 3, 2)
	UI:CreateTableText(zoneTableParams, view, Strings:Get("QUESTING_PAGE_ZONE_PROGRESS_HEADER"), UIConfig.GLOBAL_COLUMN_HEADER_COLOR, 5, 2)
	UI:CreateTableText(zoneTableParams, view, Strings:Get("QUESTING_PAGE_ZONE_XP_HEADER"), UIConfig.GLOBAL_COLUMN_HEADER_COLOR, 6, 2)
	y = y - UIConfig.QUESTING_PAGE_COLUMN_HEADER_FONT_SIZE - UIConfig.QUESTING_PAGE_LINE_BUFFER
	
	view.ZoneLevelRange = UI:CreateTableText(zoneTableParams, view, "", UIConfig.GLOBAL_DATA_TEXT_COLOR, 2, rowIndex)
	view.ZoneName = UI:CreateTableText(zoneTableParams, view, "", UIConfig.GLOBAL_DATA_TEXT_COLOR, 4, rowIndex)
	view.ZoneQuestCompletion = UI:CreateTableText(zoneTableParams, view, "", UIConfig.GLOBAL_DATA_TEXT_COLOR, 5, rowIndex)
	UI:ApplyMultiLineTooltipToWidget(page.ZoneQuestCompletion, "ANCHOR_RIGHT", function()
		local zones
		if Settings:IsShowingCompletedZonesInZonesPage() then
			zones = Zone:GetZonesForFaction()
		else
			zones = Zone:GetIncompleteZonesForFaction()
		end
		
		return ZonesPage:CreateZoneQuestCompletionTooltip(zones[zoneRow.ZoneIndex])
	end)
	view.ZoneQuestXP = UI:CreateTableText(zoneTableParams, view, "", UIConfig.GLOBAL_DATA_TEXT_COLOR, 6, rowIndex)
	
	return view
end

function ZonesPage:Build(parent)
	Log:Debug("Creating Zones page...")
	
	local page = UI:CreatePage(parent, "Session")
	ZonesPage.Page = page
	
	local expandedView = ZonesPage:BuildExpandedFrameView(page)
	page.ExpandedFrameView = expandedView
	
	local condensedView = ZonesPage:BuildCondensedFrameView(page)
	page.CondensedFrameView = condensedView
	
	-- Event Listeners
	
	-- TODO
	
	return page
end
