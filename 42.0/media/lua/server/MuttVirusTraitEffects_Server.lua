local Utils = require "Utils/MuttVirusSharedUtils"

local function getSandboxCfg()
    local cfg = SandboxVars.MuttVirus
    return {
        -- Mutt stat options
        MUTTS_NEVER_PANIC = cfg and cfg.MuttsNeverPanic ~= false,
        HUNGER_RATE_MULTIPLIER = cfg and cfg.HungerRateMultiplier or 2,

        -- Mutt healing options
        WOUND_HEALING_STEP = cfg and cfg.WoundHealingStep or 0.01,
        BITES_HEAL_FASTER = cfg and cfg.BitesHealFaster ~= false,
        DEEP_WOUND_HEAL_CRITERIA = cfg and cfg.DeepWoundHealCriteria or 1, -- 1 = No criteria, 2 = Only no glass, 3 = No glass and bandaged
        BULLETS_AUTOMATICALLY_UNLODGE = cfg and cfg.BulletsAutomaticallyUnlodge ~= false,
        BULLET_UNLODGE_SKILL = cfg and cfg.BulletUnlodgeSkill or 10,
    }
end

local function tryRemovePlayerInfection(player)
    -- Players with the mutt trait can no longer become infected with the Knox Infection
    if player:getBodyDamage():isInfected() then
        Utils.removePlayerInfection(player)
        sendDamage(player)
        Utils.syncPlayerStat(player, CharacterStat.ZOMBIE_INFECTION)
    end
end

local woundTypes = { "Scratch", "Cut", "DeepWound", "Bite", "Bleeding", "Burn", "Fracture", }

-- Helper function for clearing a wound after it should heal
-- Consider removing additional panic on deep wound heal
local function finishWound(part, woundType)
    local cfg = getSandboxCfg()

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
        if part:haveBullet() and cfg.BULLETS_AUTOMATICALLY_UNLODGE then
            part:setHaveBullet(false, cfg.BULLET_UNLODGE_SKILL)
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
    local cfg = getSandboxCfg()
    local parts = player:getBodyDamage():getBodyParts()
    local healingAmount = cfg.WOUND_HEALING_STEP * getGameTime():getMultiplier()

    for i = 0, parts:size() - 1 do
        local part = parts:get(i)

        for _, woundType in ipairs(woundTypes) do
            local currentTime = part["get" .. woundType .. "Time"](part)

            -- Skip certain wounds under certain conditions
            if woundType == "Bite" and not cfg.BITES_HEAL_FASTER then currentTime = -1 end -- Skip fast healing for bites if they don't heal faster
            if woundType == "Bleeding" and part:bitten() and not cfg.BITES_HEAL_FASTER then currentTime = -1 end -- Skip fast healing for bleeding wounds if the part is bitten and bites don't heal faster
            
            if currentTime > 0 then
                local newTime = currentTime - healingAmount
                if (woundType == "DeepWound" and (part:haveGlass() or not part:bandaged()))
                    or (woundType == "Bleeding" and part:haveGlass()) then
                    newTime = math.max(3, newTime)
                end

                part["set" .. woundType .. "Time"](part, math.max(0, newTime))
                local deepWoundFlag = woundType == "DeepWound" and (cfg.DEEP_WOUND_HEAL_CRITERIA == 1 or (cfg.DEEP_WOUND_HEAL_CRITERIA == 2 and not part:haveGlass())) and newTime <= 3
                if newTime <= 0 or deepWoundFlag then
                    finishWound(part, woundType)
                end
            end
        end
    end

    sendDamage(player)
end

local traitStatuses = { GOOD = "good", BAD = "bad", NONE = "none", }

