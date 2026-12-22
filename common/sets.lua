-- sets.lua - gear sets shared by every job. Loaded by gcinclude-rag.lua.
--
-- HOLIDAY / SEASONAL EVENT IDLE GEAR
-- Commands (type the same one again to turn it off):
--   /christmas      Starlight Celebration gear   (/xmas works too)
--   /halloween      Harvest Festival gear
--   /thanksgiving   same as /halloween (HorizonXI has no Thanksgiving event; Harvest Festival is the autumn one)
--   /easter         Egg Hunt Egg-stravaganza gear
--   /summer         Sunbreeze Festival swimwear   (/sunbreeze works too)
--   /yukata         Sunbreeze Festival yukata
--   /holiday        shows which holiday is on;  /holiday off  turns it off
--
-- While a holiday is on, its gear replaces your normal idle gear whenever you are idle
-- (not engaged, not resting, not casting). Engaged, casting and weapon skill sets are not touched.
-- Style lock is turned off when you switch a holiday on (and is not turned on again at job change
-- while one is on) so you can see the gear. Your choice survives job changes.
--
-- Each slot is a list: the first item you own (inventory or wardrobes) is worn. Items you don't
-- own are skipped, so race-specific items can all be listed. Every name below is from the
-- HorizonXI wiki event pages. Blocks marks an item that can't be worn with those slots
-- (it is skipped if you own a holiday item for one of them, otherwise they are emptied).
--
-- /HEALING IDLE GEAR
-- /healing (same command again turns it off) layers holiday.HealingPriority (bottom of this file)
-- over your idle gear, on any job. BLM and SMN also use it to build their Cure set.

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
holiday.Sets.xmas = holiday.Sets.christmas
holiday.Sets.thanksgiving = holiday.Sets.halloween
holiday.Sets.sunbreeze = holiday.Sets.summer

-- Commands handled here (gcinclude registers them as /<name> shortcuts).
holiday.Commands = { 'christmas', 'xmas', 'halloween', 'thanksgiving', 'easter', 'summer', 'sunbreeze', 'yukata', 'holiday' }

-- Global so the chosen holiday survives a job change. nil = off.
gcHoliday = gcHoliday

-- Name shown by gcdisplay while a holiday is on, or nil when off.
local DisplayNames = {
    christmas = 'Christmas', xmas = 'Christmas', halloween = 'Halloween', thanksgiving = 'Thanksgiving',
    easter = 'Easter', summer = 'Summer', sunbreeze = 'Summer', yukata = 'Yukata',
}
function holiday.DisplayName()
    return gcHoliday and DisplayNames[gcHoliday] or nil
end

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
        AshitaCore:GetChatManager():QueueCommand(-1, '/lockstyle off')
        local set = holiday.BuildSet()
        if (set == nil or next(set) == nil) then
            Say(holiday.Sets[cmd].Label .. ' gear on, but you own none of it (check inventory/wardrobes)')
        else
            Say(holiday.Sets[cmd].Label .. ' gear on')
        end
    end
    return true
end

-- ------------------------------------------------------------
-- Shared set builder: for each slot, the first entry (top = best) that you own, your job can
-- wear and you are high enough level for. An entry is 'Name' or { Name = 'Name', Level = n }.
-- ------------------------------------------------------------
local BuildOrder = { 'Main','Sub','Range','Ammo','Head','Neck','Ear1','Ear2','Body','Hands','Ring1','Ring2','Back','Waist','Legs','Feet' }
local Placeholders = { displaced = true, remove = true, empty = true, ignore = true }

local function OwnedCounts()
    local counts = {}
    local inv = AshitaCore:GetMemoryManager():GetInventory()
    for _, c in ipairs(Containers) do
        local ok, max = pcall(function() return inv:GetContainerCountMax(c) end)
        if (ok and max ~= nil and max > 0) then
            for i = 0, max do
                local item = inv:GetContainerItem(c, i)
                if (item ~= nil and item.Id ~= nil and item.Id ~= 0 and item.Id ~= 65535) then
                    counts[item.Id] = (counts[item.Id] or 0) + 1
                end
            end
        end
    end
    return counts
end

local cachedCounts, countsAt = nil, -100

function holiday.Build(lists)
    local now = os.clock()
    if (cachedCounts == nil or (now - countsAt) >= 2) then
        cachedCounts, countsAt = OwnedCounts(), now
    end
    local player = AshitaCore:GetMemoryManager():GetPlayer()
    local level, job = player:GetMainJobLevel(), player:GetMainJob()
    local out, used = {}, {}
    for _, slot in ipairs(BuildOrder) do
        for _, entry in ipairs(lists[slot] or {}) do
            local e = (type(entry) == 'table') and entry or { Name = entry }
            if (Placeholders[string.lower(e.Name)]) then
                if ((e.Level or 1) <= level) then
                    out[slot] = e.Name
                    break
                end
            else
                local res = resourceCache[e.Name]
                if (res == nil) then
                    res = AshitaCore:GetResourceManager():GetItemByName(e.Name, 0) or false
                    resourceCache[e.Name] = res
                end
                if (res and (e.Level or 1) <= level and (res.Level or 1) <= level
                    and (res.Jobs == nil or bit.band(res.Jobs, bit.lshift(1, job)) ~= 0)
                    and (cachedCounts[res.Id] or 0) > (used[res.Id] or 0)) then
                    used[res.Id] = (used[res.Id] or 0) + 1
                    out[slot] = e.Priority and { Name = e.Name, Priority = e.Priority } or e.Name
                    break
                end
            end
        end
    end
    return out
