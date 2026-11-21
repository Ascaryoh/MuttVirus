-- This file contains all events related to being turned into a mutt
    -- One time event for turning (calls when player is a mutt and it becomes night)
    -- One time event for reverting (calls when player is a mutt and it becomes day)
    -- Repeating event for being a mutt (calls every in-game minute while player is a mutt and it is night)

local function MuttVirusOnPlayerTurned(player)
    MuttVirusSetMoodleValue("mutt", player, 1)
end

Events.MuttVirus_PlayerTurned.Add(MuttVirusOnPlayerTurned)

local function MuttVirusPlayerMuttTick(player)
    -- TODO: add stuff ig
end

Events.MuttVirus_PlayerMuttTick.Add(MuttVirusPlayerMuttTick)

local function MuttVirusOnPlayerReverted(player)
    MuttVirusSetMoodleValue("mutt", player, 0.5)
end

Events.MuttVirus_PlayerReverted.Add(MuttVirusOnPlayerReverted)
