Shaggy_Module("MogIt", function(...)
-- Shaggy_Collect: MogIt used the addon's private table, which is now shared by all of !Shaggy_Core.
-- It gets its own table instead. Lists.lua still publishes it as the global MogIt.
MogIt_Private = MogIt_Private or {}

end, ...)
