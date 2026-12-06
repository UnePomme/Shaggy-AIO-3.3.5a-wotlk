Shaggy_Module("AHDepositFix", function(...)
--[[
  Shaggy_Craft - AH Deposit Fix
  Based on "AH Deposit Fixer" (author not listed in the original addon).
  ChromieCraft charges a reduced AH deposit; this shows the real amount in the Auctions tab.

  Changes from the original:
  - Waits for Blizzard_AuctionUI to load (Shaggy_Craft itself loads at login).
  - Deposits under 1 copper now display correctly (the original only updated the display for 1c+).
  - The tab hook only refreshes the deposit; it no longer re-runs Blizzard's whole tab code.
]]

local DEPOSIT_PERCENT = 10 -- ChromieCraft: deposit is 10% of the normal rate

local function UpdateModifiedDeposit()
	if not AuctionFrameAuctions or not AuctionsStackSizeEntry then return end
	local count = AuctionsStackSizeEntry:GetNumber() * AuctionsNumStacksEntry:GetNumber()
	local default = CalculateAuctionDeposit(AuctionFrameAuctions.duration, count)
	if not default then return end
	local modified = default * (DEPOSIT_PERCENT / 100)
	local final
	if modified == 0 then
		final = 0
	elseif modified < 1 then
		final = 1
	else
		final = math.floor(modified)
	end
	MoneyFrame_Update("AuctionsDepositMoneyFrame", final)
end

local function Hook()
	hooksecurefunc("UpdateDeposit", UpdateModifiedDeposit)
	hooksecurefunc("AuctionFrameTab_OnClick", function(self)
		if self:GetID() == 3 then UpdateModifiedDeposit() end
	end)
end

if IsAddOnLoaded("Blizzard_AuctionUI") then
	Hook()
else
	local f = CreateFrame("Frame")
	f:RegisterEvent("ADDON_LOADED")
	f:SetScript("OnEvent", function(self, _, name)
		if name == "Blizzard_AuctionUI" then
			self:UnregisterEvent("ADDON_LOADED")
			Hook()
		end
	end)
end

end, ...)
