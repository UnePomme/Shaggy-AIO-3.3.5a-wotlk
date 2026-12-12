Shaggy_Module("HealBot", function(...)
--[[
	ShaggyAIO: faster health and mana on HealBot's bars (new code by Shaggy), same as the Diablo orbs.
	The client sends health/power events in bursts, so about 20 times a second this reads every unit HealBot
	shows and hands HealBot the new numbers only when one changed. HealBot then updates the bar as usual.
]]
local UnitExists, UnitHealth, UnitHealthMax, UnitPower = UnitExists, UnitHealth, UnitHealthMax, UnitPower
local lastHP, lastMax, lastPW = {}, {}, {}
local wait = 0

local f = CreateFrame("Frame")
f:SetScript("OnUpdate", function(self, elapsed)
	wait = wait + elapsed
	if wait < .05 then return end
	wait = 0
	if not HealBot_Unit_Button or not HealBot_OnEvent_UnitHealth then return end
	if HealBot_Config and HealBot_Config.DisableHealBot == 1 then return end
	for unit in pairs(HealBot_Unit_Button) do
		if UnitExists(unit) then
			local hp, hpMax, pw = UnitHealth(unit), UnitHealthMax(unit), UnitPower(unit)
			if hp ~= lastHP[unit] or hpMax ~= lastMax[unit] then
				lastHP[unit], lastMax[unit] = hp, hpMax
				HealBot_OnEvent_UnitHealth(nil, unit, hp, hpMax)
			end
			if pw ~= lastPW[unit] then
				lastPW[unit] = pw
				if HealBot_OnEvent_UnitMana then HealBot_OnEvent_UnitMana(nil, unit) end
			end
		else
			lastHP[unit], lastMax[unit], lastPW[unit] = nil, nil, nil
		end
	end
end)

end, ...)
