-- ChromieAIO: the always-on packs were merged into !Shaggy_Core (each one is now a subfolder).
-- Saved settings may still hold file paths like Interface\AddOns\<old pack>\... (bar textures,
-- borders, map shapes). This rewrites them once, before the addons read their settings.
-- Old names are built from pieces on purpose, so the merge script's rename pass leaves them alone.
local OLD = { "Hub", "Media", "Move", "QoL", "Panel", "Class", "Craft", "Loot", "Bags", "UI", "Chat", "Plates" }
local ACCOUNT = { "ACP_Data", "MoveAnything_CustomFrames", "MoveAnything_CharacterSettings", "MoveAnything_UseCharacterSettings", "MADB", "ButtonFacadeDB", "Bartender4DB", "OmniCCGlobalSettings", "Quartz3DB", "SexyMapDB", "SimpleUnitFramesDB", "BagnonGlobalSettings", "BagnonForeverDB", "JPackDB", "Scrap_AutoSell", "Scrap_Tutorials", "XLootDB", "EasyLootSettings", "loothog_settings", "loothog_rollStats", "RecipeRadar_SkillDB", "RecipeRadar_NameCache", "gOutfitter_GlobalSettings", "Postal3DB", "sdm_version", "sdm_listFilters", "sdm_iconSize", "sdm_mainContents", "sdm_macros", "TalentedDB", "Prat3DB", "WIM3_Data", "WIM3_Cache", "WIM3_Filters", "WIM3_History", "WIM3_ChatFilters", "WIM3_Alias", "TidyPlatesData", "TidyPlatesHubTankCache", "TidyPlatesHubDamageCache", "ThreatPlatesDB", "PB_DB", "TitanSettings", "TitanSkins", "ServerTimeOffsets", "ServerHourFormat", "GoldArray", "PallyPowerDB", "PallyPower_Assignments", "PallyPower_NormalAssignments", "PallyPower_AuraAssignments", "PallyPower_SavedPresets", "MinimapPos", "MinimapPosUnboundY", "MinimapPosUnboundX", "HideMMIcon", "KeepWindowOpen", "windowCollapseState", "MinimapButtonUnbind" }
local CHARACTER = { "ShaggyHubCharDB", "BagnonFrameSettings", "Scrap_List", "EasyLootLootList", "RecipeRadar_Options", "RecipeRadar_Filters", "gOutfitter_Settings", "Prat3HighCPUPerCharDB", "TidyPlatesOptions", "TidyPlatesHubTankSavedVariables", "TidyPlatesHubDamageSavedVariables", "ShaggyGroupBuffsDB" }

local function fixString(s)
	if not s:find("Shaggy_", 1, true) then return s end
	for _, name in ipairs(OLD) do
		s = s:gsub("([Aa][Dd][Dd][Oo][Nn][Ss][\\/]+)!" .. "Shaggy_" .. name .. "([\\/])", "%1!Shaggy_Core%2" .. name .. "%2")
	end
	return s
end

local seen
local function fix(v)
	if type(v) == "string" then return fixString(v) end
	if type(v) ~= "table" or seen[v] then return v end
	seen[v] = true
	local moves
	for k, sub in pairs(v) do
		local nv = fix(sub)
		if nv ~= sub then v[k] = nv end
		if type(k) == "string" then
			local nk = fixString(k)
			if nk ~= k then moves = moves or {} moves[k] = nk end
		end
	end
	if moves then
		for k, nk in pairs(moves) do
			if v[nk] == nil then v[nk] = v[k] end
			v[k] = nil
		end
	end
	return v
end

local function run(list)
	seen = {}
	for _, name in ipairs(list) do
		local v = _G[name]
		if v ~= nil then _G[name] = fix(v) end
	end
	seen = nil
end

local f = CreateFrame("Frame")
f:RegisterEvent("ADDON_LOADED")
f:SetScript("OnEvent", function(self, event, name)
	if name ~= "!Shaggy_Core" then return end
	self:UnregisterEvent("ADDON_LOADED")
	ShaggyCoreDB = ShaggyCoreDB or {}
	ShaggyCoreCharDB = ShaggyCoreCharDB or {}
	if not ShaggyCoreDB.pathfix then run(ACCOUNT) ShaggyCoreDB.pathfix = 1 end
	if not ShaggyCoreCharDB.pathfix then run(CHARACTER) ShaggyCoreCharDB.pathfix = 1 end
end)
