--[[
  Shaggy_Hub - module switches for ChromieAIO (!Shaggy_Core).

  - The "AddOns" button in the Esc menu (or /shub) opens the module window; its "Addon list" button opens ACP.
  - Every module of the pack is listed by group with the size of its code.
    Untick what you don't use (handy on slower PCs), then "Apply & Reload".
  - Choices are saved per character. "Same for all characters" uses one shared list instead.
  - A module that needs another one turns that one on with it.
  - /shub opens the window. /shub reset goes back to the defaults for this character.
  - Addon Control Panel (also in this pack) still switches whole addons you added yourself.
]]

local ADDON = "!Shaggy_Core"
local SETTINGS = "!Shaggy_Core_Settings"

local function Print(msg)
	DEFAULT_CHAT_FRAME:AddMessage("|cff33ff99Shaggy_Hub|r: " .. msg)
end

local list = Shaggy_ModuleList or {}
local byId = {}
for _, m in ipairs(list) do byId[m.id] = m end

------------------------------------------------------------------------
-- State
------------------------------------------------------------------------
local pending = {}     -- id -> true (on) / false (off)

local function SavedOff()
	local c = ShaggyCoreModulesChar
	if c and c.off and not c.useAccount then return c.off end
	if ShaggyCoreModules and ShaggyCoreModules.off then return ShaggyCoreModules.off end
	return nil
end

local function SavedOn(id)
	local off = SavedOff()
	if off then return not off[id] end
	return not byId[id].defaultOff
end

local function LoadPending()
	for _, m in ipairs(list) do pending[m.id] = SavedOn(m.id) end
end

local function UseAccount()
	return ShaggyCoreModulesChar and ShaggyCoreModulesChar.useAccount
end

local function Apply()
	if not IsAddOnLoaded(SETTINGS) then
		Print(SETTINGS .. " is missing or switched off, so choices can't be saved. Turn it on in the addon list.")
		return
	end
	local off = {}
	for _, m in ipairs(list) do
		if not pending[m.id] then off[m.id] = true end
	end
	ShaggyCoreModulesChar = ShaggyCoreModulesChar or {}
	if ShaggyCoreModulesChar.useAccount then
		ShaggyCoreModules = ShaggyCoreModules or {}
		ShaggyCoreModules.off = off
	else
		ShaggyCoreModulesChar.off = off
	end
	Print("Saved. Reloading...")
	ReloadUI()
end

-- turning a module on turns on what it needs; turning one off turns off what needs it
local function SetOn(id, on, seen)
	seen = seen or {}
	if seen[id] then return end
	seen[id] = true
	pending[id] = on
	if on then
		for _, dep in ipairs(byId[id].needs or {}) do SetOn(dep, true, seen) end
		-- modules that draw the same thing can't both be on (DiabolicUI replaces Bartender4 and the unit frames)
		for _, other in ipairs(byId[id].conflicts or {}) do
			if byId[other] and pending[other] then SetOn(other, false, seen) end
		end
		for _, m in ipairs(list) do
			for _, c in ipairs(m.conflicts or {}) do
				if c == id and pending[m.id] then SetOn(m.id, false, seen) end
			end
		end
	else
		for _, m in ipairs(list) do
			for _, dep in ipairs(m.needs or {}) do
				if dep == id then SetOn(m.id, false, seen) end
			end
		end
	end
end

------------------------------------------------------------------------
-- Window
------------------------------------------------------------------------
local ROW_H = 20
local frame, rows, statusText, totalText, accountCheck

local function Changed()
	for _, m in ipairs(list) do
		if pending[m.id] ~= SavedOn(m.id) then return true end
	end
	return false
end

local function Refresh()
	if not frame then return end
	local kb = 0
	for _, r in ipairs(rows) do
		if r.id then
			r.check:SetChecked(pending[r.id])
			if pending[r.id] then kb = kb + (byId[r.id].kb or 0) end
		end
	end
	totalText:SetText(("Switched on: %.1f MB of code"):format(kb / 1024))
	UpdateAddOnMemoryUsage()
	local mem = GetAddOnMemoryUsage(ADDON) or 0
	if Changed() then
		statusText:SetText("|cffffd100Changes not applied yet|r")
	else
		statusText:SetText(("|cff999999Pack memory now: %.1f MB|r"):format(mem / 1024))
	end
	accountCheck:SetChecked(UseAccount())
