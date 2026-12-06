--[[
	ChromieAIO: WoW reads only the first 1023 characters of a toc line, and the pack's list of saved settings
	is longer than that. So part of the list is kept by !Shaggy_Core_Settings, which loads just before this
	addon. Those settings would then arrive before the addons that own them have even loaded, so they are held
	back here and handed over when !Shaggy_Core itself has loaded - the same moment WoW would normally give
	them to their addons. (This file must be the first one in the toc.)
]]
local NAMES = {
	"Overachiever_Settings",
	"Overachiever_CharVars_Default",
	"TradeSkillMasterAppDB",
	"TradeSkillMasterDB",
	"TradeSkillMaster_AccountingDB",
	"TradeSkillMaster_AuctionDBDB",
	"TradeSkillMaster_AuctioningDB",
	"TradeSkillMaster_ShoppingDB",
	"DataStoreDB",
	"DataStore_AchievementsDB",
	"DataStore_AuctionsDB",
	"DataStore_CharactersDB",
	"DataStore_ContainersDB",
	"DataStore_CraftsDB",
	"DataStore_CurrenciesDB",
	"DataStore_InventoryDB",
	"DataStore_MailsDB",
	"DataStore_PetsDB",
	"DataStore_QuestsDB",
	"DataStore_ReputationsDB",
	"DataStore_SkillsDB",
	"DataStore_SpellsDB",
	"DataStore_StatsDB",
	"DataStore_TalentsDB",
	"DataStore_TalentsRefDB",
	"AltoholicDB",
	"Healbot_Config_Skins",
	"HealBot_Globals",
	"MobInfoConfig",
	"MobInfoDB",
	"MobHealthDB",
	"MobHealthPlayerDB",
	"MI2_ItemNameTable",
	"MI2_CharTable",
	"MI2_ZoneTable",
	"_NPCScanOptions",
	"_details_global",
	"DecursiveDB",
	"GTFOData",
	"GS_Settings",
	"GS_Guilds",
	"GS_Guids",
	"GS_MyTip",
	"AtlasLootOptions",
	"AtlasLootDB",
	"AtlasLootWishList",
}

local held = {}
for _, n in ipairs(NAMES) do
	held[n] = _G[n]
	_G[n] = nil
end

-- created before anything else in the pack, so it hears ADDON_LOADED first
local f = CreateFrame("Frame")
f:RegisterEvent("ADDON_LOADED")
f:SetScript("OnEvent", function(self, event, addon)
	if addon ~= "!Shaggy_Core" then return end
	for _, n in ipairs(NAMES) do
		if held[n] ~= nil then _G[n] = held[n] end
	end
	held = nil
	self:UnregisterEvent("ADDON_LOADED")
end)
