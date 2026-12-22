-- resting.lua - gear worn while resting (/heal), for every job. Loaded by gcinclude-rag.lua.
--
--   * HP not full:  resting.HP (HP recovered while healing) - any job.
--   * MP below 95%: resting.MP (MP recovered while healing) - jobs that have MP; wins over HP gear.
--   * MP 95%+ on a mage: MP gear is dropped so the job's full-MP gear can take over.
--   * This is the only place resting gear lives; job files have no Resting set.
-- Once HP or MP tops up, its gear stays off until you stand up, so gear that changes your max
-- HP / MP can't make it swap back and forth.
-- Lists are best first: the first item you own, can wear and are high enough level for is used.
-- Main is only used by resting.MP. With the weapon lock on, weapons are never swapped while you have TP.

local resting = {}

resting.MP = {
    Main = { 'Pluto\'s Staff', 'Dark Staff', 'Pilgrim\'s Wand' },
    Head = { 'Hydra Beret', 'Healer\'s Cap +1', 'Wizard\'s Petasos +1', 'Hlr. Cap +1', 'Wzd. Petasos +1', 'Curate\'s Hat', 'Storm Turban', 'Sol Cap', 'Lunar Cap' },
    Neck = { 'Gnole Torque', 'Grandiose Chain', 'Pch. Collar', 'Beak Necklace +1', 'Beak Necklace', 'Rep.Silver Medal' },
    Ear1 = { 'Relaxing Earring', 'Magnetic Earring', 'Rapture Earring', 'Antivenom Earring', 'Boroka Earring' },
    Ear2 = { 'Relaxing Earring', 'Magnetic Earring', 'Rapture Earring', 'Antivenom Earring', 'Boroka Earring' },
    Body = { 'Mahatma Hpl.', 'Errant Hpl.', 'Yigit Gomlek', 'Wlk. Tabard +1', 'Hlr. Bliaut +1', 'Wzd. Coat +1', 'Evk. Doublet +1', 'Vivacity Coat +1', 'Vivacity Coat', 'Seer\'s Tunic +1', 'Seer\'s Tunic' },
    Hands = { 'Oracle\'s Gloves', 'Genie Gages', 'Hydra Gloves' },
    Back = { 'Invigorating Cape' },
    Waist = { 'Duelist\'s Belt', 'Cleric\'s Belt', 'Hierarch Belt', 'Qiqirn Sash +1', 'Qiqirn Sash', 'Mohbwa Sash +1', 'Mohbwa Sash' },
    Legs = { 'Oracle\'s Braconi', 'Yigit Seraweels', 'Wzd. Tonban +1', 'Hydra Brais', 'Baron\'s Slops', 'Libra Subligar' },
    Feet = { 'Goliard Clogs', 'Hydra Gaiters', 'Chl. Slippers +1', 'Oracle\'s Pigaches' },
}

resting.HP = {
    Head = { 'Amir Puggaree', 'Tpl. Crown +1', 'Temple Crown +1', 'Temple Crown', 'Ftr. Mask +1', 'Sol Cap', 'Lunar Cap' },
    Neck = { 'Grandiose Chain', 'Pch. Collar', 'Rep.Silver Medal', 'Paisley Scarf' },
    Ear1 = { 'Sanative Earring', 'Stoic Earring' },
    Ear2 = { 'Sanative Earring', 'Stoic Earring' },
    Body = { 'Melee Cyclas +1', 'Mel. Cyclas +1', 'Melee Cyclas', 'Pln. Khazagand', 'Nomad\'s Tunica', 'Vgd. Tunica' },
    Hands = { 'Caballero Gnt.', 'Nomad\'s Gloves', 'Vgd. Gloves' },
    Back = { 'Melee Cape' },
    Waist = { 'Duelist\'s Belt', 'Marid Belt +1', 'Hierarch Belt', 'Marid Belt' },
    Legs = { 'Mst. Trousers +1', 'Mst. Trousers', 'Monster Trousers', 'Ftr. Cuisses +1', 'Nomad\'s Hose', 'Vagabond\'s Hose' },
    Feet = { 'Chl. Slippers +1', 'Amir Boots', 'Nomad\'s Boots', 'Vagabond\'s Boots' },
}

local hpFull, mpFull = false, false -- topped up during this rest

function resting.Apply(build)
    local player = gData.GetPlayer()
    if (player == nil) then return end
    if (player.Status ~= 'Resting') then
        hpFull, mpFull = false, false
        return
    end
    if (player.HPP >= 100) then hpFull = true end
    if (player.MPP >= 95) then mpFull = true end

    local set = {}
    if (not hpFull) then
        set = build(resting.HP)
    end
    if ((player.MaxMP or 0) > 0 and not mpFull) then
        local mp = build(resting.MP)
        for slot, item in pairs(mp) do set[slot] = item end
        if (mp.Main ~= nil) then set.Sub = 'displaced' end -- staff
    end
    if (next(set) == nil) then return end

    gFunc.EquipSet(set)
end

return resting
