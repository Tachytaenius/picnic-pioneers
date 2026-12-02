local bm = require("bigmaths")
local mathsies = require("lib.mathsies")

local settings = require("settings")
local util = require("util")
local consts = require("consts")

local game = {}

function game:getGravityWellSlowdownFactor(location)
	local result = location.pointLayerGravityWellSlowdownFactor
	local lastLayerLocationInfo = location.layers[#self.pointLayers]
	if lastLayerLocationInfo.currentObject then
		local obj = lastLayerLocationInfo.currentObject
		local shipPosRelative = bm.vec3.toMathsiesVec3(location.position - obj.position)
		if not obj.bodies then
			local dist = #shipPosRelative
			if dist > 0 then
				local mass = lastLayerLocationInfo.chunkExtraInfo[obj.chunkBufferIndex].mass[obj.pointId]
				result = result + mass * dist ^ consts.slowdownDistanceExponent
			end
		else
			for _, body in ipairs(obj.bodies) do
				local dist = mathsies.vec3.distance(shipPosRelative, body.position)
				if dist > 0 then
					result = result + body.mass * dist ^ consts.slowdownDistanceExponent
				end
			end
		end
	end
	return consts.gravitationalConstant * result
end

function game:getMaxShipMovementSpeed()
	local shipLocation = self.locations[consts.locationIds.ship]
	local factor = self:getGravityWellSlowdownFactor(shipLocation)
	if factor > 0 then
		return consts.gravityMovementRate / factor ^ consts.gravityFactorExponent
	end
	return 0 -- TODO: Appropriate minimum factor (for appropriate maximum speed)
end

function game:getMovementInput()
	local controls = settings.controls

	local translation = mathsies.vec3()
	if love.keyboard.isDown(controls.moveRight) then
		translation = translation + consts.rightVector
	end
	if love.keyboard.isDown(controls.moveLeft) then
		translation = translation - consts.rightVector
	end
	if love.keyboard.isDown(controls.moveUp) then
		translation = translation + consts.upVector
	end
	if love.keyboard.isDown(controls.moveDown) then
		translation = translation - consts.upVector
	end
	if love.keyboard.isDown(controls.moveForwards) then
		translation = translation + consts.forwardVector
	end
	if love.keyboard.isDown(controls.moveBackwards) then
		translation = translation - consts.forwardVector
	end

	local rotation = mathsies.vec3()
	if love.keyboard.isDown(controls.pitchDown) then
		rotation = rotation + consts.rightVector
	end
	if love.keyboard.isDown(controls.pitchUp) then
		rotation = rotation - consts.rightVector
	end
	if love.keyboard.isDown(controls.yawRight) then
		rotation = rotation + consts.upVector
	end
	if love.keyboard.isDown(controls.yawLeft) then
		rotation = rotation - consts.upVector
	end
	if love.keyboard.isDown(controls.rollAnticlockwise) then
		rotation = rotation + consts.forwardVector
	end
	if love.keyboard.isDown(controls.rollClockwise) then
		rotation = rotation - consts.forwardVector
	end

	return translation, rotation
end

function game:handleShipMovement(dt)
	local translation, rotation
	if not love.keyboard.isDown("space") then
		translation, rotation = self:getMovementInput()
	else
		translation, rotation = mathsies.vec3(), mathsies.vec3()
	end

	local maxSpeed = self:getMaxShipMovementSpeed()
	-- TEMP. Consider how velocity would work with this system?
	local speed = (love.keyboard.isDown("lshift") and 25 or 1) * maxSpeed
	if love.keyboard.isDown("lctrl") then
		speed = 7.5e27
	end
	local displacement = mathsies.vec3.rotate(util.normaliseOrZero(translation), self.ship.orientation) * speed * dt
	self.ship.position = self.ship.position + displacement

	local angularSpeed = 1 -- TODO
	local rotationQuat = mathsies.quat.fromAxisAngle(util.limitVectorLength(rotation, angularSpeed * dt))
	self.ship.orientation = mathsies.quat.normalise(self.ship.orientation * rotationQuat) -- Normalise to prevent numeric drift
end

function game:handlePlayerMovement(dt)
	local translation, rotation
	if love.keyboard.isDown("space") then
		translation, rotation = self:getMovementInput()
	else
		translation, rotation = mathsies.vec3(), mathsies.vec3()
	end

	local POVEntity = self.players[1]
	local maxSpeed = POVEntity.maxSpeed
	local maxAngularSpeed = POVEntity.maxAngularSpeed

	local displacement = mathsies.vec3.rotate(util.normaliseOrZero(translation), POVEntity.orientation) * maxSpeed * dt
	POVEntity.position = POVEntity.position + displacement

	local rotationQuat = mathsies.quat.fromAxisAngle(util.limitVectorLength(rotation, maxAngularSpeed * dt))
	POVEntity.orientation = mathsies.quat.normalise(POVEntity.orientation * rotationQuat)
end

return game
