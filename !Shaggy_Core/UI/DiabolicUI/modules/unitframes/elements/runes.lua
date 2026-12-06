Shaggy_Module("DiabolicUI", function(...)
local _, Engine = "!Shaggy_Core", Shaggy_NS("!Shaggy_Core/UI/DiabolicUI")
local Handler = Engine:GetHandler("UnitFrame")

local Update = function(self, event, ...)
	local unit = self.unit
end

local Enable = function(self, unit)
	local Runes = self.Runes
	if Runes then
	end
end

local Disable = function(self, unit)
	local Runes = self.Runes
	if Runes then
	end
end

Handler:RegisterElement("Runes", Enable, Disable, Update)
end, ...)
