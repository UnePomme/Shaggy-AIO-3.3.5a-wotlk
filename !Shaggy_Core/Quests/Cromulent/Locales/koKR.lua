-- ChromieAIO: kept as text and only run the first time the world map opens (Shaggy_CromulentLoad.lua)
if Shaggy_ModuleIsOn("Cromulent") then Shaggy_DeferSource("!Shaggy_Core_Cromulent", "Quests/Cromulent/Locales/koKR.lua", [=[
local L = LibStub("AceLocale-3.0"):NewLocale("Cromulent", "koKR")
if not L then return end
--
L["%d-man"] = "%d명"
L["Instances"] = "인스턴스"

]=]) end
