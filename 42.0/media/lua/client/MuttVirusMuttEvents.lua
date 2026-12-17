-- This file contains all events related to being turned into a mutt
    -- One time event for turning (calls when player is a mutt and it becomes night)
    -- One time event for reverting (calls when player is a mutt and it becomes day)
    -- Repeating event for being a mutt (calls on player update while player is a mutt and it is night)

local function MuttVirusOnPlayerTurned(player)
    MuttVirusSetMoodleValue("mutt", player, 1)
end

Events.MuttVirus_PlayerTurned.Add(MuttVirusOnPlayerTurned)

local function MuttVirusPlayerMuttUpdate(player)
    player:getStats():reset(CharacterStat.PANIC) -- Turned players should have no panic
end

Events.MuttVirus_PlayerMuttUpdate.Add(MuttVirusPlayerMuttUpdate)

local function MuttVirusOnPlayerReverted(player)
    MuttVirusSetMoodleValue("mutt", player, 0.5)
end

Events.MuttVirus_PlayerReverted.Add(MuttVirusOnPlayerReverted)
