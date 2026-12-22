-- starting.lua - level 1-9 idle gear shared by every job.
-- Each job file calls starting.Attach(sets), which adds these items to the bottom of its
-- Idle_Priority lists (every slot except Main, Sub, Range and Ammo).
--   * Lv1-9:   this is what you wear.
--   * Lv10+:   the job's own Idle_Priority wins; a slot it has nothing for falls back to these.
-- Lists are best first: the first item you own, can wear and are high enough level for is used.
-- Level is the item's equip level. Add your own items anywhere in a list.

local starting = {}

starting.Gear = {
    Head = {
        { Name = 'Cmp. Eye Circlet', Level = 9 },
        { Name = 'Hachimaki +1', Level = 8 },
        { Name = 'Hachimaki', Level = 8 },
        { Name = 'Lth. Bandana +1', Level = 7 },
        { Name = 'Leather Bandana', Level = 7 },
        { Name = 'Traveler\'s Hat', Level = 6 },
        { Name = 'Bone Hairpin +1', Level = 5 },
        { Name = 'Bone Hairpin', Level = 5 },
        { Name = 'Windshear Hat', Level = 4 },
        { Name = 'Dream Ribbon', Level = 1 },
        { Name = 'Bronze Cap +1', Level = 1 },
        { Name = 'Bronze Cap', Level = 1 },
        { Name = 'Circlet +1', Level = 1 },
        { Name = 'Circlet', Level = 1 },
        { Name = 'Copper Hairpin +1', Level = 1 },
        { Name = 'Copper Hairpin', Level = 1 },
        { Name = 'Dream Hat +1', Level = 1 },
        { Name = 'Dream Hat', Level = 1 },
        { Name = 'Onion Cap', Level = 1 },
    },
    Neck = {
        { Name = 'Dog Collar', Level = 9 },
        { Name = 'Justice Badge', Level = 7 },
        { Name = 'Feather Collar +1', Level = 7 },
        { Name = 'Feather Collar', Level = 7 },
        { Name = 'Leather Gorget +1', Level = 7 },
        { Name = 'Leather Gorget', Level = 7 },
        { Name = 'Rabbit Charm', Level = 7 },
        { Name = 'Wing Pendant', Level = 7 },
    },
    Ear = {
        { Name = 'Protect Earring', Level = 9 },
        { Name = 'Cassie Earring', Level = 1 },
    },
    Body = {
        { Name = 'Kenpogi +1', Level = 8 },
        { Name = 'Kenpogi', Level = 8 },
        { Name = 'Tunic +1', Level = 8 },
        { Name = 'Tunic', Level = 8 },
        { Name = 'Leather Vest +1', Level = 7 },
        { Name = 'Leather Vest', Level = 7 },
        { Name = 'Bronze Harness +1', Level = 1 },
        { Name = 'Bronze Harness', Level = 1 },
        { Name = 'Robe +1', Level = 1 },
        { Name = 'Dream Robe +1', Level = 1 },
		{ Name = 'Robe', Level = 1 },
        { Name = 'Dream Robe', Level = 1 },
        { Name = 'Fsh. Tunica', Level = 1 },
        { Name = 'Hume Tunic', Level = 1 },
        { Name = 'Hume Vest', Level = 1 },
        { Name = 'Elvaan Jerkin', Level = 1 },
        { Name = 'Elvaan Bodice', Level = 1 },
        { Name = 'Tarutaru Kaftan', Level = 1 },
        { Name = 'Mithran Separates', Level = 1 },
        { Name = 'Galkan Surcoat', Level = 1 },
        { Name = 'Onion Harness', Level = 1 },
    },
    Hands = {
        { Name = 'Coarse Gauntlets', Level = 9 },
        { Name = 'Mitts +1', Level = 8 },
        { Name = 'Mitts', Level = 8 },
        { Name = 'Tekko +1', Level = 8 },
        { Name = 'Tekko', Level = 8 },
        { Name = 'Leather Gloves +1', Level = 7 },
        { Name = 'Leather Gloves', Level = 7 },
		{ Name = 'Dream Mittens +1', Level = 1 },		
        { Name = 'Bronze Mittens +1', Level = 1 },
        { Name = 'Bronze Mittens', Level = 1 },
        { Name = 'Cuffs +1', Level = 1 },
        { Name = 'Dream Mittens', Level = 1 },		
        { Name = 'Cuffs', Level = 1 },
        { Name = 'Fsh. Gloves', Level = 1 },
        { Name = 'Hume M Gloves', Level = 1 },
        { Name = 'Hume F Gloves', Level = 1 },
        { Name = 'Elvaan Gloves', Level = 1 },
        { Name = 'Elvaan Gauntlets', Level = 1 },
        { Name = 'Tarutaru Mitts', Level = 1 },
        { Name = 'Mithran Gauntlets', Level = 1 },
        { Name = 'Galkan Bracers', Level = 1 },
    },
    Ring = {
        { Name = 'Desperado Ring', Level = 9 },
        { Name = 'Bastokan Ring', Level = 1 },
        { Name = 'San d\'Orian Ring', Level = 1 },
        { Name = 'Windurstian Ring', Level = 1 },
        { Name = 'Brass Ring +1', Level = 7 },
        { Name = 'Brass Ring', Level = 7 },
        { Name = 'Copper Ring +1', Level = 1 },
        { Name = 'Copper Ring', Level = 1 },
    },
    Back = {
        { Name = 'Cape +1', Level = 7 },
        { Name = 'Cape', Level = 7 },
        { Name = 'Rabbit Mantle +1', Level = 4 },
        { Name = 'Rabbit Mantle', Level = 4 },
    },
    Waist = {
        { Name = 'Leather Belt +1', Level = 7 },
        { Name = 'Leather Belt', Level = 7 },
        { Name = 'Heko Obi +1', Level = 8 },
        { Name = 'Heko Obi', Level = 8 },
        { Name = 'White Belt', Level = 1 },
        { Name = 'Blood Stone +1', Level = 1 },
        { Name = 'Blood Stone', Level = 1 },
    },
    Legs = {
        { Name = 'Slacks +1', Level = 8 },
        { Name = 'Slacks', Level = 8 },
        { Name = 'Sitabaki +1', Level = 8 },
        { Name = 'Sitabaki', Level = 8 },
        { Name = 'Lth. Trousers +1', Level = 7 },
        { Name = 'Leather Trousers +1', Level = 7 },
        { Name = 'Leather Trousers', Level = 7 },
        { Name = 'Brz. Subligar +1', Level = 1 },
		{ Name = 'Dream Trousers +1', Level = 1 },
		{ Name = 'Dream Pants +1', Level = 1 },
        { Name = 'Bronze Subligar', Level = 1 },
        { Name = 'Slops +1', Level = 1 },
		{ Name = 'Dream Trousers', Level = 1 },
        { Name = 'Dream Pants', Level = 1 },		
        { Name = 'Slops', Level = 1 },
        { Name = 'Fisherman\'s Hose', Level = 1 },
        { Name = 'Hume Slacks', Level = 1 },
        { Name = 'Hume Pants', Level = 1 },
        { Name = 'Elvaan M Chausses', Level = 1 },
        { Name = 'Elvaan F Chausses', Level = 1 },
        { Name = 'Tarutaru Braccae', Level = 1 },
        { Name = 'Mithran Loincloth', Level = 1 },
        { Name = 'Galkan Braguette', Level = 1 },
    },
    Feet = {
        { Name = 'Leaping Boots', Level = 7 },
        { Name = 'Bounding Boots', Level = 7 },
        { Name = 'Coarse Leggings', Level = 6 },
        { Name = 'Kyahan +1', Level = 8 },
        { Name = 'Kyahan', Level = 8 },
        { Name = 'Solea +1', Level = 8 },
        { Name = 'Solea', Level = 8 },
        { Name = 'Lth. Highboots +1', Level = 7 },
        { Name = 'Leather Highboots', Level = 7 },
        { Name = 'Dream Boots +1', Level = 1 },
        { Name = 'Brz. Leggings +1', Level = 1 },
        { Name = 'Ash Clogs +1', Level = 1 },
        { Name = 'Dream Boots', Level = 1 },
        { Name = 'Bronze Leggings', Level = 1 },
        { Name = 'Ash Clogs', Level = 1 },
        { Name = 'Fisherman\'s Boots', Level = 1 },
        { Name = 'Hume M Boots', Level = 1 },
        { Name = 'Hume F Boots', Level = 1 },
        { Name = 'Elvaan M Ledelsens', Level = 1 },
        { Name = 'Elvaan F Ledelsens', Level = 1 },
        { Name = 'Tarutaru Clomps', Level = 1 },
        { Name = 'Mithran Gaiters', Level = 1 },
        { Name = 'Galkan Sandals', Level = 1 },
    },
}

