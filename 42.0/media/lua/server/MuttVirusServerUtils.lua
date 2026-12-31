local MuttVirusServerUtils = {}

-- TRAIT HELPERS

function MuttVirusServerUtils.addTrait(player, trait)
    if not player:hasTrait(trait) then
        player:getCharacterTraits():add(trait)
    end
end

function MuttVirusServerUtils.removeTrait(player, trait)
    if player:hasTrait(trait) then
        player:getCharacterTraits():remove(trait)
    end
end

-- PLAYER ROUTINES & HELPERS

function MuttVirusServerUtils.removePlayerInfection(player)
    local bd = player:getBodyDamage()
    local parts = bd:getBodyParts()
    local stats = player:getStats()

    for i = 0, parts:size() - 1 do
        local part = parts:get(i)
        part:SetInfected(false)
    end

    bd:setInfected(false)
    bd:setInfectionTime(-1)
    bd:setInfectionMortalityDuration(-1)

    stats:reset(CharacterStat.ZOMBIE_INFECTION)
end

function MuttVirusServerUtils.forEachValidPlayer(fn)
    if isServer() then
        local players = getOnlinePlayers()
        if not players then return end
        for i = 0, players:size() - 1 do
            local player = players:get(i)
            if player then fn(player) end
        end
    else
        for i = 0, getNumActivePlayers() - 1 do
            local player = getSpecificPlayer(i)
            if player then fn(player) end
        end
    end
end

return MuttVirusServerUtils