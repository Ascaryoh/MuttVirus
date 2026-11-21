require "MF_ISMoodle"

-- This file registers any and all moodles for the mod

local function MuttVirusRegisterMoodle(name)
    if MF and type(MF.createMoodle) == "function" then
        MF.createMoodle(name)
    else
        print("Mutt Virus compatibility warning - Could not create Moodle with Moodle Framework API")
    end
end

if MF then
    MuttVirusRegisterMoodle("mutt")
else
    print("Mutt Virus compatibility warning - Moodle Framework API is unavailable")
end

local function MuttVirusGetMoodle(name, player)
    if not player then return nil end
    local playerNum = player:getIndex()

    return MF and type(MF.getMoodle) == "function" and MF.getMoodle(name, playerNum) or nil
end

function MuttVirusSetMoodleValue(name, player, value)
    local moodle = MuttVirusGetMoodle(name, player)

    if moodle and type(moodle.setValue) == "function" then
        moodle:setValue(value)
        return true
    else
        print("Mutt Virus compatibility warning - Could not set Moodle value with Moodle Framework API")
        return false
    end
end
