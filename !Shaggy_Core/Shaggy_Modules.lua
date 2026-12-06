--[[
	ChromieAIO: module switches for !Shaggy_Core.

	Everything lives in this one addon, split into modules (Bartender4, Prat, Questie, TSM...).
	Each module's Lua files are wrapped in Shaggy_Module("<id>", function(...) ... end, ...).
	While WoW loads this addon, a module that is switched off simply doesn't run: its code is
	read but never executed, and the memory it would have used is never taken.

	The on/off list comes from !Shaggy_Core_Settings (a tiny addon that loads first), because
	WoW only hands an addon its own saved settings after all of its files have run.

	XML files of a switched-off module still create their frames. Errors from those frames
	while loading are ignored, and the frames are hidden and silenced once the module's part
	of the load is done (Shaggy_ModuleMark is called between modules).
]]

if Shaggy_Module then return end

local list = Shaggy_ModuleList or {}
local byId = {}
for _, m in ipairs(list) do byId[m.id] = m end

-- settings: this character's list, else the account default, else every module's default
local function OffList()
	local c = ShaggyCoreModulesChar
	if c and c.off and not c.useAccount then return c.off end
	local a = ShaggyCoreModules
	if a and a.off then return a.off end
	return nil
end

local off = OffList()
local state = {}
local function IsOn(id, seen)
	if state[id] ~= nil then return state[id] end
	local m = byId[id]
	local on
	if off then on = not off[id] else on = not (m and m.defaultOff) end
	-- a module that needs another one only runs if that one does
	if on and m and m.needs then
		seen = seen or {}
		seen[id] = true
		for _, dep in ipairs(m.needs) do
			if not seen[dep] and not IsOn(dep, seen) then on = false break end
		end
	end
	state[id] = on
	return on
end

Shaggy_ModuleState = state
Shaggy_ModuleIsOn = function(id) return IsOn(id) end

function Shaggy_Module(id, fn, ...)
	if IsOn(id) then return fn(...) end
end

------------------------------------------------------------------------
-- Regions: which module the toc is loading right now
------------------------------------------------------------------------
local current
local skipped = {}

-- frames are listed in the order they were made; check that once before relying on it
local lastFrame
do
	local f = EnumerateFrames()
	while f do lastFrame = f f = EnumerateFrames(f) end
end
local probe = CreateFrame("Frame")
local ordered = lastFrame and EnumerateFrames(lastFrame) == probe
lastFrame = probe

local function Silence(f)
	pcall(f.Hide, f)
	pcall(f.UnregisterAllEvents, f)
	pcall(f.SetScript, f, "OnUpdate", nil)
	pcall(f.SetScript, f, "OnEvent", nil)
end

local function CloseRegion()
	if not lastFrame then return end
	local f = EnumerateFrames(lastFrame)
	local mute = ordered and current and not IsOn(current)
	while f do
		if mute then
			Silence(f)
			skipped[current] = (skipped[current] or 0) + 1
		end
		lastFrame = f
		f = EnumerateFrames(f)
	end
end

-- errors from a switched-off module's frames while loading are expected; ignore them
local prevHandler = geterrorhandler()
seterrorhandler(function(...)
	if current and not IsOn(current) then return end
	return prevHandler(...)
end)

-- Shaggy_ModuleMark("<id>") starts a module's part of the toc, (false) goes back to the always-on
-- part, (nil) is the end of the toc.
function Shaggy_ModuleMark(id)
	CloseRegion()
	current = id or nil
	if id == nil then
		seterrorhandler(prevHandler)
	end
end

-- for the Hub: what actually ran this session
function Shaggy_ModuleRan(id) return IsOn(id) end
function Shaggy_ModuleFramesHidden(id) return skipped[id] or 0 end
