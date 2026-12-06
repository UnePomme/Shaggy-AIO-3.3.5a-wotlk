Shaggy_Module("DiabolicUI", function(...)
local _, Engine = "!Shaggy_Core", Shaggy_NS("!Shaggy_Core/UI/DiabolicUI")
local Handler = Engine:GetHandler("UnitFrame")

local Update = function(self, event, ...)
end

local Enable = function(self)
end

local Disable = function(self)
end

Handler:RegisterElement("CombatFeedback", Enable, Disable, Update)

end, ...)
