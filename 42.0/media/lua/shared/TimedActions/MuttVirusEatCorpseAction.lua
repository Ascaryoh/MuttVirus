-- This action allows turned players to eat zed and human corpses that are NOT skeletons

local Utils = require "Utils/MuttVirusSharedUtils"
require "TimedActions/ISBaseTimedAction"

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
    local corpse = self.corpse
    if corpse then
        corpse:getModData().isEaten = true
    end

    return true
end

function MuttVirusEatCorpseAction:getDuration()
    if self.character:isTimedActionInstant() then
        return 1;
    end
    return 200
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