end

local function Size(kb)
	if kb >= 1024 then return ("%.1f MB"):format(kb / 1024) end
	return ("%d KB"):format(kb + .5)
end

-- measured this session (Shaggy_Modules.lua): load = reading and running its files, start = its Ace3
-- addons starting up, kb = memory while loading
local function Measured(id)
	local stats = Shaggy_ModuleStats and Shaggy_ModuleStats()
	local s = stats and stats[id]
	if not s then return end
	local _, tl = Shaggy_ModuleStats()
	return s.load, s.init + s.enable, (tl and tl.gcPaused) and s.kb or nil
end

local function MsText(ms)
	if ms >= 1000 then return ("%.1f s"):format(ms / 1000) end
	return ("%d ms"):format(ms + .5)
end

local function SizeText(m)
	local load, start, kb = Measured(m.id)
	if not load then return Size(m.kb or 0) end
	if not (Shaggy_ModuleRan and Shaggy_ModuleRan(m.id)) then
		return ("|cff666666off  %s|r"):format(MsText(load))
	end
	local ms = load + start
	local col = ms >= 500 and "|cffff5050" or ms >= 150 and "|cffffd100" or "|cffaaaaaa"
	if not kb then return ("%s%s|r"):format(col, MsText(ms)) end
	return ("%s%s|r  |cffaaaaaa%s|r"):format(col, MsText(ms), Size(kb))
end

