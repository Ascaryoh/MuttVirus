-- This adds a context menu for debugging mod features
-- Obv, only admins can use the debug menu if on a multiplayer world

-- Current debugging features:
	-- 1. Set Time of Day (in hour increments)
	-- 2. Infect Self
	-- 3. Zombify Self

local function setTimeOfDay(player, timeOfDay)
	if isClient() then
		sendClientCommand(player, "MuttVirus", "setTimeOfDay", { timeOfDay = timeOfDay })
	else
		getGameTime():setTimeOfDay(timeOfDay)
	end
end

-- Later, externalize server-side branch as there is duplicate code
local function infectSelf(player, _)
	if isClient() then
		sendClientCommand(player, "MuttVirus", "infectSelf", {})
	else
		local bd = player:getBodyDamage()
		bd:setInfectionTime(player:getHoursSurvived())
		bd:setInfectionMortalityDuration(bd:pickMortalityDuration())
		bd:setInfected(true)

		sendDamage(player)
	end
end

-- Later, externalize server-side branch as there is duplicate code
local function zombifySelf(player, _)
	if isClient() then
		sendClientCommand(player, "MuttVirus", "zombifySelf", {})
	else
		player:getBodyDamage():setInfectionMortalityDuration(0.1)
		sendDamage(player)
	end
end

local function addSetTimeOfDayMenu(player, muttMenu)
	local timeOption = muttMenu:addOption(getText("IGUI_DebugContext_SetTimeOfDay"), nil, nil)
	local timeMenu = ISContextMenu:getNew(muttMenu)
	muttMenu:addSubMenu(timeOption, timeMenu)

	for i = 0, 12 do
		timeMenu:addOption(i .. ":00", player, setTimeOfDay, i)
	end
end

local function doMuttVirusDebugMenu(playerNum, context, worldobjects, test)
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

	local muttOption = debugMenu:addOption(getText("IGUI_DebugContext_MuttVirus"), nil, nil)
	local muttMenu = ISContextMenu:getNew(debugMenu)
	debugMenu:addSubMenu(muttOption, muttMenu)

	-- Add the sub menus for the mod debug options
	addSetTimeOfDayMenu(player, muttMenu)
	muttMenu:addOption(getText("IGUI_DebugContext_InfectSelf"), player, infectSelf, nil)
	muttMenu:addOption(getText("IGUI_DebugContext_ZombifySelf"), player, zombifySelf, nil)
end

Events.OnFillWorldObjectContextMenu.Add(doMuttVirusDebugMenu)
