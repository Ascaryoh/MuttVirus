local function getSandboxCfg()
    local cfg = SandboxVars.MuttVirus
    return {
        -- Speech options
        PLAYER_SPEECH = cfg and cfg.PlayerSpeech ~= false,
    }
end

local AQUIRE_MUTT_TRAIT_PHRASE_COUNT = 15
local AQUIRE_MUTT_TRAIT_AT_NIGHT_PHRASE_COUNT = 5

local function onPlayerAcquiredMuttTrait(player)
    if not player then return end
    if player:isAsleep() or not getSandboxCfg().PLAYER_SPEECH then return end

    local phraseNum = ZombRand(1, AQUIRE_MUTT_TRAIT_PHRASE_COUNT + (getGameTime():isNight() and AQUIRE_MUTT_TRAIT_AT_NIGHT_PHRASE_COUNT or 0) + 1)
    if phraseNum <= AQUIRE_MUTT_TRAIT_PHRASE_COUNT then
        player:Say(getText("IGUI_PlayerText_BecameMutt" .. phraseNum))
    else
        player:Say(getText("IGUI_PlayerText_BecameMuttAtNight" .. (phraseNum - AQUIRE_MUTT_TRAIT_PHRASE_COUNT)))
    end
end

local function onServerCommand(module, command, args)
    if module ~= "MuttVirus" or command ~= "aquireMuttTrait" then return end

    onPlayerAcquiredMuttTrait(getPlayerByOnlineID(args.playerOnlineID))
end

Events.OnServerCommand.Add(onServerCommand)

-- Lua events are being used as a substitute for server commands when running on the client side
LuaEventManager.AddEvent("MuttVirus_aquireMuttTrait")
Events.MuttVirus_aquireMuttTrait.Add(onPlayerAcquiredMuttTrait) 