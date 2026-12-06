Shaggy_Module("DiabolicUI", function(...)
local _, Engine = "!Shaggy_Core", Shaggy_NS("!Shaggy_Core/UI/DiabolicUI")
local Module = Engine:NewModule("CaptureBars")

Module.OnEnable = function(self)
	Engine:GetHandler("BlizzardUI"):GetElement("CaptureBars"):Disable()
end


end, ...)
