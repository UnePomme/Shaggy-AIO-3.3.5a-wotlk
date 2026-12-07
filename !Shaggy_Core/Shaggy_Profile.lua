--[[
	ChromieAIO: the "Shaggy AIO" profile system.

	Shaggy_ProfileData.lua holds the pack's default layout and settings. This file hands them out:
	  * a fresh install gets them: any of those saved settings that don't exist yet are filled in
	    (module switches, bars, unit frames, HealBot skins, bags, nameplates, chat windows...);
	  * addons with profiles (Bartender4, Quartz, Postal, Prat...) get a "Shaggy AIO" profile, and a
	    character that has never used that addon starts on it - existing characters keep their own;
	  * /shub profile (or the "Shaggy AIO layout" button in the Hub) switches the current character
	    to it on purpose;
	  * the first time each character logs in with the pack, it is asked once whether to switch
	    (remembered in ShaggyCoreCharDB.aioAsked), first and on top of everything else.

	Timing: !Shaggy_Core's own saved settings arrive just before its ADDON_LOADED, and the part kept
	by !Shaggy_Core_Settings is handed back by Shaggy_SavedFix.lua in the first ADDON_LOADED handler.
	This file's handler is created right after that one, so it runs before any addon reads its settings.
]]
local P = Shaggy_ProfileDefaults
if not P or Shaggy_Profile then return end
local NAME = P.name

local function Copy(t)
	if type(t) ~= "table" then return t end
	local c = {}
	for k, v in pairs(t) do c[k] = Copy(v) end
	return c
end

-- module switches are read while the pack loads, so a fresh install gets them right now
if ShaggyCoreModules == nil and P.sv.ShaggyCoreModulesChar and not (ShaggyCoreModulesChar and ShaggyCoreModulesChar.off) then
	ShaggyCoreModules = { off = Copy(P.sv.ShaggyCoreModulesChar.data.off or {}) }
end

local function CharKey()
	return (UnitName("player") or "?") .. " - " .. (GetRealmName() or "?")
end

-- an addon with profiles: add the Shaggy AIO profile; start this character on it if the addon has never
-- seen this character (or switch = true)
local function SeedAce(name, e, switch)
	local sv = _G[name]
	if type(sv) ~= "table" then sv = {} _G[name] = sv end
	local key = CharKey()
	sv.profiles = sv.profiles or {}
	if sv.profiles[NAME] == nil then sv.profiles[NAME] = Copy(e.profile or {}) end
	sv.profileKeys = sv.profileKeys or {}
	local use = switch or sv.profileKeys[key] == nil
	if use then sv.profileKeys[key] = NAME end
	for ns, p in pairs(e.namespaces or {}) do
		sv.namespaces = sv.namespaces or {}
		local n = sv.namespaces[ns]
		if type(n) ~= "table" then n = {} sv.namespaces[ns] = n end
		n.profiles = n.profiles or {}
		if n.profiles[NAME] == nil then n.profiles[NAME] = Copy(p) end
		if use then
			n.profileKeys = n.profileKeys or {}
			n.profileKeys[key] = NAME
		end
	end
end

local function Seed(when, switch)
	for name, e in pairs(P.sv) do
		if e.when == when then
			if e.kind == "ace" then
				SeedAce(name, e, switch)
			elseif e.kind == "raw" then
				if _G[name] == nil or switch then _G[name] = Copy(e.data) end
			end
		end
	end
end

local f = CreateFrame("Frame")
f:RegisterEvent("ADDON_LOADED")
f:SetScript("OnEvent", function(self, event, addon)
	if addon == "!Shaggy_Core" then
		Seed("settings") Seed("core")
	elseif addon == "!Shaggy_Quests" then
		Seed("quests")
		self:UnregisterEvent("ADDON_LOADED")
	end
end)

-- switch this character to the Shaggy AIO layout (addons with profiles switch profile; the others get
-- the Shaggy AIO settings in place of their own), then reload
Shaggy_GitHubURL = Shaggy_GitHubURL or "https://github.com/UnePomme"

StaticPopupDialogs["SHAGGY_AIO_PROFILE"] = {
	text = "Switch this character to the |cffffd100Shaggy AIO|r layout?\n\nAddons with profiles switch to the \"Shaggy AIO\" profile (your own profiles are kept). Addons without profiles (HealBot skins, bags, nameplates, MoveAnything...) get the Shaggy AIO settings instead of yours.\n\nThe interface reloads.\n\n|cff999999You can do this any time later with the \"Shaggy AIO layout\" button in the Shaggy Hub, or /shub profile.|r\n\nIf you run into problems, please report them at (Ctrl+C to copy):",
	button1 = YES, button2 = NO,
	hasEditBox = 1,
	-- the box only holds the link to copy: Enter does not accept, typing does not change it
	EditBoxOnEnterPressed = function(self) self:HighlightText() end,
	EditBoxOnEscapePressed = function(self) self:GetParent():Hide() end,
	EditBoxOnTextChanged = function(self)
		if self:GetText() ~= Shaggy_GitHubURL then self:SetText(Shaggy_GitHubURL) self:HighlightText() end
	end,
	OnAccept = function()
		Seed("settings", true) Seed("core", true) Seed("quests", true)
		ReloadUI()
	end,
	timeout = 0, whileDead = 1, hideOnEscape = 1,
	-- on top of every other window and popup (the popup frames are shared, so put them back afterwards)
	OnShow = function(self)
		self.shaggyStrata = self.shaggyStrata or self:GetFrameStrata()
		self:SetFrameStrata("FULLSCREEN_DIALOG")
		self:Raise()
		local eb = _G[self:GetName() .. "EditBox"]
		if eb then
			self.shaggyEBWidth = self.shaggyEBWidth or eb:GetWidth()
			eb:SetWidth(240)
			eb:SetText(Shaggy_GitHubURL)
			eb:HighlightText()
		end
	end,
	OnHide = function(self)
		if self.shaggyStrata then self:SetFrameStrata(self.shaggyStrata) end
		local eb = _G[self:GetName() .. "EditBox"]
		if eb then
			eb:SetText("")
			if self.shaggyEBWidth then eb:SetWidth(self.shaggyEBWidth) end
		end
	end,
}

-- ask once per character, the moment the first login with the pack finishes (before any other popup)
local ask = CreateFrame("Frame")
ask:RegisterEvent("PLAYER_LOGIN")
ask:SetScript("OnEvent", function(self)
	self:UnregisterEvent("PLAYER_LOGIN")
	ShaggyCoreCharDB = ShaggyCoreCharDB or {}
	if ShaggyCoreCharDB.aioAsked then return end
	ShaggyCoreCharDB.aioAsked = true
	StaticPopup_Show("SHAGGY_AIO_PROFILE")
end)

Shaggy_Profile = {
	name = NAME,
	Apply = function() StaticPopup_Show("SHAGGY_AIO_PROFILE") end,
}
