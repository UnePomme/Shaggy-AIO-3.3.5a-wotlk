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

------------------------------------------------------------------------
-- Measuring (for the Hub and /shub perf): how long each module's part of the toc takes to read and run,
-- how much memory it takes while loading, and how long its Ace3 addons take to start up afterwards.
-- The garbage collector is paused while the pack's files load so the memory numbers are clean;
-- it starts again at the end of the toc.
------------------------------------------------------------------------
-- debugprofilestop counts from the last debugprofilestart, and some addons call that while loading; keep
-- a running total across those restarts so the clock never jumps back
local clock
do
	local base, start = 0, debugprofilestart
	debugprofilestart = function(...)
		base = base + debugprofilestop()
		return start(...)
	end
	clock = function() return base + debugprofilestop() end
end
-- per-file profile (/smm perf files on): times each wrapped file of the pack. "run" is the time its code took;
-- "before" is the time since the previous wrapped file finished: reading and compiling this file, plus any XML
-- frames and unwrapped files in between. Off by default (it costs a little itself).
local fileStats
if ShaggyCoreModules and ShaggyCoreModules.profileFiles then
	fileStats = {}
	local orig, last = Shaggy_Module, nil
	local dstack, smatch, sgsub = debugstack, string.match, string.gsub
	Shaggy_Module = function(id, fn, ...)
		local t0 = clock()
		local where = smatch(dstack(2, 1, 0) or "", "^%s*(.-):%d+:") or "?"
		where = sgsub(where, "^.-!Shaggy_Core\\", "")
		local before = last and (t0 - last) or 0
		orig(id, fn, ...)
		local t1 = clock()
		fileStats[#fileStats + 1] = { file = where, before = before, run = t1 - t0, id = id }
		last = t1
	end
	fileStats.stop = function() last = nil end
end
function Shaggy_FileStats() return fileStats end

local stats = {}             -- [id] = { load = ms, kb = KB, init = ms, enable = ms }
local timeline = { start = clock() }
local regionStart, regionMem = clock(), collectgarbage("count")
local gcStopped = pcall(collectgarbage, "stop")
timeline.gcPaused = gcStopped  -- memory numbers are only meaningful when this worked

local function Stat(id)
	local s = stats[id]
	if not s then s = { load = 0, kb = 0, init = 0, enable = 0 } stats[id] = s end
	return s
end

local function Account()
	local now, mem = clock(), collectgarbage("count")
	local s = Stat(current or "(core)")
	s.load = s.load + (now - regionStart)
	if mem > regionMem then s.kb = s.kb + (mem - regionMem) end
	regionStart, regionMem = clock(), collectgarbage("count")
end

-- Ace3 addons: remember which module made each one, and time its OnInitialize / OnEnable
local aceOwner = setmetatable({}, { __mode = "k" })
local QUESTS = "Quest pack (Questie + TomTom)"   -- !Shaggy_Quests is its own addon; measured as one entry
local questsFrom, loadingQuests, aceBefore
local aceDetail = {}                               -- [Ace addon or module name] = { id, init, enable } (own time)
local aceStack = { init = {}, enable = {} }
local function ParentOwner(Ace, name)
	if type(name) ~= "string" or not Ace.addons then return end
	local i = #name
	while i > 1 do
		if name:byte(i) == 95 then   -- "_"
			local p = Ace.addons[name:sub(1, i - 1)]
			if p and aceOwner[p] then return aceOwner[p] end
		end
		i = i - 1
	end
end
local function HookAce()
	local Ace = LibStub and LibStub("AceAddon-3.0", true)
	if not Ace then return end
	-- a newer copy of the library loading later replaces these functions, so check every time
	if Ace.NewAddon ~= Ace.shaggyNew then
		local orig = Ace.NewAddon
		Ace.shaggyNew = function(...)
			local a = orig(...)
			if a then
				-- an Ace module (named "<parent>_<module>") belongs to whatever made its parent: Prat makes its
				-- modules after the pack has loaded, while the quest pack loads, and used to show up as quest pack
				local owner = ParentOwner(Ace, a.name) or current or (loadingQuests and QUESTS)
				if owner then aceOwner[a] = owner end
			end
			return a
		end
		Ace.NewAddon = Ace.shaggyNew
	end
	-- EnableAddon enables an addon's modules from inside its own call, so only the outermost call counts
	-- toward the module's total (it used to add the modules' time a second time). Each Ace addon / module
	-- also gets its own time without its modules (aceDetail, for /shub perf detail).
	local function timed(field, key)
		if Ace[field] == Ace["shaggy" .. field] then return end
		local orig = Ace[field]
		Ace["shaggy" .. field] = function(self, addon, ...)
			local id = addon and aceOwner[addon]
			if not id then return orig(self, addon, ...) end
			local stack = aceStack[key]
			stack[#stack + 1] = 0   -- time spent in nested calls
			local t = clock()
			local r1, r2 = orig(self, addon, ...)
			local dt = clock() - t
			local inner = tremove(stack)
			if #stack == 0 then
				local s = Stat(id)
				s[key] = s[key] + dt
			else
				stack[#stack] = stack[#stack] + dt
			end
			local name = addon.name or tostring(addon)
			local d = aceDetail[name]
			if not d then d = { id = id, init = 0, enable = 0 } aceDetail[name] = d end
			d[key] = d[key] + (dt - inner)
			return r1, r2
		end
		Ace[field] = Ace["shaggy" .. field]
	end
	timed("InitializeAddon", "init")
	timed("EnableAddon", "enable")
end

local watch = CreateFrame("Frame")
watch:RegisterEvent("ADDON_LOADED")
watch:RegisterEvent("PLAYER_LOGIN")
watch:RegisterEvent("PLAYER_ENTERING_WORLD")
local otherFrom   -- after the pack: other addons that load at login (WeakAuras, ...) are timed on their own
watch:SetScript("OnEvent", function(self, event, addon)
	if event == "ADDON_LOADED" then
		if otherFrom and addon ~= "!Shaggy_Quests" and not timeline.login then
			if not addon:find("^Blizzard_") and not addon:find("^!Shaggy") then
				local s = Stat(addon)
				s.load = s.load + (clock() - otherFrom)
			end
			otherFrom = clock()
		end
		if addon == "!Shaggy_Core" then
			timeline.loaded = clock()
			if fileStats then fileStats.stop() end
			-- the quest pack loads right after: time its files, and own the Ace3 addons it makes
			HookAce()
			questsFrom, loadingQuests = clock(), true
			otherFrom = clock()
			local Ace = LibStub and LibStub("AceAddon-3.0", true)
			aceBefore = {}
			if Ace and Ace.addons then for name in pairs(Ace.addons) do aceBefore[name] = true end end
		elseif addon == "!Shaggy_Quests" and questsFrom then
			local s = Stat(QUESTS)
			s.load = s.load + (clock() - questsFrom)
			loadingQuests, questsFrom = nil, nil
			-- Ace3 addons it made through a newer copy of AceAddon (which replaced our hook) still count as its own
			local Ace = LibStub and LibStub("AceAddon-3.0", true)
			if Ace and Ace.addons and aceBefore then
				for name, a in pairs(Ace.addons) do
					if not aceBefore[name] and not aceOwner[a] then aceOwner[a] = ParentOwner(Ace, name) or QUESTS end
				end
			end
			aceBefore = nil
			HookAce()
			otherFrom = clock()
		end
		return
	end
	if event == "PLAYER_LOGIN" then timeline.login = clock() return end
	timeline.world = clock()
	self:UnregisterAllEvents()
end)

-- for the Hub: { id = { load, kb, init, enable } }, and the login timeline (ms since the pack started loading)
function Shaggy_ModuleStats() return stats, timeline, aceDetail end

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
	HookAce()
	Account()
	current = id or nil
	if id == nil then
		seterrorhandler(prevHandler)
		timeline.files = clock()
		if gcStopped then pcall(collectgarbage, "restart") end
	end
end

-- for the Hub: what actually ran this session
function Shaggy_ModuleRan(id) return IsOn(id) end
function Shaggy_ModuleFramesHidden(id) return skipped[id] or 0 end
