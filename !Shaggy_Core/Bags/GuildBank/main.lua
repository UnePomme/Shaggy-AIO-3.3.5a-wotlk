Shaggy_Module("Bagnon", function(...)
Shaggy_Defer("!Shaggy_Bags_GuildBank", function(...)
--[[
	main.lua
		The bagnon driver thingy
--]]

local Bagnon = LibStub('AceAddon-3.0'):GetAddon('Bagnon')
local GuildBank = Bagnon:NewModule('GuildBank', 'AceEvent-3.0')

function GuildBank:OnEnable()
	Bagnon.GuildFrame:New('guildbank')

	self:RegisterEvent('GUILDBANKFRAME_OPENED')
	self:RegisterEvent('GUILDBANKFRAME_CLOSED')

	-- Shaggy fix: this addon is loaded *while* the guild bank is opening, so it missed
	-- that GUILDBANKFRAME_OPENED event and the window stayed closed until the 2nd visit.
	self:GUILDBANKFRAME_OPENED()
end

function GuildBank:GUILDBANKFRAME_OPENED()
	Bagnon.FrameSettings:Get('guildbank'):Show()
	QueryGuildBankTab(GetCurrentGuildBankTab())
end

function GuildBank:GUILDBANKFRAME_CLOSED()
	Bagnon.FrameSettings:Get('guildbank'):Hide()
end

end)

end, ...)
