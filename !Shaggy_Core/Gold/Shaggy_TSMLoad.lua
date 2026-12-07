Shaggy_Module("TSM", function(...)
-- ShaggyAIO: TradeSkillMaster (core + Accounting, AuctionDB, Auctioning, Shopping) is kept as text at login
-- (Shaggy_DeferSource, part "!Shaggy_Core_TSM"), so it costs almost nothing while the game loads. It starts:
--   * 2 seconds after you enter the world, out of combat (tooltip prices, minimap button, bag tracking)
--   * straight away if you type /tsm, or open the auction house, mailbox, bank, guild bank, a merchant or a
--     profession window before that
local PART = "!Shaggy_Core_TSM"

local function DropStub()
	SlashCmdList.SHAGGYTSM = nil
	SLASH_SHAGGYTSM1, SLASH_SHAGGYTSM2 = nil, nil
	if hash_SlashCmdList then
		hash_SlashCmdList["/TSM"] = nil
		hash_SlashCmdList["/TRADESKILLMASTER"] = nil
	end
end

local function Load()
	if Shaggy_PartLoaded(PART) then return true end
	DropStub()
	Shaggy_LoadPart(PART)
	-- TSM builds its main window shown and relied on the game closing open windows when you enter the world;
	-- starting later, it has to be closed here (/tsm opens it again right after)
	local TSM = Shaggy_NS and Shaggy_NS("!Shaggy_Core/Gold/TradeSkillMaster")
	if TSM and TSM.Frame and TSM.Frame.Hide then TSM.Frame:Hide() end
	return true
end
Shaggy_TSMLoad = Load

-- /tsm before it has started: start it, then hand the command to TSM's own handler
SLASH_SHAGGYTSM1, SLASH_SHAGGYTSM2 = "/tsm", "/tradeskillmaster"
SlashCmdList.SHAGGYTSM = function(msg)
	Load()
	local fn = SlashCmdList.ACECONSOLE_TSM
	if fn then fn(msg or "") end
end

local f = CreateFrame("Frame")
for _, e in ipairs({ "AUCTION_HOUSE_SHOW", "MAIL_SHOW", "BANKFRAME_OPENED", "GUILDBANKFRAME_OPENED",
		"MERCHANT_SHOW", "TRADE_SKILL_SHOW", "PLAYER_ENTERING_WORLD", "PLAYER_REGEN_ENABLED" }) do
	f:RegisterEvent(e)
end
f:RegisterEvent("ADDON_LOADED")
local wait
f:SetScript("OnEvent", function(self, event, arg)
	if event == "ADDON_LOADED" then
		-- before the auction house window builds, so TSM can add its tabs
		if arg ~= "Blizzard_AuctionUI" then return end
	elseif event == "PLAYER_ENTERING_WORLD" then
		wait = 2
		self:SetScript("OnUpdate", function(s, elapsed)
			wait = wait - elapsed
			if wait <= 0 and not InCombatLockdown() then
				s:SetScript("OnUpdate", nil)
				Load()
				s:UnregisterAllEvents()
			end
		end)
		return
	elseif event == "PLAYER_REGEN_ENABLED" then
		return   -- the OnUpdate above picks it up once combat ends
	end
	self:SetScript("OnUpdate", nil)
	self:UnregisterAllEvents()
	Load()
end)
end, ...)
