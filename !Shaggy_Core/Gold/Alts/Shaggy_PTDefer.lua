-- ChromieAIO: the PeriodicTable data sets DataStore ships (instance loot, currency items, reputation rewards,
-- tradeskill recipes/levels/reagents - about 520 KB) are kept as text at login. The first time anything asks
-- PeriodicTable for data, they are run, and the call goes through as normal.
local PT = LibStub and LibStub("LibPeriodicTable-3.1", true)
if PT and Shaggy_ModuleIsOn("Altoholic") then
	local names = { "GetSetTable", "GetSetString", "IsSetMulti", "IterateSet", "ItemInSet", "ItemSearch" }
	local orig = {}
	local function LoadData()
		for _, n in ipairs(names) do PT[n] = orig[n] end
		Shaggy_LoadPart("!Shaggy_Core_PTData")
	end
	for _, n in ipairs(names) do
		if PT[n] then
			orig[n] = PT[n]
			PT[n] = function(...)
				LoadData()
				return PT[n](...)
			end
		end
	end
end
