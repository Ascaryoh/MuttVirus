require "MuttVirusMoodles"

LuaEventManager.AddEvent("MuttVirus_PlayerTurned")
LuaEventManager.AddEvent("MuttVirus_PlayerMuttUpdate")
LuaEventManager.AddEvent("MuttVirus_PlayerReverted")

-- Update this to work for splitscreen (iterate through all client players...)
-- local function MuttVirusUpdateMuttTraits()
--     local player = getPlayer()

--     local hasMuttTrait = player:getCharacterTraits():get(MuttVirus.CharacterTrait.MUTT)
--     local isNight = getGameTime():isNight()

--     MuttVirusSetMoodleValue("mutt", player, hasMuttTrait and isNight and 1 or 0.5)
-- end

-- Events.EveryOneMinute.Add(MuttVirusUpdateMuttTraits)

local isPlayerTurned = {}

local function MuttVirusEveryOneMinuteEventHandler()
    -- Iterate through all split screen players
    for i = 0, getNumActivePlayers() - 1 do
        local player = getSpecificPlayer(i)
        local playerNum = i

        local hasMuttTrait = player:getCharacterTraits():get(MuttVirus.CharacterTrait.MUTT)
        local isNight = getGameTime():isNight()
        local playerIsTurned = isPlayerTurned[playerNum] == true

        -- Call playerTurned (once when the player becomes a mutt at night)
        if hasMuttTrait and isNight and not playerIsTurned then
            triggerEvent("MuttVirus_PlayerTurned", player)
            playerIsTurned = true
        end

        -- Call playerReverted (once when the player is no longer turned)
        if playerIsTurned and (not isNight or not hasMuttTrait) then
            triggerEvent("MuttVirus_PlayerReverted", player)
            playerIsTurned = false
        end

        isPlayerTurned[playerNum] = playerIsTurned
    end
end

Events.EveryOneMinute.Add(MuttVirusEveryOneMinuteEventHandler)

local function MuttVirusPlayerUpdateEventHandler(player)
    local hasMuttTrait = player:getCharacterTraits():get(MuttVirus.CharacterTrait.MUTT)
    local isNight = getGameTime():isNight()

    -- Call playerMuttUpdate on each player update when the player is turned
    if hasMuttTrait and isNight then
        triggerEvent("MuttVirus_PlayerMuttUpdate", player)
    end
end

Events.OnPlayerUpdate.Add(MuttVirusPlayerUpdateEventHandler)
