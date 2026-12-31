-- Transform a Catalyst player before infection damage kills them.

local Utils = require "Utils/MuttVirusSharedUtils"

local function onPlayerGetDamage(player, damageType, damage)
    if damageType ~= "INFECTION" or not player or player:isDead() then return end

    local traits = player:getCharacterTraits()
    local stats = player:getStats()
    local bd = player:getBodyDamage()

    if not traits:get(MuttVirus.CharacterTrait.CATALYST) then return end
    if not bd:IsInfected() then return end
    if damage < 100 and stats:get(CharacterStat.ZOMBIE_INFECTION) < 99 then return end

    -- Update player traits
    Utils.removeTrait(player, MuttVirus.CharacterTrait.CATALYST)
    Utils.addTrait(player, MuttVirus.CharacterTrait.MUTT)

    -- Reset infection status
    Utils.removePlayerInfection(player)

    -- Reset overall health to 100
    local parts = bd:getBodyParts()
    for i = 0, parts:size() - 1 do
        local part = parts:get(i)
        part:SetHealth(100)
    end
    bd:setOverallBodyHealth(100)
    
    -- Sync all changes to player
    sendDamage(player)
    Utils.syncPlayerStat(player, CharacterStat.ZOMBIE_INFECTION)

    if isServer() then
        sendServerCommand(player, "MuttVirus", "aquireMuttTrait", { playerOnlineID = player:getOnlineID() })
    else
        triggerEvent("MuttVirus_aquireMuttTrait", player)
    end
end

Events.OnPlayerGetDamage.Add(onPlayerGetDamage)
