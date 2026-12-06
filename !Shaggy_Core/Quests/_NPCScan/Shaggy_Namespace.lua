Shaggy_Module("NPCScan", function(...)
-- Shaggy_Quests: _NPCScan used the addon's private table (shared by everything in !Shaggy_Core).
-- It gets its own table instead, so its fields can't clash with Questie or MobInfo2.
_NPCScan_Private = _NPCScan_Private or {}

end, ...)
