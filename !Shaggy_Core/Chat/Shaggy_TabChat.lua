Shaggy_Module("Prat", function(...)
--[[
	ShaggyAIO: Tab switches the chat channel while you type (new code by Shaggy).
	- Box empty: Tab = next channel, Shift-Tab = previous one.
	- Text already typed: Tab still completes names as before; Ctrl-Tab switches the channel and keeps the text.
	- Slash commands (/...) keep Blizzard's own Tab.
	Order: Say, Party, Raid, Battleground, Guild, Officer, last whisper, then your numbered channels (General, Trade...).
	Only the ones you can use right now are in the list.
]]

local function Channels()
	local list = {}
	local function add(t, target) list[#list + 1] = { t = t, target = target } end
	local _, where = IsInInstance()
	local raid = GetNumRaidMembers() > 0
	add("SAY")
	if raid or GetNumPartyMembers() > 0 then add("PARTY") end
	if raid and where ~= "pvp" then add("RAID") end
	if where == "pvp" then add("BATTLEGROUND") end
	if IsInGuild() then
		add("GUILD")
		if CanEditOfficerNote and CanEditOfficerNote() then add("OFFICER") end
	end
	local tell = ChatEdit_GetLastTellTarget and ChatEdit_GetLastTellTarget()
	if tell and tell ~= "" then add("WHISPER", tell) end
	local ch = { GetChannelList() }
	for i = 1, #ch, 2 do
		if tonumber(ch[i]) then add("CHANNEL", tonumber(ch[i])) end
	end
	return list
end

local function Cycle(box, back)
	local list = Channels()
	local n = #list
	if n == 0 then return end
	local cur = box:GetAttribute("chatType")
	local idx
	for i, c in ipairs(list) do
		if c.t == cur and (c.t ~= "CHANNEL" or tonumber(box:GetAttribute("channelTarget")) == c.target) then
			idx = i
			break
		end
	end
	if idx then
		idx = back and ((idx - 2) % n + 1) or (idx % n + 1)
	else
		idx = back and n or 1
	end
	local c = list[idx]
	box:SetAttribute("chatType", c.t)
	if c.t == "CHANNEL" then
		box:SetAttribute("channelTarget", c.target)
	elseif c.t == "WHISPER" then
		box:SetAttribute("tellTarget", c.target)
	end
	ChatEdit_UpdateHeader(box)
end

-- Blizzard asks ChatEdit_CustomTabPressed first (it is there for addons); returning true means "handled"
local orig = ChatEdit_CustomTabPressed
function ChatEdit_CustomTabPressed(self, ...)
	local box = (type(self) == "table" and self.GetText and self) or (ChatEdit_GetActiveWindow and ChatEdit_GetActiveWindow())
	if box and box.GetAttribute then
		local text = box:GetText() or ""
		if (text == "" or IsControlKeyDown()) and text:sub(1, 1) ~= "/" then
			Cycle(box, IsShiftKeyDown())
			return true
		end
	end
	if orig then return orig(self, ...) end
end

end, ...)
