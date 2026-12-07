-- ChromieAIO: kept as text and only run the first time the world map opens (Shaggy_CromulentLoad.lua)
if Shaggy_ModuleIsOn("Cromulent") then Shaggy_DeferSource("!Shaggy_Core_Cromulent", "Quests/Cromulent/Locales/frFR.lua", [=[
local L = LibStub("AceLocale-3.0"):NewLocale("Cromulent", "frFR")
if not L then return end
--
L["%d-man"] = "%dj"
--L["Instances"] = true

]=]) end
