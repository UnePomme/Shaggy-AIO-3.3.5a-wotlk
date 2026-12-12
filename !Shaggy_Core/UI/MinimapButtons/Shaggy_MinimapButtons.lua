Shaggy_Module("MinimapButtons", function(...)
--[[
	Shaggy Minimap Menu (Shaggy_MinimapButtons; ChromieAIO / !Shaggy_Core) - new code by Shaggy.

	Every addon's minimap button is tucked away behind one button on the minimap edge.
	Hover it: one list of all of them. Hover a line: that addon's own tooltip. Click a line:
	the same as clicking its button (left and right click both pass through).
	Drag the Shaggy button around the minimap. Alt-click it to bring the original buttons back
	(again to tuck them away). /smm does the same.
]]

local IGNORE = {
	MiniMapTracking = true, MiniMapTrackingButton = true, MiniMapMailFrame = true, MiniMapBattlefieldFrame = true,
	MiniMapWorldMapButton = true, MinimapZoomIn = true, MinimapZoomOut = true, GameTimeFrame = true,
	MiniMapLFGFrame = true, MiniMapVoiceChatFrame = true, TimeManagerClockButton = true, MinimapToggleButton = true,
	MiniMapInstanceDifficulty = true, MinimapZoneTextButton = true, MiniMapMeetingStoneFrame = true,
	MinimapBackdrop = true, MinimapCluster = true, ShaggyMinimapButton = true, MiniMapCompassRing = true,
}

local hidden = CreateFrame("Frame") hidden:Hide()
local entries, byButton = {}, {}
local seq = 0   -- order in which entries were first listed (last tie-break of the sort)
local db

local function DB()
	ShaggyCoreDB = ShaggyCoreDB or {}
	ShaggyCoreDB.minimap = ShaggyCoreDB.minimap or { angle = 200, collect = true }
	return ShaggyCoreDB.minimap
end

local function CleanName(name)
	name = name:gsub("^LibDBIcon10_", ""):gsub("MinimapButton", ""):gsub("MiniMapButton", "")
	name = name:gsub("Minimap", ""):gsub("MiniMap", ""):gsub("Button$", ""):gsub("Icon$", ""):gsub("Frame$", "")
	name = name:gsub("[_%-]+", " "):gsub("^%s+", ""):gsub("%s+$", "")
	return name ~= "" and name or "?"
end

local function IconOf(btn)
	if btn.icon and btn.icon.GetTexture and btn.icon:GetTexture() then return btn.icon:GetTexture() end
	for _, r in ipairs({ btn:GetRegions() }) do
		if r:GetObjectType() == "Texture" then
			local t = r:GetTexture()
			if type(t) == "string" then
				local l = t:lower()
				if not l:find("border") and not l:find("highlight") and not l:find("background") and not l:find("trackingbackground") then
					return t
				end
			end
		end
	end
	return "Interface\\Icons\\INV_Misc_QuestionMark"
end

local function LooksLikeButton(f)
	local name = f:GetName()
	if not name or IGNORE[name] or byButton[f] then return false end
	if f:GetObjectType() ~= "Button" and f:GetObjectType() ~= "Frame" then return false end
	local function has(script) return f.HasScript and f:HasScript(script) and f:GetScript(script) end
	if not (has("OnClick") or has("OnMouseUp") or has("OnMouseDown")) then return false end
	-- map pins (Questie, TomTom, HereBeDragons...) also live on the minimap; buttons are the 24-40px round ones
	local l = name:lower()
	if l:find("^questieframe") or l:find("pin") or l:find("herebedragons") or l:find("tomtom.*waypoint") or l:find("arrow") then return false end
	local w, h = f:GetWidth(), f:GetHeight()
	return w >= 24 and w <= 40 and h >= 24 and h <= 40
end

-- clearer names for some addons' own buttons (key: the name squashed to lower-case letters and digits)
local RENAME = {
	questie = "Questie Tracker",
	attunebroker = "Attune",
	healbotmm = "HealBot",
}

local function Add(btn, ldbName, ldbObject, holder)
	if byButton[btn] then return end
	local name = ldbName or CleanName(btn:GetName() or "?")
	name = RENAME[(name:lower():gsub("[^%a%d]", ""))] or name
	local e = {
		button = btn,
		holder = holder,                 -- the frame that is tucked away (the button itself, or its holder)
		name = name,
		icon = (ldbObject and ldbObject.icon) or IconOf(btn),
		ldb = ldbObject,
		parent = btn:GetParent(),
		points = {},
	}
	for i = 1, btn:GetNumPoints() do e.points[i] = { btn:GetPoint(i) } end
	byButton[btn] = e
	entries[#entries + 1] = e
end

local function Tuck(e)
	if e.tucked or e.settings then return end
	e.tucked = true
	local f = e.holder or e.button
	e.oldParent = e.oldParent or f:GetParent()
	f:SetParent(hidden)
end

local function Untuck(e)
	if not e.tucked then return end
	e.tucked = nil
	local f = e.holder or e.button
	f:SetParent(e.oldParent or Minimap)
	f:Show()
end

------------------------------------------------------------------------
-- a settings entry for every module of the pack (most have no minimap button of their own)
------------------------------------------------------------------------
local G = "Interface\\Icons\\"
local SETTINGS = {
	{ ui = true, id = "MoveAnything", name = "MoveAnything", slash = { "/move", "/mam", "/moveanything" }, icon = "INV_Misc_Gear_02" },
	{ id = "ButtonFacade", name = "ButtonFacade", slash = { "/bf", "/buttonfacade" }, icon = "INV_Misc_Gem_Pearl_04" },
	{ id = "Bartender4", name = "Bartender4", slash = { "/bt", "/bartender", "/bt4" }, icon = "INV_Misc_Book_09" },
	{ id = "OmniCC", name = "OmniCC", slash = { "/omnicc", "/occ" }, icon = "Spell_Holy_BorrowedTime" },
	{ id = "Quartz", name = "Quartz", slash = { "/quartz", "/q3" }, icon = "Spell_Nature_Lightning" },
	{ id = "SimpleUnitFrames", name = "SimpleUnitFrames", slash = { "/suf", "/simpleunitframes" }, icon = "Achievement_Character_Human_Male" },
	{ id = "Bagnon", name = "Bagnon", slash = { "/bagnon", "/bgn" }, icon = "INV_Misc_Bag_08" },
	{ id = "JPack", name = "JPack", icon = "INV_Misc_Bag_10",
		help = "Sorts your bags (also /jp). Pick how to sort:",
		actions = {
			{ "Sort bags", function() SlashCmdList.JPACK("") end },
			{ "Sort ascending", function() SlashCmdList.JPACK("asc") end },
			{ "Sort descending", function() SlashCmdList.JPACK("desc") end },
			{ "Bags to bank", function() SlashCmdList.JPACK("deposit") end },
			{ "Bank to bags", function() SlashCmdList.JPACK("draw") end },
			{ "Stop", function() SlashCmdList.JPACK("stop") end },
		} },
	{ id = "xMerchant", name = "xMerchant", icon = "INV_Misc_Coin_02",
		help = "Works by itself: talk to any vendor for the bigger merchant window, with a search box and more item details." },
	{ id = "Scrap", name = "Scrap", icon = "INV_Misc_Coin_01", menu = function()
		-- its options are a small menu from two parts that only load when first used (the merchant part makes its texts)
		if Shaggy_LoadPart then Shaggy_LoadPart("!Shaggy_Loot_ScrapMerchant") Shaggy_LoadPart("!Shaggy_Loot_ScrapOptions") end
		if ScrapOptions and ScrapOptions.ToggleDropdown then ScrapOptions:ToggleDropdown("cursor") return true end
	end },
	{ id = "XLoot", name = "XLoot", slash = { "/xloot" }, icon = "INV_Misc_Bag_07",
		open = function() return XLoot and XLoot.opts and Shaggy_OpenAce2Options("XLoot", XLoot.opts, XLoot) end },
	{ id = "EasyLoot", name = "EasyLoot", slash = { "/easyloot", "/el" }, arg = "options", icon = "INV_Misc_Dice_01" },
	{ id = "AHDepositFix", name = "AH Deposit Fix", icon = "INV_Misc_Coin_03",
		help = "Works by itself at the Auction House: shows the right deposit when you post an auction." },
	{ ui = true, id = "RecipeRadar", name = "Recipe Radar", slash = { "/radar", "/reciperadar", "/rr" }, icon = "INV_Scroll_03", match = { "reciperadar" } },
	{ ui = true, id = "ProfessionCapper", name = "Profession Capper", slash = { "/pcapper" }, arg = "show", icon = "Trade_BlackSmithing" },
	{ id = "Zoom", name = "Zoom", icon = "INV_Misc_Spyglass_02",
		help = "Works by itself: lets the camera zoom out further than the game normally allows." },
	{ id = "AllStats", name = "AllStats", icon = "INV_Misc_Note_01",
		help = "Works by itself: open your character sheet (C) to see all your stats at once." },
	{ ui = true, id = "Outfitter", name = "Outfitter", slash = { "/outfitter", "/out" }, icon = "INV_Chest_Cloth_17" },
	{ id = "Postal", name = "Postal", icon = "INV_Letter_15", menu = function()
		-- Postal has no command; its settings are the menu behind the Postal button on the mailbox
		if Postal and Postal.Menu and Postal_DropDownMenu then
			Postal_DropDownMenu.initialize = Postal.Menu
			ToggleDropDownMenu(1, nil, Postal_DropDownMenu, "cursor", 0, 0)
			return true
		end
	end },
	{ ui = true, id = "SuperDuperMacro", name = "Super Duper Macro", slash = { "/sdm" }, icon = "INV_Misc_Note_04" },
	{ ui = true, id = "Talented", name = "Talented", slash = { "/talented" }, icon = "Ability_Marksmanship" },
	{ id = "Prat", name = "Prat", slash = { "/prat" }, icon = "INV_Misc_Note_06" },
	{ ui = true, id = "WIM", name = "WIM", slash = { "/wim" }, icon = "INV_Letter_06" },
	{ ui = true, id = "Translate", name = "ShaggyTranslate", slash = { "/stranslate" }, icon = "INV_Misc_Book_11",
		open = function() if ShaggyTranslate_Toggle then ShaggyTranslate_Toggle() return true end end },
	{ id = "TidyPlates", name = "Tidy Plates", slash = { "/tptp", "/tidyplates", "/tp" }, icon = "Spell_Nature_WispSplode" },
	{ id = "PlateBuffs", name = "Plate Buffs", slash = { "/pb", "/platebuffs" }, icon = "Spell_Holy_WordFortitude" },
	{ ui = true, id = "PallyPower", name = "PallyPower", slash = { "/pp", "/pallypower" }, icon = "Spell_Holy_GreaterBlessingofKings" },
	{ ui = true, id = "GroupBuffs", name = "Shaggy GroupBuffs", slash = { "/sbuff" }, icon = "Spell_Holy_PrayerOfFortitude", classOnly = true },
	{ ui = true, id = "Details", name = "Details!", slash = { "/details", "/de" }, icon = "INV_Misc_PocketWatch_01" },
	{ id = "Decursive", name = "Decursive", slash = { "/decursive", "/dcr" }, icon = "Spell_Holy_DispelMagic" },
	{ id = "GTFO", name = "GTFO", slash = { "/gtfo" }, arg = "options", icon = "Spell_Fire_Fire" },
	{ ui = true, id = "GearScoreLite", name = "GearScoreLite", slash = { "/gs", "/gearscore", "/gset" }, icon = "INV_Chest_Plate06" },
	{ ui = true, id = "AtlasLoot", name = "AtlasLoot", slash = { "/atlasloot", "/al" }, icon = "INV_Box_01" },
	{ ui = true, id = "AtlasLoot", name = "Atlas", always = true, icon = "INV_Misc_Map_01",
		open = function() if ShaggyAtlas_Toggle then ShaggyAtlas_Toggle() return true end end },
	{ ui = true, id = "TSM", name = "TradeSkillMaster", slash = { "/tsm", "/tradeskillmaster" }, icon = "INV_Misc_Coin_17", match = { "tradeskillmaster" } },
	{ ui = true, id = "Altoholic", name = "Altoholic", slash = { "/altoholic", "/alto" }, icon = "INV_Drink_13" },
	{ ui = true, id = "HealBot", name = "HealBot", slash = { "/hb", "/healbot" }, icon = "Spell_Holy_FlashHeal" },
	{ ui = true, id = "MobInfo2", name = "MobInfo2", slash = { "/mi2", "/mobinfo2", "/mobinfo" }, icon = "INV_Misc_Head_Dragon_01", match = { "mi2" } },
	{ id = "Cromulent", name = "Cromulent", icon = "INV_Misc_Map_01",
		help = "Works by itself: open the world map to see each zone's level range and its dungeons." },
	{ id = "TomTom", name = "TomTom", icon = "INV_Misc_Map02", addon = "!Shaggy_Quests", category = "TomTom" },
	{ id = "NPCScan", name = "_NPCScan", slash = { "/npcscan", "/_npcscan" }, icon = "INV_Misc_Spyglass_03" },
	{ ui = true, id = "MogIt", name = "MogIt", slash = { "/mog", "/mogit" }, icon = "INV_Chest_Cloth_21" },
	{ id = "transmogTip", name = "transmogTip", icon = "INV_Misc_Note_02",
		help = "Marks gear you have not collected yet with \"New Appearance\" in its tooltip. Sync once to load your whole collection from the server.",
		extra = function() return string.format("Appearances collected: %d", TransmogTipList and #TransmogTipList or 0) end,
		button = { "Sync with server", function(refresh) if TransmogTip_Sync then TransmogTip_Sync(refresh) end end } },
	{ ui = true, id = "CollectMe", name = "CollectMe", slash = { "/collectme", "/cm" }, icon = "Ability_Mount_RidingHorse" },
	{ ui = true, id = "Attune", name = "Attune", slash = { "/attune" }, icon = "INV_Misc_Key_14" },
	{ id = "Factionizer", name = "Factionizer", icon = "INV_Misc_Tabardpvp_01",
		open = function() if FIZ_ToggleConfigWindow then FIZ_ToggleConfigWindow() return true end end },
	{ id = "Overachiever", name = "Overachiever", slash = { "/overachiever", "/oa" }, icon = "Achievement_Quests_Completed_08" },
	{ ui = true, id = "Questie", name = "Questie Settings", slash = { "/questie" }, icon = "INV_Misc_Book_08", addon = "!Shaggy_Quests", always = true },
}

local function Squash(s) return ((s or ""):lower():gsub("[^%a%d]", "")) end   -- one value (gsub also returns a count)

-- the slash command an addon really registered, if any of ours match
local function FindSlash(list)
	if not list then return nil end
	for _, want in ipairs(list) do
		want = want:lower()
		for key in pairs(SlashCmdList) do
			for i = 1, 9 do
				local cmd = _G["SLASH_" .. key .. i]
				if not cmd then break end
				if type(cmd) == "string" and cmd:lower() == want then return key, cmd end
			end
		end
	end
end

local function ModuleOn(s)
	if s.addon then return IsAddOnLoaded(s.addon) end
	-- class helpers that sit idle for this class (no command registered) are left out
	if s.classOnly and not FindSlash(s.slash) then return false end
	return not Shaggy_ModuleIsOn or Shaggy_ModuleIsOn(s.id)
end

-- the addon's page in Interface Options (exact name first, then one that starts with it, like "Quartz 3")
local function FindPanel(s)
	local want = Squash(s.category or s.name)
	if want == "" then return end
	local best
	for _, panel in ipairs(INTERFACEOPTIONS_ADDONCATEGORIES or {}) do
		if not panel.parent then
			local pn = Squash(panel.name)
			if pn == want then return panel end
			if not best and pn:find(want, 1, true) == 1 then best = panel end
		end
	end
	return best
end

-- the first OpenToCategory of a session only opens the window, so it is called twice
local function ShowPanel(panel)
	local ok, err = pcall(InterfaceOptionsFrame_OpenToCategory, panel)
	if not ok then geterrorhandler()(err) end
	pcall(InterfaceOptionsFrame_OpenToCategory, panel)
	return true
end

local function Call(f, ...)
	local ok, r = pcall(f, ...)
	if not ok then geterrorhandler()(r) return nil end
	return r
end

------------------------------------------------------------------------
-- a small window for modules that have no settings of their own
------------------------------------------------------------------------
local info
local function ModInfo(id)
	for _, m in ipairs(Shaggy_ModuleList or {}) do if m.id == id then return m end end
end

local function ShowInfo(s)
	if not info then
		info = CreateFrame("Frame", "ShaggyModuleInfo", UIParent)
		info:SetWidth(320) info:SetHeight(180)
		info:SetPoint("CENTER")
		info:SetFrameStrata("DIALOG")
		info:SetBackdrop({
			bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background",
			edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
			tile = true, tileSize = 32, edgeSize = 32,
			insets = { left = 11, right = 12, top = 12, bottom = 11 },
		})
		info:EnableMouse(true) info:SetMovable(true)
		info:RegisterForDrag("LeftButton")
		info:SetScript("OnDragStart", info.StartMoving)
		info:SetScript("OnDragStop", info.StopMovingOrSizing)
		tinsert(UISpecialFrames, "ShaggyModuleInfo")
		info.icon = info:CreateTexture(nil, "ARTWORK")
		info.icon:SetWidth(32) info.icon:SetHeight(32)
		info.icon:SetPoint("TOPLEFT", 20, -20)
		info.title = info:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
		info.title:SetPoint("TOPLEFT", info.icon, "TOPRIGHT", 10, -2)
		info.sub = info:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
		info.sub:SetPoint("TOPLEFT", info.title, "BOTTOMLEFT", 0, -3)
		info.text = info:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
		info.text:SetPoint("TOPLEFT", info.icon, "BOTTOMLEFT", 0, -12)
		info.text:SetWidth(280) info.text:SetJustifyH("LEFT")
		info.extra = info:CreateFontString(nil, "ARTWORK", "GameFontNormal")
		info.extra:SetPoint("TOPLEFT", info.text, "BOTTOMLEFT", 0, -8)
		info.extra:SetJustifyH("LEFT")
		local close = CreateFrame("Button", nil, info, "UIPanelCloseButton")
		close:SetPoint("TOPRIGHT", -6, -6)
		info.hub = CreateFrame("Button", nil, info, "UIPanelButtonTemplate")
		info.hub:SetWidth(130) info.hub:SetHeight(22)
		info.hub:SetPoint("BOTTOMRIGHT", -18, 18)
		info.hub:SetText("Shaggy Hub")
		info.hub:SetScript("OnClick", function()
			info:Hide()
			local key = FindSlash({ "/shub" })
			if key then SlashCmdList[key]("") end
		end)
		info.btn = CreateFrame("Button", nil, info, "UIPanelButtonTemplate")
		info.btn:SetWidth(130) info.btn:SetHeight(22)
		info.btn:SetPoint("BOTTOMLEFT", 18, 18)
	end
	local m = ModInfo(s.id) or {}
	info.icon:SetTexture(G .. s.icon)
	info.title:SetText(s.name)
	info.sub:SetText((m.cat and (m.cat .. "  -  ") or "") .. (m.kb and (m.kb .. " KB") or ""))
	info.text:SetText((m.desc and (m.desc .. ".|n|n") or "") .. (s.help or "Works by itself - there is nothing to set up."))
	local function refresh() info.extra:SetText(s.extra and s.extra() or "") end
	refresh()
	if s.button then
		info.btn:SetText(s.button[1])
		info.btn:SetScript("OnClick", function() s.button[2](refresh) end)
		info.btn:Show()
	else
		info.btn:Hide()
	end
	-- a grid of buttons for addons that are driven by commands (two per row)
	info.actions = info.actions or {}
	for _, b in ipairs(info.actions) do b:Hide() end
	local rows = 0
	for i, a in ipairs(s.actions or {}) do
		local b = info.actions[i]
		if not b then
			b = CreateFrame("Button", nil, info, "UIPanelButtonTemplate")
			b:SetWidth(135) b:SetHeight(22)
			info.actions[i] = b
		end
		local col, row = (i - 1) % 2, math.floor((i - 1) / 2)
		b:ClearAllPoints()
		b:SetPoint("TOPLEFT", info.text, "BOTTOMLEFT", col * 145, -10 - row * 26)
		b:SetText(a[1])
		b:SetScript("OnClick", function() local ok, err = pcall(a[2]) if not ok then geterrorhandler()(err) end refresh() end)
		b:Show()
		rows = row + 1
	end
	if rows > 0 then
		info.extra:ClearAllPoints()
		info.extra:SetPoint("TOPLEFT", info.text, "BOTTOMLEFT", 0, -14 - rows * 26)
	else
		info.extra:ClearAllPoints()
		info.extra:SetPoint("TOPLEFT", info.text, "BOTTOMLEFT", 0, -8)
	end
	info:SetHeight(math.max(150, 110 + info.text:GetHeight() + (s.extra and 22 or 0) + rows * 26))
	info:Show()
end

------------------------------------------------------------------------
-- Ace2 addons (settings only as a chat-command list, like XLoot): their option table is turned into
-- an Ace3 one and shown in a small window (AceConfigDialog, already in the pack)
------------------------------------------------------------------------
local function Ace2Convert(node, handler)
	handler = node.handler or handler
	local pv = node.passValue
	local function call(f, ...)
		if type(f) == "string" then return handler[f](handler, ...) end
		if type(f) == "function" then return f(...) end
	end
	local function args(...) if pv ~= nil then return pv, ... end return ... end
	local function str(v) if type(v) == "function" then return v() end return v end
	local function flag(v) if type(v) == "function" then return function() return call(v) end end return v end
	local t = node.type
	if node.guiHidden or not t then return end
	local o = { name = str(node.name) or "", desc = str(node.desc), order = node.order,
		hidden = flag(node.hidden), disabled = flag(node.disabled) }
	if t == "group" then
		o.type = "group"
		o.args = {}
		for k, v in pairs(node.args or {}) do
			local c = Ace2Convert(v, handler)
			if c then o.args[k] = c end
		end
	elseif t == "header" then
		o.type = "header"
	elseif t == "toggle" then
		o.type = "toggle"
		o.get = function() return call(node.get, args()) end
		o.set = function(_, v) call(node.set, args(v)) end
	elseif t == "range" then
		o.type, o.min, o.max, o.step, o.bigStep, o.isPercent = "range", node.min or 0, node.max or 1, node.step, node.bigStep, node.isPercent
		o.get = function() return call(node.get, args()) end
		o.set = function(_, v) call(node.set, args(v)) end
	elseif t == "color" then
		o.type, o.hasAlpha = "color", node.hasAlpha
		o.get = function() return call(node.get, args()) end
		o.set = function(_, r, g, b, a) call(node.set, args(r, g, b, a)) end
	elseif t == "execute" then
		o.type = "execute"
		o.func = function() call(node.func, args()) end
	elseif t == "text" then
		if type(node.validate) == "table" then
			-- list keys are passed as their text, named keys as the key (as Ace2 does)
			o.type, o.values = "select", {}
			for k, v in pairs(node.validate) do
				if type(k) == "number" then o.values[v] = v else o.values[k] = v end
			end
		else
			o.type = "input"
		end
		o.get = function() local v = call(node.get, args()) return v ~= nil and v or "" end
		o.set = function(_, v) call(node.set, args(v)) end
	else
		return
	end
	return o
end

function Shaggy_OpenAce2Options(name, opts, handler)
	local reg = LibStub and LibStub("AceConfig-3.0", true)
	local dlg = LibStub and LibStub("AceConfigDialog-3.0", true)
	if not (reg and dlg and opts) then return false end
	local app = "Shaggy_" .. name
	local t = Ace2Convert(opts, handler)
	if not t then return false end
	t.name = name
	reg:RegisterOptionsTable(app, t)
	dlg:SetDefaultSize(app, 560, 480)
	dlg:Open(app)
	return true
end

local function OpenSettings(s)
	if s.actions then ShowInfo(s) return true end
	if s.menu and Call(s.menu) then return true end
	if s.open and Call(s.open) then return true end
	local key = FindSlash(s.slash)
	if key then
		Call(SlashCmdList[key], s.arg or "")
		-- a command that opened Interface Options with one call lands on the wrong page the first time
		if InterfaceOptionsFrame and InterfaceOptionsFrame:IsShown() then
			local panel = FindPanel(s)
			if panel then ShowPanel(panel) end
		end
		return true
	end
	local panel = FindPanel(s)
	if panel then return ShowPanel(panel) end
	ShowInfo(s)
end

local function RemoveEntry(e)
	for i = #entries, 1, -1 do
		if entries[i] == e then tremove(entries, i) end
	end
end

local function AddSettingsEntries()
	for _, s in ipairs(SETTINGS) do
		-- an addon that starts after login (TSM, AtlasLoot, Questie...) gets its own button later: then its
		-- settings entry goes, so it isn't listed twice
		if s.entry and not s.always then
			local names = { Squash(s.id), Squash(s.name) }
			for _, m in ipairs(s.match or {}) do names[#names + 1] = m end
			for _, e in ipairs(entries) do
				if not e.settings and s.entry then
					local en = Squash(e.name)
					for _, n in ipairs(names) do
						if n ~= "" and en:find(n, 1, true) then RemoveEntry(s.entry) s.entry = nil break end
					end
				end
			end
		end
		if ModuleOn(s) and not s.entry then
			-- skip it when the addon already has its own minimap button in the list
			local have
			local names = { Squash(s.id), Squash(s.name) }
			for _, m in ipairs(s.match or {}) do names[#names + 1] = m end
			for _, e in ipairs(entries) do
				if not e.settings then
					local en = Squash(e.name)
					for _, n in ipairs(names) do if n ~= "" and en:find(n, 1, true) then have = true end end
				end
			end
			if not have or s.always then
				local e = { name = s.name, icon = G .. s.icon, settings = s, ui = s.ui }
				s.entry = e
				entries[#entries + 1] = e
			end
		end
	end
end

local function Scan()
	-- LibDBIcon buttons come with a name, an icon and click/tooltip handlers
	local dbi = LibStub and LibStub("LibDBIcon-1.0", true)
	local ldb = LibStub and LibStub("LibDataBroker-1.1", true)
	if dbi and dbi.objects then
		for name, btn in pairs(dbi.objects) do
			Add(btn, name, ldb and ldb:GetDataObjectByName(name))
		end
	end
	for _, holder in ipairs({ Minimap, MinimapBackdrop, MinimapCluster }) do
		for _, child in ipairs({ holder:GetChildren() }) do
			if LooksLikeButton(child) then
				Add(child)
			elseif child:GetName() and not IGNORE[child:GetName()] then
				-- a holder frame with the real button inside (Recipe Radar, HealBot and other older addons)
				for _, inner in ipairs({ child:GetChildren() }) do
					if LooksLikeButton(inner) then Add(inner, nil, nil, child) break end
				end
			end
		end
	end
	AddSettingsEntries()
	-- addons with a real window or menu first (white), then those that only have our info window (grey)
	-- same order every time: each entry gets one sort key (grey last, then name, then kind, then when it was
	-- first listed). The old compare could leave the grey ones half-sorted and moving between openings.
	for _, e in ipairs(entries) do
		local st = e.settings
		if st then
			local ok, grey = pcall(function()
				return (st.actions or (not st.menu and not st.open and not FindSlash(st.slash) and not FindPanel(st))) and true or false
			end)
			e.infoOnly = ok and grey or false
		else
			e.infoOnly = false
		end
		seq = seq + (e.seq and 0 or 1)
		e.seq = e.seq or seq
		e.sortKey = (e.infoOnly and "1" or "0") .. "\001" .. tostring(e.name):lower() .. "\001" .. (st and "1" or "0")
			.. "\001" .. ("%06d"):format(e.seq)
	end
	table.sort(entries, function(a, b) return a.sortKey < b.sortKey end)
	for _, e in ipairs(entries) do
		if db.collect then Tuck(e) else Untuck(e) end
	end
end

------------------------------------------------------------------------
-- the Shaggy button on the minimap edge
------------------------------------------------------------------------
local main = CreateFrame("Button", "ShaggyMinimapButton", Minimap)
main:SetWidth(31) main:SetHeight(31)
main:SetFrameStrata("MEDIUM")
main:SetFrameLevel(8)
main:RegisterForClicks("AnyUp")
main:RegisterForDrag("LeftButton")
main:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")
local icon = main:CreateTexture(nil, "BACKGROUND")
icon:SetTexture("Interface\\Icons\\INV_Misc_Gear_01")
icon:SetWidth(20) icon:SetHeight(20)
icon:SetPoint("TOPLEFT", 7, -5)
icon:SetTexCoord(.08, .92, .08, .92)
local border = main:CreateTexture(nil, "OVERLAY")
border:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
border:SetWidth(53) border:SetHeight(53)
border:SetPoint("TOPLEFT")

local function Place()
	local a = math.rad(db.angle or 200)
	local r = (Minimap:GetWidth() / 2) + 5
	main:ClearAllPoints()
	main:SetPoint("CENTER", Minimap, "CENTER", math.cos(a) * r, math.sin(a) * r)
end

main:SetScript("OnDragStart", function(self)
	self:SetScript("OnUpdate", function()
		local mx, my = Minimap:GetCenter()
		local px, py = GetCursorPosition()
		local s = Minimap:GetEffectiveScale()
		db.angle = math.deg(math.atan2(py / s - my, px / s - mx))
		Place()
	end)
end)
main:SetScript("OnDragStop", function(self) self:SetScript("OnUpdate", nil) end)

------------------------------------------------------------------------
-- the list
------------------------------------------------------------------------
local ROW = 20
local list = CreateFrame("Frame", "ShaggyMinimapList", UIParent)
list:SetFrameStrata("TOOLTIP")
list:SetBackdrop({
	bgFile = "Interface\\Tooltips\\UI-Tooltip-Background",
	edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
	tile = true, tileSize = 16, edgeSize = 16,
	insets = { left = 4, right = 4, top = 4, bottom = 4 },
})
list:SetBackdropColor(0, 0, 0, .9)
list:SetBackdropBorderColor(.6, .6, .6)
list:EnableMouse(true)
list:Hide()
local title = list:CreateFontString(nil, "ARTWORK", "GameFontNormal")
title:SetPoint("TOPLEFT", 10, -8)
title:SetText("Shaggy Minimap Menu")
local hint = list:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
hint:SetText("Alt-click the gear to put the buttons back on the minimap.  /smm check")
local rows = {}

------------------------------------------------------------------------
-- About: what every addon in the pack is for (last line of the list)
------------------------------------------------------------------------
local about
local EXTRA_ABOUT = {
	{ name = "Questie", addon = "!Shaggy_Quests", desc = "Quests, objectives and quest givers on your map and minimap (!Shaggy_Quests)" },
	{ name = "TomTom", addon = "!Shaggy_Quests", desc = "Waypoint arrow and coordinates (!Shaggy_Quests)" },
	{ name = "Swatter", addon = "!Swatter", desc = "Catches Lua errors and shows them in a window instead of a popup (!Swatter)" },
}

local function ShowAbout()
	if not about then
		about = CreateFrame("Frame", "ShaggyAboutFrame", UIParent)
		about:SetWidth(460) about:SetHeight(440)
		about:SetPoint("CENTER")
		about:SetFrameStrata("DIALOG")
		about:SetBackdrop({
			bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background",
			edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
			tile = true, tileSize = 32, edgeSize = 32,
			insets = { left = 11, right = 12, top = 12, bottom = 11 },
		})
		about:EnableMouse(true) about:SetMovable(true)
		about:RegisterForDrag("LeftButton")
		about:SetScript("OnDragStart", about.StartMoving)
		about:SetScript("OnDragStop", about.StopMovingOrSizing)
		tinsert(UISpecialFrames, "ShaggyAboutFrame")
		local t = about:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
		t:SetPoint("TOP", 0, -18)
		t:SetText("Shaggy AIO - what each addon is for")
		local close = CreateFrame("Button", nil, about, "UIPanelCloseButton")
		close:SetPoint("TOPRIGHT", -6, -6)
		local sf = CreateFrame("ScrollFrame", "ShaggyAboutScroll", about, "UIPanelScrollFrameTemplate")
		sf:SetPoint("TOPLEFT", 20, -46)
		sf:SetPoint("BOTTOMRIGHT", -40, 66)
		local child = CreateFrame("Frame", nil, sf)
		child:SetWidth(390) child:SetHeight(10)
		sf:SetScrollChild(child)
		about.text = child:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
		about.text:SetPoint("TOPLEFT")
		about.text:SetWidth(390)
		about.text:SetJustifyH("LEFT")
		about.child = child
		local foot = about:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
		foot:SetPoint("BOTTOMLEFT", 22, 46)
		foot:SetText("Grey = switched off. Turn modules on or off in the Shaggy Hub (/shub).")
		-- where to report problems (WoW can't open links: a box to copy it from)
		local rep = about:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
		rep:SetPoint("BOTTOMLEFT", 22, 22)
		rep:SetText("Report issues:")
		local url = Shaggy_GitHubURL or "https://github.com/UnePomme"
		local eb = CreateFrame("EditBox", nil, about, "InputBoxTemplate")
		eb:SetWidth(190) eb:SetHeight(20)
		eb:SetPoint("LEFT", rep, "RIGHT", 10, 0)
		eb:SetAutoFocus(false)
		eb:SetFontObject("GameFontHighlightSmall")
		eb:SetText(url)
		eb:SetCursorPosition(0)
		eb:SetScript("OnTextChanged", function(self) if self:GetText() ~= url then self:SetText(url) self:HighlightText() end end)
		eb:SetScript("OnEditFocusGained", function(self) self:HighlightText() end)
		eb:SetScript("OnEditFocusLost", function(self) self:HighlightText(0, 0) end)
		eb:SetScript("OnEnterPressed", function(self) self:ClearFocus() end)
		eb:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
		eb:SetScript("OnEnter", function(self)
			GameTooltip:SetOwner(self, "ANCHOR_TOP")
			GameTooltip:AddLine("Click, then Ctrl+C to copy")
			GameTooltip:Show()
		end)
		eb:SetScript("OnLeave", function() GameTooltip:Hide() end)
		local hub = CreateFrame("Button", nil, about, "UIPanelButtonTemplate")
		hub:SetWidth(110) hub:SetHeight(22)
		hub:SetPoint("BOTTOMRIGHT", -18, 16)
		hub:SetText("Shaggy Hub")
		hub:SetScript("OnClick", function()
			about:Hide()
			local key = FindSlash({ "/shub" })
			if key then SlashCmdList[key]("") end
		end)
	end
	local list = {}
	for _, m in ipairs(Shaggy_ModuleList or {}) do
		list[#list + 1] = { name = m.name, desc = m.desc, cat = m.cat, kb = m.kb, on = not Shaggy_ModuleIsOn or Shaggy_ModuleIsOn(m.id) }
	end
	for _, x in ipairs(EXTRA_ABOUT) do
		local _, _, _, enabled = GetAddOnInfo(x.addon)
		if enabled ~= nil or IsAddOnLoaded(x.addon) then
			list[#list + 1] = { name = x.name, desc = x.desc, cat = "Separate addon", on = IsAddOnLoaded(x.addon) and true or false }
		end
	end
	table.sort(list, function(a, b) return a.name:lower() < b.name:lower() end)
	local out = {}
	for _, m in ipairs(list) do
		local head = m.on and ("|cffffd100" .. m.name .. "|r") or ("|cff808080" .. m.name .. "|r")
		local info = (m.cat or "") .. (m.kb and ("  -  " .. m.kb .. " KB") or "")
		local body = m.on and (m.desc or "") or ("|cff808080" .. (m.desc or "") .. "|r")
		out[#out + 1] = head .. "  |cff999999" .. info .. "|r|n" .. body
	end
	about.text:SetText(table.concat(out, "|n|n"))
	about.child:SetHeight(about.text:GetHeight() + 10)
	ShaggyAboutScroll:SetVerticalScroll(0)
	about:Show()
end
local ABOUT_ENTRY = { name = "About Shaggy AIO", icon = "Interface\\Icons\\INV_Misc_Book_11", about = true }

local function ShowAddonTooltip(row, e)
	GameTooltip:SetOwner(row, "ANCHOR_NONE")
	GameTooltip:SetPoint("TOPRIGHT", list, "TOPLEFT", -2, 0)
	if e.about then
		GameTooltip:AddLine(e.name)
		GameTooltip:AddLine("Click: a list of every addon in the pack and what it is for", 1, 1, 1, true)
		GameTooltip:Show()
		return
	end
	if e.settings then
		GameTooltip:AddLine(e.name)
		local _, cmd = FindSlash(e.settings.slash)
		local m = ModInfo(e.settings.id)
		if m and m.desc then GameTooltip:AddLine(m.desc, .8, .8, .8, true) end
		if e.settings.actions then GameTooltip:AddLine("Click: open its window", 1, 1, 1)
		elseif e.settings.menu then GameTooltip:AddLine("Click: open its settings menu", 1, 1, 1)
		elseif e.settings.open or cmd or FindPanel(e.settings) then GameTooltip:AddLine("Click: open its settings", 1, 1, 1)
		else GameTooltip:AddLine("Click: about this module (works on its own)", 1, 1, 1) end
		GameTooltip:Show()
		return
	end
	local o = e.ldb
	if o and o.OnTooltipShow then
		o.OnTooltipShow(GameTooltip)
		GameTooltip:Show()
	elseif o and o.OnEnter then
		o.OnEnter(row)
	elseif e.button:GetScript("OnEnter") then
		-- the addon's own OnEnter usually anchors GameTooltip to its button; re-anchor afterwards
		local ok = pcall(e.button:GetScript("OnEnter"), e.button)
		if ok and GameTooltip:IsShown() then
			GameTooltip:ClearAllPoints()
			GameTooltip:SetPoint("TOPRIGHT", list, "TOPLEFT", -2, 0)
		end
	else
		GameTooltip:AddLine(e.name)
		GameTooltip:Show()
	end
end

local function HideAddonTooltip(e)
	if e and (e.settings or e.about) then GameTooltip:Hide() return end
	local o = e and e.ldb
	if o and o.OnLeave then pcall(o.OnLeave, list) end
	if e and not o and e.button:GetScript("OnLeave") then pcall(e.button:GetScript("OnLeave"), e.button) end
	GameTooltip:Hide()
end

local function ClickEntry(row, e, mouse)
	HideAddonTooltip(e)
	list:Hide()
	if e.about then ShowAbout() return end
	if e.settings then OpenSettings(e.settings) return end
	local o = e.ldb
	if o and o.OnClick then
		o.OnClick(row, mouse)
	elseif e.button:HasScript("OnClick") and e.button:GetScript("OnClick") then
		e.button:GetScript("OnClick")(e.button, mouse)
	else
		local down = e.button:HasScript("OnMouseDown") and e.button:GetScript("OnMouseDown")
		local up = e.button:HasScript("OnMouseUp") and e.button:GetScript("OnMouseUp")
		if down then pcall(down, e.button, mouse) end
		if up then up(e.button, mouse) end
	end
end

local function Row(i)
	local r = rows[i]
	if r then return r end
	r = CreateFrame("Button", nil, list)
	r:SetHeight(ROW)
	r:RegisterForClicks("AnyUp")
	r:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight", "ADD")
	r.icon = r:CreateTexture(nil, "ARTWORK")
	r.icon:SetWidth(16) r.icon:SetHeight(16)
	r.icon:SetPoint("LEFT", 4, 0)
	r.text = r:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
	r.text:SetPoint("LEFT", r.icon, "RIGHT", 6, 0)
	r:SetScript("OnEnter", function(self) if self.entry then ShowAddonTooltip(self, self.entry) end end)
	r:SetScript("OnLeave", function(self) if self.entry then HideAddonTooltip(self.entry) end end)
	r:SetScript("OnClick", function(self, mouse) if self.entry then ClickEntry(self, self.entry, mouse) end end)
	rows[i] = r
	return r
end

local function Fill()
	Scan()
	-- alphabetical, with the info-window-only addons after the rest (Scan sorts the entries)
	local lines = {}
	for _, e in ipairs(entries) do lines[#lines + 1] = e end
	lines[#lines + 1] = ABOUT_ENTRY   -- always last
	-- columns of up to 18 lines so a long list still fits on screen
	local n = #lines
	local cols = math.max(1, math.ceil(n / 18))
	local perCol = math.max(1, math.ceil(n / cols))
	local colW = 150
	for i, e in ipairs(lines) do
		local r = Row(i)
		if e.header then
			r.entry = nil
			r.icon:SetTexture(nil)
			r.text:SetText("|cffffd100" .. e.header .. "|r")
			r:EnableMouse(false)
		else
			r.entry = e
			r.icon:SetTexture(e.icon)
			r.text:SetText(e.name)
			if e.infoOnly then r.text:SetTextColor(.6, .6, .6) else r.text:SetTextColor(1, 1, 1) end
			r:EnableMouse(true)
		end
		colW = math.max(colW, r.text:GetStringWidth() + 34)
	end
	for i = 1, n do
		local r = rows[i]
		local c = math.floor((i - 1) / perCol)
		local y = (i - 1) % perCol
		r:ClearAllPoints()
		r:SetWidth(colW)
		r:SetPoint("TOPLEFT", 6 + c * colW, -26 - y * ROW)
		r:Show()
	end
	for i = n + 1, #rows do rows[i]:Hide() end
	hint:ClearAllPoints()
	hint:SetPoint("TOPLEFT", 10, -30 - perCol * ROW)
	list:SetWidth(math.max(cols * colW + 12, hint:GetStringWidth() + 20))
	list:SetHeight(46 + perCol * ROW)
end

local function Open()
	Fill()
	list:ClearAllPoints()
	local x = main:GetCenter()
	if x and x > UIParent:GetWidth() / 2 then
		list:SetPoint("TOPRIGHT", main, "BOTTOMLEFT", 8, 8)
	else
		list:SetPoint("TOPLEFT", main, "BOTTOMRIGHT", -8, 8)
	end
	list:Show()
end

-- close once the mouse has left both the button and the list for a moment
local away = 0
list:SetScript("OnUpdate", function(self, elapsed)
	if MouseIsOver(self) or MouseIsOver(main) then away = 0 return end
	away = away + elapsed
	if away > .4 then self:Hide() GameTooltip:Hide() end
end)
list:SetScript("OnShow", function() away = 0 end)

main:SetScript("OnEnter", Open)
main:SetScript("OnClick", function(self, mouse)
	if IsAltKeyDown() then
		db.collect = not db.collect
		Scan()
		DEFAULT_CHAT_FRAME:AddMessage("|cff33ff99Shaggy|r: minimap buttons " .. (db.collect and "tucked away." or "back on the minimap."))
	elseif list:IsShown() then
		list:Hide()
	else
		Open()
	end
end)

------------------------------------------------------------------------
-- start: buttons appear at different times, so look again a few times
------------------------------------------------------------------------
local ev = CreateFrame("Frame")
ev:RegisterEvent("PLAYER_LOGIN")
ev:SetScript("OnEvent", function()
	db = DB()
	Place()
	Scan()
	local t, n = 0, 0
	ev:SetScript("OnUpdate", function(self, elapsed)
		t = t + elapsed
		if t > 3 then
			t = 0 n = n + 1
			Scan()
			if n >= 4 then self:SetScript("OnUpdate", nil) end
		end
	end)
end)

SLASH_SHAGGYMINIMAP1 = "/smm"
SlashCmdList["SHAGGYMINIMAP"] = function(msg)
	-- /smm perf and /smm perf detail: the Hub's login-time reports
	local m = (msg or ""):lower():gsub("^%s+", "")
	if m:match("^perf") and SlashCmdList["SHAGGYHUB"] then SlashCmdList["SHAGGYHUB"](m) return end
	db = db or DB()
	if (msg or ""):lower():match("^%s*check") then
		-- every module that is on should be reachable from the list: its own button, or a settings line
		Scan()
		local bad = 0
		for _, s in ipairs(SETTINGS) do
			if ModuleOn(s) then
				local how
				if s.entry then
					local _, cmd = FindSlash(s.slash)
					local panel = FindPanel(s)
					how = s.menu and "settings menu" or s.open and "settings window" or (cmd and ("settings " .. cmd))
						or (panel and "Interface Options page") or (s.slash and "|cffff5555no command found|r") or "info window (works on its own)"
					if s.slash and not cmd and not s.menu and not s.open and not panel then bad = bad + 1 end
				else
					how = "own minimap button"
				end
				DEFAULT_CHAT_FRAME:AddMessage("|cff33ff99Shaggy|r: " .. s.name .. " - " .. how)
			end
		end
		DEFAULT_CHAT_FRAME:AddMessage("|cff33ff99Shaggy|r: check done, " .. bad .. " module(s) without a working settings command.")
		return
	end
	db.collect = not db.collect
	Scan()
	DEFAULT_CHAT_FRAME:AddMessage("|cff33ff99Shaggy|r: minimap buttons " .. (db.collect and "tucked away." or "back on the minimap."))
end

end, ...)
