local _, Frogtome = ...
if not Frogtome.UI then
	Frogtome.UI = {}
end
if not Frogtome.UI.Pages then
	Frogtome.UI.Pages = {}
end
Frogtome.UI.Pages.Dungeons = {}

local Character = Frogtome.Core.Character
local Dungeon = Frogtome.Core.Dungeon
local DungeonsPage = Frogtome.UI.Pages.Dungeons
local Inventory = Frogtome.Core.Inventory
local Log = Frogtome.Root.Log
local Quest = Frogtome.Core.Quest
local QuestData = Frogtome.Data.QuestData
local QuestLog = Frogtome.Features.QuestLog
local Settings = Frogtome.Settings.Settings
local State = Frogtome.Features.State
local Strings = Frogtome.UI.Strings
local UI = Frogtome.UI.UI
local UIConfig = Frogtome.UI.UIConfig
local Utils = Frogtome.Root.Utils
local XP = Frogtome.Core.XP

----------------------------------
-- Display Update Functionality --
----------------------------------

function DungeonsPage:GetDungeonsToDisplay()
	local dungeons = {}
	
	local currentLevel = XP:GetCurrentLevel()
	local currentFaction = Character:GetFaction()
	local includeAllAttunementDungeons = Settings:IsAlwaysShowingAttunementDungeonsInDungeonsPage()
	for _, dungeon in ipairs(Dungeon:GetDungeonsForFaction(currentLevel, currentFaction, includeAllAttunementDungeons)) do
		local includeDungeon = true
		
		if not Settings:IsShowingLowDungeonsInDungeonsPage() and dungeon.MaxLevel < currentLevel then
			includeDungeon = false
		end
		
		if not Settings:IsShowingHighDungeonsInDungeonsPage() and dungeon.MinLevel > currentLevel then
			includeDungeon = false
		end
		
		if not Settings:IsShowingCompletedDungeonsInDungeonsPage() and #Dungeon:GetIncompleteDungeonQuestsForFaction(dungeon, nil, true) == 0 then
			includeDungeon = false
		end
		
		if includeAllAttunementDungeons and #dungeon.Attunements > 0  then
			includeDungeon = true
		end
		
		if includeDungeon then
			table.insert(dungeons, dungeon)
		end
	end
	
	return dungeons
end

function DungeonsPage:CreateTerritoryColor(territory)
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

function DungeonsPage:CreateLevelRangeString(minLevel, maxLevel)
	if minLevel < maxLevel then
		local levelRangeString = tostring(minLevel) .. "-" .. tostring(maxLevel)
		
		local currentLevel = XP:GetCurrentLevel()
		local distanceFromMinLevel = currentLevel - minLevel
		local distanceFromMaxLevel = maxLevel - currentLevel
		
		if currentLevel < minLevel then
			return levelRangeString, UIConfig.GLOBAL_DIFFICULTY_EXTREME_COLOR
		elseif currentLevel > maxLevel then
			return levelRangeString, UIConfig.GLOBAL_DIFFICULTY_NEGLIGIBLE_COLOR
		end
		
		if maxLevel - minLevel >= 5 then
			if distanceFromMinLevel < 2 then
				return levelRangeString, UIConfig.GLOBAL_DIFFICULTY_HARD_COLOR
			elseif distanceFromMinLevel > 4 then
				return levelRangeString, UIConfig.GLOBAL_DIFFICULTY_EASY_COLOR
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

