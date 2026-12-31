local MuttVirusSharedUtils = {}

-- TRAIT HELPERS

function MuttVirusSharedUtils.addTrait(player, trait)
    if not player:hasTrait(trait) then
        player:getCharacterTraits():add(trait)
    end
end

function MuttVirusSharedUtils.removeTrait(player, trait)
    if player:hasTrait(trait) then
        player:getCharacterTraits():remove(trait)
    end
end

function MuttVirusSharedUtils.isPlayerTurned(player)
    return player and player:hasTrait(MuttVirus.CharacterTrait.MUTT) and getGameTime():isNight()
end

-- PLAYER ROUTINES & HELPERS

function MuttVirusSharedUtils.removePlayerInfection(player)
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

function MuttVirusSharedUtils.forEachValidPlayer(fn)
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

-- SYNC SYNC HELPERS

local statBitCache = {}

local function getStatBit(stat)
    local name = stat.id
    local bit = statBitCache[name]
    if bit == nil then
        local stat = CharacterStat.getById(name)
        bit = stat and SyncPlayerStatsPacket.getBitMaskForStat(stat) or false
        statBitCache[name] = bit
    end
    return bit or nil
end

local function getStatBitmask(stats)
    local mask = 0
    for _, stat in ipairs(stats) do
        local bit = getStatBit(stat)
        if bit then
            mask = mask + bit
        end
    end
    return mask
end

function MuttVirusSharedUtils.syncPlayerStat(player, stat)
    if not isServer() then return end

    local statFlag = getStatBit(stat)
    if statFlag then
        syncPlayerStats(player, statFlag)
    end
end

function MuttVirusSharedUtils.syncPlayerStats(player, stats)
    if not isServer() then return end

    local mask = getStatBitmask(stats)
    if mask ~= 0 then
        syncPlayerStats(player, mask)
    end
end

return MuttVirusSharedUtils