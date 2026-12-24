local SU = require "MuttVirusServerUtils"

local function tryRemovePlayerInfection(player)
    -- Players with the mutt trait can no longer become infected with the Knox Infection
    if player:getBodyDamage():isInfected() then
        SU.removePlayerInfection(player)
        sendDamage(player)
        syncPlayerStats(player, 0x00800000) -- Sync code for zombie infection
    end
end

-- Replace these with sandbox configs later
local WOUND_HEALING_MULTIPLIER = 0.01
local DEEP_WOUNDS_FULLY_HEAL = true
local BULLETS_AUTOMATICALLY_UNLODGE = true
local BULLET_UNLODGE_SKILL = 10 -- Must be 1 to 10 I think
local BITES_HEAL_FASTER = false

local wounds = { "Scratch", "Cut", "DeepWound", "Bite", "Bleeding", "Burn", "Fracture", }

-- Helper function for clearing a wound after it should heal
local function finishWound(part, woundType)
    if woundType == "Scratch" or woundType == "Cut" or woundType == "DeepWound" then
        part:setGetBandageXp(true)
        part:setGetStitchXp(true)
    end

    if woundType == "Scratch" then
        part:setScratched(false, false)
        part:setBleeding(false)
    elseif woundType == "Cut" then
        part:setCut(false)
        part:setBleeding(false)
    elseif woundType == "DeepWound" then
        part:setDeepWoundTime(0) -- Extra insurance for when a deep wound finishes early (not bandaged or still has glass in it)
        part:setDeepWounded(false)
        part:setHaveGlass(false)
        part:setBleeding(false)
    elseif woundType == "Bite" then
        part:SetBitten(false, false)
        part:setGetBandageXp(true)
    elseif woundType == "Bleeding" then
        if part:haveBullet() and BULLETS_AUTOMATICALLY_UNLODGE then
            part:setHaveBullet(false, BULLET_UNLODGE_SKILL)
        end
        part:setBleeding(false)
    elseif woundType == "Fracture" then
        part:setGetSplintXp(true)
    end

    if woundType == "Scratch" or woundType == "Cut" or woundType == "DeepWound" then
        part:setBleedingTime(0)
    end
    if woundType == "Scratch" or woundType == "Cut" or woundType == "DeepWound" or woundType == "Fracture" then
        part:setComfreyFactor(0)
        part:setGarlicFactor(0)
        part:setPlantainFactor(0)
    end
end

local function updateWoundTimes(player)
    local parts = player:getBodyDamage():getBodyParts()
    local healingAmount = WOUND_HEALING_MULTIPLIER * getGameTime():getMultiplier()

    for i = 0, parts:size() - 1 do
        local part = parts:get(i)

        for n, woundType in ipairs(wounds) do
            local currentTime = part["get" .. woundType .. "Time"](part)
            if woundType == "Bite" and not BITES_HEAL_FASTER then currentTime = -1 end -- Skip fast healing for bites if they don't heal faster
            
            if currentTime > 0 then
                local newTime = currentTime - healingAmount
                if (woundType == "DeepWound" and (part:haveGlass() or not part:bandaged()))
                    or (woundType == "Bleeding" and part:haveGlass()) then
                    newTime = math.max(3, newTime)
                end

                part["set" .. woundType .. "Time"](part, math.max(0, newTime))
                if newTime <= 0 or (DEEP_WOUNDS_FULLY_HEAL and woundType == "DeepWound" and newTime <= 3) then
                    finishWound(part, woundType)
                end
            end
        end
    end

    sendDamage(player)
end

local function onTick()
    SU.forEachValidPlayer(function(player)
        if player:hasTrait(MuttVirus.CharacterTrait.MUTT) then
            tryRemovePlayerInfection(player)
            
            if not player:isDead() and getGameTime():isNight() then
                updateWoundTimes(player)
            end
        end
    end)
end

Events.OnTick.Add(onTick)