end

-- ------------------------------------------------------------
-- /healing
-- ------------------------------------------------------------
holiday.HealingPriority = {
    Main = {
        { Name = 'Apollo\'s Staff', Level = 51 },
        { Name = 'Light Staff', Level = 51 },
        { Name = 'Kukulcan\'s Staff', Level = 40 },
        { Name = 'Solid Wand', Level = 32 },
        { Name = 'Yew Wand +1', Level = 18 },
        { Name = 'Yew Wand', Level = 18 },
        { Name = 'Willow Wand +1', Level = 9 },
        { Name = 'Willow Wand', Level = 9 },
        { Name = 'Maple Wand', Level = 1 },
    },
    Sub = {
        { Name = 'Raptor Strap +1', Level = 55 },
        { Name = 'Raptor Strap', Level = 55 },
        { Name = 'displaced', Level = 1 },
    },
    Head = {
        { Name = 'Electrum Hairpin', Level = 40 },
        { Name = 'Seer\'s Crown +1', Level = 29 },
        { Name = 'Seer\'s Crown', Level = 29 },
        { Name = 'Silver Hairpin', Level = 20 },
        { Name = 'Brass Hairpin +1', Level = 10 },
        { Name = 'Brass Hairpin', Level = 10 },
        { Name = 'Bone Hairpin +1', Level = 5 },
        { Name = 'Bone Hairpin', Level = 5 },
    },
    Neck = {
        { Name = 'Ajari Necklace', Level = 58 },
        { Name = 'Promise Badge', Level = 48 },
        { Name = 'Holy Phial', Level = 26 },
        { Name = 'Justice Badge', Level = 7 },
    },
    Ear1 = {
        { Name = 'Aura Earring +1', Level = 31 },
        { Name = 'Black Earring', Level = 31 },
        { Name = 'Energy Earring +1', Level = 10 },
        { Name = 'Onyx Earring', Level = 10 },
    },
    Ear2 = {
        { Name = 'Aura Earring +1', Level = 31 },
        { Name = 'Black Earring', Level = 31 },
        { Name = 'Energy Earring +1', Level = 10 },
        { Name = 'Onyx Earring', Level = 10 },
    },
    Body = {
        { Name = 'Ryl.Sqr. Robe +1', Level = 43 },
        { Name = 'Ryl.Sqr. Robe', Level = 43 },
        { Name = 'Seer\'s Tunic +1', Level = 29 },
        { Name = 'Seer\'s Tunic', Level = 29 },
        { Name = 'Baron\'s Saio', Level = 20 },
        { Name = 'Linen Robe', Level = 12 },
    },
    Hands = {
        { Name = 'Devotee\'s Mitts', Level = 27 },
        { Name = 'Baron\'s Cuffs', Level = 20 },
        { Name = 'Mitts', Level = 8 },
    },
    Ring1 = {
        { Name = 'Ether Ring', Level = 40 },
        { Name = 'Astral Ring', Level = 10 },
        { Name = 'Bastokan Ring', Level = 1 },
        { Name = 'San d\'Orian Ring', Level = 1 },
        { Name = 'Windurstian Ring', Level = 1 },
    },
    Ring2 = {
        { Name = 'Solace Ring +1', Level = 36 },
        { Name = 'Solace Ring', Level = 36 },
        { Name = 'Astral Ring', Level = 10 },
    },
    Back = {
        { Name = 'Red Cape +1', Level = 43 },
        { Name = 'Red Cape', Level = 43 },
        { Name = 'White Cape +1', Level = 32 },
        { Name = 'White Cape', Level = 32 },
        { Name = 'Cape +1', Level = 7 },
        { Name = 'Cape', Level = 7 },
    },
    Waist = {
        { Name = 'Mohbwa Sash +1', Level = 20 },
        { Name = 'Mohbwa Sash', Level = 20 },
        { Name = 'Friar\'s Rope', Level = 14 },
    },
    Legs = {
        { Name = 'Evoker\'s Spats +1', Level = 52 },
        { Name = 'Evk. Spats +1', Level = 52 },
        { Name = 'Evoker\'s Spats', Level = 52 },
        { Name = 'Seer\'s Slacks +1', Level = 29 },
        { Name = 'Seer\'s Slacks', Level = 29 },
        { Name = 'Baron\'s Slops', Level = 20 },
        { Name = 'Linen Slops', Level = 12 },
        { Name = 'Slacks', Level = 8 },
    },
    Feet = {
        { Name = 'Seer\'s Pumps +1', Level = 29 },
        { Name = 'Seer\'s Pumps', Level = 29 },
        { Name = 'Mage\'s Sandals', Level = 20 },
        { Name = 'Holly Clogs', Level = 12 },
    },
}

local HealingWeaponJobs = { WHM = true, BLM = true, RDM = true, BRD = true, SMN = true }

-- Called after the job's HandleDefault. BLM and SMN have sets.Healing_Priority and do this
-- themselves; this covers every other job. Melee jobs keep their weapons.
function holiday.ApplyHealing(profile)
    if (gcdisplay == nil or gcdisplay.IdleSet ~= 'Healing') then return end
    if (profile ~= nil and profile.Sets ~= nil and profile.Sets.Healing_Priority ~= nil) then return end
    local player = gData.GetPlayer()
    if (player == nil or player.Status ~= 'Idle') then return end
    local set = holiday.Build(holiday.HealingPriority)
    if (not HealingWeaponJobs[player.MainJob] or set.Main == nil) then
        set.Main, set.Sub = nil, nil
    end
    gFunc.EquipSet(set)
end

return holiday
