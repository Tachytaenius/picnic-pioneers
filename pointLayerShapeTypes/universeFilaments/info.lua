local info = {}

info.volumetricMaxRayStepsOld = 12
info.volumetricMaxRayStepsNew = 64

info.valueNoiseInfo = {
	{
		countX = 64,
		countY = 64,
		countZ = 64
	},
	{
		countX = 64,
		countY = 64,
		countZ = 64
	}
}

local outputAmplifier = 40
info.constants = {
	noise1Exponent = 100,
	noise2Exponent = 100,
	distExponent = 1,
	outputAmplifier = outputAmplifier
}

local min = math.min

-- valueNoise is given by setfenv elsewhere in the codebase
function info.getDensity(x, y, z)
	local len = math.sqrt(x^2+y^2+z^2)

	local noise1Value = math.max(0, 1 - math.abs(valueNoise(1, x, y, z) * 2 - 1)) ^ info.constants.noise1Exponent
	local noise2Value = math.max(0, 1 - math.abs(valueNoise(2, x, y, z) * 2 - 1)) ^ info.constants.noise2Exponent

	local densityMultiplier = math.max(0, 1 - len) ^ info.constants.distExponent

	return min(1, outputAmplifier * densityMultiplier * noise1Value * noise2Value)
end

return info
