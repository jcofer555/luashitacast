-- holiday.lua - holiday / seasonal event idle gear for every job.
-- Loaded by gcinclude-rag.lua, so no job file needs changing.
--
-- Commands (type the same one again to turn it off):
--   /christmas      Starlight Celebration gear
--   /halloween      Harvest Festival gear
--   /thanksgiving   same as /halloween (HorizonXI has no Thanksgiving event; Harvest Festival is the autumn one)
--   /easter         Egg Hunt Egg-stravaganza gear
--   /summer         Sunbreeze Festival swimwear   (/sunbreeze works too)
--   /yukata         Sunbreeze Festival yukata
--   /holiday        shows which holiday is on;  /holiday off  turns it off
--
-- While a holiday is on, its gear replaces your normal idle gear whenever you are idle
-- (not engaged, not resting, not casting). Engaged, casting and weapon skill sets are not touched,
-- and neither are Main/Sub/Range/Ammo. Your choice survives job changes.
--
-- Each slot is a list: the first item you own (inventory or wardrobes) is worn. Items you don't
-- own are skipped, so race-specific items can all be listed. Every name below is from the
-- HorizonXI wiki event pages. Blocks = '<slot>' marks an item that can't be worn with that slot
-- (it is skipped if you own a holiday item for that slot, otherwise that slot is emptied).

local holiday = {}

holiday.Sets = {
    christmas = {
        Label = 'Starlight Celebration',
		Main  = { 'Dream Bell +1', 'Dream bell' },
        Head  = { 'Dream Hat +1', 'Dream Hat', 'Snowman Cap' },
        Body  = { 'Dream Robe +1', 'Dream Robe' },
        Hands = { 'Dream Mittens +1', 'Dream Mittens' },
        Legs  = { 'Dream Trousers +1', 'Dream Pants +1', 'Dream Trousers', 'Dream Pants' },
        Feet  = { 'Dream Boots +1', 'Dream Boots' },
        Waist = { 'Gyokuto Obi' },
    },
    halloween = {
        Label = 'Harvest Festival',
        Head  = { 'Pumpkin Head II', 'Pumpkin Head', 'Horror Head II', 'Horror Head' },
                Body  = { { Name = 'Goblin Suit', Blocks = { 'Head', 'Feet' } }, { Name = 'Eerie Cloak', Blocks = 'Head' } },
    },
    easter = {
        Label = 'Egg Hunt Egg-stravaganza',
        Head  = { 'Egg Helm', 'Rabbit Cap' },
        Body  = { 'Morbol Apron' },
        Waist = { 'Rabbit Belt', 'Gyokuto Obi' },
    },
    summer = {
        Label = 'Sunbreeze Festival (swimwear)',
        Body  = {
            -- Midgardsormr rewards
            { Name = 'Custom Gilet +1', Blocks = 'Hands' }, { Name = 'Custom Top +1', Blocks = 'Hands' },
            { Name = 'Savage Top +1', Blocks = 'Hands' }, { Name = 'Magna Gilet +1', Blocks = 'Hands' },
            { Name = 'Magna Top +1', Blocks = 'Hands' }, { Name = 'Elder Gilet +1', Blocks = 'Hands' },
            { Name = 'Wonder Maillot +1', Blocks = 'Hands' }, { Name = 'Wonder Top +1', Blocks = 'Hands' },
            -- Racetrack (HQ) and Whack-a-mandie tops
            { Name = 'Hume Top +1', Blocks = 'Hands' }, { Name = 'Hume Gilet +1', Blocks = 'Hands' },
            { Name = 'Mithra Top +1', Blocks = 'Hands' }, { Name = 'Elvaan Top +1', Blocks = 'Hands' },
            { Name = 'Elvaan Gilet +1', Blocks = 'Hands' }, { Name = 'Galka Gilet +1', Blocks = 'Hands' },
            { Name = 'Tarutaru Top +1', Blocks = 'Hands' }, { Name = 'Tarutaru Maillot +1', Blocks = 'Hands' },
            { Name = 'Hume Top', Blocks = 'Hands' }, { Name = 'Hume Gilet', Blocks = 'Hands' },
            { Name = 'Mithra Top', Blocks = 'Hands' }, { Name = 'Elvaan Top', Blocks = 'Hands' },
            { Name = 'Elvaan Gilet', Blocks = 'Hands' }, { Name = 'Galka Gilet', Blocks = 'Hands' },
            { Name = 'Tarutaru Top', Blocks = 'Hands' }, { Name = 'Tarutaru Maillot', Blocks = 'Hands' },
        },
        Legs  = {
            'Hume Shorts +1', 'Hume Trunks +1', 'Mithra Shorts +1', 'Elvaan Shorts +1', 'Elvaan Trunks +1',
            'Galka Trunks +1', 'Tarutaru Shorts +1', 'Tarutaru Trunks +1',
            'Hume Shorts', 'Hume Trunks', 'Mithra Shorts', 'Elvaan Shorts', 'Elvaan Trunks',
            'Galka Trunks', 'Tarutaru Shorts', 'Tarutaru Trunks',
        },
    },
    yukata = {
        Label = 'Sunbreeze Festival (yukata)',
        Body  = { "Lord's Yukata", "Lady's Yukata", 'Onoko Yukata', 'Omina Yukata', 'Ominaeshi Yukata' },
    },
}
holiday.Sets.thanksgiving = holiday.Sets.halloween
holiday.Sets.sunbreeze = holiday.Sets.summer

