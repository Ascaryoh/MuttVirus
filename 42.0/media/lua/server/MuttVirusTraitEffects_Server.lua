local SU = require "MuttVirusServerUtils"

local function onTick()
    SU.forEachValidPlayer(function(player)
        local bd = player:getBodyDamage()

        if player:hasTrait(MuttVirus.CharacterTrait.MUTT) then
            -- Players with the mutt trait can no longer become infected with the Knox Infection
            if bd:isInfected() then
                SU.removePlayerInfection(player)

                -- Sync all changes to player
                sendDamage(player)
                syncPlayerStats(player, 0x00800000) -- Sync code for zombie infection
            end
        end
    end)
end

Events.OnTick.Add(onTick)