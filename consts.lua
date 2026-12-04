---@class bm.vec3
---@field x mapm.number
---@field y mapm.number
---@field z mapm.number

---@class mathsies.vec3
---@field x number
---@field y number
---@field z number

---@class BufferFormat
---@field name string
---@field format string
---@field location number|nil

---@class Consts
---@field identity string
---@field loveVersion string
---@field windowTitle string
---@field windowWidth number
---@field windowHeight number
---@field tau number
---@field maxDeltaTime number
---@field rightVector mathsies.vec3
---@field upVector mathsies.vec3
---@field forwardVector mathsies.vec3
---@field mapmDigits number
---@field bytesPerGPUVar number
---@field pointMinDistanceInChunk number
---@field pointAsyncSetupDistanceMultiplier number
---@field idObjectTypes table<string, number>
---@field objectGenerationStages table<string, number>
---@field noAttenuationShapeTypeName string
---@field controls table<string, string>
---@field intBufferFormat BufferFormat[]
---@field uintBufferFormat BufferFormat[]
---@field floatBufferFormat BufferFormat[]
---@field indirectDrawBufferFormat BufferFormat[]
---@field pointDrawableBufferFormat BufferFormat[]
---@field pointDiskVertexFormat BufferFormat[]
---@field gravitationalConstant number
---@field planckConstant number
---@field speedOfLight number
---@field stefanBoltzmannConstant number
---@field starLayerChunkSize number
---@field maxStellarDensity number
---@field galaxyLayerChunkSize number
---@field maxGalacticDensity number
---@field galaxyGroupPosition bm.vec3
---@field galaxyGroupScale number
---@field galaxyGroupZScaleRatio number
---@field galaxyGroupShapeTypeName string
---@field galaxyGroupAttenuationShapeName string
---@field galaxyGroupAttenuationMultiplier number
---@field slowdownDistanceExponent number
---@field gravityFactorExponent number
---@field gravityMovementRate number
---@field pointAttenuationTextureScale number
---@field pointAttenuationTextureSteps number
---@field diskMeshVertices number
---@field pointAngularRadius number
---@field pointFadeStart number
---@field pointFadeExponent number
---@field celestialRadianceMultiplier number
---@field pointPreparationThreadgroupSize number
---@field pointLayerShapeTypeAmountIntegralMaxThreads number
---@field shapeIntegralThreadTimeout number
---@field pointLayerShapeTypeAmountIntegralSteps number
---@field pointLayerShapeTypeAmountIntegralAverageRepeatCount number
---@field lodBoxRange number
---@field shapeSlowdownIntegralDetail number
---@field shapeSlowdownIntegralHighestStepCount number
---@field shapeSlowdownIntegralDataStarts number[]
---@field shapeSlowdownIntegralDataCount number
---@field volumetricMaxRaySteps number
---@field volumetricCanvasScale number
---@field volumetricMaxPixelAdditions number
local consts = {}

consts.identity = "picnic-pioneers"
consts.loveVersion = "12.0"

