-- Transform a Catalyst player before infection damage kills them.

local function onPlayerGetDamage(player, damageType, damage)
    if damageType ~= "INFECTION" or not player or player:isDead() then return end

    local traits = player:getCharacterTraits()
    local stats = player:getStats()
    local bd = player:getBodyDamage()

    if not traits:get(MuttVirus.CharacterTrait.CATALYST) then return end
    if not bd:IsInfected() then return end
    if damage < 100 and stats:get(CharacterStat.ZOMBIE_INFECTION) < 99 then return end

    -- Update player traits
    traits:remove(MuttVirus.CharacterTrait.CATALYST)
    if not traits:get(MuttVirus.CharacterTrait.MUTT) then
        traits:add(MuttVirus.CharacterTrait.MUTT)
    end

    -- Reset body parts health and infection status
    local parts = bd:getBodyParts()
    for i = 0, parts:size() - 1 do
        local part = parts:get(i)
        part:SetHealth(100)
        part:SetInfected(false)
    end

    -- Reset overall body health and infection status
    bd:setOverallBodyHealth(100)
    bd:setInfected(false)
    bd:setInfectionTime(-1)
    bd:setInfectionMortalityDuration(-1)

    -- Reset zombie infection stat
    stats:reset(CharacterStat.ZOMBIE_INFECTION)
    
    -- Sync all changes to player
    sendDamage(player)
    syncPlayerStats(player, 0x00800000) -- Sync code for zombie infection

    if isServer() then
        sendServerCommand(player, "MuttVirus", "aquireMuttTrait", { playerOnlineID = player:getOnlineID() })
    else
        triggerEvent("MuttVirus_aquireMuttTrait", player)
    end
end

Events.OnPlayerGetDamage.Add(onPlayerGetDamage)
