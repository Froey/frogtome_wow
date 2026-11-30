local _, Frogtome = ...
if not Frogtome.UI then
	Frogtome.UI = {}
end
if not Frogtome.UI.Pages then
	Frogtome.UI.Pages = {}
end
Frogtome.UI.Pages.Dungeons = {}

local Dungeon = Frogtome.Core.Dungeon
local DungeonsPage = Frogtome.UI.Pages.Dungeons
local Log = Frogtome.Root.Log
local Quest = Frogtome.Core.Quest
local QuestData = Frogtome.Data.QuestData
local QuestLog = Frogtome.Features.QuestLog
local Settings = Frogtome.Settings.Settings
local UI = Frogtome.UI.UI
local UIConfig = Frogtome.UI.UIConfig
local Utils = Frogtome.Root.Utils
local XP = Frogtome.Core.XP

----------------------------------
-- Display Update Functionality --
----------------------------------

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
			if distanceFromMinLevel <= 2 and minLevel > 1 then
				return levelRangeString, UIConfig.GLOBAL_DIFFICULTY_HARD_COLOR
			elseif distanceFromMaxLevel <= 2 and maxLevel < 60 then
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
	
	if Settings:IsShowingDungeonPreQuestCountInQuestingPage() then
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
	
	if Settings:IsShowingDungeonQuestToBringCountInQuestingPage() then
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
			lineColor = UIConfig.GLOBAL_QUEST_IRRELEVANT_COLOR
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
	
	if Settings:IsShowingDungeonQuestCountInQuestingPage() then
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
	end
	
	return lines
end

----------------------------
-- Display Update Process --
----------------------------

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
			statusColor = 0x007777
		else
			statusColor = 0x00FFFF
		end
	elseif Quest:HasCompletedPrerequisiteQuests(questUi.Quest.ID) then
		statusText = "Available"
		if isPrereq then
			statusColor = 0x777777
		else
			statusColor = 0xFFFFFF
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

function DungeonsPage:UpdateExpandedFrameView()
	local selectedDungeon = nil
	if #DungeonsPage.Dungeons > 0 and DungeonsPage.SelectedDungeonIndex <= #DungeonsPage.Dungeons then
		selectedDungeon = DungeonsPage.Dungeons[DungeonsPage.SelectedDungeonIndex]
	end
	
	if selectedDungeon then
		local levelText, levelColor = DungeonsPage:CreateLevelRangeString(selectedDungeon.MinLevel, selectedDungeon.MaxLevel)
		DungeonsPage.Page.ExpandedFrameView.DungeonLevelLabel:SetText("(" .. levelText .. ")")
		UI:ApplyTextWidgetFont(DungeonsPage.Page.ExpandedFrameView.DungeonLevelLabel, levelColor)
		
		DungeonsPage.Page.ExpandedFrameView.DungeonNameLabel:SetText(selectedDungeon.Name)
		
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
		if not dungeonTableFrame then
			dungeonTableFrame = CreateFrame("Frame", nil, tableScrollFrame)
			dungeonTableFrame:SetSize(UIConfig.MAIN_FRAME_CONTENT_WIDTH - UIConfig.DUNGEONS_PAGE_SCROLL_FRAME_SCROLLBAR_BUFFER, 200)
			dungeonTableFrame:SetPoint("TOP", DungeonsPage.Page.ExpandedFrameView.TableScrollFrame, "TOP", 0, 0)
			DungeonsPage.DungeonTableFrames[selectedDungeon.Name] = dungeonTableFrame
			
			local rowIndex = 1
			local y = 0
			
			-- Collect all quests and figure out what sections we need to show
			
			local gatedQuests = {}
			local ungatedQuests = {}
			for _, questToBring in ipairs(Dungeon:GetDungeonQuestsForFaction(selectedDungeon)) do
				if #questToBring.PrereqQuests > 0 then
					table.insert(gatedQuests, questToBring)
				else
					table.insert(ungatedQuests, questToBring)
				end
			end
			
			local dungeonQuests = Dungeon:GetDungeonMidQuestsForFaction(selectedDungeon)
			
			-- Gated Quest Section
			
			dungeonTableFrame.GatedQuests = {}
			if #gatedQuests > 0 then
				UI:SetTableRowParameters(DungeonsPage.Page.ExpandedFrameView.QuestTableParameters, rowIndex, y)
				UI:CreateTableText(DungeonsPage.Page.ExpandedFrameView.QuestTableParameters, dungeonTableFrame, "Gated Quests", UIConfig.GLOBAL_SECTION_TEXT_COLOR, 1, rowIndex)
				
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
					
					dungeonTableFrame.GatedQuests[gatedQuest.ID] = gatedQuestUi
				end
			end
			
			-- Ungated Quest Section
			
			dungeonTableFrame.UngatedQuests = {}
			if #ungatedQuests > 0 then
				if #gatedQuests > 0 then
					y = y - 20
				end
				
				UI:SetTableRowParameters(DungeonsPage.Page.ExpandedFrameView.QuestTableParameters, rowIndex, y)
				UI:CreateTableText(DungeonsPage.Page.ExpandedFrameView.QuestTableParameters, dungeonTableFrame, "Ungated Quests", UIConfig.GLOBAL_SECTION_TEXT_COLOR, 1, rowIndex)
				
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
			end
			
			-- Dungeon Quest Section
			
			dungeonTableFrame.DungeonQuests = {}
			if #dungeonQuests > 0 then
				if #gatedQuests > 0 or #ungatedQuests > 0 then
					y = y - 20
				end
				
				UI:SetTableRowParameters(DungeonsPage.Page.ExpandedFrameView.QuestTableParameters, rowIndex, y)
				UI:CreateTableText(DungeonsPage.Page.ExpandedFrameView.QuestTableParameters, dungeonTableFrame, "At/In Dungeon Quests", UIConfig.GLOBAL_SECTION_TEXT_COLOR, 1, rowIndex)
				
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
					
					dungeonTableFrame.DungeonQuests[dungeonQuest.ID] = dungeonQuestUi
				end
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

