local consts = require("consts")

local game = {}

function game:updateCelestial(dt)
	self:handleShipMovement(dt)
	local shipLocation = self.locations[consts.locationIds.ship]
	shipLocation.position = self.ship.position

	if self.locations[consts.locationIds.wormholeOtherSide].active then
		self.locations[consts.locationIds.wormholeOtherSide].position = self.locations[consts.locationIds.wormholeOtherSide].position + require("bigmaths").vec3(0, 0, 0) * dt
	end

	for _, location in ipairs(self.locations) do
		if not location.active then
			goto continue
		end
		self:handlePointLayers(location)
		::continue::
	end

	self.celestialTime = self.celestialTime + dt
end

return game
