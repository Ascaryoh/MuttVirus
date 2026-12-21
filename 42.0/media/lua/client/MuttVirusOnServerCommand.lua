local aquireMuttTraitPhrases = 15

local function onServerCommand(module, command, args)
    if module ~= "MuttVirus" or command ~= "aquireMuttTrait" then return end

    local player = getPlayer()
    if not player then return end

    -- Do aquire mutt trait logic for player client
    if player:isAsleep() then return end

    local phraseNum = ZombRand(1, aquireMuttTraitPhrases + 1)
    player:Say(getText("IGUI_PlayerText_BecameMutt" .. phraseNum))
end

Events.OnServerCommand.Add(onServerCommand)