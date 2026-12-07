-- ChromieAIO: Cromulent (zone levels / instances / fishing on the world map) and its LibTourist + LibBabble-Zone
-- copies are kept as text at login and only run the first time the world map opens.
if Shaggy_ModuleIsOn("Cromulent") and WorldMapFrame then
	WorldMapFrame:HookScript("OnShow", function()
		if not Shaggy_PartLoaded("!Shaggy_Core_Cromulent") then
			Shaggy_LoadPart("!Shaggy_Core_Cromulent")
			-- Cromulent draws on map updates; make it draw for the map that is opening now
			if Cromulent and Cromulent.WorldMapButton_OnUpdate and WorldMapButton then
				pcall(Cromulent.WorldMapButton_OnUpdate, Cromulent, WorldMapButton)
			end
		end
	end)
end
