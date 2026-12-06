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
	sub:SetText("Modules for this character (size = code read at login)")

	local scroll = CreateFrame("ScrollFrame", "ShaggyHubScroll", frame, "UIPanelScrollFrameTemplate")
	scroll:SetPoint("TOPLEFT", 20, -48)
	scroll:SetPoint("BOTTOMRIGHT", -40, 112)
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
		size:SetText(Size(m.kb or 0))
		local id = m.id
		cb:SetScript("OnClick", function(self)
			SetOn(id, self:GetChecked() and true or false)
			Refresh()
		end)
		cb:SetScript("OnEnter", function(self)
			if not m.desc then return end
			GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
			GameTooltip:AddLine(m.name)
			GameTooltip:AddLine(m.desc, 1, 1, 1, true)
			GameTooltip:Show()
		end)
		cb:SetScript("OnLeave", function() GameTooltip:Hide() end)
		rows[#rows + 1] = { id = id, check = cb }
		y = y + ROW_H
	end
	child:SetHeight(y + 4)

	totalText = frame:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
	totalText:SetPoint("BOTTOMLEFT", 24, 92)

	accountCheck = CreateFrame("CheckButton", "ShaggyHubAccount", frame, "UICheckButtonTemplate")
	accountCheck:SetWidth(22); accountCheck:SetHeight(22)
	accountCheck:SetPoint("BOTTOMLEFT", 20, 66)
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
	Button("ShaggyHubAllOn", "All on", 80, "BOTTOMRIGHT", -196, 68, function()
		for _, m in ipairs(list) do pending[m.id] = not m.defaultOff end
		Refresh()
	end)
	Button("ShaggyHubAllOff", "All off", 80, "BOTTOMRIGHT", -112, 68, function()
		for _, m in ipairs(list) do pending[m.id] = false end
		Refresh()
	end)
	Button("ShaggyHubUndo", "Undo", 80, "BOTTOMRIGHT", -28, 68, function()
		LoadPending()
		Refresh()
	end)

	statusText = frame:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
	statusText:SetPoint("BOTTOM", 0, 48)

	Button("ShaggyHubApply", "Apply & Reload", 130, "BOTTOMLEFT", 20, 18, Apply)
	-- whole addons (yours, or the pack's separate ones) are still switched in Addon Control Panel
	if ACP_AddonList then
		Button("ShaggyHubACP", "Addon list", 100, "BOTTOM", 18, 18, function()
			frame:Hide()
			ShowUIPanel(ACP_AddonList)
		end)
	end
	Button("ShaggyHubClose", CLOSE, 100, "BOTTOMRIGHT", -20, 18, function() frame:Hide() end)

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

SLASH_SHAGGYHUB1 = "/shub"
SlashCmdList["SHAGGYHUB"] = function(msg)
	msg = (msg or ""):lower()
	if msg == "reset" then
		ShaggyCoreModulesChar = nil
		Print("This character is back to the default modules. /reload to apply.")
		if frame and frame:IsShown() then frame:Hide(); frame:Show() end
	else
		ToggleFrame()
	end
end
