local version = love.filesystem.read("version.txt") or "unknown" -- This file is provided on build

-- Assume that this love instance runs on a separate thread to
-- whatever started it (rounding modes are per-thread).
local extutils = require("lib.extutils")
extutils.ensureRoundingMode()

local bm = require("bigmaths")
local consts = require("consts")
consts.loadAll()
local game = require("game")
local settings = require("settings")
local util = require("util")

---@type Gamestate
local state

local initCoroutine
local shouldResize
local skipUpdateCount

local function clearCache()
	print("Clearing cache...")
	local success, err = pcall(util.recursiveDelete, "cache")
	if not success then
		error("Error clearing cache:\n\n" .. err)
	end
	print("Cache cleared")
end

function love.load(args)
	local startPosStrings = {}
	local quitAfterInit
	local celestialRadianceMultiplier

	local i = 1
	while true do
		local arg = args[i]
		if not arg then
			break
		end
		i = i + 1
		if arg == "--clearCache" then
			clearCache()
		elseif arg == "--noRun" then
			love.event.quit()
			return
		elseif arg == "--quitAfterInit" then
			quitAfterInit = true
		elseif arg == "--startPosition" then
			startPosStrings[1] = args[i]
			startPosStrings[2] = args[i + 1]
			startPosStrings[3] = args[i + 2]
			i = i + 3
		elseif arg == "--brightnessMultiplier" then
			celestialRadianceMultiplier = tonumber(args[i])
			i = i + 1
		else
			error("Invalid argument \"" .. arg .. "\"")
		end
	end

	bm.mapm.digits(consts.mapmDigits)
	love.graphics.setDefaultFilter("nearest", "nearest")
	settings:load()
	settings:save()
	state = game:newState()
	state.loadInfo = {}
	state.quitAfterInit = quitAfterInit

	-- Setup window
	util.remakeWindow(consts.defaultWindowWidth, consts.defaultWindowHeight)

	initCoroutine = coroutine.create(function() state:initState({
		shipPosition = bm.vec3(unpack(startPosStrings)),
		celestialRadianceMultiplier = celestialRadianceMultiplier
	}) end)

	shouldResize = false
end

function love.update(dt)
	if state.loadInfo then
		if not state.loadInfo.skippedFirstUpdate then
			state.loadInfo.skippedFirstUpdate = true -- Skipped loading update
			return
		end

		local start = love.timer.getTime()
		local time
		repeat
			if coroutine.status(initCoroutine) == "dead" then
				state.loadInfo = nil
				skipUpdateCount = 1
				if state.quitAfterInit then
					love.event.quit()
					return
				end
				break
			end

			local success, err = coroutine.resume(initCoroutine)
			if not success then
				error("Game init failed:\n\n" .. err .. "\n\nCoroutine traceback:\n" .. debug.traceback(initCoroutine))
			end
			time = love.timer.getTime() - start
		until time >= consts.initMaxTickLength or (state.loadInfo and state.loadInfo.forceLoadingBreak)
		if state.loadInfo then
			state.loadInfo.forceLoadingBreak = false
		end

		return
	end

	if shouldResize then -- Don't handle during loading
		state:resizeGameScreen(love.graphics.getDimensions())
	end

	if skipUpdateCount > 0 then
		-- Avoid large initial dt updates. Probably a better way
		skipUpdateCount = skipUpdateCount - 1
		return
	end

	local dtLimited = math.min(dt, consts.maxDeltaTime)
	state:update(dtLimited)

	-- TEMP (would we want this to be dmath's exp?)
	local rate = 5
	if love.keyboard.isDown("-") then
		state.celestialRadianceMultiplier = state.celestialRadianceMultiplier * math.exp(-rate * dt)
	end
	if love.keyboard.isDown("=") then
		state.celestialRadianceMultiplier = state.celestialRadianceMultiplier * math.exp(rate * dt)
	end
end

-- TEMP
local function printPos()
	if not (state and state.ship) then
		return false
	end
	print(tostring(state.ship.position.x) .. " " .. tostring(state.ship.position.y) .. " " .. tostring(state.ship.position.z))
	return true
end
function love.keypressed(key)
	if key == "p" then
		printPos()
	end
end

function love.draw()
	if state.loadInfo then
		-- TODO: Clean this up!!!

		local done = state.loadInfo.shapeTypePrecalcIntegralsDone
		local required = state.loadInfo.shapeTypePrecalcIntegralsRequired
		if done and required then
			love.graphics.print(
				"Precalculating (and caching) various object masses...\n" ..
				math.floor(done / required * 100) .. "% (" .. done .. "/" .. required .. ")"
			)
			return
		end

		local done = state.loadInfo.starPrecalcSamplesDone
		local required = state.loadInfo.starPrecalcSamplesRequired
		if done and required then
			love.graphics.print(
				"Precalculating average star properties...\n" ..
				math.floor(done / required * 100) .. "% (" .. done .. "/" .. required .. ")"
			)
			return
		end

		local done = state.loadInfo.intensitiesMeasured
		local required = state.loadInfo.intensitiesToMeasure or true
		if done and required then
			love.graphics.print(
				"Precalculating object radiant intensities...\n" ..
				math.floor(done / required * 100) .. "% (" .. done .. "/" .. required .. ")"
			)
			return
		end

		-- Misc loading
		love.graphics.print("Loading...")
		return
	end

	state:draw()
	local info =
		"fps: " .. love.timer.getFPS() .. "\n" ..
		"x: " .. tostring(state.ship.position.x) .. "\n" ..
		"y: " .. tostring(state.ship.position.y) .. "\n" ..
		"z: " .. tostring(state.ship.position.z) .. "\n" ..
		"base max speed: " .. state:getMaxShipMovementSpeed() .. "\n" ..
		"radiance multiplier order: " .. math.floor(math.log10(state.celestialRadianceMultiplier)) .. "\n" ..
		"radiance multiplier: " .. state.celestialRadianceMultiplier .. "\n"
	local stats = love.graphics.getStats()
	local lines = {}
	for k, v in pairs(stats) do
		table.insert(lines, k .. ": " .. v .. "\n")
	end
	table.sort(lines)
	local str = table.concat(lines)
	info = info .. str
	love.graphics.print(info)
end

function love.resize(w, h)
	shouldResize = true
end