-- /shub perf: the slowest and largest modules this session
local function PerfReport()
	local stats, tl = Shaggy_ModuleStats()
	local rows = {}
	for id, s in pairs(stats) do
		rows[#rows + 1] = { id = id, ms = s.load + s.init + s.enable, load = s.load, start = s.init + s.enable, kb = s.kb }
	end
	table.sort(rows, function(a, b) return a.ms > b.ms end)
	Print("Login, measured this session:")
	if tl.files then DEFAULT_CHAT_FRAME:AddMessage(("  pack files: %s, start-up to login: %s, to world: %s"):format(
		MsText(tl.files - tl.start), MsText((tl.login or tl.files) - tl.files), MsText((tl.world or tl.login or tl.files) - tl.start))) end
	for i = 1, math.min(15, #rows) do
		local r = rows[i]
		local name = byId[r.id] and byId[r.id].name or r.id
		DEFAULT_CHAT_FRAME:AddMessage(("  %2d. %s: %s (files %s, start-up %s)%s"):format(i, name, MsText(r.ms), MsText(r.load), MsText(r.start),
			tl.gcPaused and (", " .. Size(r.kb)) or ""))
	end
end

-- /shub perf detail: start-up time of each Ace3 addon and module on its own (without its modules)
local function PerfDetail()
	local _, _, detail = Shaggy_ModuleStats()
	local rows = {}
	for name, d in pairs(detail or {}) do
		local ms = d.init + d.enable
		if ms >= 0.5 then rows[#rows + 1] = { name = name, id = d.id, ms = ms, init = d.init, enable = d.enable } end
	end
	table.sort(rows, function(a, b) return a.ms > b.ms end)
	Print("Start-up per addon / module, measured this session (own time, without its modules):")
	for i = 1, math.min(25, #rows) do
		local r = rows[i]
		local mod = byId[r.id] and byId[r.id].name or r.id
		DEFAULT_CHAT_FRAME:AddMessage(("  %2d. %s (%s): %s (init %s, enable %s)"):format(i, r.name, mod, MsText(r.ms), MsText(r.init), MsText(r.enable)))
	end
end

-- /shub perf files: the slowest files of the pack (needs /shub perf files on, then a /reload)
local function PerfFiles(arg)
	if arg == "on" or arg == "off" then
		ShaggyCoreModules = ShaggyCoreModules or {}
		ShaggyCoreModules.profileFiles = (arg == "on") or nil
		Print("Per-file timing " .. (arg == "on" and "on" or "off") .. " from the next /reload or login.")
		return
	end
	local list = Shaggy_FileStats and Shaggy_FileStats()
	if not list then Print("Per-file timing is off. Type /smm perf files on, then /reload.") return end
	local rows = {}
	for _, r in ipairs(list) do rows[#rows + 1] = r end
	table.sort(rows, function(a, b) return a.before + a.run > b.before + b.run end)
	local total = 0
	for _, r in ipairs(rows) do total = total + r.before + r.run end
	Print(("Slowest files this session (%d files, %s in all; \"before\" = reading/compiling it and any XML just before it):"):format(#rows, MsText(total)))
	for i = 1, math.min(30, #rows) do
		local r = rows[i]
		local mod = byId[r.id] and byId[r.id].name or r.id
		DEFAULT_CHAT_FRAME:AddMessage(("  %2d. %s: %s (before %s, run %s) [%s]"):format(i, r.file, MsText(r.before + r.run), MsText(r.before), MsText(r.run), mod))
	end
end

local function BuildFrame()
	frame = CreateFrame("Frame", "ShaggyHubFrame", UIParent)
	frame:SetWidth(420)
	frame:SetHeight(520)
	frame:SetPoint("CENTER")
	frame:SetFrameStrata("DIALOG")
	frame:SetToplevel(true)
	frame:EnableMouse(true)
	frame:SetMovable(true)
	frame:SetClampedToScreen(true)
	frame:RegisterForDrag("LeftButton")
	frame:SetScript("OnDragStart", frame.StartMoving)
	frame:SetScript("OnDragStop", frame.StopMovingOrSizing)
	frame:SetBackdrop({
		bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background",
		edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
		tile = true, tileSize = 32, edgeSize = 32,
		insets = { left = 11, right = 12, top = 12, bottom = 11 },
	})
	frame:Hide()
	tinsert(UISpecialFrames, "ShaggyHubFrame")

	local header = frame:CreateTexture(nil, "ARTWORK")
	header:SetTexture("Interface\\DialogFrame\\UI-DialogBox-Header")
	header:SetWidth(256); header:SetHeight(64)
	header:SetPoint("TOP", 0, 12)
	local title = frame:CreateFontString(nil, "ARTWORK", "GameFontNormal")
	title:SetPoint("TOP", header, "TOP", 0, -14)
	title:SetText("Shaggy_Hub")

	local sub = frame:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
	sub:SetPoint("TOP", 0, -30)
	sub:SetText("Modules for this character (time and memory measured this login)")

	local scroll = CreateFrame("ScrollFrame", "ShaggyHubScroll", frame, "UIPanelScrollFrameTemplate")
	scroll:SetPoint("TOPLEFT", 20, -48)
	scroll:SetPoint("BOTTOMRIGHT", -40, 124)
	local child = CreateFrame("Frame", nil, scroll)
	child:SetWidth(350)
	scroll:SetScrollChild(child)

	rows = {}
	local y, lastCat = 0, nil
	for _, m in ipairs(list) do
		if m.cat ~= lastCat then
			lastCat = m.cat
			local h = child:CreateFontString(nil, "ARTWORK", "GameFontNormal")
			h:SetPoint("TOPLEFT", 2, -y - 4)
			h:SetText(m.cat)
			rows[#rows + 1] = { header = h }
			y = y + ROW_H + 2
		end
		local cb = CreateFrame("CheckButton", nil, child, "UICheckButtonTemplate")
		cb:SetWidth(22); cb:SetHeight(22)
		cb:SetPoint("TOPLEFT", 8, -y)
		local label = cb:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
		label:SetPoint("LEFT", cb, "RIGHT", 2, 0)
		local text = m.name
		if m.needs and #m.needs > 0 then
			local n = {}
			for _, d in ipairs(m.needs) do n[#n + 1] = byId[d] and byId[d].name or d end
			text = text .. " |cff999999(needs " .. table.concat(n, ", ") .. ")|r"
		end
		if m.note then text = text .. " |cffff7f3f" .. m.note .. "|r" end
		if m.conflicts and #m.conflicts > 0 then
			local n = {}
			for _, d in ipairs(m.conflicts) do n[#n + 1] = byId[d] and byId[d].name:gsub(" %(.*%)", "") or d end
			m.desc = (m.desc or "") .. "|n|cffff7f3fTurning it on switches off: " .. table.concat(n, ", ") .. "|r"
		end
		label:SetText(text)
		local size = child:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
		size:SetPoint("TOPRIGHT", child, "TOPRIGHT", -4, -y - 5)
		size:SetText(SizeText(m))
		local id = m.id
		cb:SetScript("OnClick", function(self)
			SetOn(id, self:GetChecked() and true or false)
			Refresh()
		end)
		cb:SetScript("OnEnter", function(self)
			GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
			GameTooltip:AddLine(m.name)
			if m.desc then GameTooltip:AddLine(m.desc, 1, 1, 1, true) end
			local load, start, kb = Measured(m.id)
			if load then
				GameTooltip:AddLine(" ")
				if Shaggy_ModuleRan and Shaggy_ModuleRan(m.id) then
					GameTooltip:AddDoubleLine("Loading its files", MsText(load), .8, .8, .8, 1, 1, 1)
					GameTooltip:AddDoubleLine("Starting up", MsText(start), .8, .8, .8, 1, 1, 1)
					if kb then GameTooltip:AddDoubleLine("Memory while loading", Size(kb), .8, .8, .8, 1, 1, 1) end
				else
					GameTooltip:AddDoubleLine("Off: still read at login", MsText(load), .6, .6, .6, .6, .6, .6)
				end
				GameTooltip:AddDoubleLine("Code size", Size(m.kb or 0), .6, .6, .6, .6, .6, .6)
			end
			GameTooltip:Show()
		end)
		cb:SetScript("OnLeave", function() GameTooltip:Hide() end)
		rows[#rows + 1] = { id = id, check = cb }
		y = y + ROW_H
	end
	child:SetHeight(y + 4)

	totalText = frame:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
	totalText:SetPoint("BOTTOMLEFT", 24, 104)

	accountCheck = CreateFrame("CheckButton", "ShaggyHubAccount", frame, "UICheckButtonTemplate")
	accountCheck:SetWidth(22); accountCheck:SetHeight(22)
	accountCheck:SetPoint("BOTTOMLEFT", 20, 72)
	_G[accountCheck:GetName() .. "Text"]:SetText("Same for all characters")
	accountCheck:SetScript("OnClick", function(self)
		ShaggyCoreModulesChar = ShaggyCoreModulesChar or {}
		ShaggyCoreModulesChar.useAccount = self:GetChecked() and true or nil
		LoadPending()
		Refresh()
	end)

	local function Button(name, text, w, point, x, yy, fn)
		local b = CreateFrame("Button", name, frame, "UIPanelButtonTemplate")
		b:SetWidth(w); b:SetHeight(22)
		b:SetPoint(point, x, yy)
		b:SetText(text)
		b:SetScript("OnClick", fn)
		return b
	end
	Button("ShaggyHubAllOn", "All on", 70, "BOTTOMRIGHT", -176, 46, function()
		for _, m in ipairs(list) do pending[m.id] = not m.defaultOff end
		Refresh()
	end)
	Button("ShaggyHubAllOff", "All off", 70, "BOTTOMRIGHT", -102, 46, function()
		for _, m in ipairs(list) do pending[m.id] = false end
		Refresh()
	end)
	Button("ShaggyHubUndo", "Undo", 70, "BOTTOMRIGHT", -28, 46, function()
		LoadPending()
		Refresh()
	end)

	statusText = frame:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
	statusText:SetPoint("BOTTOMRIGHT", -28, 78)
	statusText:SetJustifyH("RIGHT")

	Button("ShaggyHubApply", "Apply & Reload", 130, "BOTTOMLEFT", 20, 18, Apply)
	-- whole addons (yours, or the pack's separate ones) are still switched in Addon Control Panel
	if ACP_AddonList then
		Button("ShaggyHubACP", "Addon list", 100, "BOTTOM", 18, 18, function()
			frame:Hide()
			ShowUIPanel(ACP_AddonList)
		end)
	end
	Button("ShaggyHubClose", CLOSE, 100, "BOTTOMRIGHT", -20, 18, function() frame:Hide() end)
	if Shaggy_Profile then
		local b = Button("ShaggyHubProfile", "Shaggy AIO layout", 130, "BOTTOMLEFT", 20, 46, function() Shaggy_Profile.Apply() end)
		b:SetScript("OnEnter", function(self)
			GameTooltip:SetOwner(self, "ANCHOR_TOP")
			GameTooltip:AddLine("Shaggy AIO layout")
			GameTooltip:AddLine("Switch this character to the pack's default layout and settings. New characters start on it by themselves. Also /shub profile.", 1, 1, 1, true)
			GameTooltip:Show()
		end)
		b:SetScript("OnLeave", function() GameTooltip:Hide() end)
	end

	frame:SetScript("OnShow", function()
		LoadPending()
		Refresh()
	end)
end

local function ToggleFrame()
	if not frame then BuildFrame() end
	if frame:IsShown() then frame:Hide() else frame:Show() end
end

------------------------------------------------------------------------
-- Esc (game) menu: the "AddOns" button (from ACP) opens the Hub; without ACP the Hub gets its own button
------------------------------------------------------------------------
local function AddGameMenuButton()
	if GameMenuButtonAddOns then
		GameMenuButtonAddOns:SetScript("OnClick", function()
			PlaySound("igMainMenuOption")
			HideUIPanel(GameMenuFrame)
			ToggleFrame()
		end)
		return
	end
	if GameMenuButtonShaggyHub or not GameMenuButtonLogout then return end
	local btn = CreateFrame("Button", "GameMenuButtonShaggyHub", GameMenuFrame, "GameMenuButtonTemplate")
	btn:SetText("Shaggy_Hub")
	local p, rel, rp, x, y = GameMenuButtonLogout:GetPoint(1)
	btn:SetPoint(p, rel, rp, x, y)
	GameMenuButtonLogout:ClearAllPoints()
	GameMenuButtonLogout:SetPoint("TOP", btn, "BOTTOM", 0, -1)
	GameMenuFrame:SetHeight(GameMenuFrame:GetHeight() + btn:GetHeight() + 1)
	btn:SetScript("OnClick", function()
		PlaySound("igMainMenuOption")
		HideUIPanel(GameMenuFrame)
		ToggleFrame()
	end)
end

-- the old Shaggy sets in ACP's Sets menu pointed at packs that no longer exist
local function ClearOldACPSets()
	if not ACP_Data or not ACP_Data.AddonSet or ACP_Data.ShaggyHubSeeded == "modules" then return end
	for i = 1, 10 do
		local s = ACP_Data.AddonSet[i]
		if s and s.shaggy then ACP_Data.AddonSet[i] = {} end
	end
	ACP_Data.ShaggyHubSeeded = "modules"
end

local events = CreateFrame("Frame")
events:RegisterEvent("PLAYER_LOGIN")
events:SetScript("OnEvent", function()
	AddGameMenuButton()
	ClearOldACPSets()
	-- the pack can't work without its settings addon being enabled next time
	if GetAddOnInfo(SETTINGS) and not IsAddOnLoaded(SETTINGS) then EnableAddOn(SETTINGS) end
end)

-- /smm perf (and /smm perf detail) run the same reports; if the minimap-buttons module (which owns /smm)
-- is switched off, the Hub takes /smm for them
local hubSlash = CreateFrame("Frame")
hubSlash:RegisterEvent("PLAYER_LOGIN")
hubSlash:SetScript("OnEvent", function()
	if not SlashCmdList["SHAGGYMINIMAP"] then
		SLASH_SHAGGYMINIMAP1 = "/smm"
		SlashCmdList["SHAGGYMINIMAP"] = function(msg)
			msg = (msg or ""):lower():gsub("^%s+", "")
			if msg:match("^perf") then SlashCmdList["SHAGGYHUB"](msg)
			else Print("/smm perf - login times, /smm perf detail - start-up per addon, /smm perf files - slowest files") end
		end
	end
end)

SLASH_SHAGGYHUB1 = "/shub"
SlashCmdList["SHAGGYHUB"] = function(msg)
	msg = (msg or ""):lower()
	if msg == "profile" or msg == "layout" then
		if Shaggy_Profile then Shaggy_Profile.Apply() end
	elseif msg == "perf" then
		PerfReport()
	elseif msg == "perf detail" then
		PerfDetail()
	elseif msg:match("^perf files") then
		PerfFiles(msg:match("^perf files%s+(%a+)"))
	elseif msg == "reset" then
		ShaggyCoreModulesChar = nil
		Print("This character is back to the default modules. /reload to apply.")
		if frame and frame:IsShown() then frame:Hide(); frame:Show() end
	else
		ToggleFrame()
	end
end
