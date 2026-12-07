-- AUTO GENERATED FILE! DO NOT EDIT!

---@type QuestieDB
local QuestieDB = QuestieLoader:ImportModule("QuestieDB");

QuestieDB.objectKeys = {
    ['name'] = 1, -- string
    ['questStarts'] = 2, -- table {questID(int),...}
    ['questEnds'] = 3, -- table {questID(int),...}
    ['spawns'] = 4, -- table {[zoneID(int)] = {coordPair(floatVector2D),...},...}
    ['zoneID'] = 5, -- guess as to where this object is most common
    ['factionID'] = 6, -- faction restriction mask (same as spawndb factionid)
}

-- ShaggyAIO: the raw data (several MB of text) moved to the load-on-demand addon !Shaggy_Quests_DB.
-- Questie only reads it when it rebuilds its database (first start, a new version or another language);
-- the rest of the time it uses the built copy in its saved variables. The empty string stands in for it.
QuestieDB.objectData = ""