function consts.loadAll()
	local util = require("util")
	local bm = require("bigmaths")
	local mathsies = require("lib.mathsies")

	consts.windowTitle = "Picnic Pioneers"
	consts.defaultWindowWidth = 640
	consts.defaultWindowHeight = 480
	consts.iconPath = "icon.png"
	consts.iconScale = 16
	consts.windowIconImageData = util.getScaledImageData(consts.iconPath, consts.iconScale)

	-- Determinism! Being silly about the precision
	consts.tau = 6.28318530717958647692528676655900576839433879875021164194988918461563281257241799725606965068423413 -- OEIS
	consts.pi = consts.tau / 2
	consts.e = 2.7182818284590452353602874713526624977572470936999595749669676277 -- WolframAlpha

	consts.maxDeltaTime = 0.1
	consts.initMaxTickLength = 0.2

	consts.rightVector = mathsies.vec3(1, 0, 0)
	consts.upVector = mathsies.vec3(0, 1, 0)
	consts.forwardVector = mathsies.vec3(0, 0, 1)

	consts.mapmDigits = 16

	consts.bytesPerGPUVar = 4

	consts.pointMinDistanceInChunk = 0.03125 -- Use of this during generation is TODO!!!!
	consts.pointAsyncSetupDistanceMultiplier = 1.24 -- Generate point info before reaching the distance where points need to be generated. Must be >= 1
	consts.bodyToPointLerpEnd = 1.2 -- Must be <= pointAsyncSetupDistanceMultiplier.
	consts.bodyToPointLerpStart = 0.9

	consts.idObjectTypes = util.makeBidirectional({
		[0] = "special", -- E.g. shape type integral noise seed

		"universe",
		"galaxyChunk",
		"galaxy",
		"starChunk",
		"starSystem",
		"systemBody"
	})
	consts.objectGenerationStages = util.makeBidirectional({ -- For multithreading
		[0] = "main",
		"noiseValues"
	})
	consts.shapeIntegralNoiseSeedTypes = util.makeBidirectional({
		[0] = "baseAmounts",
		"intensities"
	})

	consts.noAttenuationShapeTypeName = "noAttenuation"

	consts.locationIds = util.makeBidirectional({
		"ship",
		"wormholeOtherSide"
	})

	-- Buffer formats

	consts.intBufferFormat = {
		{name = "value", format = "int32"}
	}
	consts.uintBufferFormat = {
		{name = "value", format = "uint32"}
	}
	consts.floatBufferFormat = {
		{name = "value", format = "float"}
	}
	consts.vec3BufferFormat = {
		{name = "value", format = "floatvec3"}
	}

	consts.indirectDrawBufferFormat = {
		{name = "vertexCount", format = "uint32"},
		{name = "instanceCount", format = "uint32"},
		{name = "baseVertex", format = "uint32"},
		{name = "baseInstance", format = "uint32"}
	}

	consts.pointDrawableBufferFormat = {
		{name = "direction", format = "floatvec3"},
		{name = "radiance", format = "floatvec3"}
	}

	-- Vertex formats

	consts.pointDiskVertexFormat = {
		{name = "VertexPosition", location = 0, format = "floatvec2"},
		{name = "VertexFade", location = 1, format = "float"}
	}

	consts.entityVertexFormat = {
		{name = "VertexPosition", location = 0, format = "floatvec3"},
		{name = "VertexTexCoord", location = 1, format = "floatvec2"},
		{name = "VertexNormal", location = 2, format = "floatvec3"}
	}
	consts.entityLoadObjZMultiplier = -1 -- Notably not a vertex format :3

	-- Simulation/graphics parameters

	consts.starLUTDepthSamples = 1 -- TODO: Increase when (if?) the LUTs aren't just constant values.

	consts.starPlanckLawSamplesPerBin = 6

	consts.gravitationalConstant = 6.6743e-11
	consts.planckConstant = 6.62607015e-34
	consts.speedOfLight = 299792458
	consts.stefanBoltzmannConstant = 5.670374419e-8
	consts.boltzmannConstant = 1.380649e-23

	consts.starLayerChunkSize = 6e17
	consts.maxStellarDensity = 4.72e-51 -- Stellar density near the sun
	consts.galaxyLayerChunkSize = 2.5e25
	consts.maxGalacticDensity = 5e-75
	consts.galaxyGroupPosition = bm.vec3(0, 0, 0)
	consts.galaxyGroupOrientation = mathsies.quat()
	consts.galaxyGroupScale = 5e28 -- Object radii do not need to be precise like positions do
	consts.galaxyGroupZScaleRatio = 1
	consts.galaxyGroupShapeTypeName = "universeFilaments"
	consts.galaxyGroupAttenuationShapeName = consts.noAttenuationShapeTypeName
	consts.galaxyGroupAttenuationMultiplier = 0

	consts.slowdownDistanceExponent = -6
	consts.gravityFactorExponent = 1/6
	consts.gravityMovementRate = 4e3

	consts.pointAttenuationTextureScale = 0.2
	consts.pointAttenuationTextureSteps = 6
	assert(consts.pointAttenuationTextureSteps > 1, "A pointAttenuationTextureSteps count of 1 would mean no point attenuation since the first layer in the point attenuation texture is always 1")

	consts.diskMeshVertices = 5
	consts.pointAngularRadius = 0.006
	-- This fade is the distance to an object when its brightness (in point form) fades out:
	consts.pointFadeStart = 1 / 3
	consts.pointFadeExponent = 1
	-- This fade is across the disk of a point:
	consts.pointDiskFadeExponent = 2.5

	consts.POVFarDistance = 1000
	consts.POVNearDistance = 0.01

	consts.maxPointLights = 6
	consts.shadowCubemapNearDistance = 0.01
	consts.shadowCubemapSideLength = 512
	consts.shadowColourCubemapFormat = "rgba16f"
	consts.pointLightCutoffRadiance = 1e4

	consts.pointLayerShapeTypeAmountIntegralMaxThreads = 7
	consts.shapeIntegralThreadTimeout = 1

	consts.pointLayerShapeTypeAmountIntegralSteps = 80
	consts.pointLayerShapeTypeAmountIntegralAverageRepeatCount = 5 -- Skips noiseless shape types

	consts.lodBoxRange = 2
	consts.shapeSlowdownIntegralDetail = 7
	-- Derived
	consts.shapeSlowdownIntegralHighestStepCount = 2 ^ consts.shapeSlowdownIntegralDetail
	local currentStart = 0
	consts.shapeSlowdownIntegralDataStarts = {}
	for i = 0, consts.shapeSlowdownIntegralDetail do
		consts.shapeSlowdownIntegralDataStarts[i] = currentStart
		local sideLengthThisDetail = 2 ^ i
		local count = sideLengthThisDetail ^ 3
		currentStart = currentStart + count
	end
	consts.shapeSlowdownIntegralDataCount = currentStart

	consts.volumetricCanvasScale = 1
	-- Per shape type info:
	-- volumetricMaxStepsOld
	-- volumetricMaxStepsNew
	-- Per point layer:
	-- volumetricInitialPrevToNewLerp
	-- volumetricRayResetShapeDist
	-- Defaults
	consts.defaultVolumetricMaxRayStepsOld = 6
	consts.defaultVolumetricMaxRayStepsNew = 12
	consts.volumetricRotationReprojectionExtraNewBias = 1.4

	consts.starParamCount = 2
	consts.maxStarsPerSystem = 4
	consts.invalidStarParam = -1
	consts.starAxisSamples = 1250

	consts.intensityPrecalcThetaSamples = 4
	consts.intensityPrecalcPhiSamples = 4
	consts.intensityPrecalcMaxRaySteps = 24
	consts.intensityPrecalcCanvasSizePower = 5

	consts.shapeTypeAmountIntegralResultVersion = "1"
	consts.intensityPrecalcResultVersion = "1"

	consts.maxMiscPointDrawables = 256

	consts.cubemapOrientations = {
		mathsies.quat.fromAxisAngle(consts.upVector * consts.tau * 0.25),
		mathsies.quat.fromAxisAngle(consts.upVector * consts.tau * -0.25),
		mathsies.quat.fromAxisAngle(consts.rightVector * consts.tau * 0.25),
		mathsies.quat.fromAxisAngle(consts.rightVector * consts.tau * -0.25),
		mathsies.quat(),
		mathsies.quat.fromAxisAngle(consts.upVector * consts.tau * 0.5)
	}
	consts.cubemapOrientationsYFlip = {
		consts.cubemapOrientations[1],
		consts.cubemapOrientations[2],
		consts.cubemapOrientations[4],
		consts.cubemapOrientations[3],
		consts.cubemapOrientations[5],
		consts.cubemapOrientations[6]
	}
end

return consts