function DungeonsPage:UpdateCondensedFrameView()
	-- TODO
end

function DungeonsPage:UpdateDisplay(force)
	if not force and not DungeonsPage.Page:IsVisible() then
		return
	end
	
	if force or DungeonsPage.Page.ExpandedFrameView:IsVisible() then
		DungeonsPage:UpdateExpandedFrameView()
	end
	if force or DungeonsPage.Page.CondensedFrameView:IsVisible() then
		DungeonsPage:UpdateCondensedFrameView()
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
	
	UI:CreateText(view, "Prequesting", "TOP", "TOP", -200, UIConfig.DUNGEONS_PAGE_DUNGEON_NAME_OFFSET_Y - 28, UIConfig.GLOBAL_DATA_TEXT_COLOR, 13)
	view.DungeonPrequestCompletionLabel = UI:CreateText(view, "", "TOP", "TOP", -200, UIConfig.DUNGEONS_PAGE_DUNGEON_NAME_OFFSET_Y - 45, UIConfig.GLOBAL_DATA_TEXT_COLOR, 13)
	
	UI:CreateText(view, "To Bring", "TOP", "TOP", -65, UIConfig.DUNGEONS_PAGE_DUNGEON_NAME_OFFSET_Y - 28, UIConfig.GLOBAL_DATA_TEXT_COLOR, 13)
	view.DungeonQuestsToBringLabel = UI:CreateText(view, "", "TOP", "TOP", -60, UIConfig.DUNGEONS_PAGE_DUNGEON_NAME_OFFSET_Y - 45, UIConfig.GLOBAL_DATA_TEXT_COLOR, 13)
	
	UI:CreateText(view, "Completion", "TOP", "TOP", 70, UIConfig.DUNGEONS_PAGE_DUNGEON_NAME_OFFSET_Y - 28, UIConfig.GLOBAL_DATA_TEXT_COLOR, 13)
	view.DungeonQuestCompletionLabel = UI:CreateText(view, "", "TOP", "TOP", 75, UIConfig.DUNGEONS_PAGE_DUNGEON_NAME_OFFSET_Y - 45, UIConfig.GLOBAL_DATA_TEXT_COLOR, 13)
	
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
	UI:SetTableColumnParameters(questTableParameters, 4, 375, "TOP", 10)
	UI:SetTableColumnParameters(questTableParameters, 5, 500, "TOP", 10)
	view.QuestTableParameters = questTableParameters
	
	return view
end

function DungeonsPage:BuildCondensedFrameView(page)
	local view = UI:CreateCondensedView(page)
	
	-- Content
	
	local widget
	-- TODO
	
	return view
end

function DungeonsPage:Build(parent)
	Log:Debug("Creating Dungeons page...")
	
	local page = UI:CreatePage(parent, "Session")
	DungeonsPage.Page = page
	
	DungeonsPage.Dungeons = Dungeon.GetDungeonsForFaction()
	DungeonsPage.DungeonTableFrames = {}
	DungeonsPage.SelectedDungeonIndex = 4
	
	local expandedView = DungeonsPage:BuildExpandedFrameView(page)
	page.ExpandedFrameView = expandedView
	
	local condensedView = DungeonsPage:BuildCondensedFrameView(page)
	page.CondensedFrameView = condensedView
	
	-- Event Listeners
	
	QuestLog:RegisterListener(function(changeManifest)
		DungeonsPage:UpdateDisplay(false)
	end)
	
	return page
end
