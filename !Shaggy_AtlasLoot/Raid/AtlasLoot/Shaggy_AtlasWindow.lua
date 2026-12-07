Shaggy_Module("AtlasLoot", function(...)
--[[
	ChromieAIO: the Atlas window - new code by Shaggy, laid out like the Atlas browser.
	Pick a category and a map; the map is on the left, its details and legend on the right.
	Click a boss in the legend to see its AtlasLoot loot table right on the map (click again to close).
	Maps and legend data: Atlas 1.17.0 by Dan Gilbert (GPL v2). Which legend line belongs to which loot
	table comes from AtlasLoot's own Atlas lists (AtlasLootBossButtons and friends).
	Open it with /atlas, from the Shaggy Minimap Menu, or with the "Atlas window" button on the world map.
]]

local W, H = 920, 602
local MAP = 512
local COL_X = 12 + MAP + 4 + 8
local COL_W = W - COL_X - 12
local LINE_H = 15
local IMAGES = [[Interface\AddOns\!Shaggy_Core\Raid\AtlasLoot\Atlas\Images\]]

local CATS = {
	{ name = "Eastern Kingdoms Instances", cont = 2 },
	{ name = "Kalimdor Instances", cont = 1 },
	{ name = "Outland Instances", cont = 3 },
	{ name = "Northrend Instances", cont = 4 },
	{ name = "Dungeon Entrances", ent = true },
}

local frame, lists
local cur = { cat = 1, map = 1 }
local legendLines, shownRows = {}, {}

local function DB()
	local p = AtlasLoot and AtlasLoot.db and AtlasLoot.db.profile
	return p or {}
end

-- ChromieAIO: legend colours - white for a line with a loot table, Atlas blue for lettered places, grey for the rest
local function LegendColour(raw, hasLoot)
	local t = (raw or ""):gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")
	if hasLoot then return "|cffffffff" .. t .. "|r" end
	if t:match("^%s*%u%)") then return "|cff6666ff" .. t .. "|r" end
	return "|cff999999" .. t .. "|r"
end

local function Data(key) return ShaggyAtlas_Maps and ShaggyAtlas_Maps[key] end

local function Plain(t)
	t = (t or ""):gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")
	return t
end

------------------------------------------------------------------------
-- the map lists for each category
------------------------------------------------------------------------
local function BuildLists()
	if lists then return end
	lists = {}
	for i in ipairs(CATS) do lists[i] = {} end
	local A, seen = Shaggy_AtlasInfo, {}
	if not A then return end
	for _, g in ipairs(A.groups) do
		for _, e in ipairs(A.info[g.key] or {}) do
			if e.atlas then
				local cont = e.cont or 4
				for _, key in ipairs(e.atlas) do
					if not seen[key] and Data(key) then
						seen[key] = true
						local d = Data(key)
						local row = { key = key, e = e, label = d.ZoneName and d.ZoneName[1] or key }
						for ci, c in ipairs(CATS) do
							if (c.ent and key:find("Ent$")) or (not c.ent and not key:find("Ent$") and c.cont == cont) then
								table.insert(lists[ci], row)
							end
						end
					end
				end
			end
		end
	end
	for _, l in ipairs(lists) do table.sort(l, function(a, b) return a.label < b.label end) end
end

local function FindMap(key)
	BuildLists()
	for ci, l in ipairs(lists) do
		for mi, row in ipairs(l) do
			if row.key == key then return ci, mi end
		end
	end
end

------------------------------------------------------------------------
-- the legend: Atlas's lines, plus the extra lines AtlasLoot adds (trash mobs etc.), each with its loot table
------------------------------------------------------------------------
local function LootFor(key, i)
	for _, t in ipairs({ AtlasLootBossButtons, AtlasLootWBBossButtons, AtlasLootBattlegrounds }) do
		local id = t and t[key] and t[key][i]
		if id and id ~= "" then return id end
	end
end

local function BuildRows(key)
	local d, rows = Data(key) or {}, {}
	for _, r in ipairs(d) do rows[#rows + 1] = r[1] or "" end
	-- the same way AtlasLoot appends its lines to Atlas, so the line numbers match its lists
	local extra = AtlasLoot_ExtraText and AtlasLoot_ExtraText[key]
	if extra and #rows > 0 then
		local n = #rows
		for i = 1, #extra + 1 do rows[n + i] = "" end
		for _, v in ipairs(extra) do n = n + 1 rows[n] = v end
		rows[n + 2] = ""
	end
	return rows
end

local function HideLoot()
	if AtlasLootItemsFrame and frame and AtlasLootItemsFrame:GetParent() == frame.map then
		AtlasLootItemsFrame:Hide()
		AtlasLootItemsFrame.externalBoss = nil
	end
	frame.selected = nil
end

local function ShowLoot(line)
	if not AtlasLoot_ShowBossLoot or not line.lootID then return end
	if frame.selected == line.index and AtlasLootItemsFrame:IsShown() then
		HideLoot()
	else
		local boss = Plain(line.raw):gsub("^%s*[%wX']*%)%s*", ""):gsub("^%s+", "")
		AtlasLoot_ShowBossLoot(line.lootID, boss, { "TOPLEFT", frame.map, "TOPLEFT", 0, 0 })
		if Shaggy_AtlasInfo and Shaggy_AtlasInfo.RaiseLoot then Shaggy_AtlasInfo.RaiseLoot(frame.map) end
		AtlasLootItemsFrame.externalBoss = nil -- so clicking another boss swaps tables instead of closing
		frame.selected = line.index
	end
	frame:UpdateLegend()
end

local function LegendLine(i)
	if legendLines[i] then return legendLines[i] end
	local b = CreateFrame("Button", nil, frame.legend.child)
	b:SetHeight(LINE_H)
	b:SetPoint("TOPLEFT", 4, -(i - 1) * LINE_H)
	b:SetPoint("RIGHT", frame.legend.child, "RIGHT", 0, 0)
	b.text = b:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
	b.text:SetPoint("LEFT", 2, 0)
	b.text:SetPoint("RIGHT", -2, 0)
	b.text:SetJustifyH("LEFT")
	b.sel = b:CreateTexture(nil, "BACKGROUND")
	b.sel:SetAllPoints()
	b.sel:SetTexture([[Interface\QuestFrame\UI-QuestTitleHighlight]])
	b.sel:SetBlendMode("ADD")
	b.sel:SetVertexColor(1, .8, .2, .6)
	b:SetHighlightTexture([[Interface\QuestFrame\UI-QuestTitleHighlight]], "ADD")
	b:SetScript("OnClick", ShowLoot)
	b:SetScript("OnEnter", function(self)
		if not self.lootID then return end
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
		GameTooltip:AddLine((Plain(self.raw):gsub("^%s+", "")))
		GameTooltip:AddLine("Click to see its loot on the map (again to close)", 1, 1, 1)
		GameTooltip:Show()
	end)
	b:SetScript("OnLeave", function() GameTooltip:Hide() end)
	legendLines[i] = b
	return b
end

------------------------------------------------------------------------
-- the window
------------------------------------------------------------------------
local function Inset(parent)
	local f = CreateFrame("Frame", nil, parent)
	f:SetBackdrop({
		bgFile = [[Interface\Tooltips\UI-Tooltip-Background]],
		edgeFile = [[Interface\Tooltips\UI-Tooltip-Border]],
		tile = true, tileSize = 16, edgeSize = 14,
		insets = { left = 3, right = 3, top = 3, bottom = 3 },
	})
	f:SetBackdropColor(0, 0, 0, .75)
	f:SetBackdropBorderColor(.45, .45, .45, 1)
	return f
end

local function Dropdown(name, parent, label, x, init)
	local t = parent:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
	t:SetPoint("TOPLEFT", x + 20, -30)
	t:SetText(label)
	local dd = CreateFrame("Frame", name, parent, "UIDropDownMenuTemplate")
	dd:SetPoint("TOPLEFT", x, -42)
	UIDropDownMenu_SetWidth(dd, 190)
	UIDropDownMenu_Initialize(dd, init)
	return dd
end

local function Create()
	BuildLists()
	local f = CreateFrame("Frame", "ShaggyAtlasFrame", UIParent)
	frame = f
	f:SetWidth(W) f:SetHeight(H)
	f:SetPoint("CENTER")
	f:SetFrameStrata("HIGH")
	f:SetToplevel(true)
	f:SetClampedToScreen(true)
	f:SetMovable(true)
	f:EnableMouse(true)
	f:RegisterForDrag("LeftButton")
	f:SetScript("OnDragStart", function(self) if not DB().ShaggyAtlasLocked then self:StartMoving() end end)
	f:SetScript("OnDragStop", function(self) self:StopMovingOrSizing() end)
	f:SetBackdrop({
		bgFile = [[Interface\DialogFrame\UI-DialogBox-Background-Dark]],
		edgeFile = [[Interface\Tooltips\UI-Tooltip-Border]],
		tile = true, tileSize = 32, edgeSize = 16,
		insets = { left = 4, right = 4, top = 4, bottom = 4 },
	})
	f:SetBackdropColor(.12, .12, .12, 1)
	f:SetBackdropBorderColor(.7, .7, .7, 1)
	tinsert(UISpecialFrames, "ShaggyAtlasFrame")
	f:Hide()

	-- title bar
	local bar = f:CreateTexture(nil, "BORDER")
	bar:SetTexture(0, 0, 0, .7)
	bar:SetPoint("TOPLEFT", 5, -5) bar:SetPoint("TOPRIGHT", -5, -5)
	bar:SetHeight(20)
	local barLine = f:CreateTexture(nil, "BORDER")
	barLine:SetTexture(.5, .5, .5, .8)
	barLine:SetPoint("TOPLEFT", bar, "BOTTOMLEFT") barLine:SetPoint("TOPRIGHT", bar, "BOTTOMRIGHT")
	barLine:SetHeight(1)
	local title = f:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
	title:SetPoint("TOP", 0, -9)
	title:SetText("Atlas")

	-- portrait
	local portrait = f:CreateTexture(nil, "ARTWORK")
	portrait:SetWidth(58) portrait:SetHeight(58)
	portrait:SetPoint("TOPLEFT", -8, 8)
	SetPortraitToTexture(portrait, [[Interface\Icons\INV_Misc_Map_01]])
	local ringHolder = CreateFrame("Frame", nil, f)
	ringHolder:SetAllPoints(f)
	ringHolder:SetFrameLevel(f:GetFrameLevel() + 5)
	local ring = ringHolder:CreateTexture(nil, "OVERLAY")
	ring:SetTexture([[Interface\Minimap\MiniMap-TrackingBorder]])
	ring:SetWidth(148) ring:SetHeight(148)
	ring:SetPoint("TOPLEFT", portrait, "TOPLEFT", -19, 14)

	-- close and lock
	local close = CreateFrame("Button", nil, f, "UIPanelCloseButton")
	close:SetPoint("TOPRIGHT", 2, 2)
	local lock = CreateFrame("Button", nil, f)
	lock:SetWidth(24) lock:SetHeight(24)
	lock:SetPoint("RIGHT", close, "LEFT", 2, 0)
	local function LockArt()
		local l = DB().ShaggyAtlasLocked
		lock:SetNormalTexture(IMAGES .. (l and "LockButton-Locked-Up" or "LockButton-Unlocked-Up"))
		lock:SetPushedTexture(IMAGES .. (l and "LockButton-Locked-Down" or "LockButton-Unlocked-Down"))
	end
	lock:SetHighlightTexture([[Interface\Buttons\UI-Panel-MinimizeButton-Highlight]], "ADD")
	lock:SetScript("OnClick", function() local p = DB() p.ShaggyAtlasLocked = not p.ShaggyAtlasLocked LockArt() end)
	lock:SetScript("OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
		GameTooltip:AddLine(DB().ShaggyAtlasLocked and "Unlock the window (lets you drag it)" or "Lock the window in place")
		GameTooltip:Show()
	end)
	lock:SetScript("OnLeave", function() GameTooltip:Hide() end)
	LockArt()

	-- category and map
	f.catDrop = Dropdown("ShaggyAtlasCategoryDropDown", f, "Select Category", 60, function()
		local info = UIDropDownMenu_CreateInfo()
		for i, c in ipairs(CATS) do
			info.text, info.checked, info.arg1 = c.name, i == cur.cat, i
			info.func = function(_, ci) f:Select(ci, 1) end
			UIDropDownMenu_AddButton(info)
		end
	end)
	f.mapDrop = Dropdown("ShaggyAtlasMapDropDown", f, "Select Map", 300, function()
		local info = UIDropDownMenu_CreateInfo()
		for i, row in ipairs(lists[cur.cat] or {}) do
			info.text, info.checked, info.arg1 = row.label, i == cur.map, i
			info.func = function(_, mi) f:Select(cur.cat, mi) end
			UIDropDownMenu_AddButton(info)
		end
	end)

	-- the map
	local mapBox = Inset(f)
	mapBox:SetPoint("TOPLEFT", 12, -74)
	mapBox:SetWidth(MAP + 4) mapBox:SetHeight(MAP + 4)
	f.map = CreateFrame("Frame", "ShaggyAtlasMapHolder", mapBox)
	f.map:SetPoint("TOPLEFT", 2, -2)
	f.map:SetWidth(MAP) f.map:SetHeight(MAP)
	f.mapTex = f.map:CreateTexture(nil, "ARTWORK")
	f.mapTex:SetAllPoints()
	f.missing = f.map:CreateFontString(nil, "OVERLAY", "GameFontDisable")
	f.missing:SetPoint("CENTER")
	f.missing:SetText("This map is missing.")
	local c1 = f.map:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
	c1:SetPoint("BOTTOMLEFT", 6, 30)
	c1:SetTextColor(.6, .6, .6)
	c1:SetText("Atlas")
	local c2 = f.map:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
	c2:SetPoint("TOPLEFT", c1, "BOTTOMLEFT", 0, -2)
	c2:SetJustifyH("LEFT")
	c2:SetText("Maps: Atlas 1.17 (Dan Gilbert)\nLoot: AtlasLoot")

	-- details
	local head = Inset(f)
	head:SetPoint("TOPLEFT", COL_X, -74)
	head:SetWidth(COL_W) head:SetHeight(98)
	f.zone = head:CreateFontString(nil, "ARTWORK", "GameFontHighlightLarge")
	f.zone:SetPoint("TOPLEFT", 10, -10)
	f.zone:SetPoint("RIGHT", -8, 0)
	f.zone:SetJustifyH("LEFT")
	f.info = head:CreateFontString(nil, "ARTWORK", "GameFontNormal")
	f.info:SetPoint("TOPLEFT", f.zone, "BOTTOMLEFT", 0, -4)
	f.info:SetPoint("RIGHT", -8, 0)
	f.info:SetJustifyH("LEFT")
	f.info:SetSpacing(1)

	-- legend
	local legBox = Inset(f)
	legBox:SetPoint("TOPLEFT", COL_X, -176)
	legBox:SetPoint("BOTTOMRIGHT", -12, 44)
	local sf = CreateFrame("ScrollFrame", "ShaggyAtlasLegendScroll", legBox, "UIPanelScrollFrameTemplate")
	sf:SetPoint("TOPLEFT", 6, -8)
	sf:SetPoint("BOTTOMRIGHT", -28, 8)
	sf.child = CreateFrame("Frame", nil, sf)
	sf.child:SetWidth(COL_W - 40) sf.child:SetHeight(1)
	sf:SetScrollChild(sf.child)
	f.legend = sf

	-- search
	local eb = CreateFrame("EditBox", "ShaggyAtlasSearchBox", f, "InputBoxTemplate")
	eb:SetAutoFocus(false)
	eb:SetWidth(150) eb:SetHeight(20)
	local clear = CreateFrame("Button", nil, f, "UIPanelButtonTemplate")
	clear:SetWidth(64) clear:SetHeight(24)
	clear:SetPoint("BOTTOMRIGHT", -12, 12)
	clear:SetText("Clear")
	local search = CreateFrame("Button", nil, f, "UIPanelButtonTemplate")
	search:SetWidth(72) search:SetHeight(24)
	search:SetPoint("RIGHT", clear, "LEFT", -4, 0)
	search:SetText("Search")
	eb:SetPoint("RIGHT", search, "LEFT", -10, 0)
	-- filters the legend; if no line matches, AtlasLoot's loot is searched and shown on the map
	local function DoSearch()
		f.query = eb:GetText():lower()
		eb:ClearFocus()
		if f:UpdateLegend() == 0 and f.query ~= "" and Shaggy_AtlasInfo and Shaggy_AtlasInfo.LootSearch then
			Shaggy_AtlasInfo.LootSearch(eb:GetText(), f.map)
		end
	end
	search:SetScript("OnClick", DoSearch)
	eb:SetScript("OnEnterPressed", DoSearch)
	eb:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
	clear:SetScript("OnClick", function() eb:SetText("") f.query = nil f:UpdateLegend() eb:ClearFocus() end)
	f.searchBox = eb

	function f:UpdateLegend()
		for _, l in ipairs(legendLines) do l:Hide() end
		local q = self.query ~= "" and self.query or nil
		local n = 0
		for i, raw in ipairs(self.rows or {}) do
			if not q or Plain(raw):lower():find(q, 1, true) then
				n = n + 1
				local l = LegendLine(n)
				l.index, l.raw = i, raw
				l.lootID = self.key and LootFor(self.key, i)
				if l.lootID and AtlasLoot_IsLootTableAvailable and not AtlasLoot_IsLootTableAvailable(l.lootID) then l.lootID = nil end
				-- bosses with loot read white, the rest keep Atlas's colours
				l.text:SetText(LegendColour(raw, l.lootID))
				local open = AtlasLootItemsFrame and AtlasLootItemsFrame:IsShown() and AtlasLootItemsFrame:GetParent() == self.map
				if open and self.selected == i then l.sel:Show() else l.sel:Hide() end
				l:GetHighlightTexture():SetAlpha(l.lootID and 1 or 0)
				l:Show()
			end
		end
		self.legend.child:SetHeight(math.max(1, n * LINE_H))
		self.legend:UpdateScrollChildRect()
		return n
	end

	function f:ShowMap(key)
		HideLoot()
		self.key = key
		local d = Data(key) or {}
		if self.mapTex:SetTexture(IMAGES .. key) then self.missing:Hide() else self.mapTex:SetTexture(nil) self.missing:Show() end
		local name = d.ZoneName and d.ZoneName[1] or key
		if d.Acronym then name = name .. " |cffcc3333[" .. d.Acronym .. "]|r" end
		self.zone:SetText(name)
		local t = {}
		if d.Location then t[#t + 1] = "Location: " .. d.Location[1] end
		if d.LevelRange then t[#t + 1] = "Level Range: " .. d.LevelRange end
		if d.MinLevel then t[#t + 1] = "Minimum Level: " .. d.MinLevel end
		if d.PlayerLimit then t[#t + 1] = "Player Limit: " .. d.PlayerLimit end
		self.info:SetText(table.concat(t, "\n"))
		self.rows = BuildRows(key)
		self.query = nil
		self.searchBox:SetText("")
		self.legend:SetVerticalScroll(0)
		self:UpdateLegend()
	end

	function f:Select(ci, mi)
		local l = lists[ci]
		if not l or not l[mi] then return end
		cur.cat, cur.map = ci, mi
		DB().ShaggyAtlasMap = l[mi].key
		UIDropDownMenu_SetText(self.catDrop, CATS[ci].name)
		UIDropDownMenu_SetText(self.mapDrop, l[mi].label)
		CloseDropDownMenus()
		self:ShowMap(l[mi].key)
	end

	f:SetScript("OnHide", function() HideLoot() end)
	-- the loot list's own close button: clear the highlight
	if AtlasLootItemsFrame then
		AtlasLootItemsFrame:HookScript("OnHide", function(self)
			if frame:IsShown() and self:GetParent() == frame.map then frame.selected = nil frame:UpdateLegend() end
		end)
	end
end

-- open the window; with a map key it opens on that map, otherwise on the instance you are in or the last one
function ShaggyAtlas_Show(key)
	if not frame then Create() end
	if not key and IsInInstance() and Shaggy_AtlasInfo then
		local e = Shaggy_AtlasInfo.byName[GetRealZoneText()]
		key = e and e.atlas and e.atlas[1]
	end
	key = key or DB().ShaggyAtlasMap
	local ci, mi = 1, 1
	if key then
		local a, b = FindMap(key)
		if a then ci, mi = a, b end
	end
	frame:Show()
	frame:Select(ci, mi)
end

function ShaggyAtlas_Toggle()
	if frame and frame:IsShown() then frame:Hide() else ShaggyAtlas_Show() end
end

SLASH_SHAGGYATLAS1 = "/atlas"
SlashCmdList["SHAGGYATLAS"] = function() ShaggyAtlas_Toggle() end

end, ...)
