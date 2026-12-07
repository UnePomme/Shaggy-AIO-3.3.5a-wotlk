-- ChromieAIO: kept as text and only run the first time the world map opens (Shaggy_CromulentLoad.lua)
if Shaggy_ModuleIsOn("Cromulent") then Shaggy_DeferSource("!Shaggy_Core_Cromulent", "Quests/Cromulent/Locales/deDE.lua", [=[
local L = LibStub("AceLocale-3.0"):NewLocale("Cromulent", "deDE")
if not L then return end
--
L["%d-man"] = "%d Spieler"
L["Instances"] = "Instanzen"

]=]) end
