-- Server-side handling for mod debug commands

local function onClientCommand(module, command, player, args)
	if module ~= "MuttVirus" or command ~= "setTimeOfDay" then return end

	if not player or not player:getRole() or not player:getRole():hasCapability(Capability.UseDebugContextMenu) then
		print("MuttVirus.setTimeOfDay denied for " .. tostring(player and player:getUsername()))
		return
	end

	if not args or args.timeOfDay == nil or args.timeOfDay < 0 or args.timeOfDay > 12 then
		print("MuttVirus.setTimeOfDay received an invalid time")
		return
	end

	getGameTime():setTimeOfDay(args.timeOfDay)
end

Events.OnClientCommand.Add(onClientCommand)
