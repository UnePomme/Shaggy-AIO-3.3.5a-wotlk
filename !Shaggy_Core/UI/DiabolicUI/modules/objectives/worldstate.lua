Shaggy_Module("DiabolicUI", function(...)
local _, Engine = "!Shaggy_Core", Shaggy_NS("!Shaggy_Core/UI/DiabolicUI")
local Module = Engine:NewModule("WorldState")

Module.OnInit = function(self)
end

Module.OnEnable = function(self)
	self:GetHandler("BlizzardUI"):GetElement("WorldState"):Disable()
end

end, ...)
