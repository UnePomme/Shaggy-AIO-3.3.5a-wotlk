-- ChromieAIO: kept as text and only run the first time the world map opens (Shaggy_CromulentLoad.lua)
if Shaggy_ModuleIsOn("Cromulent") then Shaggy_DeferSource("!Shaggy_Core_Cromulent", "Quests/Cromulent/Locales/zhTW.lua", [=[
local L = LibStub("AceLocale-3.0"):NewLocale("Cromulent", "zhTW")
if not L then return end
--
L["%d-man"] = "%d人"
L["Instances"] = "副本"

]=]) end
