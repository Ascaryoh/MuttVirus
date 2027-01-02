-- This action allows turned players to eat zed and human corpses that are NOT skeletons

local Utils = require "Utils/MuttVirusSharedUtils"
require "TimedActions/ISBaseTimedAction"

local function getSandboxCfg()
    local cfg = SandboxVars.MuttVirus
    return {
        -- Mutt eating corpse options
        EATING_CORPSE_UNHAPPINESS_RELIEF = cfg and cfg.EatingCorpseUnhappinessRelief or 25.0,
        EATING_CORPSE_BOREDOM_RELIEF = cfg and cfg.EatingCorpseBoredomRelief or 20.0,
        EATING_CORPSE_STRESS_RELIEF = cfg and cfg.EatingCorpseStressRelief or 0.30,
        EATING_CORPSE_HUNGER_RELIEF = cfg and cfg.EatingCorpseHungerRelief or 0.20,
        EATING_HUMAN_CORPSE_MULTIPLIER = cfg and cfg.EatingHumanCorpseMultiplier or 2.0,
    }
end

MuttVirusEatCorpseAction = ISBaseTimedAction:derive("MuttVirusEatCorpseAction")

function MuttVirusEatCorpseAction:isValid()
    local corpse = self.corpse
    if not corpse then return false end

    local isEaten = corpse:getModData().isEaten
    return not corpse:isSkeleton() and not isEaten and self.square ~= nil
end

function MuttVirusEatCorpseAction:waitToStart()
    self.character:faceThisObject(self.corpse)
    return self.character:shouldBeTurning()
end

function MuttVirusEatCorpseAction:update()
    self.character:faceThisObject(self.corpse)
end

function MuttVirusEatCorpseAction:start()
    self:setActionAnim(ZombRand(2) == 0 and "MuttVirusEatCorpse" or "MuttVirusEatCorpseOnKnees")
    self.sound = self.character:getEmitter():playSound("EatingCorpse")
end

function MuttVirusEatCorpseAction:stop()
    if self.sound and self.character:getEmitter():isPlaying(self.sound) then
        self.character:getEmitter():stopSound(self.sound)
        self.sound = nil
    end
    ISBaseTimedAction.stop(self)
end

function MuttVirusEatCorpseAction:perform()
    if self.sound and self.character:getEmitter():isPlaying(self.sound) then
        self.character:getEmitter():stopSound(self.sound)
        self.sound = nil
    end
    ISBaseTimedAction.perform(self)
end

function MuttVirusEatCorpseAction:complete()
    local cfg = getSandboxCfg()
    self.corpse:getModData().isEaten = true

    -- Add blood to ground (3 to 8)
    local characterSquare = self.character:getCurrentSquare()
    if characterSquare then addBloodSplat(characterSquare, ZombRand(3, 9)) end
    addBloodSplat(self.square, ZombRand(3, 9))

    -- Add blood to character (1 to 2 for each)
    local parts = {
        BloodBodyPartType.Head,
        BloodBodyPartType.Neck,
        -- BloodBodyPartType.Torso_Upper,
        BloodBodyPartType.Hand_L,
        BloodBodyPartType.Hand_R,
    }

    for _, part in ipairs(parts) do
        for i = 0, ZombRand(2) do
            self.character:addBlood(part, true, false, false)
        end
    end

    syncVisuals(self.character)
    syncClothingFields(self.character)
    sendHumanVisual(self.character)

    -- Update player stats (lower unhappiness, boredom, stress, and hunger)
    local stats = self.character:getStats()
    local isHumanCorpse = not self.corpse:isZombie() and not self.corpse:isAnimal() and not self.corpse:isSkeleton()
    local multiplier = isHumanCorpse and cfg.EATING_HUMAN_CORPSE_MULTIPLIER or 1

    stats:add(CharacterStat.UNHAPPINESS, -cfg.EATING_CORPSE_UNHAPPINESS_RELIEF * multiplier)
    stats:add(CharacterStat.BOREDOM, -cfg.EATING_CORPSE_BOREDOM_RELIEF * multiplier)
    stats:add(CharacterStat.STRESS, -cfg.EATING_CORPSE_STRESS_RELIEF * multiplier)
    stats:add(CharacterStat.HUNGER, -cfg.EATING_CORPSE_HUNGER_RELIEF)
    Utils.syncPlayerStats(self.character, {
        CharacterStat.UNHAPPINESS,
        CharacterStat.BOREDOM,
        CharacterStat.STRESS,
        CharacterStat.HUNGER,
    })

    -- Sync player hunger stuffs
    if stats:isAtMinimum(CharacterStat.HUNGER) then
        local bodyDamage = self.character:getBodyDamage()
        local foodTimer = math.floor(bodyDamage:getHealthFromFoodTimer() + cfg.EATING_CORPSE_HUNGER_RELIEF * 13000)
        bodyDamage:setHealthFromFoodTimer(math.min(foodTimer, 11000))
        sendSyncPlayerFields(self.character, 0x08) -- Sync flag for main body damage fields
    end

    local nutrition = self.character:getNutrition()
    nutrition:setCalories(nutrition:getCalories() + 110)
    nutrition:setProteins(nutrition:getProteins() + 15.81)
    nutrition:setLipids(nutrition:getLipids() + 4.675)
    syncPlayerStats(self.character, -1) -- Sync flag for nutrition

    return true
end

function MuttVirusEatCorpseAction:getDuration()
    if self.character:isTimedActionInstant() then
        return 1;
    end
    return 250
end

function MuttVirusEatCorpseAction:new(character, corpse, square)
    local o = ISBaseTimedAction.new(self, character)
    setmetatable(o, self)
    self.__index = self

    o.character  = character
    o.corpse     = corpse
    o.square     = square
    o.stopOnWalk = true
    o.stopOnRun  = true
    o.maxTime    = o:getDuration()

    return o
end