-- ChromieAIO: parts that used to be separate load-on-demand addons now live inside their pack.
-- Their files are wrapped as Shaggy_Defer("<old addon name>", function(...) ... end), so they are
-- only compiled at login and only run when first needed, the same moment the old addon loaded:
--   Shaggy_LoadPart(name)    runs the part once (what LoadAddOn(name) used to do), returns 1
--   Shaggy_PartLoaded(name)  1 once it has run (was IsAddOnLoaded)
--   Shaggy_PartInfo(name)    like GetAddOnInfo: name, title, notes, enabled, loadable
--   Shaggy_LoadWith(name, blizzardAddon)   run when that Blizzard window loads (was "LoadWith")
--   Shaggy_OnPartLoaded(name, func)        call func right after the part has run
--   Shaggy_DeferSource(name, label, text)  a part kept as plain text: it is not even compiled at login
--                                          (reading a long string costs almost nothing), only when it runs
if not Shaggy_Parts then
	Shaggy_Parts = {}
	local function get(name)
		local p = Shaggy_Parts[name]
		if not p then p = { chunks = {}, after = {}, ns = {} } Shaggy_Parts[name] = p end
		return p
	end
	local function report(err) local h = geterrorhandler() if h then h(err) end end

	function Shaggy_Defer(name, fn) local p = get(name) p.chunks[#p.chunks + 1] = fn end
	function Shaggy_OnPartLoaded(name, fn) local p = get(name) p.after[#p.after + 1] = fn end
	function Shaggy_DeferSource(name, label, src)
		local p = get(name)
		p.chunks[#p.chunks + 1] = function(...)
			local fn, err = loadstring(src, "@Interface\\AddOns\\!Shaggy_Core\\" .. (label or name))
			src = nil
			if not fn then error(err, 0) end
			return fn(...)
		end
	end

	function Shaggy_LoadPart(name)
		local p = Shaggy_Parts[name]
		if not p or #p.chunks == 0 then return nil, "MISSING" end
		if not p.loaded then
			p.loaded = true
			for _, fn in ipairs(p.chunks) do
				local ok, err = pcall(fn, name, p.ns)
				if not ok then report(err) end
			end
			-- what a real ADDON_LOADED would have done: start any Ace3 addons/modules the part created
			local AceAddon = LibStub and LibStub("AceAddon-3.0", true)
			local onEvent = AceAddon and AceAddon.frame and AceAddon.frame:GetScript("OnEvent")
			if onEvent then
				local ok, err = pcall(onEvent, AceAddon.frame, "ADDON_LOADED", name)
				if not ok then report(err) end
			end
			for _, fn in ipairs(p.after) do
				local ok, err = pcall(fn)
				if not ok then report(err) end
			end
		end
		return 1
	end

	function Shaggy_PartLoaded(name)
		local p = Shaggy_Parts[name]
		return (p and p.loaded) and 1 or nil
	end

	function Shaggy_PartInfo(name)
		local p = Shaggy_Parts[name]
		if not p or #p.chunks == 0 then return name, name, "", nil, nil, "MISSING" end
		return name, name, "", 1, 1
	end

	local waiting = {}
	local watcher = CreateFrame("Frame")
	watcher:SetScript("OnEvent", function(self, event, addon)
		local list = waiting[addon]
		if list then
			waiting[addon] = nil
			for _, name in ipairs(list) do Shaggy_LoadPart(name) end
		end
	end)
	function Shaggy_LoadWith(name, blizzard)
		if IsAddOnLoaded(blizzard) then
			-- already open (or loaded by another addon): run once the pack has finished loading
			watcher:RegisterEvent("PLAYER_LOGIN")
			waiting.__login = waiting.__login or {}
			tinsert(waiting.__login, name)
		else
			watcher:RegisterEvent("ADDON_LOADED")
			waiting[blizzard] = waiting[blizzard] or {}
			tinsert(waiting[blizzard], name)
		end
	end
	local base = watcher:GetScript("OnEvent")
	watcher:SetScript("OnEvent", function(self, event, addon)
		if event == "PLAYER_LOGIN" then
			local list = waiting.__login
			waiting.__login = nil
			if list then for _, name in ipairs(list) do Shaggy_LoadPart(name) end end
			return
		end
		base(self, event, addon)
	end)
end
