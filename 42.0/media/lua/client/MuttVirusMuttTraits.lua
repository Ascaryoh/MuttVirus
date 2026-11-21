require "MuttVirusMoodles"

-- Update this to work for splitscreen (iterate through all client players...)
local function MuttVirusUpdateMuttTraits()
    local player = getPlayer()

    local hasMuttTrait = player:getCharacterTraits():get(MuttVirus.CharacterTrait.MUTT)
    local isNight = getGameTime():isNight()

    MuttVirusSetMoodleValue("mutt", player, hasMuttTrait and isNight and 1 or 0.5)
end

Events.EveryOneMinute.Add(MuttVirusUpdateMuttTraits)