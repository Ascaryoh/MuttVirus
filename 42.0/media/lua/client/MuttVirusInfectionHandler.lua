-- When a catalyst player would die from infection, they become a mutt instead.

local function MuttVirusInfectionHandler(player)
    if not player or player:isDead() then return end

    local traits = player:getCharacterTraits()
    local bd = player:getBodyDamage()

    -- Mutts are immune to the zombie virus
    if traits:get(MuttVirus.CharacterTrait.MUTT) then
        if bd:IsInfected() then
            bd:setInfected(false)
            bd:setInfectionLevel(0)
        end
        return
    end

    if not traits:get(MuttVirus.CharacterTrait.CATALYST) then return end

    if not bd:IsInfected() then return end

    -- Turn into a mutt when about to turn
    if bd:getApparentInfectionLevel() >= 99 then
        traits:remove(MuttVirus.CharacterTrait.CATALYST)
        traits:add(MuttVirus.CharacterTrait.MUTT)

        bd:setInfected(false)
        bd:RestoreToFullHealth()
    end
end

Events.OnPlayerUpdate.Add(MuttVirusInfectionHandler)
