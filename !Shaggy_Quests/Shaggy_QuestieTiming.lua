-- ShaggyAIO: times Questie's start after login / reload and prints one line when it is done, e.g.
-- "Questie ready in 2.1 s (start 0.4, quest log 0.2, quests 0.9, icons 0.6)". Used to tune the start speed.
local QuestieInit = QuestieLoader:ImportModule("QuestieInit")
local AvailableQuests = QuestieLoader:ImportModule("AvailableQuests")
local QuestieMap = QuestieLoader:ImportModule("QuestieMap")
if not (QuestieInit and QuestieInit.Stages and AvailableQuests and QuestieMap) then return end

local t = {}
local function mark(k) if not t[k] then t[k] = GetTime() end end

local init = QuestieInit.Init
if init then
	QuestieInit.Init = function(...)
		mark("start")
		return init(...)
	end
end
for i, fn in ipairs(QuestieInit.Stages) do
	QuestieInit.Stages[i] = function(...)
		local a, b = fn(...)
		mark("stage" .. i)
		return a, b
	end
end
local calc = AvailableQuests.CalculateAndDrawAll
if calc then
	AvailableQuests.CalculateAndDrawAll = function(callback, ...)
		return calc(function(...)
			if t.stage3 then mark("quests") end
			if callback then return callback(...) end
		end, ...)
	end
end

local f = CreateFrame("Frame")
f:SetScript("OnUpdate", function(self)
	if not t.quests then return end
	if next(QuestieMap._mapDrawQueue or {}) or next(QuestieMap._minimapDrawQueue or {}) then return end
	mark("icons")
	self:SetScript("OnUpdate", nil)
	local s = t.start or t.stage1
	if not s then return end
	local function d(a, b) return ("%.1f"):format((t[b] or t[a] or s) - (t[a] or s)) end
	print(("|cFF4DDBFFShaggy:|r Questie ready in %.1f s (start %s, quest log %s, setup %s, quests %s, icons %s)"):format(
		t.icons - s, d("start", "stage1"), d("stage1", "stage2"), d("stage2", "stage3"), d("stage3", "quests"), d("quests", "icons")))
end)
