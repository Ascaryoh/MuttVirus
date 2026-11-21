-----------------------------
--- Mutt Virus REGISTRIES ---
-----------------------------
MuttVirus = MuttVirus or {} -- Mod def
MuttVirus.CharacterTrait = MuttVirus.CharacterTrait or {}

-- ====================
-- CHARACTER TRAITS
-- ====================
if not MuttVirus.CharacterTrait.MUTT then
    MuttVirus.CharacterTrait.MUTT = CharacterTrait.register("muttvirus:mutt")
end

if not MuttVirus.CharacterTrait.CATALYST then
    MuttVirus.CharacterTrait.CATALYST = CharacterTrait.register("muttvirus:catalyst")
end