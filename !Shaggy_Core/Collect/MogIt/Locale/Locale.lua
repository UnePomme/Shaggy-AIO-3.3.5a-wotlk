Shaggy_Module("MogIt", function(...)
local MogIt,mog = "MogIt", MogIt_Private;
mog.L = setmetatable({},{__index = function(tbl,key)
	return key;
end});
end, ...)
