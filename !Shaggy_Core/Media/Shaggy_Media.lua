--[[
  Shaggy_Media
  Registers the ChatSounds sound files with LibSharedMedia-3.0.
  They show up in any SharedMedia sound picker (Prat > Sounds, etc.)
  as "ChatSounds - <name>".

  Sounds: ChatSounds by AlmostConnected (original) and Driizt (3.3.0 update).
  Library: LibSharedMedia-3.0 by Elkano. See CREDITS.md.
]]

local LSM = LibStub("LibSharedMedia-3.0")
local PATH = "Interface\\AddOns\\!Shaggy_Core\\Media\\Sounds\\"

local SOUNDS = {
	"Choo", "Dirty", "doublehit", "Dullhit", "gasp", "Heart", "himetal", "hit",
	"Kachink", "Link", "pop1", "pop2", "shaker1", "switchy", "Text1", "Text2",
}

for _, name in ipairs(SOUNDS) do
	LSM:Register("sound", "ChatSounds - " .. name, PATH .. name .. ".wav")
end