function DungeonsPage:CreateDungeonAttunementCompletionString(dungeon)
	local attunements = Dungeon:GetDungeonAttunementsForFaction(dungeon)
	
	if #attunements == 0 then
		return "None", UIConfig.GLOBAL_POSITIVE_VALUE_COLOR
	end
	
	local completedAttunements = 0
	for _, attunement in ipairs(attunements) do
		if Inventory:HasItem(attunement.ID) then
			completedAttunements = completedAttunements + 1
		end
	end
	
	local color = UIConfig.GLOBAL_DATA_TEXT_COLOR
	if completedAttunements == #attunements then
		color = UIConfig.GLOBAL_POSITIVE_VALUE_COLOR
	end
	
	if Settings:IsShowingAttunementCountInDungeonsPage() then
		return tostring(completedAttunements) .. " / " .. tostring(#attunements), color
	else
		return Utils:PercentageString(completedAttunements, #attunements, 0), color
	end
end

function DungeonsPage:CreateDungeonAttunementCompletionTooltip(dungeon)
	if not dungeon then
		return {
			{
				["Text"] = "",
				["Color"] = UIConfig.GLOBAL_DISABLED_DATA_TEXT_COLOR
			}
		}
	end
	
	local attunements = Dungeon:GetDungeonAttunementsForFaction(dungeon)
	if #attunements == 0 then
		return {
			{
				["Text"] = Strings:Get("QUESTING_PAGE_DUNGEON_QUEST_TOOLTIP_NO_ATTUNEMENTS") .. " " .. dungeon.Name .. ".",
				["Color"] = UIConfig.GLOBAL_DISABLED_DATA_TEXT_COLOR
			}
		}
	end
	
	local lines = {}
	
	local headerLine = {}
	headerLine.Text = Strings:Get("QUESTING_PAGE_DUNGEON_QUEST_TOOLTIP_NO_ATTUNEMENTS") .. " " .. dungeon.Name .. ":"
	headerLine.Color = UIConfig.GLOBAL_DATA_TEXT_COLOR
	table.insert(lines, headerLine)
	
	local bufferLine = {}
	bufferLine.Text = " "
	bufferLine.Color = UIConfig.QUEST_PAGE_ITEM_LABEL_COLOR
	table.insert(lines, bufferLine)
	
	-- Sort by level and, within each level, alphabetically
	local attunementsForTooltip = {}
	for _, attunement in ipairs(attunements) do
		table.insert(attunementsForTooltip, attunement)
	end
	table.sort(attunementsForTooltip, function(a1, a2) return a1.Name:lower() < a2.Name:lower() end)
	
	for _, attunement in ipairs(attunementsForTooltip) do
		local lineColor = UIConfig.GLOBAL_DATA_TEXT_COLOR
		if Inventory:IsItemOnPerson(attunement.ID) then
			lineColor = UIConfig.GLOBAL_QUEST_COMPLETED_COLOR
		elseif Inventory:IsItemInBank(attunement.ID) then
			lineColor = UIConfig.GLOBAL_QUEST_AVAILABLE_COLOR
		else
			lineColor = UIConfig.GLOBAL_QUEST_LOCKED_COLOR
		end
		
		local text = "- " .. attunement.Name
		
		local line = {}
		line.Text = text
		line.Color = lineColor
		table.insert(lines, line)
	end
	
	return lines
end

function DungeonsPage:CreateDungeonPreQuestCompletionString(dungeon)
	local preQuests = Dungeon:GetDungeonPreQuestsForFaction(dungeon)
	
	if #preQuests == 0 then
		return "None", UIConfig.GLOBAL_POSITIVE_VALUE_COLOR
	end
	
	local completedPreQuests = 0
	for _, preQuest in ipairs(preQuests) do
		if Quest:HasCompletedQuest(preQuest.ID, true) then
			completedPreQuests = completedPreQuests + 1
		end
	end
	
	local color = UIConfig.GLOBAL_DATA_TEXT_COLOR
	if completedPreQuests == #preQuests then
		color = UIConfig.GLOBAL_POSITIVE_VALUE_COLOR
	end
	
	if Settings:IsShowingPrequestCountInDungeonsPage() then
		return tostring(completedPreQuests) .. " / " .. tostring(#preQuests), color
	else
		return Utils:PercentageString(completedPreQuests, #preQuests, 0), color
	end
end

function DungeonsPage:CreateDungeonPreQuestCompletionTooltip(dungeon)
	if not dungeon then
		return {
			{
				["Text"] = "",
				["Color"] = UIConfig.GLOBAL_DISABLED_DATA_TEXT_COLOR
			}
		}
	end
	
	local preQuests = Dungeon:GetDungeonPreQuestsForFaction(dungeon)
	if #preQuests == 0 then
		return {
			{
				["Text"] = Strings:Get("QUESTING_PAGE_DUNGEON_QUEST_TOOLTIP_NO_PRE_QUESTS") .. " " .. dungeon.Name .. ".",
				["Color"] = UIConfig.GLOBAL_DISABLED_DATA_TEXT_COLOR
			}
		}
	end
	
	local lines = {}
	
	local headerLine = {}
	headerLine.Text = Strings:Get("QUESTING_PAGE_DUNGEON_QUEST_TOOLTIP_PRE_QUESTS") .. " " .. dungeon.Name .. ":"
	headerLine.Color = UIConfig.GLOBAL_DATA_TEXT_COLOR
	table.insert(lines, headerLine)
	
	local bufferLine = {}
	bufferLine.Text = " "
	bufferLine.Color = UIConfig.QUEST_PAGE_ITEM_LABEL_COLOR
	table.insert(lines, bufferLine)
	
	-- Sort by level and, within each level, alphabetically
	local questsForTooltip = {}
	for _, quest in ipairs(preQuests) do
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
	
	for _, quest in ipairs(questsForTooltip) do
		local lineColor = UIConfig.GLOBAL_DATA_TEXT_COLOR
		if Quest:HasCompletedQuest(quest.ID, true) then
			lineColor = UIConfig.GLOBAL_QUEST_COMPLETED_COLOR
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
	end
	
	return lines
end

function DungeonsPage:CreateDungeonQuestsToBringString(dungeon)
	local quests = Dungeon:GetDungeonQuestsForFaction(dungeon)
	
	local heldQuests = 0
	local completedQuests = 0
	for _, quest in ipairs(quests) do
		if Quest:HasCompletedQuest(quest.ID, true) then
			completedQuests = completedQuests + 1
		elseif QuestLog:IsOnQuest(quest.ID, true) then
			heldQuests = heldQuests + 1
		end
	end
	
	local availableQuests = #quests - completedQuests
	if availableQuests == 0 then
		return "None", UIConfig.GLOBAL_POSITIVE_VALUE_COLOR
	end
	
	local color = UIConfig.GLOBAL_DATA_TEXT_COLOR
	if heldQuests == availableQuests then
		color = UIConfig.GLOBAL_POSITIVE_VALUE_COLOR
	end
	
	if Settings:IsShowingQuestToBringCountInDungeonsPage() then
		return tostring(heldQuests) .. " / " .. tostring(availableQuests), color
	else
		return Utils:PercentageString(heldQuests, availableQuests, 0), color
	end
end

function DungeonsPage:CreateDungeonQuestsToBringTooltip(dungeon)
	if not dungeon then
		return {
			{
				["Text"] = "",
				["Color"] = UIConfig.GLOBAL_DISABLED_DATA_TEXT_COLOR
			}
		}
	end
	
	local quests = Dungeon:GetDungeonQuestsForFaction(dungeon)
	if #quests == 0 then
		return {
			{
				["Text"] = Strings:Get("QUESTING_PAGE_DUNGEON_QUEST_TOOLTIP_NO_QUESTS_TO_BRING") .. " " .. dungeon.Name .. ".",
				["Color"] = UIConfig.GLOBAL_DISABLED_DATA_TEXT_COLOR
			}
		}
	end
	
	local lines = {}
	
	local headerLine = {}
	headerLine.Text = Strings:Get("QUESTING_PAGE_DUNGEON_QUEST_TOOLTIP_QUESTS_TO_BRING") .. " " .. dungeon.Name .. ":"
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
	
	for _, quest in ipairs(questsForTooltip) do
		local lineColor = UIConfig.GLOBAL_DATA_TEXT_COLOR
		if Quest:HasCompletedQuest(quest.ID, true) then
			lineColor = UIConfig.GLOBAL_QUEST_COMPLETED_COLOR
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
	end
	
	return lines
end

function DungeonsPage:CreateDungeonQuestCompletionString(dungeon)
	local quests = Dungeon:GetDungeonQuestsForFaction(dungeon)
	local midQuests = Dungeon:GetDungeonMidQuestsForFaction(dungeon)
	
	local completedQuests = 0
	for _, quest in ipairs(quests) do
		if Quest:HasCompletedQuest(quest.ID, true) then
			completedQuests = completedQuests + 1
		end
	end
	for _, midQuest in ipairs(midQuests) do
		if Quest:HasCompletedQuest(midQuest.ID, true) then
			completedQuests = completedQuests + 1
		end
	end
	
	local totalQuests = #quests + #midQuests
	if totalQuests == 0 then
		return "None", UIConfig.GLOBAL_POSITIVE_VALUE_COLOR
	end
	
	local color = UIConfig.GLOBAL_DATA_TEXT_COLOR
	if completedQuests == totalQuests then
		color = UIConfig.GLOBAL_POSITIVE_VALUE_COLOR
	end
	
	if Settings:IsShowingQuestCompletionCountInDungeonsPage() then
		return tostring(completedQuests) .. " / " .. tostring(totalQuests), color
	else
		return Utils:PercentageString(completedQuests, totalQuests, 0), color
	end
end

function DungeonsPage:CreateDungeonQuestCompletionTooltip(dungeon)
	if not dungeon then
		return {
			{
				["Text"] = "",
				["Color"] = UIConfig.GLOBAL_DISABLED_DATA_TEXT_COLOR
			}
		}
	end
	
	local quests = Dungeon:GetDungeonQuestsForFaction(dungeon)
	local midQuests = Dungeon:GetDungeonMidQuestsForFaction(dungeon)
	if #quests == 0 and #midQuests == 0 then
		return {
			{
				["Text"] = Strings:Get("QUESTING_PAGE_DUNGEON_QUEST_TOOLTIP_NO_QUESTS") .. " " .. dungeon.Name .. ".",
				["Color"] = UIConfig.GLOBAL_DISABLED_DATA_TEXT_COLOR
			}
		}
	end
	
	local lines = {}
	
	local headerLine = {}
	headerLine.Text = Strings:Get("QUESTING_PAGE_DUNGEON_QUEST_TOOLTIP_QUESTS") .. " " .. dungeon.Name .. ":"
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
	for _, midQuest in ipairs(midQuests) do
		table.insert(questsForTooltip, midQuest)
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
	
	for _, quest in ipairs(questsForTooltip) do
		local lineColor = UIConfig.GLOBAL_DATA_TEXT_COLOR
		if Quest:HasCompletedQuest(quest.ID, true) then
			lineColor = UIConfig.GLOBAL_QUEST_COMPLETED_COLOR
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
	end
	
	return lines
end

----------------------------
-- Display Update Process --
----------------------------

function DungeonsPage:CreateAttunementDescription(attunement)
	local neededPiece = ""
	if attunement.Needed == true then
		neededPiece = "|cffffff00REQUIRED|r"
	elseif attunement.Needed == false then
		neededPiece = "Optionally used"
	end
	
	local typePiece = ""
	if attunement.Type == "ENTRY" then
		typePiece = "entry"
	elseif attunement.Type == "WING" then
		typePiece = "area/wing"
	elseif attunement.Type == "SKIP" then
		typePiece = "skip"
	elseif attunement.Type == "BOSS" then
		typePiece = "boss"
	end
	
	local everyoneNeedsPiece = ""
	if attunement.EveryoneNeeds == true then
		everyoneNeedsPiece = "|cffffff00EVERYONE|r"
	elseif attunement.EveryoneNeeds == false then
		everyoneNeedsPiece = "Only one person"
	end
	
	return neededPiece .. " for " .. typePiece .. ". " .. everyoneNeedsPiece .. " needs it."
end

function DungeonsPage:GetLinearPrereqQuests(quest, reverse)
	local prereqQuests = {}
	for _, prereqQuestId in ipairs(quest.PrereqQuests) do
		local prereqQuest = QuestData.Quests[prereqQuestId]
		if prereqQuest then
			local nestedPrereqQuests = DungeonsPage:GetLinearPrereqQuests(prereqQuest)
			if #nestedPrereqQuests > 0 then
				for _, nestedPrereqQuest in ipairs(nestedPrereqQuests) do
					local foundQuest = false
					for _, potentialDuplicateQuest in ipairs(prereqQuests) do
						if potentialDuplicateQuest.ID == nestedPrereqQuest.ID then
							foundQuest = true
						end
					end
					
					if not foundQuest then
						if reverse then
							table.insert(prereqQuests, 1, nestedPrereqQuest)
						else
							table.insert(prereqQuests, nestedPrereqQuest)
						end
					end
				end
			end
			
			local foundQuest = false
			for _, potentialDuplicateQuest in ipairs(prereqQuests) do
				if potentialDuplicateQuest.ID == prereqQuest.ID then
					foundQuest = true
				end
			end
			
			if reverse then
				table.insert(prereqQuests, 1, prereqQuest)
			else
				table.insert(prereqQuests, prereqQuest)
			end
		end
	end
	
	return prereqQuests
end

function DungeonsPage:UpdateItemAttunementUi(itemAttunementUi, isPrereq)
	DungeonsPage:UpdateItemUi(itemAttunementUi, isPrereq)
	
	for _, itemRequirementUi in pairs(itemAttunementUi.ItemRequirements) do
		DungeonsPage:UpdateItemUi(itemRequirementUi, true)
	end
	for _, questRequirementUi in pairs(itemAttunementUi.QuestRequirements) do
		DungeonsPage:UpdateQuestUi(questRequirementUi, true)
	end
end

function DungeonsPage:UpdateItemUi(itemUi, isPrereq)
	local statusText, statusColor
	if Inventory:IsItemOnPerson(itemUi.Item.ID) then
		statusText = "On Person"
		if isPrereq then
			statusColor = 0x007700
		else
			statusColor = 0x00FF00
		end
	elseif Inventory:IsItemInBank(itemUi.Item.ID) then
		statusText = "In Bank"
		if isPrereq then
			statusColor = 0x777700
		else
			statusColor = 0xFFFF00
		end
	else
		statusText = "Unowned"
		if isPrereq then
			statusColor = 0x770000
		else
			statusColor = 0xFF0000
		end
	end
	
	UI:ApplyTextWidgetFont(itemUi.ItemNameText, statusColor)
	if itemUi.ItemLocationText then
		UI:ApplyTextWidgetFont(itemUi.ItemLocationText, statusColor)
	end
	UI:ApplyTextWidgetFont(itemUi.ItemStatusText, statusColor)
	itemUi.ItemStatusText:SetText(statusText)
end

function DungeonsPage:UpdateQuestUi(questUi, isPrereq)
	local statusText, statusColor
	if Quest:HasCompletedQuest(questUi.Quest.ID, true) then
		statusText = "Completed"
		if isPrereq then
			statusColor = 0x007700
		else
			statusColor = 0x00FF00
		end
	elseif QuestLog:IsOnQuest(questUi.Quest.ID) then
		statusText = "In Log"
		if isPrereq then
			statusColor = 0x004477
		else
			statusColor = 0x0077FF
		end
	elseif Quest:HasCompletedPrerequisiteQuests(questUi.Quest.ID) then
		statusText = "Available"
		if isPrereq then
			statusColor = 0x777700
		else
			statusColor = 0xFFFF00
		end
	else
		statusText = "Locked"
		if isPrereq then
			statusColor = 0x770000
		else
			statusColor = 0xFF0000
		end
	end
	
	UI:ApplyTextWidgetFont(questUi.QuestNameText, statusColor)
	if questUi.QuestLocationText then
		UI:ApplyTextWidgetFont(questUi.QuestLocationText, statusColor)
	end
	UI:ApplyTextWidgetFont(questUi.QuestStatusText, statusColor)
	questUi.QuestStatusText:SetText(statusText)
	
	if questUi.PrereqQuests then
		for _, prereqQuestUi in pairs(questUi.PrereqQuests) do
			DungeonsPage:UpdateQuestUi(prereqQuestUi, true)
		end
	end
end

function DungeonsPage:UpdateExpandedFrameView(forceDungeonUpdate)
	local showLowDungeonsSetting = Settings:IsShowingLowDungeonsInDungeonsPage()
	local showHighDungeonsSetting = Settings:IsShowingHighDungeonsInDungeonsPage()
	local showCompletedDungeonsSetting = Settings:IsShowingCompletedDungeonsInDungeonsPage()
	local alwaysShowAttunementDungeonsSetting = Settings:IsAlwaysShowingAttunementDungeonsInDungeonsPage()
	
	local mismatchedDungeonSettings = false
	mismatchedDungeonSettings = mismatchedDungeonSettings or not (DungeonsPage.Page.ExpandedFrameView.ShowLowDungeonsSetting == showLowDungeonsSetting)
	mismatchedDungeonSettings = mismatchedDungeonSettings or not (DungeonsPage.Page.ExpandedFrameView.ShowHighDungeonsSetting == showHighDungeonsSetting)
	mismatchedDungeonSettings = mismatchedDungeonSettings or not (DungeonsPage.Page.ExpandedFrameView.ShowCompletedDungeonsSetting == showCompletedDungeonsSetting)
	mismatchedDungeonSettings = mismatchedDungeonSettings or not (DungeonsPage.Page.ExpandedFrameView.AlwaysShowAttunementDungeonsSetting == alwaysShowAttunementDungeonsSetting)
	
	DungeonsPage.Page.ExpandedFrameView.ShowLowDungeonsSetting = showLowDungeonsSetting
	DungeonsPage.Page.ExpandedFrameView.ShowHighDungeonsSetting = showHighDungeonsSetting
	DungeonsPage.Page.ExpandedFrameView.ShowCompletedDungeonsSetting = showCompletedDungeonsSetting
	DungeonsPage.Page.ExpandedFrameView.AlwaysShowAttunementDungeonsSetting = alwaysShowAttunementDungeonsSetting
	
	if mismatchedDungeonSettings then
		DungeonsPage.Dungeons = DungeonsPage:GetDungeonsToDisplay()
	end
	
	local selectedDungeon = nil
	if #DungeonsPage.Dungeons > 0 then
		-- TODO: Find something better
		if DungeonsPage.SelectedDungeonIndex > #DungeonsPage.Dungeons then
			DungeonsPage.SelectedDungeonIndex = 1
		end
		
		selectedDungeon = DungeonsPage.Dungeons[DungeonsPage.SelectedDungeonIndex]
	end
	
	if selectedDungeon then
		local levelText, levelColor = DungeonsPage:CreateLevelRangeString(selectedDungeon.MinLevel, selectedDungeon.MaxLevel)
		DungeonsPage.Page.ExpandedFrameView.DungeonLevelLabel:SetText("(" .. levelText .. ")")
		UI:ApplyTextWidgetFont(DungeonsPage.Page.ExpandedFrameView.DungeonLevelLabel, levelColor)
		
		DungeonsPage.Page.ExpandedFrameView.DungeonNameLabel:SetText(selectedDungeon.Name)
		
		local attunementText, attunementTextColor = DungeonsPage:CreateDungeonAttunementCompletionString(selectedDungeon)
		DungeonsPage.Page.ExpandedFrameView.DungeonAttunementCompletionLabel:SetText(attunementText)
		UI:ApplyTextWidgetFont(DungeonsPage.Page.ExpandedFrameView.DungeonAttunementCompletionLabel, attunementTextColor)
		
		local prequestText, prequestColor = DungeonsPage:CreateDungeonPreQuestCompletionString(selectedDungeon)
		DungeonsPage.Page.ExpandedFrameView.DungeonPrequestCompletionLabel:SetText(prequestText)
		UI:ApplyTextWidgetFont(DungeonsPage.Page.ExpandedFrameView.DungeonPrequestCompletionLabel, prequestColor)
		
		local questsToBringText, questsToBringColor = DungeonsPage:CreateDungeonQuestsToBringString(selectedDungeon)
		DungeonsPage.Page.ExpandedFrameView.DungeonQuestsToBringLabel:SetText(questsToBringText)
		UI:ApplyTextWidgetFont(DungeonsPage.Page.ExpandedFrameView.DungeonQuestsToBringLabel, questsToBringColor)
		
		local completionText, completionColor = DungeonsPage:CreateDungeonQuestCompletionString(selectedDungeon)
		DungeonsPage.Page.ExpandedFrameView.DungeonQuestCompletionLabel:SetText(completionText)
		UI:ApplyTextWidgetFont(DungeonsPage.Page.ExpandedFrameView.DungeonQuestCompletionLabel, completionColor)
		
		local dungeonTableFrame = DungeonsPage.DungeonTableFrames[selectedDungeon.Name]
		
		local characterFullyLoaded = State:IsCharacterFullyLoaded()
		local showCompletedAttunementStepsSetting = Settings:IsShowingCompletedAttunementStepsInDungeonsPage()
		local showCompletedQuestsSetting = Settings:IsShowingCompletedQuestsInDungeonsPage()
		local showCompletedPreQuestsSetting = Settings:IsShowingCompletedPreQuestsInDungeonsPage()
		
		local mismatchedQuestSettings = false
		if dungeonTableFrame then
			mismatchedQuestSettings = mismatchedQuestSettings or not (dungeonTableFrame.CharacterFullyLoaded == characterFullyLoaded)
			mismatchedQuestSettings = mismatchedQuestSettings or not (dungeonTableFrame.ShowCompletedAttunementStepsSetting == showCompletedAttunementStepsSetting)
			mismatchedQuestSettings = mismatchedQuestSettings or not (dungeonTableFrame.ShowCompletedQuestsSetting == showCompletedQuestsSetting)
			mismatchedQuestSettings = mismatchedQuestSettings or not (dungeonTableFrame.ShowCompletedPreQuestsSetting == showCompletedPreQuestsSetting)
		end
		
		if (not dungeonTableFrame) or mismatchedQuestSettings or forceDungeonUpdate then
			-- TODO: Garbage collect old dungeon table frames
			
			dungeonTableFrame = CreateFrame("Frame", nil, tableScrollFrame)
			dungeonTableFrame:SetSize(UIConfig.MAIN_FRAME_CONTENT_WIDTH - UIConfig.DUNGEONS_PAGE_SCROLL_FRAME_SCROLLBAR_BUFFER, 200)
			dungeonTableFrame:SetPoint("TOP", DungeonsPage.Page.ExpandedFrameView.TableScrollFrame, "TOP", 0, 0)
			DungeonsPage.DungeonTableFrames[selectedDungeon.Name] = dungeonTableFrame
			
			dungeonTableFrame.CharacterFullyLoaded = characterFullyLoaded
			dungeonTableFrame.ShowCompletedAttunementStepsSetting = showCompletedAttunementStepsSetting
			dungeonTableFrame.ShowCompletedQuestsSetting = showCompletedQuestsSetting
			dungeonTableFrame.ShowCompletedPreQuestsSetting = showCompletedPreQuestsSetting
			
			local rowIndex = 1
			local y = 0
			
			-- Collect all attunements/quests and figure out what sections we need to show
			
			local questAttunements = {}
			local itemAttunements = {}
			for _, attunement in ipairs(Dungeon:GetDungeonAttunementsForFaction(selectedDungeon)) do
				if attunement.Manifestation == "QUEST" then
					table.insert(questAttunements, attunement)
				end
				if attunement.Manifestation == "ITEM" then
					table.insert(itemAttunements, attunement)
				end
			end
			
			local gatedQuests = {}
			local ungatedQuests = {}
			for _, questToBring in ipairs(Dungeon:GetDungeonQuestsForFaction(selectedDungeon)) do
				if Settings:IsShowingCompletedQuestsInDungeonsPage() or not Quest:HasCompletedQuest(questToBring.ID, true) then
					if #questToBring.PrereqQuests > 0 then
						table.insert(gatedQuests, questToBring)
					else
						table.insert(ungatedQuests, questToBring)
					end
				end
			end
			
			local dungeonQuests = {}
			for _, dungeonQuest in ipairs(Dungeon:GetDungeonMidQuestsForFaction(selectedDungeon)) do
				if Settings:IsShowingCompletedQuestsInDungeonsPage() or not Quest:HasCompletedQuest(dungeonQuest.ID, true) then
					table.insert(dungeonQuests, dungeonQuest)
				end
			end
			
			-- Item Attunement Section
			
			dungeonTableFrame.ItemAttunements = {}
			if #itemAttunements > 0 then
				UI:SetTableRowParameters(DungeonsPage.Page.ExpandedFrameView.QuestTableParameters, rowIndex, y)
				UI:CreateTableText(DungeonsPage.Page.ExpandedFrameView.QuestTableParameters, dungeonTableFrame, "Attunement Items", UIConfig.GLOBAL_LABEL_TEXT_COLOR, 1, rowIndex)
				
				rowIndex = rowIndex + 1
				y = y - 24
				
				for _, itemAttunement in ipairs(itemAttunements) do
					local itemAttunementUi = {}
					
					UI:SetTableRowParameters(DungeonsPage.Page.ExpandedFrameView.QuestTableParameters, rowIndex, y)
					
					itemAttunementUi.Item = itemAttunement
					itemAttunementUi.ItemNameText = UI:CreateTableText(DungeonsPage.Page.ExpandedFrameView.QuestTableParameters, dungeonTableFrame, itemAttunement.Name, UIConfig.GLOBAL_LABEL_TEXT_COLOR, 2, rowIndex)
					UI:ApplyTooltipToWidget(itemAttunementUi.ItemNameText, "ANCHOR_RIGHT", function()
						return DungeonsPage:CreateAttunementDescription(itemAttunement)
					end)
					if #itemAttunement.Quests == 0 then
						itemAttunementUi.ItemLocationText = UI:CreateTableText(DungeonsPage.Page.ExpandedFrameView.QuestTableParameters, dungeonTableFrame, itemAttunement.Location, UIConfig.GLOBAL_LABEL_TEXT_COLOR, 4, rowIndex)
					end
					itemAttunementUi.ItemStatusText = UI:CreateTableText(DungeonsPage.Page.ExpandedFrameView.QuestTableParameters, dungeonTableFrame, "", UIConfig.GLOBAL_LABEL_TEXT_COLOR, 5, rowIndex)
					
					rowIndex = rowIndex + 1
					y = y - 20
					
					-- Build the list of requirements. Unless Blizzard devises a really whacky attunement, requirements
					-- will either be entirely quests or entirely items (or no requirements); this will handle itself.
					itemAttunementUi.ItemRequirements = {}
					for _, itemRequirement in ipairs(itemAttunement.Items) do
						-- TODO: We might have to deal with nested required items in the future. Right now it's not necessary
						if Settings:IsShowingCompletedAttunementStepsInDungeonsPage() or not Inventory:HasItem(itemAttunement.ID, true) then
							local itemRequirementUi = {}
							
							UI:SetTableRowParameters(DungeonsPage.Page.ExpandedFrameView.QuestTableParameters, rowIndex, y)
							
							itemRequirementUi.Item = itemRequirement
							itemRequirementUi.ItemNameText = UI:CreateTableText(DungeonsPage.Page.ExpandedFrameView.QuestTableParameters, dungeonTableFrame, itemRequirement.Name, UIConfig.GLOBAL_LABEL_TEXT_COLOR, 3, rowIndex)
							itemRequirementUi.ItemLocationText = UI:CreateTableText(DungeonsPage.Page.ExpandedFrameView.QuestTableParameters, dungeonTableFrame, itemRequirement.Location, UIConfig.GLOBAL_LABEL_TEXT_COLOR, 4, rowIndex)
							itemRequirementUi.ItemStatusText = UI:CreateTableText(DungeonsPage.Page.ExpandedFrameView.QuestTableParameters, dungeonTableFrame, "", UIConfig.GLOBAL_LABEL_TEXT_COLOR, 5, rowIndex)
							
							rowIndex = rowIndex + 1
							y = y - 20
							
							itemAttunementUi.ItemRequirements[itemRequirement.ID] = itemRequirementUi
						end
					end
					itemAttunementUi.QuestRequirements = {}
					for _, questRequirementId in ipairs(itemAttunement.Quests) do
						local questRequirement = QuestData.Quests[questRequirementId]
						if questRequirement then
							if (not questRequirement.FactionRestriction or questRequirement.FactionRestriction == Character:GetFaction()) then
								if Settings:IsShowingCompletedAttunementStepsInDungeonsPage() or not Quest:HasCompletedQuest(questRequirement.ID, true) then
									local questRequirementUi = {}
									
									UI:SetTableRowParameters(DungeonsPage.Page.ExpandedFrameView.QuestTableParameters, rowIndex, y)
									
									questRequirementUi.Quest = questRequirement
									questRequirementUi.QuestNameText = UI:CreateTableText(DungeonsPage.Page.ExpandedFrameView.QuestTableParameters, dungeonTableFrame, questRequirement.Name, UIConfig.GLOBAL_LABEL_TEXT_COLOR, 3, rowIndex)
									questRequirementUi.QuestLocationText = UI:CreateTableText(DungeonsPage.Page.ExpandedFrameView.QuestTableParameters, dungeonTableFrame, questRequirement.Zone, UIConfig.GLOBAL_LABEL_TEXT_COLOR, 4, rowIndex)
									questRequirementUi.QuestStatusText = UI:CreateTableText(DungeonsPage.Page.ExpandedFrameView.QuestTableParameters, dungeonTableFrame, "", UIConfig.GLOBAL_LABEL_TEXT_COLOR, 5, rowIndex)
									
									rowIndex = rowIndex + 1
									y = y - 20
									
									for _, prereqQuest in ipairs(DungeonsPage:GetLinearPrereqQuests(questRequirement, true)) do
										if Settings:IsShowingCompletedAttunementStepsInDungeonsPage() or not Quest:HasCompletedQuest(prereqQuest.ID, true) then
											local prereqQuestUi = {}
											
											UI:SetTableRowParameters(DungeonsPage.Page.ExpandedFrameView.QuestTableParameters, rowIndex, y)
											
											prereqQuestUi.Quest = prereqQuest
											prereqQuestUi.QuestNameText = UI:CreateTableText(DungeonsPage.Page.ExpandedFrameView.QuestTableParameters, dungeonTableFrame, prereqQuest.Name, UIConfig.GLOBAL_LABEL_TEXT_COLOR, 3, rowIndex)
											prereqQuestUi.QuestLocationText = UI:CreateTableText(DungeonsPage.Page.ExpandedFrameView.QuestTableParameters, dungeonTableFrame, prereqQuest.Zone, UIConfig.GLOBAL_LABEL_TEXT_COLOR, 4, rowIndex)
											prereqQuestUi.QuestStatusText = UI:CreateTableText(DungeonsPage.Page.ExpandedFrameView.QuestTableParameters, dungeonTableFrame, "", UIConfig.GLOBAL_LABEL_TEXT_COLOR, 5, rowIndex)
											
											rowIndex = rowIndex + 1
											y = y - 20
											
											itemAttunementUi.QuestRequirements[prereqQuest.ID] = prereqQuestUi
										end
									end
									
									itemAttunementUi.QuestRequirements[questRequirement.ID] = questRequirementUi
								end
							end
						end
					end
					
					dungeonTableFrame.ItemAttunements[itemAttunement.Name] = itemAttunementUi
				end
				
				y = y - 20
			end
			
			-- Gated Quest Section
			
			dungeonTableFrame.GatedQuests = {}
			if #gatedQuests > 0 then
				UI:SetTableRowParameters(DungeonsPage.Page.ExpandedFrameView.QuestTableParameters, rowIndex, y)
				UI:CreateTableText(DungeonsPage.Page.ExpandedFrameView.QuestTableParameters, dungeonTableFrame, "Gated Quests", UIConfig.GLOBAL_LABEL_TEXT_COLOR, 1, rowIndex)
				
				rowIndex = rowIndex + 1
				y = y - 24
				
				for _, gatedQuest in ipairs(gatedQuests) do
					local gatedQuestUi = {}
					
					UI:SetTableRowParameters(DungeonsPage.Page.ExpandedFrameView.QuestTableParameters, rowIndex, y)
					
					gatedQuestUi.Quest = gatedQuest
					gatedQuestUi.QuestNameText = UI:CreateTableText(DungeonsPage.Page.ExpandedFrameView.QuestTableParameters, dungeonTableFrame, gatedQuest.Name, UIConfig.GLOBAL_LABEL_TEXT_COLOR, 2, rowIndex)
					gatedQuestUi.QuestLocationText = UI:CreateTableText(DungeonsPage.Page.ExpandedFrameView.QuestTableParameters, dungeonTableFrame, gatedQuest.Zone, UIConfig.GLOBAL_LABEL_TEXT_COLOR, 4, rowIndex)
					gatedQuestUi.QuestStatusText = UI:CreateTableText(DungeonsPage.Page.ExpandedFrameView.QuestTableParameters, dungeonTableFrame, "", UIConfig.GLOBAL_LABEL_TEXT_COLOR, 5, rowIndex)
					
					rowIndex = rowIndex + 1
					y = y - 20
					
					gatedQuestUi.PrereqQuests = {}
					for _, prereqQuest in ipairs(DungeonsPage:GetLinearPrereqQuests(gatedQuest, true)) do
						if Settings:IsShowingCompletedPreQuestsInDungeonsPage() or not Quest:HasCompletedQuest(prereqQuest.ID, true) then
							local prereqQuestUi = {}
							
							UI:SetTableRowParameters(DungeonsPage.Page.ExpandedFrameView.QuestTableParameters, rowIndex, y)
							
							prereqQuestUi.Quest = prereqQuest
							prereqQuestUi.QuestNameText = UI:CreateTableText(DungeonsPage.Page.ExpandedFrameView.QuestTableParameters, dungeonTableFrame, prereqQuest.Name, UIConfig.GLOBAL_LABEL_TEXT_COLOR, 3, rowIndex)
							prereqQuestUi.QuestLocationText = UI:CreateTableText(DungeonsPage.Page.ExpandedFrameView.QuestTableParameters, dungeonTableFrame, prereqQuest.Zone, UIConfig.GLOBAL_LABEL_TEXT_COLOR, 4, rowIndex)
							prereqQuestUi.QuestStatusText = UI:CreateTableText(DungeonsPage.Page.ExpandedFrameView.QuestTableParameters, dungeonTableFrame, "", UIConfig.GLOBAL_LABEL_TEXT_COLOR, 5, rowIndex)
							
							rowIndex = rowIndex + 1
							y = y - 20
							
							gatedQuestUi.PrereqQuests[prereqQuest.ID] = prereqQuestUi
						end
					end
					
					dungeonTableFrame.GatedQuests[gatedQuest.ID] = gatedQuestUi
				end
				
				y = y - 20
			end
			
			-- Ungated Quest Section
			
			dungeonTableFrame.UngatedQuests = {}
			if #ungatedQuests > 0 then
				UI:SetTableRowParameters(DungeonsPage.Page.ExpandedFrameView.QuestTableParameters, rowIndex, y)
				UI:CreateTableText(DungeonsPage.Page.ExpandedFrameView.QuestTableParameters, dungeonTableFrame, "Ungated Quests", UIConfig.GLOBAL_LABEL_TEXT_COLOR, 1, rowIndex)
				
				rowIndex = rowIndex + 1
				y = y - 24
				
				for _, ungatedQuest in ipairs(ungatedQuests) do
					local ungatedQuestUi = {}
					
					UI:SetTableRowParameters(DungeonsPage.Page.ExpandedFrameView.QuestTableParameters, rowIndex, y)
					
					ungatedQuestUi.Quest = ungatedQuest
					ungatedQuestUi.QuestNameText = UI:CreateTableText(DungeonsPage.Page.ExpandedFrameView.QuestTableParameters, dungeonTableFrame, ungatedQuest.Name, UIConfig.GLOBAL_LABEL_TEXT_COLOR, 2, rowIndex)
					ungatedQuestUi.QuestLocationText = UI:CreateTableText(DungeonsPage.Page.ExpandedFrameView.QuestTableParameters, dungeonTableFrame, ungatedQuest.Zone, UIConfig.GLOBAL_LABEL_TEXT_COLOR, 4, rowIndex)
					ungatedQuestUi.QuestStatusText = UI:CreateTableText(DungeonsPage.Page.ExpandedFrameView.QuestTableParameters, dungeonTableFrame, "", UIConfig.GLOBAL_LABEL_TEXT_COLOR, 5, rowIndex)
					
					rowIndex = rowIndex + 1
					y = y - 20
					
					dungeonTableFrame.UngatedQuests[ungatedQuest.ID] = ungatedQuestUi
				end
				
				y = y - 20
			end
			
			-- Dungeon Quest Section
			
			dungeonTableFrame.DungeonQuests = {}
			if #dungeonQuests > 0 then
				UI:SetTableRowParameters(DungeonsPage.Page.ExpandedFrameView.QuestTableParameters, rowIndex, y)
				UI:CreateTableText(DungeonsPage.Page.ExpandedFrameView.QuestTableParameters, dungeonTableFrame, "At/In Dungeon Quests", UIConfig.GLOBAL_LABEL_TEXT_COLOR, 1, rowIndex)
				
				rowIndex = rowIndex + 1
				y = y - 24
				
				for _, dungeonQuest in ipairs(dungeonQuests) do
					local dungeonQuestUi = {}
					
					UI:SetTableRowParameters(DungeonsPage.Page.ExpandedFrameView.QuestTableParameters, rowIndex, y)
					
					dungeonQuestUi.Quest = dungeonQuest
					dungeonQuestUi.QuestNameText = UI:CreateTableText(DungeonsPage.Page.ExpandedFrameView.QuestTableParameters, dungeonTableFrame, dungeonQuest.Name, UIConfig.GLOBAL_LABEL_TEXT_COLOR, 2, rowIndex)
					dungeonQuestUi.QuestLocationText = UI:CreateTableText(DungeonsPage.Page.ExpandedFrameView.QuestTableParameters, dungeonTableFrame, dungeonQuest.Zone, UIConfig.GLOBAL_LABEL_TEXT_COLOR, 4, rowIndex)
					dungeonQuestUi.QuestStatusText = UI:CreateTableText(DungeonsPage.Page.ExpandedFrameView.QuestTableParameters, dungeonTableFrame, "", UIConfig.GLOBAL_LABEL_TEXT_COLOR, 5, rowIndex)
					
					rowIndex = rowIndex + 1
					y = y - 20
					
					dungeonQuestUi.PrereqQuests = {}
					for _, prereqQuest in ipairs(DungeonsPage:GetLinearPrereqQuests(dungeonQuest, true)) do
						if Settings:IsShowingCompletedPreQuestsInDungeonsPage() or not Quest:HasCompletedQuest(prereqQuest.ID, true) then
							local prereqQuestUi = {}
							
							UI:SetTableRowParameters(DungeonsPage.Page.ExpandedFrameView.QuestTableParameters, rowIndex, y)
							
							prereqQuestUi.Quest = prereqQuest
							prereqQuestUi.QuestNameText = UI:CreateTableText(DungeonsPage.Page.ExpandedFrameView.QuestTableParameters, dungeonTableFrame, prereqQuest.Name, UIConfig.GLOBAL_LABEL_TEXT_COLOR, 3, rowIndex)
							prereqQuestUi.QuestLocationText = UI:CreateTableText(DungeonsPage.Page.ExpandedFrameView.QuestTableParameters, dungeonTableFrame, prereqQuest.Zone, UIConfig.GLOBAL_LABEL_TEXT_COLOR, 4, rowIndex)
							prereqQuestUi.QuestStatusText = UI:CreateTableText(DungeonsPage.Page.ExpandedFrameView.QuestTableParameters, dungeonTableFrame, "", UIConfig.GLOBAL_LABEL_TEXT_COLOR, 5, rowIndex)
							
							rowIndex = rowIndex + 1
							y = y - 20
							
							dungeonQuestUi.PrereqQuests[prereqQuest.ID] = prereqQuestUi
						end
						
						if Quest:HasCompletedQuest(prereqQuest.ID, true) then
						
						else
						
						end
					end
					
					dungeonTableFrame.DungeonQuests[dungeonQuest.ID] = dungeonQuestUi
				end
				
				y = y - 20
			end
			
			y = y + 13
			UI:CreateText(dungeonTableFrame, " ", "TOPLEFT", "TOPLEFT", 5, y, UIConfig.GLOBAL_SECTION_TEXT_COLOR, 13)
		end
		
		-- Update dungeon table visibility
		
		DungeonsPage.Page.ExpandedFrameView.TableScrollFrame:SetScrollChild(dungeonTableFrame)
		if DungeonsPage.Page.ExpandedFrameView.CurrentDungeonTableFrame then
			DungeonsPage.Page.ExpandedFrameView.CurrentDungeonTableFrame:SetShown(false)
		end
		DungeonsPage.Page.ExpandedFrameView.CurrentDungeonTableFrame = dungeonTableFrame
		DungeonsPage.Page.ExpandedFrameView.CurrentDungeonTableFrame:SetShown(true)
		
		-- Update all quest displays within the dungeon table
		
		for _, itemAttunementUi in pairs(dungeonTableFrame.ItemAttunements) do
			DungeonsPage:UpdateItemAttunementUi(itemAttunementUi)
		end
		for _, gatedQuestUi in pairs(dungeonTableFrame.GatedQuests) do
			DungeonsPage:UpdateQuestUi(gatedQuestUi)
		end
		for _, ungatedQuestUi in pairs(dungeonTableFrame.UngatedQuests) do
			DungeonsPage:UpdateQuestUi(ungatedQuestUi)
		end
		for _, dungeonQuestUi in pairs(dungeonTableFrame.DungeonQuests) do
			DungeonsPage:UpdateQuestUi(dungeonQuestUi)
		end
	else
		DungeonsPage.Page.ExpandedFrameView.DungeonNameLabel:SetText("(No Dungeons)")
	end
	
	DungeonsPage.Page.ExpandedFrameView.PreviousDungeonButton:SetEnabled(DungeonsPage.SelectedDungeonIndex > 1 and #DungeonsPage.Dungeons > 0)
	DungeonsPage.Page.ExpandedFrameView.NextDungeonButton:SetEnabled(DungeonsPage.SelectedDungeonIndex < #DungeonsPage.Dungeons and #DungeonsPage.Dungeons > 0)
end

function DungeonsPage:UpdateCondensedFrameView(forceDungeonUpdate)
	local showLowDungeonsSetting = Settings:IsShowingLowDungeonsInDungeonsPage()
	local showHighDungeonsSetting = Settings:IsShowingHighDungeonsInDungeonsPage()
	local showCompletedDungeonsSetting = Settings:IsShowingCompletedDungeonsInDungeonsPage()
	local alwaysShowAttunementDungeonsSetting = Settings:IsAlwaysShowingAttunementDungeonsInDungeonsPage()
	
	local mismatchedDungeonSettings = false
	mismatchedDungeonSettings = mismatchedDungeonSettings or not (DungeonsPage.Page.CondensedFrameView.ShowLowDungeonsSetting == showLowDungeonsSetting)
	mismatchedDungeonSettings = mismatchedDungeonSettings or not (DungeonsPage.Page.CondensedFrameView.ShowHighDungeonsSetting == showHighDungeonsSetting)
	mismatchedDungeonSettings = mismatchedDungeonSettings or not (DungeonsPage.Page.CondensedFrameView.ShowCompletedDungeonsSetting == showCompletedDungeonsSetting)
	mismatchedDungeonSettings = mismatchedDungeonSettings or not (DungeonsPage.Page.CondensedFrameView.AlwaysShowAttunementDungeonsSetting == alwaysShowAttunementDungeonsSetting)
	
	DungeonsPage.Page.CondensedFrameView.ShowLowDungeonsSetting = showLowDungeonsSetting
	DungeonsPage.Page.CondensedFrameView.ShowHighDungeonsSetting = showHighDungeonsSetting
	DungeonsPage.Page.CondensedFrameView.ShowCompletedDungeonsSetting = showCompletedDungeonsSetting
	DungeonsPage.Page.CondensedFrameView.AlwaysShowAttunementDungeonsSetting = alwaysShowAttunementDungeonsSetting
	
	if mismatchedDungeonSettings then
		DungeonsPage.Dungeons = DungeonsPage:GetDungeonsToDisplay()
	end
	
	local selectedDungeon = nil
	if #DungeonsPage.Dungeons > 0 then
		-- TODO: Find something better
		if DungeonsPage.SelectedDungeonIndex > #DungeonsPage.Dungeons then
			DungeonsPage.SelectedDungeonIndex = 1
		end
		
		selectedDungeon = DungeonsPage.Dungeons[DungeonsPage.SelectedDungeonIndex]
	end
	
	if selectedDungeon then
		local levelText, levelColor = DungeonsPage:CreateLevelRangeString(selectedDungeon.MinLevel, selectedDungeon.MaxLevel)
		DungeonsPage.Page.CondensedFrameView.DungeonLevelLabel:SetText("(" .. levelText .. ")")
		UI:ApplyTextWidgetFont(DungeonsPage.Page.CondensedFrameView.DungeonLevelLabel, levelColor)
		
		DungeonsPage.Page.CondensedFrameView.DungeonNameLabel:SetText(selectedDungeon.Name)
		
		local attunementText, attunementTextColor = DungeonsPage:CreateDungeonAttunementCompletionString(selectedDungeon)
		DungeonsPage.Page.CondensedFrameView.DungeonAttunementCompletionLabel:SetText(attunementText)
		UI:ApplyTextWidgetFont(DungeonsPage.Page.CondensedFrameView.DungeonAttunementCompletionLabel, attunementTextColor)
		
		local prequestText, prequestColor = DungeonsPage:CreateDungeonPreQuestCompletionString(selectedDungeon)
		DungeonsPage.Page.CondensedFrameView.DungeonPrequestCompletionLabel:SetText(prequestText)
		UI:ApplyTextWidgetFont(DungeonsPage.Page.CondensedFrameView.DungeonPrequestCompletionLabel, prequestColor)
		
		local questsToBringText, questsToBringColor = DungeonsPage:CreateDungeonQuestsToBringString(selectedDungeon)
		DungeonsPage.Page.CondensedFrameView.DungeonQuestsToBringLabel:SetText(questsToBringText)
		UI:ApplyTextWidgetFont(DungeonsPage.Page.CondensedFrameView.DungeonQuestsToBringLabel, questsToBringColor)
		
		local completionText, completionColor = DungeonsPage:CreateDungeonQuestCompletionString(selectedDungeon)
		DungeonsPage.Page.CondensedFrameView.DungeonQuestCompletionLabel:SetText(completionText)
		UI:ApplyTextWidgetFont(DungeonsPage.Page.CondensedFrameView.DungeonQuestCompletionLabel, completionColor)
	else
		DungeonsPage.Page.CondensedFrameView.DungeonNameLabel:SetText("(No Dungeons)")
	end
	
	DungeonsPage.Page.CondensedFrameView.PreviousDungeonButton:SetEnabled(DungeonsPage.SelectedDungeonIndex > 1 and #DungeonsPage.Dungeons > 0)
	DungeonsPage.Page.CondensedFrameView.NextDungeonButton:SetEnabled(DungeonsPage.SelectedDungeonIndex < #DungeonsPage.Dungeons and #DungeonsPage.Dungeons > 0)
end

function DungeonsPage:UpdateDisplay(force)
	if not force and not DungeonsPage.Page:IsVisible() then
		return
	end
	
	if force or DungeonsPage.Page.ExpandedFrameView:IsVisible() then
		DungeonsPage:UpdateExpandedFrameView(force)
	end
	if force or DungeonsPage.Page.CondensedFrameView:IsVisible() then
		DungeonsPage:UpdateCondensedFrameView(force)
	end
end

------------------------
-- Listener Functions --
------------------------

function DungeonsPage:OnExpandedFrameViewShown()
	DungeonsPage:UpdateDisplay(true)
end

function DungeonsPage:OnCondensedFrameViewShown()
	DungeonsPage:UpdateDisplay(true)
end

function DungeonsPage:OnPageShown()
	DungeonsPage:UpdateDisplay(true)
end

function DungeonsPage:OnPageHidden()
	-- TODO
end

-----------------------
-- Page Construction --
-----------------------

function DungeonsPage:BuildExpandedFrameView(page)
	local view = UI:CreateExpandedView(page)
	
	view.DungeonLevelLabel = UI:CreateText(view, "", "TOP", "TOP", -230, UIConfig.DUNGEONS_PAGE_DUNGEON_NAME_OFFSET_Y, UIConfig.GLOBAL_SECTION_TEXT_COLOR, UIConfig.DUNGEONS_PAGE_DUNGEON_NAME_FONT_SIZE)
	view.DungeonNameLabel = UI:CreateText(view, "", "TOPLEFT", "TOPLEFT", 100, UIConfig.DUNGEONS_PAGE_DUNGEON_NAME_OFFSET_Y, UIConfig.GLOBAL_SECTION_TEXT_COLOR, UIConfig.DUNGEONS_PAGE_DUNGEON_NAME_FONT_SIZE)
	
	view.PreviousDungeonButton = UI:CreateButton(view, "Prev", 60, 30, "TOPRIGHT", "TOPRIGHT", -70, UIConfig.DUNGEONS_PAGE_DUNGEON_NAME_OFFSET_Y - 12, function()
		local minDungeonIndex = 1
		DungeonsPage.SelectedDungeonIndex = math.max(DungeonsPage.SelectedDungeonIndex - 1, minDungeonIndex)
		
		DungeonsPage:UpdateDisplay()
	end, 16)
	view.NextDungeonButton = UI:CreateButton(view, "Next", 60, 30, "TOPRIGHT", "TOPRIGHT", -10, UIConfig.DUNGEONS_PAGE_DUNGEON_NAME_OFFSET_Y - 12, function()
		local maxDungeonIndex = #DungeonsPage.Dungeons
		DungeonsPage.SelectedDungeonIndex = math.min(DungeonsPage.SelectedDungeonIndex + 1, maxDungeonIndex)
		
		DungeonsPage:UpdateDisplay()
	end, 16)
	
	UI:CreateText(view, "Attunement", "TOP", "TOP", -220, UIConfig.DUNGEONS_PAGE_DUNGEON_NAME_OFFSET_Y - 28, UIConfig.GLOBAL_DATA_TEXT_COLOR, 13)
	view.DungeonAttunementCompletionLabel = UI:CreateText(view, "", "TOP", "TOP", -220, UIConfig.DUNGEONS_PAGE_DUNGEON_NAME_OFFSET_Y - 45, UIConfig.GLOBAL_DATA_TEXT_COLOR, 13)
	UI:ApplyMultiLineTooltipToWidget(view.DungeonAttunementCompletionLabel, "ANCHOR_RIGHT", function()
		return DungeonsPage:CreateDungeonAttunementCompletionTooltip(DungeonsPage.Dungeons[DungeonsPage.SelectedDungeonIndex])
	end)
	
	UI:CreateText(view, "Prequesting", "TOP", "TOP", -110, UIConfig.DUNGEONS_PAGE_DUNGEON_NAME_OFFSET_Y - 28, UIConfig.GLOBAL_DATA_TEXT_COLOR, 13)
	view.DungeonPrequestCompletionLabel = UI:CreateText(view, "", "TOP", "TOP", -110, UIConfig.DUNGEONS_PAGE_DUNGEON_NAME_OFFSET_Y - 45, UIConfig.GLOBAL_DATA_TEXT_COLOR, 13)
	UI:ApplyMultiLineTooltipToWidget(view.DungeonPrequestCompletionLabel, "ANCHOR_RIGHT", function()
		return DungeonsPage:CreateDungeonPreQuestCompletionTooltip(DungeonsPage.Dungeons[DungeonsPage.SelectedDungeonIndex])
	end)
	
	UI:CreateText(view, "To Bring", "TOP", "TOP", -10, UIConfig.DUNGEONS_PAGE_DUNGEON_NAME_OFFSET_Y - 28, UIConfig.GLOBAL_DATA_TEXT_COLOR, 13)
	view.DungeonQuestsToBringLabel = UI:CreateText(view, "", "TOP", "TOP", -10, UIConfig.DUNGEONS_PAGE_DUNGEON_NAME_OFFSET_Y - 45, UIConfig.GLOBAL_DATA_TEXT_COLOR, 13)
	UI:ApplyMultiLineTooltipToWidget(view.DungeonQuestsToBringLabel, "ANCHOR_RIGHT", function()
		return DungeonsPage:CreateDungeonQuestsToBringTooltip(DungeonsPage.Dungeons[DungeonsPage.SelectedDungeonIndex])
	end)
	
	UI:CreateText(view, "Completion", "TOP", "TOP", 90, UIConfig.DUNGEONS_PAGE_DUNGEON_NAME_OFFSET_Y - 28, UIConfig.GLOBAL_DATA_TEXT_COLOR, 13)
	view.DungeonQuestCompletionLabel = UI:CreateText(view, "", "TOP", "TOP", 90, UIConfig.DUNGEONS_PAGE_DUNGEON_NAME_OFFSET_Y - 45, UIConfig.GLOBAL_DATA_TEXT_COLOR, 13)
	UI:ApplyMultiLineTooltipToWidget(view.DungeonQuestCompletionLabel, "ANCHOR_RIGHT", function()
		return DungeonsPage:CreateDungeonQuestCompletionTooltip(DungeonsPage.Dungeons[DungeonsPage.SelectedDungeonIndex])
	end)
	
	local dungeonHeaderBackground = view:CreateTexture(nil, "BACKGROUND")
	dungeonHeaderBackground:SetSize(UIConfig.MAIN_FRAME_CONTENT_WIDTH - 10, 70)
	dungeonHeaderBackground:SetPoint("TOPLEFT", view, "TOPLEFT", UIConfig.NOTES_PAGE_CONDENSED_BACKGROUND_OFFSET_X, UIConfig.NOTES_PAGE_CONDENSED_BACKGROUND_OFFSET_Y)
	local r, g, b, a = Utils:GetColorsFromHex(0x171717)
	dungeonHeaderBackground:SetColorTexture(r, g, b, a)
	
	-- Scroll Frame Setup
	
	local tableScrollFrame = CreateFrame("ScrollFrame", nil, view, "UIPanelScrollFrameTemplate")
	tableScrollFrame:SetPoint("TOPLEFT", view, "TOPLEFT", UIConfig.DUNGEONS_PAGE_SCROLL_FRAME_INSET_LEFT, -UIConfig.DUNGEONS_PAGE_SCROLL_FRAME_INSET_TOP)
	tableScrollFrame:SetPoint("BOTTOMRIGHT", view, "BOTTOMRIGHT", -UIConfig.DUNGEONS_PAGE_SCROLL_FRAME_INSET_RIGHT, UIConfig.DUNGEONS_PAGE_SCROLL_FRAME_INSET_BOTTOM)
	view.TableScrollFrame = tableScrollFrame
	
	local tableFrame = CreateFrame("Frame", nil, tableScrollFrame)
	tableFrame:SetSize(UIConfig.MAIN_FRAME_CONTENT_WIDTH - UIConfig.DUNGEONS_PAGE_SCROLL_FRAME_SCROLLBAR_BUFFER, 200)
	tableFrame:SetPoint("TOP", tableScrollFrame, "TOP", 0, 0)
	tableScrollFrame:SetScrollChild(tableFrame)
	view.TableFrame = tableFrame
	
	-- Dungeon Table Setup
	
	local summaryTableParameters = UI:CreateTableParameters("TOPLEFT")
	UI:SetTableColumnParameters(summaryTableParameters, 1, 5, "TOPLEFT", nil)
	UI:SetTableColumnParameters(summaryTableParameters, 2, 55, "TOPLEFT", nil)
	UI:SetTableColumnParameters(summaryTableParameters, 3, 105, "TOP", nil)
	UI:SetTableColumnParameters(summaryTableParameters, 4, 155, "TOP", nil)
	UI:SetTableColumnParameters(summaryTableParameters, 5, 205, "TOP", nil)
	view.summaryTableParameters = summaryTableParameters
	
	local questTableParameters = UI:CreateTableParameters("TOPLEFT")
	UI:SetTableColumnParameters(questTableParameters, 1, 5, "TOPLEFT", 16)
	UI:SetTableColumnParameters(questTableParameters, 2, 15, "TOPLEFT", 13)
	UI:SetTableColumnParameters(questTableParameters, 3, 35, "TOPLEFT", 13)
	UI:SetTableColumnParameters(questTableParameters, 4, 410, "TOP", 10)
	UI:SetTableColumnParameters(questTableParameters, 5, 500, "TOP", 10)
	view.QuestTableParameters = questTableParameters
	
	return view
end

function DungeonsPage:BuildCondensedFrameView(page)
	local view = UI:CreateCondensedView(page)
	
	view.DungeonLevelLabel = UI:CreateText(view, "", "TOP", "TOP", -230, UIConfig.DUNGEONS_PAGE_DUNGEON_NAME_OFFSET_Y, UIConfig.GLOBAL_SECTION_TEXT_COLOR, UIConfig.DUNGEONS_PAGE_DUNGEON_NAME_FONT_SIZE)
	view.DungeonNameLabel = UI:CreateText(view, "", "TOPLEFT", "TOPLEFT", 100, UIConfig.DUNGEONS_PAGE_DUNGEON_NAME_OFFSET_Y, UIConfig.GLOBAL_SECTION_TEXT_COLOR, UIConfig.DUNGEONS_PAGE_DUNGEON_NAME_FONT_SIZE)
	
	view.PreviousDungeonButton = UI:CreateButton(view, "Prev", 60, 30, "TOPRIGHT", "TOPRIGHT", -70, UIConfig.DUNGEONS_PAGE_DUNGEON_NAME_OFFSET_Y - 12, function()
		local minDungeonIndex = 1
		DungeonsPage.SelectedDungeonIndex = math.max(DungeonsPage.SelectedDungeonIndex - 1, minDungeonIndex)
		
		DungeonsPage:UpdateDisplay()
	end, 16)
	view.NextDungeonButton = UI:CreateButton(view, "Next", 60, 30, "TOPRIGHT", "TOPRIGHT", -10, UIConfig.DUNGEONS_PAGE_DUNGEON_NAME_OFFSET_Y - 12, function()
		local maxDungeonIndex = #DungeonsPage.Dungeons
		DungeonsPage.SelectedDungeonIndex = math.min(DungeonsPage.SelectedDungeonIndex + 1, maxDungeonIndex)
		
		DungeonsPage:UpdateDisplay()
	end, 16)
	
	UI:CreateText(view, "Attunement", "TOP", "TOP", -220, UIConfig.DUNGEONS_PAGE_DUNGEON_NAME_OFFSET_Y - 28, UIConfig.GLOBAL_DATA_TEXT_COLOR, 13)
	view.DungeonAttunementCompletionLabel = UI:CreateText(view, "", "TOP", "TOP", -220, UIConfig.DUNGEONS_PAGE_DUNGEON_NAME_OFFSET_Y - 45, UIConfig.GLOBAL_DATA_TEXT_COLOR, 13)
	UI:ApplyMultiLineTooltipToWidget(view.DungeonAttunementCompletionLabel, "ANCHOR_RIGHT", function()
		return DungeonsPage:CreateDungeonAttunementCompletionTooltip(DungeonsPage.Dungeons[DungeonsPage.SelectedDungeonIndex])
	end)
	
	UI:CreateText(view, "Prequesting", "TOP", "TOP", -110, UIConfig.DUNGEONS_PAGE_DUNGEON_NAME_OFFSET_Y - 28, UIConfig.GLOBAL_DATA_TEXT_COLOR, 13)
	view.DungeonPrequestCompletionLabel = UI:CreateText(view, "", "TOP", "TOP", -110, UIConfig.DUNGEONS_PAGE_DUNGEON_NAME_OFFSET_Y - 45, UIConfig.GLOBAL_DATA_TEXT_COLOR, 13)
	UI:ApplyMultiLineTooltipToWidget(view.DungeonPrequestCompletionLabel, "ANCHOR_RIGHT", function()
		return DungeonsPage:CreateDungeonPreQuestCompletionTooltip(DungeonsPage.Dungeons[DungeonsPage.SelectedDungeonIndex])
	end)
	
	UI:CreateText(view, "To Bring", "TOP", "TOP", -10, UIConfig.DUNGEONS_PAGE_DUNGEON_NAME_OFFSET_Y - 28, UIConfig.GLOBAL_DATA_TEXT_COLOR, 13)
	view.DungeonQuestsToBringLabel = UI:CreateText(view, "", "TOP", "TOP", -10, UIConfig.DUNGEONS_PAGE_DUNGEON_NAME_OFFSET_Y - 45, UIConfig.GLOBAL_DATA_TEXT_COLOR, 13)
	UI:ApplyMultiLineTooltipToWidget(view.DungeonQuestsToBringLabel, "ANCHOR_RIGHT", function()
		return DungeonsPage:CreateDungeonQuestsToBringTooltip(DungeonsPage.Dungeons[DungeonsPage.SelectedDungeonIndex])
	end)
	
	UI:CreateText(view, "Completion", "TOP", "TOP", 90, UIConfig.DUNGEONS_PAGE_DUNGEON_NAME_OFFSET_Y - 28, UIConfig.GLOBAL_DATA_TEXT_COLOR, 13)
	view.DungeonQuestCompletionLabel = UI:CreateText(view, "", "TOP", "TOP", 90, UIConfig.DUNGEONS_PAGE_DUNGEON_NAME_OFFSET_Y - 45, UIConfig.GLOBAL_DATA_TEXT_COLOR, 13)
	UI:ApplyMultiLineTooltipToWidget(view.DungeonQuestCompletionLabel, "ANCHOR_RIGHT", function()
		return DungeonsPage:CreateDungeonQuestCompletionTooltip(DungeonsPage.Dungeons[DungeonsPage.SelectedDungeonIndex])
	end)
	
	local dungeonHeaderBackground = view:CreateTexture(nil, "BACKGROUND")
	dungeonHeaderBackground:SetSize(UIConfig.MAIN_FRAME_CONTENT_WIDTH - 10, 70)
	dungeonHeaderBackground:SetPoint("TOPLEFT", view, "TOPLEFT", UIConfig.NOTES_PAGE_CONDENSED_BACKGROUND_OFFSET_X, UIConfig.NOTES_PAGE_CONDENSED_BACKGROUND_OFFSET_Y)
	local r, g, b, a = Utils:GetColorsFromHex(0x171717)
	dungeonHeaderBackground:SetColorTexture(r, g, b, a)
	
	return view
end

function DungeonsPage:Build(parent)
	Log:Debug("Creating Dungeons page...")
	
	local page = UI:CreatePage(parent, "Session")
	DungeonsPage.Page = page
	
	DungeonsPage.Dungeons = DungeonsPage:GetDungeonsToDisplay()
	DungeonsPage.DungeonTableFrames = {}
	DungeonsPage.SelectedDungeonIndex = 1
	
	local expandedView = DungeonsPage:BuildExpandedFrameView(page)
	page.ExpandedFrameView = expandedView
	
	local condensedView = DungeonsPage:BuildCondensedFrameView(page)
	page.CondensedFrameView = condensedView
	
	-- Event Listeners
	
	QuestLog:RegisterListener(function(changeManifest)
		DungeonsPage.Dungeons = DungeonsPage:GetDungeonsToDisplay()
		DungeonsPage:UpdateDisplay(false)
	end)
	
	return page
end
