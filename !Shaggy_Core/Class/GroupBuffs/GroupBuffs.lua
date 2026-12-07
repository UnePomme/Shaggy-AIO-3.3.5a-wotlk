Shaggy_Module("GroupBuffs", function(...)
--[[
  Shaggy_GroupBuffs - part of !Shaggy_Core (ChromieAIO).
  New code by Shaggy, in the spirit of PallyPower: a small bar with one button per group buff
  your class knows, showing how many group members are missing it.

    Left-click   cast the group version (Arcane Brilliance, Prayer of Fortitude, Gift of the Wild...)
                 or, for shouts/Horn of Winter, the buff itself.
    Right-click  cast the single version on the first member in range who is missing it.
    Shift-drag   move the bar.      /sbuff  show/hide      /sbuff lock  lock/unlock      /sbuff reset
                 /sbuff attach  attach to / detach from the PallyPower frame

  When PallyPower is on, the buttons sit in the PallyPower frame by default: anchored to its red drag
  handle (move them with it), in PallyPower's button size, skin and colours (green = everyone has it,
  yellow = some are missing it, red = everyone is missing it).

  Hunters (aspects), mages (armors) and warlocks (Demon Skin / Demon Armor / Fel Armor) get a button that
  works like PallyPower's aura button: click casts the picked one (click again to turn it off), the mouse
  wheel picks another; green = active, red = not.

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
		-- armor picker: Molten, Mage, Ice, Frost
		{ aspect = true, key = "armor", label = "Armor", list = { 30482, 6117, 7302, 168 } },
	},
	WARLOCK = {
		-- armor picker: Fel Armor, Demon Armor, Demon Skin
		{ aspect = true, key = "armor", label = "Armor", list = { 28176, 706, 687 } },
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
	HUNTER = {
		-- aspect picker: Dragonhawk, Hawk, Viper, Monkey, Cheetah, Pack, Beast, Wild
		{ aspect = true, key = "aspect", label = "Aspect", list = { 61846, 13165, 34074, 13163, 5118, 13159, 13161, 20043 } },
	},
}
-- "aspect = true" buttons work like PallyPower's aura button: the list is the order the mouse wheel steps
-- through (only spells you know are used); the pick is saved per character under ShaggyGroupBuffsDB[key]

local _, CLASS = UnitClass("player")
local defs = BUFFS[CLASS]
if not defs then return end   -- paladin (PallyPower), rogue, shaman: nothing to do

local function Name(id) return id and (GetSpellInfo(id)) end
local function Known(id)
	local n = Name(id)
	return n and GetSpellInfo(n) ~= nil   -- name lookups only answer for spells in your spellbook
end

local function KnownAspects(def)
	local list = {}
	for _, id in ipairs(def.list) do if Known(id) then list[#list + 1] = id end end
	return list
end
-- the one picked with the mouse wheel (or the first one you know)
local function CurrentAspect(def)
	local list = KnownAspects(def)
	local want = ShaggyGroupBuffsDB and ShaggyGroupBuffsDB[def.key]
	for _, id in ipairs(list) do if id == want then return id end end
	return list[1]
end
local function AspectActive(id)
	local n = Name(id)
	return n and UnitAura("player", n) ~= nil
end
-- out of combat a click turns the aspect off when it is already on; in combat the button can't change
-- (Blizzard rule), so there it always casts
local function SetAspectAction(b, forCombat)
	local id = b.aspectID
	if not id then return end
	local n = Name(id)
	b:SetAttribute("type", "macro")
	b:SetAttribute("macrotext", (not forCombat and AspectActive(id)) and ("/cancelaura " .. n) or ("/cast " .. n))
end

local Refresh   -- set further down

-- the PallyPower frame to sit in, or nil (PallyPower off/missing, or /sbuff attach turned it off)
local function PP()
	if ShaggyGroupBuffsDB and ShaggyGroupBuffsDB.detached then return end
	if not (Shaggy_ModuleIsOn and Shaggy_ModuleIsOn("PallyPower")) then return end
	local pp = _G.PallyPower
	if pp and pp.opt and pp.opt.display and _G.PallyPowerFrame then return pp end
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
	b.icon:SetTexture(select(3, GetSpellInfo(def.aspect and def.list[1] or def.self or def.group or def.single)))
	b:SetNormalTexture("Interface\\Buttons\\UI-Quickslot2")
	b:GetNormalTexture():ClearAllPoints()
	b:GetNormalTexture():SetPoint("CENTER")
	b:GetNormalTexture():SetWidth(62) b:GetNormalTexture():SetHeight(62)
	b:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square", "ADD")
	b.count = b:CreateFontString(nil, "OVERLAY", "NumberFontNormalLarge")
	b.count:SetPoint("BOTTOMRIGHT", -2, 2)
	b.ppIcon = b:CreateTexture(nil, "ARTWORK")
	b.ppIcon:SetTexture(b.icon:GetTexture())
	b.ppIcon:Hide()
	b:SetScript("OnDragStart", function()
		if bar.attached then return end   -- moved with PallyPower's drag handle
		if IsShiftKeyDown() and not ShaggyGroupBuffsDB.locked then bar:StartMoving() end
	end)
	b:SetScript("OnDragStop", function()
		if bar.attached then return end
		bar:StopMovingOrSizing()
		local p, _, rp, x, y = bar:GetPoint()
		ShaggyGroupBuffsDB.pos = { p, rp, x, y }
	end)
	if def.aspect then
		-- like PallyPower's aura button: the mouse wheel picks the aspect / armor
		b:EnableMouseWheel(true)
		b:SetScript("OnMouseWheel", function(self, delta)
			if InCombatLockdown() then return end
			local list = KnownAspects(self.def)
			if #list == 0 then return end
			local cur, i = CurrentAspect(self.def), 1
			for j, id in ipairs(list) do if id == cur then i = j end end
			i = i + (delta < 0 and 1 or -1)
			if i > #list then i = 1 elseif i < 1 then i = #list end
			ShaggyGroupBuffsDB[self.def.key] = list[i]
			Refresh()
			if GameTooltip:IsOwned(self) then self:GetScript("OnEnter")(self) end
		end)
	end
	b:SetScript("OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
		local d = self.def
		if d.aspect then
			local id = self.aspectID
			GameTooltip:AddLine(id and Name(id) or d.label)
			if id and AspectActive(id) then GameTooltip:AddLine("Active", 0.3, 1, 0.3) else GameTooltip:AddLine("Not active", 1, 0.3, 0.3) end
			GameTooltip:AddLine("Click: cast (click again to turn it off)", 0.7, 0.7, 0.7)
			GameTooltip:AddLine("Mouse wheel: pick another " .. strlower(d.label), 0.7, 0.7, 0.7)
			GameTooltip:AddLine("In combat a click always casts (buttons can't change in combat)", 0.5, 0.5, 0.5)
			GameTooltip:AddLine(bar.attached and "Move with the PallyPower drag handle" or "Shift-drag to move", 0.5, 0.5, 0.5)
			GameTooltip:Show()
			return
		end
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
		GameTooltip:AddLine(bar.attached and "Move with the PallyPower drag handle" or "Shift-drag to move", 0.5, 0.5, 0.5)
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
		if b:IsShown() and b.def.aspect then
			local on = b.aspectID and AspectActive(b.aspectID)
			b.missing = nil
			b.count:SetText("")
			local pp = bar.attached and PP()
			if pp then
				local c = on and pp.opt.cBuffGood or pp.opt.cBuffNeedAll
				if c then b:SetBackdropColor(c.r, c.g, c.b, c.t) end
			else
				b.icon:SetDesaturated(not on)
				b.icon:SetAlpha(on and 1 or 0.6)
			end
		elseif b:IsShown() then
			local missing = {}
			for _, u in ipairs(units) do
				if UnitExists(u) and UnitIsConnected(u) and not UnitIsDeadOrGhost(u) and UnitIsVisible(u)
				   and not Covered(u, b.def.have) then
					missing[#missing + 1] = u
				end
			end
			b.missing = missing
			b.count:SetText(#missing > 0 and #missing or "")
			local pp = bar.attached and PP()
			if pp then
				-- PallyPower's colours: everyone has it / some missing / everyone missing
				local c = (#missing == 0 and pp.opt.cBuffGood) or (#missing >= #units and pp.opt.cBuffNeedAll) or pp.opt.cBuffNeedSome
				if c then b:SetBackdropColor(c.r, c.g, c.b, c.t) end
				b.ppIcon:SetDesaturated(nil)
			else
				b.icon:SetDesaturated(#missing == 0)
				b.icon:SetAlpha(#missing == 0 and 0.5 or 1)
			end
		end
	end
end

-- Right-click target and visible buttons can only be set out of combat.
local function Layout()
	if InCombatLockdown() then pending = true return end
	pending = nil
	local pp = PP()
	-- attach to / detach from the PallyPower frame (allowed out of combat only, like the rest of this)
	if pp then
		if not bar.attached then
			bar.attached = true
			bar:SetParent(PallyPowerFrame)
			bar:ClearAllPoints()
			bar:SetPoint("CENTER", PallyPowerFrame, "CENTER", 0, 0)
		end
	elseif bar.attached then
		bar.attached = nil
		bar:SetParent(UIParent)
		bar:SetScale(1)
		local p = ShaggyGroupBuffsDB.pos
		bar:ClearAllPoints()
		if p then bar:SetPoint(p[1], UIParent, p[2], p[3], p[4]) else bar:SetPoint("CENTER", UIParent, "CENTER", 0, -180) end
	end
	-- PallyPower's button size, skin and stacking direction (rows grow the way its Auto/Seal/Aura buttons do)
	local w, h, step, anchor, backdrop = 36, 36, 40, "LEFT", nil
	if pp then
		local o = pp.opt.display
		w, h = o.buttonWidth or 100, o.buttonHeight or 34
		local gap = o.gapping or 2
		local align = o.alignClassButtons
		if align == "3" then anchor, step = "TOPRIGHT", -(h + gap)
		elseif align == "7" then anchor, step = "BOTTOMRIGHT", h + gap
		elseif align == "9" then anchor, step = "BOTTOMLEFT", h + gap
		else anchor, step = "TOPLEFT", -(h + gap) end
		backdrop = { bgFile = pp.Skins and pp.Skins[pp.opt.skin] or [[Interface\Tooltips\UI-Tooltip-Background]],
			edgeFile = o.edges and pp.Edge or nil, tile = false, tileSize = 8, edgeSize = 8,
			insets = { left = 0, right = 0, top = 0, bottom = 0 } }
	end
	local shown, x = 0, 0
	for _, b in ipairs(buttons) do
		local d = b.def
		local spell = d.self or d.single
		if d.aspect then b.aspectID = CurrentAspect(d) end
		if (d.aspect and b.aspectID) or (not d.aspect and Known(spell)) then
			if d.aspect then
				local icon = select(3, GetSpellInfo(b.aspectID))
				b.icon:SetTexture(icon)
				b.ppIcon:SetTexture(icon)
				SetAspectAction(b)
			elseif d.self then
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
			if pp then
				-- a PallyPower-style row: skinned backdrop, icon on the left, missing count on the right
				b:SetWidth(w) b:SetHeight(h)
				b:SetBackdrop(backdrop)
				b:GetNormalTexture():SetAlpha(0)
				b.icon:Hide()
				b.ppIcon:ClearAllPoints()
				b.ppIcon:SetPoint("LEFT", b, "LEFT", 4, 0)
				b.ppIcon:SetWidth(h - 8) b.ppIcon:SetHeight(h - 8)
				b.ppIcon:Show()
				b.count:ClearAllPoints()
				b.count:SetPoint("RIGHT", b, "RIGHT", -6, 0)
				b:SetPoint(anchor, bar, "CENTER", 0, shown * step)
			else
				b:SetWidth(36) b:SetHeight(36)
				b:SetBackdrop(nil)
				b:GetNormalTexture():SetAlpha(1)
				b.ppIcon:Hide()
				b.icon:Show()
				b.icon:SetDesaturated(nil) b.icon:SetAlpha(1)
				b.count:ClearAllPoints()
				b.count:SetPoint("BOTTOMRIGHT", -2, 2)
				b:SetPoint("LEFT", bar, "LEFT", x, 0)
			end
			x = x + 40
			b:Show()
			shown = shown + 1
		else
			b:Hide()
		end
	end
	if pp then bar:SetWidth(1) bar:SetHeight(1) else bar:SetWidth(math.max(x, 40)) bar:SetHeight(40) end
	if shown > 0 and ShaggyGroupBuffsDB.shown then bar:Show() else bar:Hide() end
end

Refresh = function()
	Layout()   -- re-picks the right-click target and the style; skipped (queued) in combat
	Counts()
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
		                     "LEARNED_SPELL_IN_TAB", "PLAYER_REGEN_ENABLED", "PLAYER_REGEN_DISABLED", "UNIT_CONNECTION", "PLAYER_UNGHOST", "PLAYER_ALIVE" }) do
			pcall(self.RegisterEvent, self, e)
		end
		self:SetScript("OnUpdate", function(f, e)   -- on this frame so it runs even while the bar is hidden
			elapsed = elapsed + e
			if elapsed < 0.5 then return end
			elapsed = 0
			if dirty then dirty = false Refresh() end
		end)
		-- follow PallyPower when its size, spacing, alignment or skin changes
		local pp = _G.PallyPower
		if pp and pp.UpdateLayout then hooksecurefunc(pp, "UpdateLayout", function() dirty = true end) end
		if pp and pp.ApplySkin then hooksecurefunc(pp, "ApplySkin", function() dirty = true end) end
		Refresh()
		return
	end
	if event == "PLAYER_REGEN_DISABLED" then
		-- last moment the aspect button may change before combat: make it a plain cast
		for _, b in ipairs(buttons) do if b.def.aspect and b:IsShown() then SetAspectAction(b, true) end end
		return
	end
	if event == "PLAYER_REGEN_ENABLED" and pending then Layout() Counts() end
	dirty = true
end)

SLASH_SHAGGYBUFFS1 = "/sbuff"
SlashCmdList["SHAGGYBUFFS"] = function(msg)
	msg = (msg or ""):lower()
	if InCombatLockdown() then print("|cff33ff99Shaggy_GroupBuffs|r: try again out of combat.") return end
	if msg == "lock" then
		ShaggyGroupBuffsDB.locked = not ShaggyGroupBuffsDB.locked
		print("|cff33ff99Shaggy_GroupBuffs|r: " .. (ShaggyGroupBuffsDB.locked and "locked" or "unlocked (Shift-drag to move)"))
	elseif msg == "attach" then
		ShaggyGroupBuffsDB.detached = not ShaggyGroupBuffsDB.detached
		Refresh()
		print("|cff33ff99Shaggy_GroupBuffs|r: " .. (ShaggyGroupBuffsDB.detached and "detached from PallyPower (Shift-drag to move)" or "attached to the PallyPower frame"))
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
