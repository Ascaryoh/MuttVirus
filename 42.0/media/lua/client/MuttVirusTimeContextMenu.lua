-- This adds a context menu for debugging mod features
-- Obv, only admins can use the debug menu if on a multiplayer world

-- Current debugging features:
	-- 1. Set Time of Day (in hour increments)

local function setTimeOfDay(player, timeOfDay)
	if isClient() then
		sendClientCommand(player, "MuttVirus", "setTimeOfDay", { timeOfDay = timeOfDay })
	else
		getGameTime():setTimeOfDay(timeOfDay)
	end
end

local function onFillWorldObjectContextMenu(playerNum, context, worldobjects, test)
	if test and ISWorldObjectContextMenu.Test then return true end

	local player = getSpecificPlayer(playerNum)
	if not player then return end

	if isClient() then
		if not player:getRole():hasCapability(Capability.UseDebugContextMenu) then
			return true
		end
	elseif not isDebugEnabled() then
		return true
	end

	local debugOption = context:getOptionFromName(getText("ContextMenu_Debug"))
	if not debugOption or not debugOption.subOption then return end
	local debugMenu = context:getSubMenu(debugOption.subOption)
	if not debugMenu then return end

	local muttOption = debugMenu:addOption("Mutt Virus", nil, nil)
	local muttMenu = ISContextMenu:getNew(debugMenu)
	debugMenu:addSubMenu(muttOption, muttMenu)

	local timeOption = muttMenu:addOption(getText("IGUI_DebugContext_SetTimeOfDay"), nil, nil)
	local timeMenu = ISContextMenu:getNew(muttMenu)
	muttMenu:addSubMenu(timeOption, timeMenu)
	for i = 0, 12 do
		timeMenu:addOption(i .. ":00", player, setTimeOfDay, i)
	end
end

Events.OnFillWorldObjectContextMenu.Add(onFillWorldObjectContextMenu)
