Shaggy_Module("GroupBuffs", function(...)
--[[
  Shaggy_GroupBuffs - part of !Shaggy_Core (ChromieAIO).
  New code by Shaggy, in the spirit of PallyPower: a small bar with one button per group buff
  your class knows, showing how many group members are missing it.

    Left-click   cast the group version (Arcane Brilliance, Prayer of Fortitude, Gift of the Wild...)
                 or, for shouts/Horn of Winter, the buff itself.
    Right-click  cast the single version on the first member in range who is missing it.
    Shift-drag   move the bar.      /sbuff  show/hide      /sbuff lock  lock/unlock      /sbuff reset

  Paladins are left to PallyPower. Classes with no group buffs never see the bar.
  Button actions can only change out of combat (Blizzard rule); counts keep updating in combat.
]]

local ADDON = "!Shaggy_Core"
local REFRESH = 2 * 60      -- a buff with less than this many seconds left counts as missing

-- id = spell id (names come from the client, so every language works)
-- have = buff ids that already cover it (same buff or one that doesn't stack with it)
local BUFFS = {
	MAGE = {
		{ single = 1459,  group = 23028, alt = { 61024, 61316 }, have = { 1459, 23028, 61024, 61316, 54424 } }, -- Arcane Intellect / Brilliance (+ Dalaran, Fel Intelligence)
	},
	PRIEST = {
		{ single = 1243,  group = 21562, have = { 1243, 21562 } },   -- Power Word: Fortitude / Prayer of Fortitude
		{ single = 14752, group = 27681, have = { 14752, 27681, 54424 } }, -- Divine Spirit / Prayer of Spirit (Fel Intelligence doesn't stack)
		{ single = 976,   group = 27683, have = { 976, 27683 } },    -- Shadow Protection / Prayer of Shadow Protection
	},
	DRUID = {
		{ single = 1126,  group = 21849, have = { 1126, 21849 } },   -- Mark of the Wild / Gift of the Wild
	},
	WARRIOR = {
		{ self = 6673, have = { 6673, 19740, 25782 } },              -- Battle Shout (Blessing of Might doesn't stack)
		{ self = 469,  have = { 469 } },                             -- Commanding Shout
	},
	DEATHKNIGHT = {
		{ self = 57330, have = { 57330, 8076 } },                    -- Horn of Winter (Strength of Earth doesn't stack)
	},
}

local _, CLASS = UnitClass("player")
local defs = BUFFS[CLASS]
if not defs then return end   -- paladin (PallyPower), rogue, hunter, shaman, warlock: nothing to do

local function Name(id) return id and (GetSpellInfo(id)) end
local function Known(id)
	local n = Name(id)
	return n and GetSpellInfo(n) ~= nil   -- name lookups only answer for spells in your spellbook
end

------------------------------------------------------------------------
-- Frame
------------------------------------------------------------------------
local bar = CreateFrame("Frame", "ShaggyGroupBuffsBar", UIParent)
bar:SetWidth(40) bar:SetHeight(40)
bar:SetClampedToScreen(true)
bar:SetMovable(true)
bar:Hide()

local buttons = {}
local pending      -- layout waiting for combat to end

for i, def in ipairs(defs) do
	local b = CreateFrame("Button", "ShaggyGroupBuffsButton" .. i, bar, "SecureActionButtonTemplate")
	b:SetWidth(36) b:SetHeight(36)
	b:RegisterForClicks("AnyUp")
	b:RegisterForDrag("LeftButton")
	b.def = def
	b.icon = b:CreateTexture(nil, "ARTWORK")
	b.icon:SetAllPoints()
	b.icon:SetTexture(select(3, GetSpellInfo(def.self or def.group or def.single)))
	b:SetNormalTexture("Interface\\Buttons\\UI-Quickslot2")
	b:GetNormalTexture():ClearAllPoints()
	b:GetNormalTexture():SetPoint("CENTER")
	b:GetNormalTexture():SetWidth(62) b:GetNormalTexture():SetHeight(62)
	b:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square", "ADD")
	b.count = b:CreateFontString(nil, "OVERLAY", "NumberFontNormalLarge")
	b.count:SetPoint("BOTTOMRIGHT", -2, 2)
	b:SetScript("OnDragStart", function()
		if IsShiftKeyDown() and not ShaggyGroupBuffsDB.locked then bar:StartMoving() end
	end)
	b:SetScript("OnDragStop", function()
		bar:StopMovingOrSizing()
		local p, _, rp, x, y = bar:GetPoint()
		ShaggyGroupBuffsDB.pos = { p, rp, x, y }
	end)
	b:SetScript("OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
		local d = self.def
		GameTooltip:AddLine(Name(d.self or d.single))
		if self.missing and #self.missing > 0 then
			GameTooltip:AddLine("Missing (" .. #self.missing .. "):", 1, 0.3, 0.3)
			for j = 1, math.min(#self.missing, 15) do
				GameTooltip:AddLine("  " .. (UnitName(self.missing[j]) or "?"), 1, 1, 1)
			end
		else
			GameTooltip:AddLine("Everyone has it.", 0.3, 1, 0.3)
		end
		if d.self then
			GameTooltip:AddLine("Click: cast", 0.7, 0.7, 0.7)
		else
			GameTooltip:AddLine("Left-click: " .. (self.groupName or Name(d.single)), 0.7, 0.7, 0.7)
			GameTooltip:AddLine("Right-click: " .. Name(d.single) .. " on someone missing it", 0.7, 0.7, 0.7)
		end
		GameTooltip:AddLine("Shift-drag to move", 0.5, 0.5, 0.5)
		GameTooltip:Show()
	end)
	b:SetScript("OnLeave", GameTooltip_Hide)
	buttons[i] = b
end

------------------------------------------------------------------------
-- Group scan
------------------------------------------------------------------------
local function Units()
	local list = {}
	local n = GetNumRaidMembers()
	if n > 0 then
		for i = 1, n do list[#list + 1] = "raid" .. i end
	else
		list[1] = "player"
		for i = 1, GetNumPartyMembers() do list[#list + 1] = "party" .. i end
	end
	return list
end

local function Covered(unit, have)
	for _, id in ipairs(have) do
		local n = Name(id)
		if n then
			local name, _, _, _, _, _, expires = UnitAura(unit, n)
			if name then
				return not expires or expires == 0 or (expires - GetTime()) > REFRESH
			end
		end
	end
	return false
end

local function Counts()
	local units = Units()
	for _, b in ipairs(buttons) do
		if b:IsShown() then
			local missing = {}
			for _, u in ipairs(units) do
				if UnitExists(u) and UnitIsConnected(u) and not UnitIsDeadOrGhost(u) and UnitIsVisible(u)
				   and not Covered(u, b.def.have) then
					missing[#missing + 1] = u
				end
			end
			b.missing = missing
			b.count:SetText(#missing > 0 and #missing or "")
			b.icon:SetDesaturated(#missing == 0)
			b.icon:SetAlpha(#missing == 0 and 0.5 or 1)
		end
	end
end

-- Right-click target and visible buttons can only be set out of combat.
local function Layout()
	if InCombatLockdown() then pending = true return end
	pending = nil
	local shown, x = 0, 0
	for _, b in ipairs(buttons) do
		local d = b.def
		local spell = d.self or d.single
		if Known(spell) then
			if d.self then
				b:SetAttribute("type", "spell")
				b:SetAttribute("spell", Name(d.self))
				b:SetAttribute("unit", "player")
			else
				local g = Known(d.group) and Name(d.group)
				if not g and d.alt then
					for _, a in ipairs(d.alt) do
						if Known(a) and a ~= d.single then g = Name(a) end
					end
				end
				b.groupName = g
				b:SetAttribute("type1", "spell")
				b:SetAttribute("spell1", g or Name(d.single))
				b:SetAttribute("unit1", "player")
				local target = "player"
				if b.missing then
					for _, u in ipairs(b.missing) do
						if IsSpellInRange(Name(d.single), u) == 1 then target = u break end
					end
				end
				b:SetAttribute("type2", "spell")
				b:SetAttribute("spell2", Name(d.single))
				b:SetAttribute("unit2", target)
			end
			b:ClearAllPoints()
			b:SetPoint("LEFT", bar, "LEFT", x, 0)
			x = x + 40
			b:Show()
			shown = shown + 1
		else
			b:Hide()
		end
	end
	bar:SetWidth(math.max(x, 40))
	if shown > 0 and ShaggyGroupBuffsDB.shown then bar:Show() else bar:Hide() end
end

local function Refresh()
	Counts()
	Layout()   -- re-picks the right-click target; skipped (queued) in combat
end

------------------------------------------------------------------------
-- Events
------------------------------------------------------------------------
local dirty, elapsed = true, 0

-- bar is hidden when it has nothing to show, so events go through a separate frame
local ev = CreateFrame("Frame")
ev:RegisterEvent("ADDON_LOADED")
ev:RegisterEvent("PLAYER_LOGIN")
ev:SetScript("OnEvent", function(self, event, arg1)
	if event == "ADDON_LOADED" then
		if arg1 ~= ADDON then return end
		ShaggyGroupBuffsDB = ShaggyGroupBuffsDB or { shown = true }
		local p = ShaggyGroupBuffsDB.pos
		bar:ClearAllPoints()
		if p then bar:SetPoint(p[1], UIParent, p[2], p[3], p[4]) else bar:SetPoint("CENTER", UIParent, "CENTER", 0, -180) end
		return
	elseif event == "PLAYER_LOGIN" then
		for _, e in ipairs({ "UNIT_AURA", "PARTY_MEMBERS_CHANGED", "RAID_ROSTER_UPDATE", "PLAYER_ENTERING_WORLD",
		                     "LEARNED_SPELL_IN_TAB", "PLAYER_REGEN_ENABLED", "UNIT_CONNECTION", "PLAYER_UNGHOST", "PLAYER_ALIVE" }) do
			pcall(self.RegisterEvent, self, e)
		end
		self:SetScript("OnUpdate", function(f, e)   -- on this frame so it runs even while the bar is hidden
			elapsed = elapsed + e
			if elapsed < 0.5 then return end
			elapsed = 0
			if dirty then dirty = false Refresh() end
		end)
		Refresh()
		return
	end
	if event == "PLAYER_REGEN_ENABLED" and pending then Layout() end
	dirty = true
end)

SLASH_SHAGGYBUFFS1 = "/sbuff"
SlashCmdList["SHAGGYBUFFS"] = function(msg)
	msg = (msg or ""):lower()
	if InCombatLockdown() then print("|cff33ff99Shaggy_GroupBuffs|r: try again out of combat.") return end
	if msg == "lock" then
		ShaggyGroupBuffsDB.locked = not ShaggyGroupBuffsDB.locked
		print("|cff33ff99Shaggy_GroupBuffs|r: " .. (ShaggyGroupBuffsDB.locked and "locked" or "unlocked (Shift-drag to move)"))
	elseif msg == "reset" then
		ShaggyGroupBuffsDB.pos = nil
		bar:ClearAllPoints()
		bar:SetPoint("CENTER", UIParent, "CENTER", 0, -180)
	else
		ShaggyGroupBuffsDB.shown = not ShaggyGroupBuffsDB.shown
		Layout()
		print("|cff33ff99Shaggy_GroupBuffs|r: " .. (ShaggyGroupBuffsDB.shown and "shown" or "hidden (/sbuff to show)"))
	end
end

end, ...)
