-- Server-side handling for mod debug commands

local function doSetTimeOfDayCommand(player, args)
	if not args or args.timeOfDay == nil or args.timeOfDay < 0 or args.timeOfDay > 12 then
		print("MuttVirus.setTimeOfDay received an invalid time")
		return
	end

	getGameTime():setTimeOfDay(args.timeOfDay)
end

local function doInfectSelfCommand(player, args)
	local bd = player:getBodyDamage()
	bd:setInfectionTime(player:getHoursSurvived())
	bd:setInfectionMortalityDuration(bd:pickMortalityDuration())
	bd:setInfected(true)

	sendDamage(player)
end

local function doZombifySelfCommand(player, args)
	player:getBodyDamage():setInfectionMortalityDuration(0.1)
	sendDamage(player)
end

local commands = {
	["setTimeOfDay"] = doSetTimeOfDayCommand,
	["infectSelf"] = doInfectSelfCommand,
	["zombifySelf"] = doZombifySelfCommand
}

local function onClientCommand(module, command, player, args)
	if module ~= "MuttVirus" or not commands[command] then return end

	if not player or not player:getRole() or not player:getRole():hasCapability(Capability.UseDebugContextMenu) then
		print("MuttVirus." .. command .. " denied for " .. tostring(player and player:getUsername()))
		return
	end

	commands[command](player, args)
end

Events.OnClientCommand.Add(onClientCommand)
