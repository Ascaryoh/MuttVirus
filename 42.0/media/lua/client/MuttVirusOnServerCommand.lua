local aquireMuttTraitPhraseCount = 15

local function onPlayerAcquiredMuttTrait(player)
    if not player then return end

    if player:isAsleep() then return end

    local phraseNum = ZombRand(1, aquireMuttTraitPhraseCount + 1)
    player:Say(getText("IGUI_PlayerText_BecameMutt" .. phraseNum))
end

local function onServerCommand(module, command, args)
    if module ~= "MuttVirus" or command ~= "aquireMuttTrait" then return end

    onPlayerAcquiredMuttTrait(getPlayerByOnlineID(args.playerOnlineID))
end

Events.OnServerCommand.Add(onServerCommand)

-- Lua events are being used as a substitute for server commands when running on the client side
LuaEventManager.AddEvent("MuttVirus_aquireMuttTrait")
Events.MuttVirus_aquireMuttTrait.Add(onPlayerAcquiredMuttTrait) 