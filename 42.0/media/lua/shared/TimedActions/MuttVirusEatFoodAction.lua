-- This script edits the vanilla ISEatFoodAction to add protection for Mutt trait players at night

require "TimedActions/ISEatFoodAction"

-- Maybe make it so that eating raw food still has benefits?

local function eatWithFoodProtection(action, eat, ...)
    local player = action.character
    local food = action.item
    if not player or not instanceof(player, "IsoPlayer") or player:isDead()
        or not player:hasTrait(MuttVirus.CharacterTrait.MUTT) or not getGameTime():isNight()
        or not food or not instanceof(food, "Food") then
        return eat(action, ...)
    end

    -- Allow the player to eat raw foods and rotten foods without penalty at night if they have the Mutt trait
    local dangerousRaw = not food:isCooked() and food:isbDangerousUncooked()
    local rotten = food:getAge() >= food:getOffAgeMax()
    if not dangerousRaw and not rotten then
        return eat(action, ...)
    end

    local stats = player:getStats()
    local bodyDamage = player:getBodyDamage()
    local poison = stats:get(CharacterStat.POISON)
    -- local unhappiness = stats:get(CharacterStat.UNHAPPINESS)
    local healingTimer = bodyDamage:getHealthFromFoodTimer()
    local restorePoison = food:getPoisonPower() <= 0 and not food:isTainted() and not food:getOnEat()

    local result = eat(action, ...)

    local syncFlags = 0
    if restorePoison and stats:get(CharacterStat.POISON) > poison then
        stats:set(CharacterStat.POISON, poison)
        syncFlags = syncFlags + 0x00004000
    end
    -- if stats:get(CharacterStat.UNHAPPINESS) > unhappiness then
    --     stats:set(CharacterStat.UNHAPPINESS, unhappiness)
    --     syncFlags = syncFlags + 0x00100000
    -- end
    if dangerousRaw and bodyDamage:getHealthFromFoodTimer() < healingTimer then
        bodyDamage:setHealthFromFoodTimer(healingTimer)
    end
    if syncFlags ~= 0 then
        syncPlayerStats(player, syncFlags)
    end

    return result
end

local completeEating = ISEatFoodAction.complete
function ISEatFoodAction:complete()
    return eatWithFoodProtection(self, completeEating)
end

local eatInterruptedFood = ISEatFoodAction.eat
function ISEatFoodAction:eat(food, percentage)
    return eatWithFoodProtection(self, eatInterruptedFood, food, percentage)
end