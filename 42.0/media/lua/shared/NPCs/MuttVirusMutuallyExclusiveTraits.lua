-- This script registers mutually exclusive traits for the Mutt Virus mod
-- Might need to change this setup if I desire the ability to change the trait cost in sandbox settings...

local function MuttVirusRegisterTraitExclusivity()
    local exclusives = {
        CharacterTrait.NIGHT_VISION,
        -- Can add more in the future if needed
    }

    for _, trait in ipairs(exclusives) do
        CharacterTraitDefinition.setMutualExclusive(
            MuttVirus.CharacterTrait.CATALYST,
            trait
        )
    end
end

Events.OnGameBoot.Add(MuttVirusRegisterTraitExclusivity)
