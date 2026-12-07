-- ShaggyAIO: Questie ships item / NPC / object / quest names in nine languages (about 37 MB). They used to be
-- read and compiled at every login. They now live in the load-on-demand addon !Shaggy_Quests_Locales, which is
-- only loaded when Questie's language is not English. Inside it, each language file hands its text to
-- Shaggy_QuestieLazy: the client's own language runs straight away, the others are only compiled if Questie
-- asks for them, and are dropped once Questie has read its tables.
local l10n = QuestieLoader:ImportModule("l10n")
local pending = {}   -- [lookup table][locale] = { source, label }

function Shaggy_QuestieLazy(tbl, loc, src, label)
	if GetLocale() == loc then
		assert(loadstring(src, label))()
		return
	end
	local p = pending[tbl]
	if not p then
		p = {}
		pending[tbl] = p
		setmetatable(tbl, { __index = function(t, k)
			local e = p[k]
			if not e then return nil end
			p[k] = nil
			assert(loadstring(e[1], e[2]))()
			return rawget(t, k)
		end })
	end
	p[loc] = { src, label }
end

local tried
local function LoadLocales()
	if tried then return end
	local want = l10n.GetUILocale and l10n:GetUILocale() or GetLocale()
	if want == "enUS" and GetLocale() == "enUS" then return end
	tried = true
	EnableAddOn("!Shaggy_Quests_Locales")
	local ok, why = LoadAddOn("!Shaggy_Quests_Locales")
	if not ok then
		print("|cFF4DDBFFShaggy_Quests:|r could not load !Shaggy_Quests_Locales (" .. tostring(why) .. "), quest names stay in English.")
	end
end

-- Questie sets its language just before this runs; load the other languages then, and drop what was not used
local init = l10n.Initialize
if init then
	function l10n:Initialize(...)
		LoadLocales()
		local a, b = init(self, ...)
		for _, p in pairs(pending) do wipe(p) end
		return a, b
	end
end