local Slots = {
    Head = 'Head', Neck = 'Neck', Ear1 = 'Ear', Ear2 = 'Ear', Body = 'Body', Hands = 'Hands',
    Ring1 = 'Ring', Ring2 = 'Ring', Back = 'Back', Waist = 'Waist', Legs = 'Legs', Feet = 'Feet',
}

-- Items your current main job can't wear are left out (not every job engine checks this).
local function JobCanWear(name, job)
    local res = AshitaCore:GetResourceManager():GetItemByName(name, 0)
    if (res == nil or res.Jobs == nil or job == nil or job == 0) then return true end
    return bit.band(res.Jobs, bit.lshift(1, job)) ~= 0
end

function starting.Attach(sets)
    local job = AshitaCore:GetMemoryManager():GetPlayer():GetMainJob()
    sets.Idle_Priority = sets.Idle_Priority or {}
    for slot, group in pairs(Slots) do
        local list = sets.Idle_Priority[slot] or {}
        local have = {}
        for _, e in ipairs(list) do have[e.Name] = true end
        for _, e in ipairs(starting.Gear[group]) do
            if (not have[e.Name] and JobCanWear(e.Name, job)) then
                list[#list + 1] = { Name = e.Name, Level = e.Level }
            end
        end
        sets.Idle_Priority[slot] = list
    end
end

return starting
