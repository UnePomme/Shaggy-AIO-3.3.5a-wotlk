Shaggy_Module("AtlasLoot", function(...)
--[[
	ChromieAIO: AtlasLoot on the world map - new code by Shaggy.

	1. Instance maps: the world map's continent dropdown gets every dungeon and raid group and the
	   battlegrounds, so instances can be opened from anywhere (the idea of Mapster's
	   Instance Maps module by Hendrik "Nevcairiel" Leppkes; map IDs from the WoWWiki SetMapByID list).
	   Classic and Burning Crusade instances have no map in 3.3.5, so picking one shows the zone with its entrance.
	2. A loot panel on the map, only for the instance the map shows (picked above, its own map, or the one you
	   are in): its bosses are listed, and clicking one shows that boss's loot table right on the map.
	3. Atlas maps: every dungeon and raid is drawn with its Atlas map and legend (maps and legend data from
	   Atlas 1.17.0 by Dan Gilbert, GPL v2, in Raid\AtlasLoot\Atlas). Instances with several maps get page buttons,
	   and the game's own map (or the entrance zone) is one click away. Clicking a boss in the legend shows its loot.
]]

local BZ = LibStub and LibStub("LibBabble-Zone-3.0", true)
BZ = BZ and BZ:GetLookupTable() or setmetatable({}, { __index = function(t, k) return k end })

-- every instance: AtlasLoot table, the game's own map (SetMapByID) where 3.3.5 has one, otherwise the zone
-- with its entrance (continent 1 Kalimdor, 2 Eastern Kingdoms, 3 Outland, 4 Northrend)
local GROUPS = {
	{ key = "cdun", title = "Classic Dungeons", list = {
		{ "Ragefire Chasm", "RagefireChasm", 1, "Orgrimmar" }, { "Wailing Caverns", "WailingCaverns1", 1, "The Barrens" },
		{ "The Deadmines", "TheDeadmines1", 2, "Westfall" }, { "Shadowfang Keep", "ShadowfangKeep1", 2, "Silverpine Forest" },
		{ "Blackfathom Deeps", "BlackfathomDeeps1", 1, "Ashenvale" }, { "The Stockade", "TheStockade", 2, "Stormwind City" },
		{ "Gnomeregan", "Gnomeregan1", 2, "Dun Morogh" }, { "Razorfen Kraul", "RazorfenKraul1", 1, "The Barrens" },
		{ "Scarlet Monastery", "Scarlet Monastery", 2, "Tirisfal Glades" }, { "Razorfen Downs", "RazorfenDowns1", 1, "The Barrens" },
		{ "Uldaman", "Uldaman", 2, "Badlands" }, { "Zul'Farrak", "ZulFarrak", 1, "Tanaris" },
		{ "Maraudon", "Maraudon1", 1, "Desolace" }, { "The Temple of Atal'Hakkar", "SunkenTemple", 2, "Swamp of Sorrows" },
		{ "Blackrock Depths", "BlackrockDepths", 2, "Burning Steppes" }, { "Lower Blackrock Spire", "LowerBlackrock", 2, "Burning Steppes" },
		{ "Upper Blackrock Spire", "UpperBlackrock", 2, "Burning Steppes" }, { "Dire Maul (East)", "DireMaulEast", 1, "Feralas" },
		{ "Dire Maul (West)", "DireMaulWest", 1, "Feralas" }, { "Dire Maul (North)", "DireMaulNorth", 1, "Feralas" },
		{ "Scholomance", "Scholomance", 2, "Western Plaguelands" }, { "Stratholme", "Stratholme", 2, "Eastern Plaguelands" },
	} },
	{ key = "craid", title = "Classic Raids", list = {
		{ "Molten Core", "MoltenCore", 2, "Burning Steppes" }, { "Blackwing Lair", "BlackwingLair", 2, "Burning Steppes" },
		{ "Zul'Gurub", "ZulGurub", 2, "Stranglethorn Vale" }, { "Ruins of Ahn'Qiraj", "RuinsofAQ", 1, "Silithus" },
		{ "Temple of Ahn'Qiraj", "TempleofAQ", 1, "Silithus" }, { "Onyxia's Lair", "Onyxia_1", 1, "Dustwallow Marsh" },
	} },
	{ key = "bdun", title = "Burning Crusade Dungeons", list = {
		{ "Hellfire Ramparts", "HCRamparts", 3, "Hellfire Peninsula" }, { "The Blood Furnace", "HCFurnace", 3, "Hellfire Peninsula" },
		{ "The Shattered Halls", "HCShatteredHalls", 3, "Hellfire Peninsula" }, { "The Slave Pens", "CFRSlavePens", 3, "Zangarmarsh" },
		{ "The Underbog", "CFRUnderbog", 3, "Zangarmarsh" }, { "The Steamvault", "CFRSteamvault", 3, "Zangarmarsh" },
		{ "Mana-Tombs", "AuchManaTombs", 3, "Terokkar Forest" }, { "Auchenai Crypts", "AuchCrypts", 3, "Terokkar Forest" },
		{ "Sethekk Halls", "AuchSethekk", 3, "Terokkar Forest" }, { "Shadow Labyrinth", "AuchShadowLab", 3, "Terokkar Forest" },
		{ "Old Hillsbrad Foothills", "CoTOldHillsbrad", 1, "Tanaris" }, { "The Black Morass", "CoTBlackMorass", 1, "Tanaris" },
		{ "The Mechanar", "TKMech", 3, "Netherstorm" }, { "The Botanica", "TKBot", 3, "Netherstorm" },
		{ "The Arcatraz", "TKArc", 3, "Netherstorm" }, { "Magisters' Terrace", "MagistersTerrace", 2, "Isle of Quel'Danas" },
	} },
	{ key = "braid", title = "Burning Crusade Raids", list = {
		{ "Karazhan", "Karazhan", 2, "Deadwind Pass" }, { "Gruul's Lair", "Gruul", 3, "Blade's Edge Mountains" },
		{ "Magtheridon's Lair", "HCMagtheridon", 3, "Hellfire Peninsula" }, { "Serpentshrine Cavern", "CFRSerpentshrine", 3, "Zangarmarsh" },
		{ "The Eye", "TKEye", 3, "Netherstorm" }, { "Hyjal Summit", "CoTHyjal", 1, "Tanaris" },
		{ "Black Temple", "BlackTemple", 3, "Shadowmoon Valley" }, { "Zul'Aman", "ZulAman", 2, "Ghostlands" },
		{ "Sunwell Plateau", "SunwellPlateau", 2, "Isle of Quel'Danas" },
	} },
	{ key = "ndun", title = "Northrend Dungeons", list = {
		{ "The Nexus", "TheNexus", 520 }, { "The Culling of Stratholme", "CoTStratholme", 521 },
		{ "Ahn'kahet: The Old Kingdom", "Ahnkahet", 522 }, { "Utgarde Keep", "UtgardeKeep", 523 },
		{ "Utgarde Pinnacle", "UtgardePinnacle", 524 }, { "Halls of Lightning", "HallsofLightning", 525 },
		{ "Halls of Stone", "HallsofStone", 526 }, { "The Oculus", "TheOculus", 528 }, { "Gundrak", "Gundrak", 530 },
		{ "Azjol-Nerub", "AzjolNerub", 533 }, { "Drak'Tharon Keep", "DrakTharonKeep", 534 },
		{ "The Violet Hold", "TheVioletHold", 536 }, { "Trial of the Champion", "TrialoftheChampion", 542 },
		{ "The Forge of Souls", "ForgeofSouls", 601 }, { "Pit of Saron", "PitofSaron", 602 },
		{ "Halls of Reflection", "HallsofReflection", 603 },
	} },
	{ key = "nraid", title = "Northrend Raids", list = {
		{ "The Eye of Eternity", "Malygos", 527 }, { "Ulduar", "Ulduar", 529 }, { "The Obsidian Sanctum", "Sartharion", 531 },
		{ "Vault of Archavon", "VaultofArchavon_A", 532 }, { "Naxxramas", "Naxxramas80", 535 },
		{ "Trial of the Crusader", "TrialoftheCrusader_A", 543 }, { "Icecrown Citadel", "IcecrownCitadel", 604 },
		{ "The Ruby Sanctum", "Halion", 609 },
	} },
	{ key = "bgs", title = "Battlegrounds", list = {
		{ "Alterac Valley", nil, 401 }, { "Warsong Gulch", nil, 443 }, { "Arathi Basin", nil, 461 },
		{ "Eye of the Storm", nil, 482 }, { "Strand of the Ancients", nil, 512 }, { "Isle of Conquest", nil, 540 },
	} },
}
-- the Atlas maps for each instance (first one opens first; the image files are in Raid\AtlasLoot\Atlas\Images)
local ATLAS = {
	["Ragefire Chasm"] = { "RagefireChasm" }, ["Wailing Caverns"] = { "WailingCaverns", "WailingCavernsEnt" },
	["The Deadmines"] = { "TheDeadmines", "TheDeadminesEnt" }, ["Shadowfang Keep"] = { "ShadowfangKeep" },
	["Blackfathom Deeps"] = { "BlackfathomDeeps", "BlackfathomDeepsEnt" }, ["The Stockade"] = { "TheStockade" },
	["Gnomeregan"] = { "Gnomeregan", "GnomereganEnt" }, ["Razorfen Kraul"] = { "RazorfenKraul" },
	["Scarlet Monastery"] = { "SMGraveyard", "SMLibrary", "SMArmory", "SMCathedral", "SMEnt" },
	["Razorfen Downs"] = { "RazorfenDowns" }, ["Uldaman"] = { "Uldaman", "UldamanEnt" }, ["Zul'Farrak"] = { "ZulFarrak" },
	["Maraudon"] = { "Maraudon", "MaraudonEnt" }, ["The Temple of Atal'Hakkar"] = { "TheSunkenTemple", "TheSunkenTempleEnt" },
	["Blackrock Depths"] = { "BlackrockDepths", "BlackrockSpireEnt" },
	["Lower Blackrock Spire"] = { "BlackrockSpireLower", "BlackrockSpireEnt" },
	["Upper Blackrock Spire"] = { "BlackrockSpireUpper", "BlackrockSpireEnt" },
	["Dire Maul (East)"] = { "DireMaulEast", "DireMaulEnt" }, ["Dire Maul (West)"] = { "DireMaulWest", "DireMaulEnt" },
	["Dire Maul (North)"] = { "DireMaulNorth", "DireMaulEnt" }, ["Scholomance"] = { "Scholomance" }, ["Stratholme"] = { "Stratholme" },
	["Molten Core"] = { "MoltenCore", "BlackrockSpireEnt" }, ["Blackwing Lair"] = { "BlackwingLair", "BlackrockSpireEnt" },
	["Zul'Gurub"] = { "ZulGurub" }, ["Ruins of Ahn'Qiraj"] = { "TheRuinsofAhnQiraj" },
	["Temple of Ahn'Qiraj"] = { "TheTempleofAhnQiraj" }, ["Onyxia's Lair"] = { "OnyxiasLair" },
	["Hellfire Ramparts"] = { "HCHellfireRamparts", "HCEnt" }, ["The Blood Furnace"] = { "HCBloodFurnace", "HCEnt" },
	["The Shattered Halls"] = { "HCTheShatteredHalls", "HCEnt" }, ["Magtheridon's Lair"] = { "HCMagtheridonsLair", "HCEnt" },
	["The Slave Pens"] = { "CFRTheSlavePens", "CoilfangReservoirEnt" }, ["The Underbog"] = { "CFRTheUnderbog", "CoilfangReservoirEnt" },
	["The Steamvault"] = { "CFRTheSteamvault", "CoilfangReservoirEnt" },
	["Serpentshrine Cavern"] = { "CFRSerpentshrineCavern", "CoilfangReservoirEnt" },
	["Mana-Tombs"] = { "AuchManaTombs", "AuchindounEnt" }, ["Auchenai Crypts"] = { "AuchAuchenaiCrypts", "AuchindounEnt" },
	["Sethekk Halls"] = { "AuchSethekkHalls", "AuchindounEnt" }, ["Shadow Labyrinth"] = { "AuchShadowLabyrinth", "AuchindounEnt" },
	["Old Hillsbrad Foothills"] = { "CoTOldHillsbrad", "CoTEnt" }, ["The Black Morass"] = { "CoTBlackMorass", "CoTEnt" },
	["Hyjal Summit"] = { "CoTHyjal", "CoTEnt" }, ["The Culling of Stratholme"] = { "CoTOldStratholme", "CoTEnt" },
	["The Mechanar"] = { "TempestKeepMechanar" }, ["The Botanica"] = { "TempestKeepBotanica" },
	["The Arcatraz"] = { "TempestKeepArcatraz" }, ["The Eye"] = { "TempestKeepTheEye" },
	["Magisters' Terrace"] = { "MagistersTerrace" }, ["Karazhan"] = { "KarazhanStart", "KarazhanEnd", "KarazhanEnt" },
	["Gruul's Lair"] = { "GruulsLair" }, ["Black Temple"] = { "BlackTempleStart", "BlackTempleBasement", "BlackTempleTop" },
	["Zul'Aman"] = { "ZulAman" }, ["Sunwell Plateau"] = { "SunwellPlateau" },
	["The Nexus"] = { "TheNexus" }, ["Ahn'kahet: The Old Kingdom"] = { "AhnKahet" }, ["Utgarde Keep"] = { "UtgardeKeep" },
	["Utgarde Pinnacle"] = { "UtgardePinnacle" }, ["Halls of Lightning"] = { "UlduarHallsofLightning" },
	["Halls of Stone"] = { "UlduarHallsofStone" }, ["The Oculus"] = { "TheOculus" }, ["Gundrak"] = { "Gundrak" },
	["Azjol-Nerub"] = { "AzjolNerub" }, ["Drak'Tharon Keep"] = { "DrakTharonKeep" }, ["The Violet Hold"] = { "VioletHold" },
	["Trial of the Champion"] = { "TrialOfTheChampion" }, ["The Forge of Souls"] = { "FHTheForgeOfSouls" },
	["Pit of Saron"] = { "FHPitOfSaron" }, ["Halls of Reflection"] = { "FHHallsOfReflection" },
	["The Eye of Eternity"] = { "TheEyeOfEternity" }, ["Ulduar"] = { "UlduarA", "UlduarB", "UlduarC", "UlduarD", "UlduarE" },
	["The Obsidian Sanctum"] = { "ObsidianSanctum" }, ["Vault of Archavon"] = { "VaultOfArchavon" },
	["Naxxramas"] = { "Naxxramas" }, ["Trial of the Crusader"] = { "TrialOfTheCrusader" },
	["Icecrown Citadel"] = { "IcecrownCitadelA", "IcecrownCitadelB", "IcecrownCitadelC" }, ["The Ruby Sanctum"] = { "RubySanctum" },
}
local ATLAS_IMAGES = [[Interface\AddOns\!Shaggy_Core\Raid\AtlasLoot\Atlas\Images\]]

-- names[group][i] (local language), info[group][i], byName[local name], byMapID[id]
local names, info, byName, byMapID = {}, {}, {}, {}
for _, g in ipairs(GROUPS) do
	local rows = {}
	for _, r in ipairs(g.list) do
		local e = { name = BZ[r[1]], loot = r[2], atlas = ATLAS[r[1]] }
		if type(r[3]) == "number" and not r[4] and r[3] > 4 then e.mapID = r[3] else e.cont, e.zone = r[3], BZ[r[4]] end
		rows[#rows + 1] = e
		byName[e.name] = e
		if e.mapID then byMapID[e.mapID] = e end
	end
	table.sort(rows, function(a, b) return a.name < b.name end)
	names[g.key], info[g.key] = {}, rows
	for i, e in ipairs(rows) do names[g.key][i] = e.name end
end

-- the zone dropdown: one line per Atlas map of an instance ("Scarlet Monastery: Library", "Karazhan: Start");
-- entrance maps are left to the Atlas window (Dungeon Entrances)
local function PageName(key)
	local d = ShaggyAtlas_Maps and ShaggyAtlas_Maps[key]
	local n = d and d.ZoneName and d.ZoneName[1] or key
	return n:match("%(([^%)]+)%)%s*$") or n:match(":%s*(.+)$") or n
end
local menu = {}
for _, g in ipairs(GROUPS) do
	menu[g.key] = {}
	for _, e in ipairs(info[g.key]) do
		local pages = {}
		for i, key in ipairs(e.atlas or {}) do if not key:find("Ent$") then pages[#pages + 1] = i end end
		if #pages <= 1 then
			table.insert(menu[g.key], { e = e, page = pages[1] or 1, label = e.name })
		else
			for _, i in ipairs(pages) do
				table.insert(menu[g.key], { e = e, page = i, label = e.name .. ": " .. PageName(e.atlas[i]) })
			end
		end
	end
end

------------------------------------------------------------------------
-- 1. instance maps in the world map dropdowns
------------------------------------------------------------------------
local mapCont, mapContId, mapZone, zoomOverride
local Update -- part 2
local atlasDismissed, useGameMap -- the Atlas map closed by hand until the map closes; the game map picked instead
local wantPage -- the Atlas map page picked in the zone dropdown

local function ContinentClick(button)
	UIDropDownMenu_SetSelectedID(WorldMapContinentDropDown, button:GetID())
	mapCont, mapContId, mapZone = button.arg1, button:GetID(), nil
	zoomOverride = true
	SetMapZoom(-1)
	zoomOverride = nil
end

local function ZoneClick(button)
	UIDropDownMenu_SetSelectedID(WorldMapZoneDropDown, button:GetID())
	mapZone = button:GetID()
	local m = menu[mapCont][mapZone]
	local e = m.e
	wantPage = m.page
	atlasDismissed, useGameMap = nil, nil
	zoomOverride = true
	if e.mapID then
		SetMapByID(e.mapID)
	elseif e.cont then
		-- no instance map in 3.3.5: show the zone with the entrance
		for i, z in ipairs({ GetMapZones(e.cont) }) do
			if z == e.zone then SetMapZoom(e.cont, i) break end
		end
	end
	zoomOverride = nil
	UIDropDownMenu_SetSelectedID(WorldMapZoneDropDown, mapZone)
	UIDropDownMenu_SetText(WorldMapZoneDropDown, m.label)
	if Update then Update() end
end

if WorldMapFrame_LoadContinents and SetMapByID then
	hooksecurefunc("WorldMapFrame_LoadContinents", function()
		local info = UIDropDownMenu_CreateInfo()
		for _, g in ipairs(GROUPS) do
			info.text, info.func, info.checked, info.arg1 = g.title, ContinentClick, nil, g.key
			UIDropDownMenu_AddButton(info)
		end
	end)
	local origZoneInit = WorldMapZoneDropDown_Initialize
	WorldMapZoneDropDown_Initialize = function(...)
		if mapCont then
			local info = UIDropDownMenu_CreateInfo()
			for _, m in ipairs(menu[mapCont]) do
				info.text, info.func, info.checked = m.label, ZoneClick, nil
				UIDropDownMenu_AddButton(info)
			end
		else
			return origZoneInit(...)
		end
	end
	hooksecurefunc("WorldMapContinentsDropDown_Update", function()
		if mapCont then UIDropDownMenu_SetSelectedID(WorldMapContinentDropDown, mapContId) end
	end)
	hooksecurefunc("WorldMapZoneDropDown_Update", function()
		if mapCont and mapZone then UIDropDownMenu_SetSelectedID(WorldMapZoneDropDown, mapZone) end
	end)
	local function reset() if not zoomOverride then mapCont, mapContId, mapZone = nil, nil, nil end end
	hooksecurefunc("SetMapZoom", reset)
	hooksecurefunc("SetMapToCurrentZone", reset)
	-- moving the map yourself (zoom out, another continent) closes the Atlas map that opened by itself inside an instance
	local function leave() if not zoomOverride and WorldMapFrame:IsShown() then atlasDismissed = true end end
	hooksecurefunc("SetMapZoom", leave)
	if ZoomOut then hooksecurefunc("ZoomOut", leave) end
end

------------------------------------------------------------------------
-- 2. the loot panel: only for the instance the map is showing (picked above, its own map, or the one you are in)
------------------------------------------------------------------------
local panel, lines = nil, {}
local LINE_H, MAX_LINES, ATLAS_LINES = 14, 42, 14
local atlas -- the Atlas map frame (part 3)
local function AtlasShown() return atlas and atlas:IsShown() end

-- the instance's AtlasLoot table, with the Horde version where AtlasLoot has one
local function LootKey(e)
	local key = e.loot
	if not key then return end
	if UnitFactionGroup("player") == "Horde" and key:find("_A$") then
		local h = key:gsub("_A$", "_H")
		if AtlasLoot_DewDropDown_SubTables and AtlasLoot_DewDropDown_SubTables[h] then key = h end
	end
	return key
end

local function TableName(id, text)
	if text and text ~= "" then return text end
	local t = AtlasLoot_TableNames and AtlasLoot_TableNames[id]
	return t and t[1] or id
end

-- AtlasLoot's own browser menu entry for an instance key, to open the full loot browser
local function MenuEntry(key)
	local hit
	local function walk(t)
		if hit or type(t) ~= "table" then return end
		if type(t[1]) == "string" and t[2] == key and (t[3] == "Table" or t[3] == "Submenu") then hit = t return end
		for _, v in pairs(t) do walk(v) end
	end
	walk(AtlasLoot_DewDropDown)
	return hit
end

local function OpenBrowser(key)
	local entry = MenuEntry(key)
	if not entry or not AtlasLootDefaultFrame then return end
	local f = AtlasLootDefaultFrame
	if not f.shaggyStrata then
		f.shaggyStrata = f:GetFrameStrata()
		f:HookScript("OnHide", function(self) self:SetFrameStrata(self.shaggyStrata) end)
	end
	f:SetFrameStrata("FULLSCREEN_DIALOG")
	f:Show()
	AtlasLoot_DewDropClick(entry[2], entry[1], entry[3])
end

-- a boss's loot right on the map, beside the panel (click the same boss again to close it)
-- the loot list goes on the Atlas map's own layer while it is there, and back to its usual layer afterwards
local function RaiseLoot(host)
	host = host or ShaggyAtlasMapFrame
	local f = AtlasLootItemsFrame
	if not f or not host or f:GetParent() ~= host then return end
	if not f.shaggyStrata then
		f.shaggyStrata = f:GetFrameStrata()
		f:HookScript("OnHide", function(self)
			if self.shaggyStrata then self:SetFrameStrata(self.shaggyStrata) end
		end)
	end
	f:SetFrameStrata(host:GetFrameStrata())
	f:SetFrameLevel(host:GetFrameLevel() + 20)
end

local function ShowLoot(tableID, title)
	if not AtlasLoot_ShowBossLoot or not ShaggyAtlasMapFrame then return end
	-- on top of the Atlas map, like the Atlas window does it
	AtlasLoot_ShowBossLoot(tableID, title or "", { "TOPLEFT", ShaggyAtlasMapFrame, "TOPLEFT", 0, 0 })
	RaiseLoot()
end
-- ChromieAIO: legend colours - white for a line with a loot table, Atlas blue for lettered places, grey for the rest
local function LegendColour(raw, hasLoot)
	local t = (raw or ""):gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")
	if hasLoot then return "|cffffffff" .. t .. "|r" end
	if t:match("^%s*%u%)") then return "|cff6666ff" .. t .. "|r" end
	return "|cff999999" .. t .. "|r"
end


local function CurrentInstance()
	if mapCont and mapZone and menu[mapCont][mapZone] then return menu[mapCont][mapZone].e end
	local id = GetCurrentMapAreaID and GetCurrentMapAreaID()
	if id and byMapID[id] then return byMapID[id] end
	-- inside an instance, on the map of where you are
	if IsInInstance() then
		local e = byName[GetRealZoneText()]
		if e then
			local x, y = GetPlayerMapPosition("player")
			if (x and x > 0) or (y and y > 0) or (e.mapID and e.mapID == id) or not e.mapID then return e end
		end
	end
end

local function Line(i)
	if lines[i] then return lines[i] end
	local b = CreateFrame("Button", nil, panel)
	b:SetHeight(LINE_H)
	b.text = b:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
	b.text:SetAllPoints()
	b.text:SetJustifyH("LEFT")
	b:SetHighlightTexture([[Interface\QuestFrame\UI-QuestTitleHighlight]], "ADD")
	b:SetScript("OnClick", function(self)
		if self.browser then OpenBrowser(self.browser) elseif self.tableID then ShowLoot(self.tableID, self.label) end
	end)
	b:SetScript("OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_LEFT")
		GameTooltip:AddLine(self.text:GetText())
		GameTooltip:AddLine(self.browser and "Open the full AtlasLoot browser" or "Click to see the loot here (again to close)", 1, 1, 1)
		GameTooltip:Show()
	end)
	b:SetScript("OnLeave", function() GameTooltip:Hide() end)
	lines[i] = b
	return b
end

local function Collapsed() return AtlasLoot and AtlasLoot.db and AtlasLoot.db.profile.ShaggyMapCollapsed end

local shownFor, AtlasUpdate, MakeAtlas -- the last two are filled in by part 3
Update = function()
	if not panel or not WorldMapFrame:IsShown() then return end
	local e = CurrentInstance()
	if AtlasUpdate then AtlasUpdate(e) end
	-- ChromieAIO: the separate loot list is gone - bosses are clicked in the Atlas legend instead
	panel:Hide()
	if shownFor ~= e and AtlasLootItemsFrame and AtlasLootItemsFrame:GetParent() == ShaggyAtlasMapFrame then
		AtlasLootItemsFrame:Hide()
		AtlasLootItemsFrame.externalBoss = nil
	end
	shownFor = e
	if atlas and atlas.Layout then atlas:Layout() end
	do return end
	local key = e and LootKey(e)
	if not key or not AtlasLoot_IsLootTableAvailable then
		panel:Hide() shownFor = nil
		if atlas and atlas.Layout then atlas:Layout() end
		return
	end
	-- another instance on the map: close the loot list that belonged to the last one
	if shownFor ~= e and AtlasLootItemsFrame and AtlasLootItemsFrame:GetParent() == panel then
		AtlasLootItemsFrame:Hide()
		AtlasLootItemsFrame.externalBoss = nil
	end
	shownFor = e
	panel.title:SetText("|cffffd100AtlasLoot|r  " .. e.name)
	local n = 0
	for _, l in ipairs(lines) do l:Hide() end
	if not Collapsed() then
		local sub = AtlasLoot_DewDropDown_SubTables and AtlasLoot_DewDropDown_SubTables[key]
		local list = sub or { { "All loot", key } }
		for _, t in ipairs(list) do
			if n >= (AtlasShown() and ATLAS_LINES or MAX_LINES) then break end
			n = n + 1
			local l = Line(n)
			l.tableID, l.label, l.browser = t[2], TableName(t[2], t[1]), nil
			l.text:SetText(l.label)
		end
	end
	for i = 1, n do
		local l = lines[i]
		l:ClearAllPoints()
		l:SetPoint("TOPLEFT", panel, "TOPLEFT", 10, -26 - (i - 1) * LINE_H)
		l:SetPoint("RIGHT", panel, "RIGHT", -10, 0)
		l:Show()
	end
	panel.toggle:SetText(Collapsed() and "+" or "-")
	panel:SetHeight(32 + n * LINE_H)
	panel:Show()
	if atlas and atlas.Layout then atlas:Layout() end
end

local function MakePanel()
	if panel or not WorldMapDetailFrame then return end
	panel = CreateFrame("Frame", "ShaggyAtlasLootMapPanel", WorldMapDetailFrame)
	panel:SetWidth(210)
	panel:SetPoint("TOPRIGHT", WorldMapDetailFrame, "TOPRIGHT", -8, -8)
	panel:SetFrameLevel(WorldMapDetailFrame:GetFrameLevel() + 20)
	panel:SetBackdrop({
		bgFile = [[Interface\Tooltips\UI-Tooltip-Background]],
		edgeFile = [[Interface\Tooltips\UI-Tooltip-Border]],
		tile = true, tileSize = 16, edgeSize = 16,
		insets = { left = 4, right = 4, top = 4, bottom = 4 },
	})
	panel:SetBackdropColor(0, 0, 0, .8)
	panel:EnableMouse(true)
	panel.title = panel:CreateFontString(nil, "ARTWORK", "GameFontNormal")
	panel.title:SetPoint("TOPLEFT", 10, -9)
	panel.title:SetPoint("RIGHT", panel, "RIGHT", -28, 0)
	panel.title:SetJustifyH("LEFT")
	local t = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
	t:SetWidth(20) t:SetHeight(18)
	t:SetPoint("TOPRIGHT", -6, -6)
	t:SetScript("OnClick", function()
		if AtlasLoot and AtlasLoot.db then AtlasLoot.db.profile.ShaggyMapCollapsed = not Collapsed() end
		Update()
	end)
	panel.toggle = t
	panel:Hide()
	local ev = CreateFrame("Frame", nil, panel)
	ev:RegisterEvent("WORLD_MAP_UPDATE")
	ev:RegisterEvent("ZONE_CHANGED_NEW_AREA")
	ev:SetScript("OnEvent", Update)
	WorldMapFrame:HookScript("OnShow", Update)
	WorldMapFrame:HookScript("OnHide", function() atlasDismissed, useGameMap = nil, nil end)
	MakeAtlas()
end


------------------------------------------------------------------------
-- 3. Atlas maps: the instance's Atlas map on the left of the world map, its details and legend on the right
------------------------------------------------------------------------
local MAP_W, COL_X = 668, 676 -- the world map is 1002 x 668: a square map, then a 318 wide column
local legend, pages, legendLines, pageButtons = nil, nil, {}, {}
local atlasFor, atlasPage = nil, 1
local bossLoot = {} -- normalized boss name -> loot table, for clicks in the legend

local function Plain(text)
	text = (text or ""):gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")
	text = text:gsub("^%s+", ""):gsub("^%w+%)%s*", ""):gsub("%s*%b()", ""):gsub("%s*<.->", "")
	return text:lower():gsub("^%s+", ""):gsub("%s+$", "")
end

local function PageLabel(key, i)
	local data = ShaggyAtlas_Maps and ShaggyAtlas_Maps[key]
	if key:find("Ent$") then return "Entrance" end
	local name = data and data.ZoneName and data.ZoneName[1] or key
	return name:match("%(([^%)]+)%)%s*$") or name:match(":%s*(.+)$") or ("Map " .. i)
end

local function LegendLine(i)
	if legendLines[i] then return legendLines[i] end
	local b = CreateFrame("Button", nil, legend.child)
	b:SetHeight(LINE_H)
	b.text = b:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
	b.text:SetAllPoints()
	b.text:SetJustifyH("LEFT")
	b:SetHighlightTexture([[Interface\QuestFrame\UI-QuestTitleHighlight]], "ADD")
	b:SetScript("OnClick", function(self) if self.tableID then ShowLoot(self.tableID, self.label) end end)
	b:SetScript("OnEnter", function(self)
		if not self.tableID then return end
		GameTooltip:SetOwner(self, "ANCHOR_LEFT")
		GameTooltip:AddLine(self.label)
		GameTooltip:AddLine("Click to see the loot here (again to close)", 1, 1, 1)
		GameTooltip:Show()
	end)
	b:SetScript("OnLeave", function() GameTooltip:Hide() end)
	b:SetScript("OnMouseWheel", function(_, d) legend:GetScript("OnMouseWheel")(legend, d) end)
	b:EnableMouseWheel(true)
	legendLines[i] = b
	return b
end

-- the boss loot tables of the instance, so a boss line in the legend can open its loot
local function BuildBossLoot(e)
	wipe(bossLoot)
	local key = e and LootKey(e)
	local sub = key and AtlasLoot_DewDropDown_SubTables and AtlasLoot_DewDropDown_SubTables[key]
	if not sub then return end
	for _, t in ipairs(sub) do
		local name = TableName(t[2], t[1])
		bossLoot[Plain(name)] = { t[2], name }
	end
end

local function FindBoss(text)
	local p = Plain(text)
	if p == "" then return end
	if bossLoot[p] then return bossLoot[p] end
	if #p < 5 then return end
	for k, v in pairs(bossLoot) do
		if #k >= 5 and (k:find(p, 1, true) or p:find(k, 1, true)) then return v end
	end
end

-- the legend lines of the page, kept so the search box can filter them
local rows = {}

local function DrawLegend(query)
	for _, l in ipairs(legendLines) do l:Hide() end
	query = query and query ~= "" and query:lower() or nil
	local n = 0
	for _, r in ipairs(rows) do
		if not query or r.plain:find(query, 1, true) then
			n = n + 1
			local l = LegendLine(n)
			l.tableID, l.label = r.tableID, r.label
			l.text:SetText(LegendColour(r.raw, r.tableID))
			l:GetHighlightTexture():SetAlpha(r.tableID and 1 or 0)
			l:ClearAllPoints()
			l:SetPoint("TOPLEFT", legend.child, "TOPLEFT", 4, -(n - 1) * LINE_H)
			l:SetPoint("RIGHT", legend.child, "RIGHT", 0, 0)
			l:Show()
		end
	end
	legend.child:SetHeight(math.max(1, n * LINE_H))
	legend:SetVerticalScroll(0)
	legend:UpdateScrollChildRect()
	return n
end

local function ShowPage(i)
	local e = atlasFor
	if not e or not e.atlas then return end
	atlasPage = i
	local key = e.atlas[i]
	local data = ShaggyAtlas_Maps and ShaggyAtlas_Maps[key] or {}
	if atlas.map:SetTexture(ATLAS_IMAGES .. key) then atlas.missing:Hide() else atlas.map:SetTexture(nil) atlas.missing:Show() end
	-- details, the way Atlas shows them
	local name = data.ZoneName and data.ZoneName[1] or e.name
	if data.Acronym then name = name .. " |cffcc3333[" .. data.Acronym .. "]|r" end
	atlas.title:SetText(name)
	local d = {}
	if data.Location then d[#d + 1] = "Location: " .. data.Location[1] end
	if data.LevelRange then d[#d + 1] = "Level Range: " .. data.LevelRange end
	if data.MinLevel then d[#d + 1] = "Minimum Level: " .. data.MinLevel end
	if data.PlayerLimit then d[#d + 1] = "Player Limit: " .. data.PlayerLimit end
	atlas.details:SetText(table.concat(d, "\n"))
	-- legend: AtlasLoot's own table for each line (the lists it keeps for Atlas), else a boss whose name matches
	wipe(rows)
	local bb = AtlasLootBossButtons and AtlasLootBossButtons[key]
	for n, row in ipairs(data) do
		local id = bb and bb[n]
		local boss = (id and id ~= "" and { id, (Plain(row[1]):gsub("^%l", string.upper)) }) or (row[2] == 2 and FindBoss(row[1]))
		if boss and AtlasLoot_IsLootTableAvailable and not AtlasLoot_IsLootTableAvailable(boss[1]) then boss = nil end
		local raw = row[1] or ""
		rows[#rows + 1] = { raw = raw, plain = raw:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):lower(),
			tableID = boss and boss[1], label = boss and boss[2] }
	end
	atlas.search:SetText("")
	DrawLegend()
end

-- the search box: filters the legend; if no line matches, it searches AtlasLoot's loot and shows the result on the map
local function LootSearch(text, host)
	host = host or ShaggyAtlasMapFrame
	if not (AtlasLoot and AtlasLoot.Search) or not host then return end
	local old = pFrame
	pFrame = { "TOPLEFT", host, "TOPLEFT", 0, 0, shaggy = true }
	AtlasLoot_AnchorFrame = pFrame
	AtlasLoot:Search(text)
	if AtlasLootItemsFrame and AtlasLootItemsFrame:GetParent() == host then
		RaiseLoot(host)
		-- keep the anchor while the results are open, so their page buttons stay on the map
		if not AtlasLootItemsFrame.shaggySearchHook then
			AtlasLootItemsFrame.shaggySearchHook = true
			AtlasLootItemsFrame:HookScript("OnHide", function()
				if type(pFrame) == "table" and pFrame.shaggy then pFrame = AtlasLootItemsFrame.shaggyOldPFrame end
			end)
		end
		AtlasLootItemsFrame.shaggyOldPFrame = old
	else
		pFrame = old
	end
end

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

MakeAtlas = function()
	if atlas or not WorldMapDetailFrame then return end
	atlas = CreateFrame("Frame", "ShaggyAtlasMapFrame", WorldMapDetailFrame)
	atlas:SetAllPoints(WorldMapDetailFrame)
	-- its own layer above everything else on the world map (quest pins, Questie, the quest objectives panel),
	-- so the legend lines and search box always get the mouse
	atlas:SetFrameStrata("FULLSCREEN_DIALOG")
	atlas:SetFrameLevel(5)
	atlas:EnableMouse(true)
	atlas:SetScript("OnMouseUp", function(_, button)
		if button ~= "RightButton" then return end
		if mapCont and WorldMapZoomOutButton_OnClick then WorldMapZoomOutButton_OnClick() return end -- like right-clicking a map
		atlasDismissed = true
		Update()
	end)
	local bg = atlas:CreateTexture(nil, "BACKGROUND")
	bg:SetAllPoints()
	bg:SetTexture(0, 0, 0, 1)
	atlas.map = atlas:CreateTexture(nil, "ARTWORK")
	atlas.map:SetPoint("TOPLEFT", 0, 0)
	atlas.map:SetWidth(MAP_W) atlas.map:SetHeight(MAP_W)
	atlas.missing = atlas:CreateFontString(nil, "ARTWORK", "GameFontDisable")
	atlas.missing:SetPoint("CENTER", atlas.map, "CENTER")
	atlas.missing:SetText("This Atlas map is missing.")
	local c1 = atlas:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
	c1:SetPoint("BOTTOMLEFT", atlas.map, "BOTTOMLEFT", 8, 30)
	c1:SetTextColor(.6, .6, .6)
	c1:SetText("Atlas")
	local c2 = atlas:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
	c2:SetPoint("TOPLEFT", c1, "BOTTOMLEFT", 0, -2)
	c2:SetJustifyH("LEFT")
	c2:SetText("Maps: Atlas 1.17 (Dan Gilbert)\nLoot: AtlasLoot")

	-- details
	local head = Inset(atlas)
	head:SetPoint("TOPLEFT", atlas, "TOPLEFT", COL_X - 2, -6)
	head:SetPoint("RIGHT", atlas, "RIGHT", -6, 0)
	head:SetHeight(98)
	atlas.title = head:CreateFontString(nil, "ARTWORK", "GameFontHighlightLarge")
	atlas.title:SetPoint("TOPLEFT", 10, -10)
	atlas.title:SetPoint("RIGHT", -8, 0)
	atlas.title:SetJustifyH("LEFT")
	atlas.details = head:CreateFontString(nil, "ARTWORK", "GameFontNormal")
	atlas.details:SetPoint("TOPLEFT", atlas.title, "BOTTOMLEFT", 0, -4)
	atlas.details:SetPoint("RIGHT", -8, 0)
	atlas.details:SetJustifyH("LEFT")
	atlas.details:SetSpacing(1)

	-- legend
	local legBox = Inset(atlas)
	legBox:SetPoint("TOPLEFT", head, "BOTTOMLEFT", 0, -4)
	legBox:SetPoint("BOTTOMRIGHT", atlas, "BOTTOMRIGHT", -6, 40)
	legend = CreateFrame("ScrollFrame", "ShaggyAtlasMapLegendScroll", legBox, "UIPanelScrollFrameTemplate")
	legend:SetPoint("TOPLEFT", 6, -8)
	legend:SetPoint("BOTTOMRIGHT", -28, 8)
	legend.child = CreateFrame("Frame", nil, legend)
	legend.child:SetWidth(1002 - COL_X - 44)
	legend.child:SetHeight(1)
	legend:SetScrollChild(legend.child)

	-- search
	local eb = CreateFrame("EditBox", "ShaggyAtlasMapSearchBox", atlas, "InputBoxTemplate")
	eb:SetAutoFocus(false)
	eb:SetHeight(20)
	local clear = CreateFrame("Button", nil, atlas, "UIPanelButtonTemplate")
	clear:SetWidth(60) clear:SetHeight(24)
	clear:SetPoint("BOTTOMRIGHT", atlas, "BOTTOMRIGHT", -6, 8)
	clear:SetText("Clear")
	local go = CreateFrame("Button", nil, atlas, "UIPanelButtonTemplate")
	go:SetWidth(70) go:SetHeight(24)
	go:SetPoint("RIGHT", clear, "LEFT", -4, 0)
	go:SetText("Search")
	eb:SetPoint("RIGHT", go, "LEFT", -10, 0)
	-- the left edge sits on the same line as the buttons (an anchor to the frame's middle-left pulled the box up into the legend)
	eb:SetPoint("LEFT", atlas, "BOTTOMLEFT", COL_X + 8, 20)
	local function DoSearch()
		local t = eb:GetText()
		eb:ClearFocus()
		if DrawLegend(t) == 0 and t ~= "" then LootSearch(t) end
	end
	go:SetScript("OnClick", DoSearch)
	eb:SetScript("OnEnterPressed", DoSearch)
	eb:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
	eb:SetScript("OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_TOP")
		GameTooltip:AddLine("Search")
		GameTooltip:AddLine("Narrows the list to matching bosses and places. If nothing on this map matches, AtlasLoot's loot is searched instead.", 1, 1, 1, true)
		GameTooltip:Show()
	end)
	eb:SetScript("OnLeave", function() GameTooltip:Hide() end)
	clear:SetScript("OnClick", function() eb:SetText("") eb:ClearFocus() DrawLegend() end)
	atlas.search = eb

	function atlas:Layout() end
	atlas:Hide()
	atlas:SetScript("OnHide", function()
		if AtlasLootItemsFrame and AtlasLootItemsFrame:GetParent() == atlas then AtlasLootItemsFrame:Hide() end
	end)
end

-- which instance gets an Atlas map: one picked from the dropdown, or the classic/BC instance you are in
-- (inside a Northrend instance the game's map with your arrow stays, and the Atlas map is in the dropdown)
AtlasUpdate = function(e)
	if not atlas then return end
	local picked = mapCont and mapZone and menu[mapCont][mapZone] and e == menu[mapCont][mapZone].e
	local auto = e and not picked and IsInInstance() and not e.mapID and byName[GetRealZoneText()] == e
	local want = e and e.atlas and ShaggyAtlas_Maps and (picked or (auto and not atlasDismissed))
	if not want then
		if atlas:IsShown() then atlas:Hide() end
		atlasFor = nil
		return
	end
	local first = atlasFor ~= e or not atlas:IsShown()
	atlas:Show()
	if first or wantPage then
		atlasFor = e
		BuildBossLoot(e)
		ShowPage(picked and wantPage or 1)
		wantPage = nil
	end
end

-- shared with the Atlas window (Shaggy_AtlasWindow.lua)
Shaggy_AtlasInfo = { groups = GROUPS, info = info, byName = byName, images = ATLAS_IMAGES, Plain = Plain,
	LootSearch = LootSearch, RaiseLoot = RaiseLoot }

local function Init()
	local ok, err = pcall(MakePanel)
	if not ok then geterrorhandler()(err) return end
	if WorldMapFrame:IsShown() then Update() end
end
if IsLoggedIn() then
	-- ShaggyAIO: AtlasLoot now starts after login (!Shaggy_AtlasLoot, loaded by Raid\Shaggy_AtlasLootLoad.lua
	-- in !Shaggy_Core), which calls this once AtlasLoot's settings are set up
	Shaggy_AtlasLootMap_Init = Init
else
	local f = CreateFrame("Frame")
	f:RegisterEvent("PLAYER_LOGIN")
	f:SetScript("OnEvent", function(self)
		self:UnregisterAllEvents()
		Init()
	end)
end
end, ...)
