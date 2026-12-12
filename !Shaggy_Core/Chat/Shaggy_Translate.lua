Shaggy_Module("Translate", function(...)
--[[
	ShaggyTranslate (new code by Shaggy): English <-> Spanish chat translation, all inside the game.
	The translating is done by Shaggy_Phrasebook.lua (word lists, phrases and a few grammar rules; rough on
	purpose). Nothing outside the game is used: no companion program, no internet.
	- Chat you receive (say, yell, party, raid, battleground, guild, officer, whispers, and optionally your numbered
	  channels) that is in the other language is printed translated under the original:  ST [Guild] Name (es): ...
	  Whispers also get the line in that person's WIM window.
	- Sending:  /spanish need a tank for heroic  posts the Spanish to the channel it was typed in (also from a WIM
	  whisper window);  /english ...  does the same the other way;  /st ...  translates into the language that
	  is not yours. What you typed is shown to you under the posted line (only you see it).
	- /stranslate (or the Shaggy Minimap Menu) opens the options: your language, which chats are translated
	  (a pick list: say, party, guild, whispers, each numbered channel ...), and incoming translation on / off.
	Earlier versions sent chat to a companion program (Google Translate) through a line of coloured pixels on the
	screen. That was cut in 3.0.93; the files are kept in the pack's _cut folder (ShaggyTranslate-companion).
	Uses no Blizzard dropdown menus (those can block Set Focus in unit menus).
]]
local LANGS = { { "en", "English" }, { "es", "Spanish" } }
local LOCALE = { enUS = "en", enGB = "en", esES = "es", esMX = "es" }
local OWN = LOCALE[GetLocale()] or "en"
local NAME = {}
for _, l in ipairs(LANGS) do NAME[l[1]] = l[2] end
local function Other(lang) return (lang == "es") and "en" or "es" end

-- settings: inside the ShaggyAIO pack they live in the pack's per-character table; as a standalone addon in its own
local function Store()
	if Shaggy_Module then ShaggyCoreCharDB = ShaggyCoreCharDB or {} return ShaggyCoreCharDB end
	ShaggyTranslateDB = ShaggyTranslateDB or {}
	return ShaggyTranslateDB
end
local function DB()
	local store = Store()
	local d = store.translate
	if not d then d = {} store.translate = d end
	if not NAME[d.read] then d.read = OWN end                              -- your language: chat is translated into it
	if d.incoming == nil then d.incoming = (d.bridge ~= false) end         -- (bridge = the setting's old name)
	if d.channels == nil then d.channels = true end                        -- (old tick box: numbered channels on / off)
	if type(d.chats) ~= "table" then d.chats = {} end                      -- chat name -> false when switched off
	return d
end
-- which chats are translated: "Say", "Guild" ... and "#general", "#trade" ... for numbered channels (all on by default)
local TYPES = { "Say", "Yell", "Party", "Raid", "Raid Warning", "Battleground", "Guild", "Officer", "Whisper" }
local function ChatOn(key)
	local d = DB()
	local v = d.chats[key]
	if v == nil then
		if key:sub(1, 1) == "#" then return d.channels ~= false end
		return true
	end
	return v
end
local function Print(msg) DEFAULT_CHAT_FRAME:AddMessage("|cff66ccffShaggyTranslate|r: " .. msg) end

------------------------------------------------------------------------
-- chat you receive
------------------------------------------------------------------------
local LABEL = {
	CHAT_MSG_SAY = "Say", CHAT_MSG_YELL = "Yell", CHAT_MSG_PARTY = "Party", CHAT_MSG_PARTY_LEADER = "Party",
	CHAT_MSG_RAID = "Raid", CHAT_MSG_RAID_LEADER = "Raid", CHAT_MSG_RAID_WARNING = "Raid Warning",
	CHAT_MSG_BATTLEGROUND = "Battleground", CHAT_MSG_BATTLEGROUND_LEADER = "Battleground",
	CHAT_MSG_GUILD = "Guild", CHAT_MSG_OFFICER = "Officer", CHAT_MSG_WHISPER = "Whisper", CHAT_MSG_CHANNEL = true,
}
local recent = {}
-- translated whispers for WIM: added a moment later, so WIM has shown the original line (and made the window) first
local wimLines = {}
local wimTimer = CreateFrame("Frame") wimTimer:Hide()
wimTimer:SetScript("OnUpdate", function(self)
	local now, left = GetTime(), 0
	for i = #wimLines, 1, -1 do
		local e = wimLines[i]
		if now >= e[3] then
			table.remove(wimLines, i)
			local info = ChatTypeInfo and ChatTypeInfo[e[5] or "WHISPER"]
			local r, g, b = info and info.r or 1, info and info.g or .5, info and info.b or 1
			if e[4] then DEFAULT_CHAT_FRAME:AddMessage(e[4], r, g, b) end   -- a line for the chat frame
			local all = e[1] and WIM and WIM.windows and WIM.windows.active and WIM.windows.active.whisper
			local win = all and (all[e[1]] or all[e[1]:sub(1, 1):upper() .. e[1]:sub(2):lower()])
			if win and win.AddMessage then pcall(win.AddMessage, win, e[2], r, g, b) end
		else left = left + 1 end
	end
	if left == 0 then self:Hide() end
end)
local listen = CreateFrame("Frame")
for e in pairs(LABEL) do listen:RegisterEvent(e) end
listen:SetScript("OnEvent", function(self, event, msg, sender, _, chanName)
	if not DB().incoming or not ShaggyPhrasebook then return end
	if type(msg) ~= "string" or msg == "" or not sender or sender == UnitName("player") then return end
	local label = LABEL[event]
	if event == "CHAT_MSG_CHANNEL" then
		label = (chanName or "Channel"):gsub("^%d+%.%s*", ""):gsub("%s+%-.*$", "")
		if not ChatOn("#" .. label:lower()) then return end
	elseif not ChatOn(label) then return end
	-- the same line from the same person within 30 s (trade spam) only once
	local key, now = sender .. "\001" .. msg, GetTime()
	if recent[key] and now - recent[key] < 30 then return end
	recent[key] = now
	if math.random(50) == 1 then for k, t in pairs(recent) do if now - t > 30 then recent[k] = nil end end end
	local to = DB().read
	local clean = msg:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):gsub("|H.-|h", ""):gsub("|h", "")
	local ok, from = pcall(ShaggyPhrasebook.Detect, clean)
	if not ok or not from or from == to then return end
	local ok2, res, unknown, total = pcall(ShaggyPhrasebook.Translate, clean, from, to)
	-- shown only when it changed something and at least half the words were known
	if not ok2 or not res or res == "" or res:lower() == clean:lower() or (unknown or 0) * 2 > (total or 1) then return end
	local info = ChatTypeInfo and ChatTypeInfo[event:sub(10)]
	DEFAULT_CHAT_FRAME:AddMessage(("|cff66ccffST|r [%s] %s (%s): %s"):format(label, sender, from, res),
		info and info.r or 1, info and info.g or .75, info and info.b or .75)
	if event == "CHAT_MSG_WHISPER" then   -- also into that person's WIM window, right under their line
		wimLines[#wimLines + 1] = { sender, ("|cff66ccffST|r (%s): %s"):format(from, res), GetTime() + .2 }
		wimTimer:Show()
	end
end)

------------------------------------------------------------------------
-- sending:  /spanish text,  /english text,  /st text
------------------------------------------------------------------------
local function FindLang(word)
	word = (word or ""):lower()
	if word == "" then return end
	for _, l in ipairs(LANGS) do
		if l[1] == word or l[2]:lower() == word then return l[1] end
	end
	if #word >= 3 then
		for _, l in ipairs(LANGS) do
			if l[2]:lower():sub(1, #word) == word then return l[1] end
		end
	end
end

-- fallback when the channel can't be worked out: the translation is put into a chat box, to send with Enter
local reopen
local reopener = CreateFrame("Frame") reopener:Hide()
reopener:SetScript("OnUpdate", function(self, elapsed)
	self.t = (self.t or 0) + elapsed
	if self.t < .1 then return end
	self.t = 0
	self:Hide()
	local p = reopen
	reopen = nil
	if not p then return end
	if p.box then
		if p.box.SetText then p.box:SetText(p.text or "") end
		if p.box.SetFocus then p.box:SetFocus() end
		return
	end
	ChatFrame_OpenChat(p.text or "")   -- the game puts the text in on the next frame
end)

local DIRECT = { SAY = true, YELL = true, PARTY = true, RAID = true, GUILD = true, OFFICER = true, BATTLEGROUND = true, RAID_WARNING = true, EMOTE = true }
local function Send(lang, text, editBox)
	text = (text or ""):gsub("^%s+", "")
	if not lang or text == "" then
		Print("type  /spanish hello there  (or /english hola).  /stranslate opens the options.")
		return
	end
	if not ShaggyPhrasebook then Print("the phrasebook did not load.") return end
	local from = Other(lang)
	local ok, res = pcall(ShaggyPhrasebook.Translate, text, from, lang)
	if not ok or not res or res == "" then Print("could not translate that.") return end
	local focus = GetCurrentKeyBoardFocus and GetCurrentKeyBoardFocus()
	local name = editBox and editBox.GetName and editBox:GetName() or ""
	local kind, target
	if focus and focus ~= editBox and focus.GetParent then
		-- another box has the keyboard: a WIM window (it passes its slash commands on to the chat box)
		local w = focus:GetParent()
		if w and w.type == "whisper" and w.theUser and not w.isBN then kind, target = "WHISPER", w.theUser
		elseif w and w.type == "chat" and w.chatType and DIRECT[tostring(w.chatType):upper()] then kind = tostring(w.chatType):upper() end
	elseif name:match("^ChatFrame%d*EditBox$") then
		local t = editBox:GetAttribute("chatType") or "SAY"
		if t == "WHISPER" then kind, target = t, editBox:GetAttribute("tellTarget")
		elseif t == "CHANNEL" then kind, target = t, editBox:GetAttribute("channelTarget")
		elseif DIRECT[t] then kind = t end
	end
	if kind and (target or (kind ~= "WHISPER" and kind ~= "CHANNEL")) then
		if #res > 255 then   -- one chat line holds 255 bytes; don't cut through an accented letter
			res = res:sub(1, 255)
			while #res > 0 and res:byte(-1) >= 128 and res:byte(-1) < 192 do res = res:sub(1, -2) end
			if #res > 0 and res:byte(-1) >= 192 then res = res:sub(1, -2) end
		end
		SendChatMessage(res, kind, nil, target)
		-- what you typed, shown to you only, under the line that was sent (chat frame, and the WIM window for whispers)
		local where = (kind == "WHISPER") and ("To " .. tostring(target)) or (kind == "CHANNEL") and ("Channel " .. tostring(target)) or (kind:sub(1, 1) .. kind:sub(2):lower():gsub("_", " "))
		wimLines[#wimLines + 1] = { (kind == "WHISPER") and target or nil, ("|cff66ccffST|r (%s): %s"):format(from, text), GetTime() + .6,
			("|cff66ccffST|r [%s] (%s): %s"):format(where, from, text), kind }
		wimTimer:Show()
		return
	end
	if name:match("^ChatFrame%d*EditBox$") and (focus == nil or focus == editBox) then reopen = { text = res }
	elseif focus and focus.SetText then reopen = { box = focus, text = res } end
	if reopen then reopener:Show() end
	Print(NAME[lang] .. ": " .. res)
end

-- /st text = into the language that is not yours;  /st spanish text also works
SLASH_SHAGGYST1 = "/st"
SlashCmdList.SHAGGYST = function(msg, editBox)
	msg = (msg or ""):gsub("^%s+", "")
	local first, rest = msg:match("^(%S+)%s+(.+)$")
	local lang = FindLang(first)
	Send(lang or Other(DB().read), lang and rest or msg, editBox)
end
for _, l in ipairs(LANGS) do
	local id = "SHAGGYST_" .. l[1]:upper()
	_G["SLASH_" .. id .. "1"] = "/" .. l[2]:lower()
	SlashCmdList[id] = function(msg, editBox) Send(l[1], msg, editBox) end
end

------------------------------------------------------------------------
-- window
------------------------------------------------------------------------
local win
local lists = {}
-- the numbered channels you are in right now (General, Trade, your own ...)
local function Channels()
	local out, list = {}, { GetChannelList() }
	for i = 2, #list, 2 do
		if type(list[i]) == "string" and list[i] ~= "" then out[#out + 1] = list[i] end
	end
	return out
end
local function Refresh()
	if not win then return end
	local d = DB()
	win.read:SetText(NAME[d.read] .. "   (" .. NAME[Other(d.read)] .. " chat is translated into it)")
	win.incoming:SetChecked(d.incoming)
	-- the chats line: "all", or the ones that are on
	local on, total = {}, 0
	for _, t in ipairs(TYPES) do total = total + 1 if ChatOn(t) then on[#on + 1] = t end end
	for _, c in ipairs(Channels()) do total = total + 1 if ChatOn("#" .. c:lower()) then on[#on + 1] = c end end
	local text = (#on == total) and "all" or (#on == 0) and "none" or table.concat(on, ", ")
	if #text > 52 then text = #on .. " of " .. total .. " chats" end
	win.chats:SetText(text)
end

-- a small pick-list under a button (no Blizzard dropdowns)
local function MakeList(button, key)
	local list = CreateFrame("Frame", nil, win)
	list:SetBackdrop({ bgFile = "Interface\\Tooltips\\UI-Tooltip-Background", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
		tile = true, tileSize = 16, edgeSize = 16, insets = { left = 4, right = 4, top = 4, bottom = 4 } })
	list:SetBackdropColor(0, 0, 0, .95)
	list:SetFrameStrata("FULLSCREEN_DIALOG")
	list:SetPoint("TOPLEFT", button, "BOTTOMLEFT", 0, 2)
	list:SetWidth(200) list:SetHeight(#LANGS * 16 + 12)
	for i, l in ipairs(LANGS) do
		local b = CreateFrame("Button", nil, list)
		b:SetHeight(16) b:SetWidth(188)
		b:SetPoint("TOPLEFT", 6, -6 - (i - 1) * 16)
		b:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight", "ADD")
		local fs = b:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
		fs:SetPoint("LEFT", 4, 0)
		fs:SetText(l[2] .. (l[1] == OWN and " (yours)" or ""))
		b:SetScript("OnClick", function()
			DB()[key] = l[1]
			list:Hide()
			Refresh()
		end)
	end
	list:Hide()
	lists[#lists + 1] = list
	button:SetScript("OnClick", function()
		local show = not list:IsShown()
		for _, other in ipairs(lists) do other:Hide() end
		if show then list:Show() end
	end)
end

local function Check(parent, anchor, text, key)
	local c = CreateFrame("CheckButton", nil, parent, "UICheckButtonTemplate")
	c:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", 0, -2)
	local fs = parent:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
	fs:SetPoint("LEFT", c, "RIGHT", 2, 0)
	fs:SetText(text)
	c:SetScript("OnClick", function(self) DB()[key] = self:GetChecked() and true or false end)
	return c
end

-- a label, a "Change..." button and the current choice under them
local function LangRow(anchor, y, label, key)
	local l = win:CreateFontString(nil, "ARTWORK", "GameFontNormal")
	if anchor then l:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", 0, y) else l:SetPoint("TOPLEFT", 24, y) end
	l:SetText(label)
	local btn = CreateFrame("Button", nil, win, "UIPanelButtonTemplate")
	btn:SetWidth(100) btn:SetHeight(22)
	btn:SetPoint("LEFT", l, "RIGHT", 10, 0)
	btn:SetText("Change...")
	local cur = win:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
	cur:SetPoint("TOPLEFT", l, "BOTTOMLEFT", 0, -8)
	MakeList(btn, key)
	return cur
end

-- "Chats to translate": a list where every line can be switched on or off (it stays open while you click)
local function MakeChatList(button)
	local list = CreateFrame("Frame", nil, win)
	list:SetBackdrop({ bgFile = "Interface\\Tooltips\\UI-Tooltip-Background", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
		tile = true, tileSize = 16, edgeSize = 16, insets = { left = 4, right = 4, top = 4, bottom = 4 } })
	list:SetBackdropColor(0, 0, 0, .95)
	list:SetFrameStrata("FULLSCREEN_DIALOG")
	list:SetPoint("TOPLEFT", button, "BOTTOMLEFT", 0, 2)
	list:SetWidth(200)
	list:Hide()
	local rows = {}
	local function Fill()
		local items = {}
		for _, t in ipairs(TYPES) do items[#items + 1] = { t, t } end
		for _, c in ipairs(Channels()) do items[#items + 1] = { "#" .. c:lower(), c .. " (channel)" } end
		for i, it in ipairs(items) do
			local b = rows[i]
			if not b then
				b = CreateFrame("Button", nil, list)
				b:SetHeight(16) b:SetWidth(188)
				b:SetPoint("TOPLEFT", 6, -6 - (i - 1) * 16)
				b:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight", "ADD")
				b.tick = b:CreateTexture(nil, "ARTWORK")
				b.tick:SetTexture("Interface\\Buttons\\UI-CheckBox-Check")
				b.tick:SetWidth(16) b.tick:SetHeight(16)
				b.tick:SetPoint("LEFT", 2, 0)
				b.text = b:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
				b.text:SetPoint("LEFT", 22, 0)
				b:SetScript("OnClick", function(self)
					DB().chats[self.key] = not ChatOn(self.key)
					if ChatOn(self.key) then self.tick:Show() else self.tick:Hide() end
					Refresh()
				end)
				rows[i] = b
			end
			b.key = it[1]
			b.text:SetText(it[2])
			if ChatOn(it[1]) then b.tick:Show() else b.tick:Hide() end
			b:Show()
		end
		for i = #items + 1, #rows do rows[i]:Hide() end
		list:SetHeight(#items * 16 + 12)
	end
	lists[#lists + 1] = list
	button:SetScript("OnClick", function()
		local show = not list:IsShown()
		for _, other in ipairs(lists) do other:Hide() end
		if show then Fill() list:Show() end
	end)
end

local function MakeWindow()
	win = CreateFrame("Frame", "ShaggyTranslateFrame", UIParent)
	win:SetWidth(380) win:SetHeight(290)
	win:SetPoint("CENTER")
	win:SetFrameStrata("DIALOG")
	win:SetBackdrop({ bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background", edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
		tile = true, tileSize = 32, edgeSize = 32, insets = { left = 11, right = 12, top = 12, bottom = 11 } })
	win:EnableMouse(true) win:SetMovable(true) win:RegisterForDrag("LeftButton")
	win:SetScript("OnDragStart", win.StartMoving)
	win:SetScript("OnDragStop", win.StopMovingOrSizing)
	tinsert(UISpecialFrames, "ShaggyTranslateFrame")   -- Esc closes it

	local title = win:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
	title:SetPoint("TOP", 0, -18) title:SetText("ShaggyTranslate")
	local close = CreateFrame("Button", nil, win, "UIPanelCloseButton")
	close:SetPoint("TOPRIGHT", -6, -6)

	win.read = LangRow(nil, -50, "My language:", "read")

	local cl = win:CreateFontString(nil, "ARTWORK", "GameFontNormal")
	cl:SetPoint("TOPLEFT", win.read, "BOTTOMLEFT", 0, -16)
	cl:SetText("Chats to translate:")
	local cb = CreateFrame("Button", nil, win, "UIPanelButtonTemplate")
	cb:SetWidth(100) cb:SetHeight(22)
	cb:SetPoint("LEFT", cl, "RIGHT", 10, 0)
	cb:SetText("Change...")
	win.chats = win:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
	win.chats:SetPoint("TOPLEFT", cl, "BOTTOMLEFT", 0, -8)
	MakeChatList(cb)

	local spacer = CreateFrame("Frame", nil, win)
	spacer:SetPoint("TOPLEFT", win.chats, "BOTTOMLEFT", -4, -8) spacer:SetWidth(1) spacer:SetHeight(1)
	win.incoming = Check(win, spacer, "Translate the chat I receive", "incoming")

	local help = win:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
	help:SetPoint("BOTTOMLEFT", 24, 20) help:SetPoint("BOTTOMRIGHT", -24, 20)
	help:SetJustifyH("LEFT") help:SetJustifyV("BOTTOM")
	help:SetHeight(52)
	help:SetText("English and Spanish, translated inside the game (rough). Sending:  /spanish need a tank  posts the Spanish to the channel you typed it in (also in WIM whisper windows);  /english  does the reverse.")
	win:SetScript("OnHide", function() for _, l in ipairs(lists) do l:Hide() end end)
	win:Hide()   -- new frames start shown: without this the first click "closed" it and it took a second one
end

function ShaggyTranslate_Toggle()
	if not win then MakeWindow() end
	if win:IsShown() then win:Hide() else Refresh() win:Show() end
end
SLASH_SHAGGYTRANSLATE1 = "/stranslate"
SLASH_SHAGGYTRANSLATE2 = "/strans"
SlashCmdList.SHAGGYTRANSLATE = function() ShaggyTranslate_Toggle() end

end, ...)
