-- ShaggyAIO: DBM loader.
-- DBM-Core, its bar timers, Spell Timers and the voice pack are load-on-demand, so DBM costs nothing while the game loads.
-- DBM sets itself up when it loads (it checks your zone and group itself), so it starts:
--   * straight away if you log in / reload inside an instance or a group (even in combat)
--   * when you join a group or enter an instance
--   * if you type /dbm, /pull, /break or /rpull
--   * otherwise 2 seconds after you enter the world, out of combat
-- If DBM-Core is turned off in the AddOns list / ACP, this does nothing.
-- Deadly Boss Mods by the DBM team (credit stays with them); this file only decides WHEN it loads.
local CORE = "DBM-Core"
local EXTRAS = { "DBM-SpellTimers" }

local function Enabled(name)
	local n, _, _, enabled = GetAddOnInfo(name)
	return n and enabled
end
if not Enabled(CORE) then return end

local started
local STUBS = {
	SHAGGYDBM      = { "/dbm",   "DEADLYBOSSMODS" },
	SHAGGYDBMPULL  = { "/pull",  "DEADLYBOSSMODSPULL" },
	SHAGGYDBMBREAK = { "/break", "DEADLYBOSSMODSBREAK" },
	SHAGGYDBMRPULL = { "/rpull", "DEADLYBOSSMODSRPULL" },
}

local function DropStubs()
	for key, s in pairs(STUBS) do
		SlashCmdList[key] = nil
		_G["SLASH_" .. key .. "1"] = nil
		if hash_SlashCmdList then hash_SlashCmdList[s[1]:upper()] = nil end
	end
end

local function Load()
	if started then return IsAddOnLoaded(CORE) end
	started = true
	DropStubs()
	local ok, why = LoadAddOn(CORE)   -- also loads DBM-StatusBarTimers (its dependency)
	if not ok then
		print("|cFF4DDBFFShaggyAIO:|r could not start DBM (" .. tostring(why) .. ").")
		return false
	end
	for _, name in ipairs(EXTRAS) do
		if Enabled(name) and not IsAddOnLoaded(name) then LoadAddOn(name) end
	end
	-- DBM listens for PLAYER_ENTERING_WORLD (asks the group for running timers); it has missed that one
	if DBM and DBM.PLAYER_ENTERING_WORLD then
		local ok2, err = pcall(DBM.PLAYER_ENTERING_WORLD, DBM)
		if not ok2 then geterrorhandler()(err) end
	end
	return true
end
Shaggy_DBMLoad = Load

for key, s in pairs(STUBS) do
	_G["SLASH_" .. key .. "1"] = s[1]
	SlashCmdList[key] = function(msg)
		if Load() and SlashCmdList[s[2]] then SlashCmdList[s[2]](msg or "") end
	end
end

local function NeedNow()
	return IsInInstance() or GetNumRaidMembers() > 0 or GetNumPartyMembers() > 0
end

local f = CreateFrame("Frame")
f:RegisterEvent("PLAYER_ENTERING_WORLD")
f:RegisterEvent("PARTY_MEMBERS_CHANGED")
f:RegisterEvent("RAID_ROSTER_UPDATE")
f:RegisterEvent("ZONE_CHANGED_NEW_AREA")
f:SetScript("OnEvent", function(self, event)
	if started then self:UnregisterAllEvents() self:SetScript("OnUpdate", nil) return end
	if NeedNow() then
		self:UnregisterAllEvents() self:SetScript("OnUpdate", nil)
		Load()
		return
	end
	if event == "PLAYER_ENTERING_WORLD" and not self.waiting then
		self.waiting = true
		local wait = 2
		self:SetScript("OnUpdate", function(s, elapsed)
			wait = wait - elapsed
			if wait <= 0 and not InCombatLockdown() then
				s:SetScript("OnUpdate", nil)
				s:UnregisterAllEvents()
				if not started then Load() end
			end
		end)
	end
end)
