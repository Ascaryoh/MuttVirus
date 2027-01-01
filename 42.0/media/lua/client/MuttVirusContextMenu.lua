local Utils = require "Utils/MuttVirusSharedUtils"

-- Helper function that gets a corpse from a square
local function getCorpsesFromSquare(square)
    local result = {}
    local seen   = {}
    if not square then return result end

    local function addBodies(col)
        if not col or col:size() == 0 then return end
        for i = 0, col:size() - 1 do
            local db = col:get(i)
            if instanceof(db, "IsoDeadBody") and not db:isAnimal() then
                local id = tostring(db)
                if not seen[id] then
                    seen[id] = true
                    table.insert(result, db)
                end
            end
        end
    end

    addBodies(square:getDeadBodys())
    if #result == 0 then addBodies(square:getStaticMovingObjects()) end
    return result
end

-- Helper function to get all corpse entries from a list of world objects
-- Returns a table of entries, each containing a corpse and its square
-- This function could be improved because we iterate over ALL dead bodies I think...
local function getAllEntries(worldobjects)
    local allEntries = {}
    local seen       = {}
 
    local function addEntry(dead, square)
        local id = tostring(dead)
        if not seen[id] then
            seen[id] = true
            table.insert(allEntries, { corpse = dead, square = square })
        end
    end
 
    for _, v in ipairs(worldobjects) do
        if instanceof(v, "IsoDeadBody") and not v:isAnimal() then
            local ok, square = pcall(function() return v:getSquare() end)
            if ok and square then addEntry(v, square) end
        end
    end
 
    if #allEntries == 0 then
        for _, v in ipairs(worldobjects) do
            if v and type(v.getSquare) == "function" then
                local ok, square = pcall(function() return v:getSquare() end)
                if ok and square then
                    for dy = -1, 1 do
                        for dx = -1, 1 do
                            local square2 = getCell():getGridSquare(square:getX() + dx, square:getY() + dy, square:getZ())
                            if square2 then
                                for _, dead in ipairs(getCorpsesFromSquare(square2)) do
                                    addEntry(dead, square2)
                                end
                            end
                        end
                    end
                    break
                end
            end
        end
    end
 
    if #allEntries == 0 then return end
    return allEntries
end

local function onEatCorpse(player, corpse, square)
    if not corpse or not square then return end
    if not luautils.walkAdj(player, square) then return end

    ISTimedActionQueue.add(MuttVirusEatCorpseAction:new(player, corpse, square))
end

local function applyScriptItemIcon(option, fullType)
    local scriptItem = ScriptManager.instance:FindItem(fullType)
    if not scriptItem then return end
    local tex = scriptItem:getNormalTexture()
    if scriptItem.getIconsForTexture and scriptItem:getIconsForTexture() and not scriptItem:getIconsForTexture():isEmpty() then
        tex = scriptItem:getIconsForTexture():get(0)
    end
    if tex then option.iconTexture = tex end
end

-- Helper function to add action options to the context menu
local function addActionOptions(context, player, entries, actionLabel, handler, filterFn)
    local filtered = {}
    for _, e in ipairs(entries) do
        if not filterFn or filterFn(e) then
            table.insert(filtered, e)
        end
    end
    if #filtered == 0 then return end

    -- Make a submenu for option(s)
    local parent = context:addOption(getText(actionLabel), {}, nil)

    local subMenu = ISContextMenu:getNew(context)
    context:addSubMenu(parent, subMenu)

    for _, entry in ipairs(filtered) do
        local option = subMenu:addOption(
            getText("IGUI_ItemCat_Corpse"),
            player,
            handler,
            entry.corpse,
            entry.square
        )

        applyScriptItemIcon(option, entry.corpse:isFemale() and "Base.CorpseFemale" or "Base.CorpseMale")
        ISWorldObjectContextMenu.initWorldItemHighlightOption(option, entry.corpse)
    end
end

local function doMuttVirusContextMenu(playerNum, context, worldObjects, test)
    if test and ISWorldObjectContextMenu.Test then return true end

    local player = getSpecificPlayer(playerNum)
	if not player then return end

    local isTurned = Utils.isPlayerTurned(player)
    if not isTurned then return end

    -- Get all the corpses on the square
    local allEntries = getAllEntries(worldObjects)
    if not allEntries then return end

    -- Add options
    addActionOptions(
        context,
        player,
        allEntries,
        "ContextMenu_MuttVirus_EatCorpse",
        onEatCorpse,
        function(e) return not e.corpse:isSkeleton() and not e.corpse:getModData().isEaten end
    )
end

Events.OnFillWorldObjectContextMenu.Add(doMuttVirusContextMenu)