-- Commands handled here (gcinclude registers them as /<name> shortcuts).
holiday.Commands = { 'christmas', 'halloween', 'thanksgiving', 'easter', 'summer', 'sunbreeze', 'yukata', 'holiday' }

-- Global so the chosen holiday survives a job change. nil = off.
gcHoliday = gcHoliday

local SlotOrder = { 'Main', 'Head', 'Neck', 'Ear1', 'Ear2', 'Hands', 'Ring1', 'Ring2', 'Back', 'Waist', 'Legs', 'Feet', 'Body' }
local Containers = { 0, 8, 10, 11, 12, 13, 14, 15, 16 } -- inventory + wardrobes 1-8

local ownedIds, ownedAt = nil, -100
local function OwnedIds()
    local now = os.clock()
    if (ownedIds == nil or (now - ownedAt) >= 5) then
        local ids = {}
        local inv = AshitaCore:GetMemoryManager():GetInventory()
        for _, c in ipairs(Containers) do
            local ok, max = pcall(function() return inv:GetContainerCountMax(c) end)
            if (ok and max ~= nil and max > 0) then
                for i = 0, max do
                    local item = inv:GetContainerItem(c, i)
                    if (item ~= nil and item.Id ~= nil and item.Id ~= 0 and item.Id ~= 65535) then
                        ids[item.Id] = true
                    end
                end
            end
        end
        ownedIds, ownedAt = ids, now
    end
    return ownedIds
end

local resourceCache = {}
local function Owns(name)
    local res = resourceCache[name]
    if (res == nil) then
        res = AshitaCore:GetResourceManager():GetItemByName(name, 0) or false
        resourceCache[name] = res
    end
    return res ~= false and OwnedIds()[res.Id] == true
end

local function FirstOwned(list)
    for _, entry in ipairs(list or {}) do
        local e = (type(entry) == 'table') and entry or { Name = entry }
        if (Owns(e.Name)) then return e end
    end
    return nil
end

-- Builds the set for the active holiday from what you own. Body is picked last so an item
-- that blocks a slot (Eerie Cloak / swim tops) only wins when that slot has no holiday item.
function holiday.BuildSet()
    local def = gcHoliday and holiday.Sets[gcHoliday]
    if (def == nil) then return nil end
    local out = {}
    for _, slot in ipairs(SlotOrder) do
        local list = def[slot]
        if (list ~= nil) then
            if (slot == 'Body') then
                for _, entry in ipairs(list) do
                    local e = (type(entry) == 'table') and entry or { Name = entry }
                    local blocks = (type(e.Blocks) == 'table') and e.Blocks or { e.Blocks }
                    local free = true
                    for _, s in ipairs(blocks) do
                        if (out[s] ~= nil) then free = false end
                    end
                    if (free and Owns(e.Name)) then
                        out.Body = e.Name
                        for _, s in ipairs(blocks) do out[s] = 'displaced' end
                        break
                    end
                end
            else
                local e = FirstOwned(list)
                if (e ~= nil) then out[slot] = e.Name end
            end
        end
    end
    if (out.Main ~= nil) then out.Sub = 'remove' end -- bell is one-handed, so no grip
    return out
end

-- Called after the job's HandleDefault. Only acts while idle.
function holiday.Apply()
    if (gcHoliday == nil) then return end
    local player = gData.GetPlayer()
    if (player == nil or player.Status ~= 'Idle') then return end
	    if (gData.GetPetAction() ~= nil) then return end -- leave Blood Pact gear alone
    local set = holiday.BuildSet()
    if (set ~= nil and next(set) ~= nil) then
        gFunc.EquipSet(set)
    end
end

local function Say(text)
    print(chat.header('Holiday'):append(chat.message(text)))
end

-- Returns true if the command was a holiday command.
function holiday.DoCommand(args)
    local cmd = args[1] and args[1]:lower()
    if (cmd == nil) then return false end
    if (cmd == 'holiday') then
        if (args[2] ~= nil and args[2]:lower() == 'off') then
            gcHoliday = nil
            Say('Holiday gear off')
        elseif (gcHoliday ~= nil) then
            Say('Holiday gear: ' .. holiday.Sets[gcHoliday].Label)
        else
            Say('Holiday gear is off. Use /christmas, /halloween, /thanksgiving, /easter, /summer or /yukata')
        end
        return true
    end
    if (holiday.Sets[cmd] == nil) then return false end
    if (gcHoliday ~= nil and holiday.Sets[gcHoliday] == holiday.Sets[cmd]) then
        gcHoliday = nil
        Say('Holiday gear off')
    else
        gcHoliday = cmd
        local set = holiday.BuildSet()
        if (set == nil or next(set) == nil) then
            Say(holiday.Sets[cmd].Label .. ' gear on, but you own none of it (check inventory/wardrobes)')
        else
            Say(holiday.Sets[cmd].Label .. ' gear on')
        end
    end
    return true
end

return holiday
