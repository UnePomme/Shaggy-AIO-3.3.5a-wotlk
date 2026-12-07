Shaggy_Module("AtlasLoot", function(...)
-- ShaggyAIO: AtlasLoot (its frames, menus, loot tables) and the Atlas maps live in the load-on-demand addon
-- !Shaggy_AtlasLoot, so they cost nothing while the game loads. Its libraries still load with !Shaggy_Core
-- (other modules use them). It starts:
--   * 3 seconds after you enter the world, out of combat (minimap / broker button, world-map loot panel)
--   * straight away if you open the world map or type /al, /atlasloot or /atlas before that
local ADDON = "!Shaggy_AtlasLoot"
local started
local stubToggle, stubShow

local function Report(err) geterrorhandler()(err) end

local function DropStubs()
	SlashCmdList.SHAGGYALSTUB, SlashCmdList.SHAGGYATLASSTUB = nil, nil
	SLASH_SHAGGYALSTUB1, SLASH_SHAGGYALSTUB2, SLASH_SHAGGYATLASSTUB1 = nil, nil, nil
	if hash_SlashCmdList then
		hash_SlashCmdList["/AL"], hash_SlashCmdList["/ATLASLOOT"], hash_SlashCmdList["/ATLAS"] = nil, nil, nil
	end
	if ShaggyAtlas_Toggle == stubToggle then ShaggyAtlas_Toggle = nil end
	if ShaggyAtlas_Show == stubShow then ShaggyAtlas_Show = nil end
end

local function Load()
	if started then return IsAddOnLoaded(ADDON) end
	started = true
	DropStubs()
	EnableAddOn(ADDON)
	local ok, why = LoadAddOn(ADDON)
	if not ok then
		print("|cFF4DDBFFShaggyAIO:|r could not start AtlasLoot (" .. tostring(why) .. "). Is the " .. ADDON .. " folder in Interface\\AddOns?")
		return false
	end
	-- what it used to do at VARIABLES_LOADED / PLAYER_LOGIN (it never listened to PLAYER_ENTERING_WORLD)
	if AtlasLoot_OnEvent then
		local ok2, err = pcall(AtlasLoot_OnEvent, "VARIABLES_LOADED")
		if not ok2 then Report(err) end
	end
	if Shaggy_AtlasLootMap_Init then Shaggy_AtlasLootMap_Init() end
	return true
end
Shaggy_AtlasLootLoad = Load

-- commands and buttons before it has started: start it, then pass the call on
SLASH_SHAGGYALSTUB1, SLASH_SHAGGYALSTUB2 = "/al", "/atlasloot"
SlashCmdList.SHAGGYALSTUB = function(msg)
	if Load() and SlashCmdList.ATLASLOOT then SlashCmdList.ATLASLOOT(msg or "") end
end
SLASH_SHAGGYATLASSTUB1 = "/atlas"
SlashCmdList.SHAGGYATLASSTUB = function(msg)
	if Load() and SlashCmdList.SHAGGYATLAS then SlashCmdList.SHAGGYATLAS(msg or "") end
end
stubToggle = function(...)
	if Load() and ShaggyAtlas_Toggle and ShaggyAtlas_Toggle ~= stubToggle then return ShaggyAtlas_Toggle(...) end
end
stubShow = function(...)
	if Load() and ShaggyAtlas_Show and ShaggyAtlas_Show ~= stubShow then return ShaggyAtlas_Show(...) end
end
ShaggyAtlas_Toggle, ShaggyAtlas_Show = stubToggle, stubShow

WorldMapFrame:HookScript("OnShow", function() if not started then Load() end end)

local f = CreateFrame("Frame")
f:RegisterEvent("PLAYER_ENTERING_WORLD")
f:SetScript("OnEvent", function(self)
	self:UnregisterAllEvents()
	local wait = 3
	self:SetScript("OnUpdate", function(s, elapsed)
		wait = wait - elapsed
		if wait <= 0 and not InCombatLockdown() then
			s:SetScript("OnUpdate", nil)
			if not started then Load() end
		end
	end)
end)
end, ...)
