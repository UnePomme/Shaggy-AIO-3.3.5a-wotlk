Shaggy_Module("MoveAnything", function(...)
--[[
  Shaggy_Move - Window Drag
  Ports BlizzMove's "grab the window and drag it" behaviour into MoveAnything.
  Original BlizzMove (v0.7) by yess. MoveAnything by Skrag, Jason, Vincent and Wagthaa.
  See CREDITS.md.

  - Left-drag a Blizzard window to move it.
  - Ctrl + mouse wheel over the window to scale it (0.5 - 1.5).
  - Positions and scale are stored in MoveAnything's own settings, so the
    MoveAnything frame list shows them and its Reset button restores defaults.
  - /madrag toggles the feature on/off (saved in MADB.windowDragDisabled).

  Loaded last by !Shaggy_Core.toc.
]]

local MovAny = MovAny
if not MovAny then return end

-- [frameToMove] = handler (nil = the frame itself). Handlers are child panels
-- that cover the parent window and would otherwise swallow the mouse.
local WINDOWS = {
	{"CharacterFrame", "PaperDollFrame"},
	{"CharacterFrame", "TokenFrame"},
	{"CharacterFrame", "SkillFrame"},
	{"CharacterFrame", "ReputationFrame"},
	{"CharacterFrame", "PetPaperDollFrameCompanionFrame"},
	{"SpellBookFrame"},
	{"QuestLogFrame"},
	{"FriendsFrame"},
	{"PVPParentFrame"},
	{"LFGParentFrame"},
	{"GameMenuFrame"},
	{"GossipFrame"},
	{"DressUpFrame"},
	{"QuestFrame"},
	{"MerchantFrame"},
	{"HelpFrame"},
	{"ClassTrainerFrame"},
	{"MailFrame"},
	{"BankFrame"},
	{"VideoOptionsFrame"},
	{"InterfaceOptionsFrame"},
	{"LootFrame"},
	{"LFDParentFrame"},
	{"LFRParentFrame"},
	{"TradeFrame"},
}

-- Blizzard load-on-demand UIs: [addon] = { {frameToMove, handler}, ... }
local LOD_WINDOWS = {
	Blizzard_InspectUI      = { {"InspectFrame"} },
	Blizzard_GuildBankUI    = { {"GuildBankFrame"} },
	Blizzard_TradeSkillUI   = { {"TradeSkillFrame"} },
	Blizzard_ItemSocketingUI= { {"ItemSocketingFrame"} },
	Blizzard_BarbershopUI   = { {"BarberShopFrame"} },
	Blizzard_GlyphUI        = { {"SpellBookFrame", "GlyphFrame"} },
	Blizzard_MacroUI        = { {"MacroFrame"} },
	Blizzard_AchievementUI  = { {"AchievementFrame", "AchievementFrameHeader"} },
	Blizzard_TalentUI       = { {"PlayerTalentFrame"} },
	Blizzard_Calendar       = { {"CalendarFrame"} },
	Blizzard_TrainerUI      = { {"ClassTrainerFrame"} },
	Blizzard_BindingUI      = { {"KeyBindingFrame"} },
	Blizzard_AuctionUI      = { {"AuctionFrame"} },
}

local MIN_SCALE, MAX_SCALE = 0.5, 1.5

local function Enabled()
	return MovAny.inited and not (MADB and MADB.windowDragDisabled)
end

-- Can we touch this frame right now?
local function CanInteract(f)
	if not f or not f.GetName or not f:GetName() then return end
	if InCombatLockdown() and MovAny:IsProtected(f) then return end
	-- MoveAnything's own mover is attached: let it handle things.
	if MovAny:GetMoverByFrameName(f:GetName()) then return end
	return true
end

-- Register the frame with MoveAnything and return its option table.
local function GetOpt(f)
	local fn = f:GetName()
	MovAny:AddFrameToMovableList(fn)
	return MovAny:HookFrame(fn, f, true)
end

local function OnDragStart(handler)
	local f = handler.MAWDFrame
	if not Enabled() or not CanInteract(f) then return end
	if not GetOpt(f) then return end
	MovAny:UnlockPoint(f)
	f:SetMovable(true)
	f:StartMoving()
	f.MAWDMoving = true
end

local function OnDragStop(handler)
	local f = handler.MAWDFrame
	if not f or not f.MAWDMoving then return end
	f.MAWDMoving = nil
	f:StopMovingOrSizing()
	-- MoveAnything owns the position, not the client's layout cache.
	if f.SetUserPlaced then f:SetUserPlaced(false) end

	local opt = MovAny:GetFrameOptions(f:GetName(), true)
	if not opt then return end
	local pos = MovAny:GetRelativePoint({"TOPLEFT", "UIParent", "BOTTOMLEFT"}, f, true)
	if pos then
		opt.pos = pos
		MovAny:ApplyPosition(f, opt)
	end
	MovAny:UpdateGUIIfShown()
end

local function OnMouseWheel(handler, dir)
	if not IsControlKeyDown() or not Enabled() then return end
	local f = handler.MAWDFrame
	if not CanInteract(f) or not MovAny:CanBeScaled(f) then return end
	local opt = GetOpt(f)
	if not opt then return end

	local scale = (opt.scale or f:GetScale() or 1) + (dir > 0 and 0.1 or -0.1)
	if scale < MIN_SCALE then scale = MIN_SCALE end
	if scale > MAX_SCALE then scale = MAX_SCALE end
	opt.scale = scale
	MovAny:ApplyScale(f, opt)
	MovAny:UpdateGUIIfShown()
end

local function SetScriptSafe(frame, script, fn)
	if frame:GetScript(script) then
		frame:HookScript(script, fn)
	else
		frame:SetScript(script, fn)
	end
end

local function Attach(fn, hn)
	local f = _G[fn]
	local h = hn and _G[hn] or f
	if not f or not h or h.MAWDFrame then return end
	if not f.EnableMouse or not h.RegisterForDrag then return end

	h.MAWDFrame = f
	f:SetMovable(true)
	h:EnableMouse(true)
	h:RegisterForDrag("LeftButton")
	SetScriptSafe(h, "OnDragStart", OnDragStart)
	SetScriptSafe(h, "OnDragStop", OnDragStop)
	h:EnableMouseWheel(true)
	SetScriptSafe(h, "OnMouseWheel", OnMouseWheel)
end

local function AttachList(list)
	for _, entry in ipairs(list) do
		Attach(entry[1], entry[2])
	end
end

local events = CreateFrame("Frame")
events:RegisterEvent("PLAYER_ENTERING_WORLD")
events:SetScript("OnEvent", function(self, event, arg1)
	if event == "PLAYER_ENTERING_WORLD" then
		self:UnregisterEvent("PLAYER_ENTERING_WORLD")
		AttachList(WINDOWS)
		for addon, list in pairs(LOD_WINDOWS) do
			if IsAddOnLoaded(addon) then
				AttachList(list)
			end
		end
		self:RegisterEvent("ADDON_LOADED")
	elseif event == "ADDON_LOADED" and LOD_WINDOWS[arg1] then
		AttachList(LOD_WINDOWS[arg1])
	end
end)

SLASH_MAWINDOWDRAG1 = "/madrag"
SlashCmdList["MAWINDOWDRAG"] = function()
	MADB.windowDragDisabled = not MADB.windowDragDisabled or nil
	DEFAULT_CHAT_FRAME:AddMessage("MoveAnything window drag: "
		.. (MADB.windowDragDisabled and "|cffff4040off|r" or "|cff40ff40on|r"))
end

end, ...)
