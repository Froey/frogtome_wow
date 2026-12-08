local _, Frogtome = ...
if not Frogtome.UI then
	Frogtome.UI = {}
end
if not Frogtome.UI.Pages then
	Frogtome.UI.Pages = {}
end
Frogtome.UI.Pages.Zones = {}

local Log = Frogtome.Root.Log
local UI = Frogtome.UI.UI
local ZonesPage = Frogtome.UI.Pages.Zones

----------------------------------
-- Display Update Functionality --
----------------------------------

----------------------------
-- Display Update Process --
----------------------------

function ZonesPage:UpdateExpandedFrameView()
	-- TODO
end

function ZonesPage:UpdateCondensedFrameView()
	-- TODO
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
	-- TODO
end

function ZonesPage:OnCondensedFrameViewShown()
	-- TODO
end

function ZonesPage:OnPageShown()
	-- TODO
end

function ZonesPage:OnPageHidden()
	-- TODO
end

-----------------------
-- Page Construction --
-----------------------

function ZonesPage:BuildExpandedFrameView(page)
	local view = UI:CreateExpandedView(page)
	
	-- Content
	
	local widget
	-- TODO
	
	return view
end

function ZonesPage:BuildCondensedFrameView(page)
	local view = UI:CreateCondensedView(page)
	
	-- Content
	
	local widget
	-- TODO
	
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