local function updatePlayerTrait(player, traitName, traitInfo)
    if traitInfo.exclusive and player:hasTrait(traitInfo.exclusive) then return end

    local traits = player:getCharacterTraits()
    local md = player:getModData()
    local isNight = getGameTime():isNight()

    local key = "MuttVirusCached" .. traitName
    local cachedTrait = md[key]

    if isNight then
        if cachedTrait == nil then
            if traitInfo.good and player:hasTrait(traitInfo.good) then
                md[key] = traitStatuses.GOOD
            elseif traitInfo.bad and player:hasTrait(traitInfo.bad) then
                md[key] = traitStatuses.BAD
            else
                md[key] = traitStatuses.NONE
            end
        end

        if traitInfo.bad then
            Utils.removeTrait(player, traitInfo.bad)
        end
        if traitInfo.good then
            Utils.addTrait(player, traitInfo.good)
        end
    elseif not isNight and cachedTrait ~= nil then
        if cachedTrait ~= traitStatuses.GOOD then
            if traitInfo.good then
                Utils.removeTrait(player, traitInfo.good)
            end
            if traitInfo.bad and cachedTrait == traitStatuses.BAD then
                Utils.addTrait(player, traitInfo.bad)
            end
        end

        if traitInfo.good and cachedTrait == traitStatuses.GOOD then
            Utils.addTrait(player, traitInfo.good)
        end

        md[key] = nil
    end
end

local function increaseHunger(player)
    local cfg = getSandboxCfg()

    local stats = player:getStats()
    local isWellFed = player:getMoodles():getMoodleLevel(MoodleType.FOOD_EATEN) > 0

    local hungerBaseRate = 0.0000096 -- This value comes from vanilla
    local hungerRate = (cfg.HUNGER_RATE_MULTIPLIER - 1) * hungerBaseRate -- Minus 1 here b/c this adds to the already existing hunger drain in vanilla, it does not replace it

    local appetite = 1 - stats:get(CharacterStat.HUNGER)
    if player:hasTrait(CharacterTrait.HEARTY_APPETITE) then appetite = appetite * 1.5 end
    if player:hasTrait(CharacterTrait.LIGHT_EATER) then appetite = appetite * 0.75 end

    local gameTime = getGameTime()
    local amount = hungerRate * getSandboxOptions():getStatsDecreaseMultiplier()
        * appetite * gameTime:getMultiplier() * gameTime:getDeltaMinutesPerDay()
        * player:getHungerMultiplier()

    if amount ~= 0 then
        stats:add(CharacterStat.HUNGER, amount)
        Utils.syncPlayerStat(player, CharacterStat.HUNGER)
    end
end

-- If the player has the exclusive traits, then they won't get any of the associated good traits during nighttime
local traitTypes = {
    NightVision = { good = CharacterTrait.NIGHT_VISION, },
    Sight = { good = CharacterTrait.EAGLE_EYED, exclusive = CharacterTrait.SHORT_SIGHTED, },
    Hearing = { good = CharacterTrait.KEEN_HEARING, bad = CharacterTrait.HARD_OF_HEARING, exclusive = CharacterTrait.DEAF, },
    Stomach = { good = CharacterTrait.IRON_GUT, bad = CharacterTrait.WEAK_STOMACH, },
    Hemophobia = { bad = CharacterTrait.HEMOPHOBIC, },
}

local function onTick()
    Utils.forEachValidPlayer(function(player)
        if player:hasTrait(MuttVirus.CharacterTrait.MUTT) then
            tryRemovePlayerInfection(player)

            for traitName, traitInfo in pairs(traitTypes) do
                updatePlayerTrait(player, traitName, traitInfo)
            end

            if not player:isDead() and getGameTime():isNight() then
                -- Player hunger stuff
                if not player:isAsleep() then
                    increaseHunger(player)
                end

                -- Reset player panic
                local cfg = getSandboxCfg()
                local stats = player:getStats()
                if cfg.MUTTS_NEVER_PANIC and stats:get(CharacterStat.PANIC) > 0 then
                    stats:reset(CharacterStat.PANIC)
                    Utils.syncPlayerStat(player, CharacterStat.PANIC)
                end

                updateWoundTimes(player)
            end
        end
    end)
end

Events.OnTick.Add(onTick)