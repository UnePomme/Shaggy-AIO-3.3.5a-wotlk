Shaggy_Module("Prat", function(...)
--[[ BEGIN STANDARD HEADER ]]--

-- Imports
local _G = _G
local SVC_NAMESPACE = SVC_NAMESPACE

-- Isolate the environment
setfenv(1, SVC_NAMESPACE)

--[[ END STANDARD HEADER ]]--

-- Shaggy_Chat: Prat now lives in a subfolder, so the old auto-detect would find "!Shaggy_Core" only.
FolderLocation = "!Shaggy_Core\\Chat\\Prat" -- was: _G.debugstack():match("ns\\(.-)\\")


end, ...)
