-- levelsync-tiers v1 (2026-12-15)
local profile = {}

local fastCastValue = 0.07 -- 7% from gear listed in Precast set
local snapShotValue = 0.00 -- 0% from gear listed in Preshot set

-- The following is provided as a convenient saved setting over using the /sethp command. HP will fluctuate with SJ and usage of the command for this is required.
local max_hp_in_idle_with_regen_gear_equipped = 0 -- Set this to 0 if you do not wish to ever use regen gear.

-- Below this main job level, the level-based Main/Sub from Idle_Priority always wins
-- over the Weapon_Loadout sets (Joyeuse, Justice Sword, Palmerin's Shield, ...).
-- Set this to the level where you can actually equip your loadout weapons/shield
-- (Joyeuse = 70; check the wiki for the others and adjust to taste).
-- At or above this level, Idle_Priority never touches Main/Sub and the loadouts work normally
-- (the original idle Main/Sub ladder is then equipped via the idle_weapons set).
local weapon_override_below_level = 70

--[[
TIERED SETS (read this once)
----------------------------
Every gear slot in every set below is a LIST of entries instead of a single item:

    Head = {
        { Name = 'Hecatomb Cap +1', Level = 1, Rank = 100, Priority = 60 },
        { Name = 'Hecatomb Cap',    Level = 1, Rank = 99, Priority = 60 },
    },

  * The highest Rank that you OWN wins (HQ above NQ, artifact/relic families ranked per slot).
  * Level is only an eligibility threshold. In addition, the item's real equip level from the game
    is checked (and that your main job can wear it), so an item above your (level-synced) main job
    level is skipped automatically.
  * Priority = <n> on an entry is passed straight through to LuAshitacast.
  * Names that don't exist on the server are skipped automatically, so extra guesses are harmless.
  * At load every list-style slot is pulled out of its set and the set is rebuilt from your bags
    (at most every 5 seconds, and whenever your level changes) by RefreshTierSets.
  * Idle_Priority / IdleALT_Priority / WS_Priority work the same way but are built by BuildLevelSet.
  * 'displaced' entries are placeholders that remove the piece in that slot.
]]

-- Comment out the equipment within these sets if you do not have them or do not wish to use them
local parade_gorget = {
    Neck = {
        { Name = 'Parade Gorget', Level = 1, Rank = 100, Priority = 50 },
    },
}
local hercules_ring = {
    Ring1 = {
        { Name = 'Hercules\' Ring', Level = 1, Rank = 100 },
    },
}
local valor_leggings = {
    Legs = {
        { Name = 'Vlr. Leggings +1', Level = 1, Rank = 100, Priority = 60 },
    },
}
local arco_de_velocidad = {
    Range = {
        { Name = 'Arco de Velocidad', Level = 1, Rank = 100, Priority = 60 },
    },
}
local warlocks_mantle = { -- Don't add 2% to fastCastValue for this as it is SJ dependant
    Back = {
        { Name = 'Warlock\'s Mantle', Level = 1, Rank = 100 },
    },
}
local shadow_mantle = {
    Back = {
        { Name = 'Shadow Mantle', Level = 1, Rank = 100 },
    },
}
local resentment_cape_override = { -- An additional override if resentment cape is active
    Ear2 = {
        { Name = 'Cassie Earring', Level = 1, Rank = 100, Priority = 20 },
    },
}

local idle_weapons = { -- Original idle Main/Sub ladder. Equipped only at/above weapon_override_below_level (see HandleDefault); Weapon_Loadout_N still overrides it.
    Main = {
        { Name = 'Darksteel Maul', Level = 65, Rank = 100 },
        { Name = 'Holy Maul +1', Level = 38, Rank = 99 },
        { Name = 'Holy Maul', Level = 38, Rank = 98 },
        { Name = 'Solid Wand', Level = 32, Rank = 97 },
        { Name = 'Yew Wand +1', Level = 18, Rank = 96 },
        { Name = 'Yew Wand', Level = 18, Rank = 95 },
        { Name = 'Willow Wand +1', Level = 9, Rank = 94 },
        { Name = 'Willow Wand', Level = 9, Rank = 93 },
        { Name = 'Maple Wand', Level = 1, Rank = 92 },
    },
    Sub = {
        { Name = 'Kaiser Shield', Level = 73, Rank = 100 },
        { Name = 'Koenig Shield', Level = 73, Rank = 99 },
        { Name = 'T.K. Shield +1', Level = 52, Rank = 98 },
        { Name = 'T.K. Shield', Level = 52, Rank = 97 },
        { Name = 'Oak Shield +1', Level = 36, Rank = 96 },
        { Name = 'Oak Shield', Level = 36, Rank = 95 },
        { Name = 'Fish Scale Shield', Level = 14, Rank = 94 },
        { Name = 'Maple Shield', Level = 8, Rank = 93 },
        { Name = 'Lauan Shield', Level = 1, Rank = 92 },
    },
}

local sets = {
    -- Intentionally empty: normal idle gear is built from Idle_Priority (and IdleALT_Priority for
    -- the Alternate idle set) by BuildLevelSet (see HandleDefault) based on your current level
    -- and what you actually own.
    Idle = {},
    IdleALT = {},
    -- Level-aware idle gear. For each slot, the first entry (top to bottom)
    -- wins if ALL of these are true:
    --   * its Level is <= your current (level-synced) main job level
    --   * the item's real equip level from the game data is <= that level
    --     and your job can wear it
    --   * you actually own it (inventory or wardrobes)
    --   * Level is only an eligibility threshold ("don't use below this level").
    --     It never affects which entry is preferred. Level = 1 just means
    --     "let the item's real equip level decide".
    --   * List order decides the winner: entries higher in the list are tried first.
    --   * Optional Rank = <number> on an entry reorders the ranked entries
    --     among themselves (higher Rank first). Ranked entries keep the list
    --     positions that ranked entries occupy; unranked entries never move.
    --   * Priority = <number> is NOT used for choosing entries. It is only
    --     passed through to LuAshitacast as the slot priority.
    -- If no entry qualifies or is owned, that slot is left untouched. Level 1
    -- fallbacks (racial starter gear) sit at the bottom of the lists.
    -- Main/Sub are only used below weapon_override_below_level (the same ladder is equipped
    -- at/above it via the idle_weapons set). Range is Lamian Kaman as before.
    -- Every entry is ranked (100 = tried first); the +1 (HQ) version of an item sits directly
    -- above its NQ version. Original entries/levels are unchanged; Royal Squire's/Eisen/Beetle/Bone
    -- etc. entries were added to fill level gaps (unowned or unwearable entries are skipped).
    Idle_Priority = {
        Main = {
            { Name = 'Darksteel Maul', Level = 65, Rank = 100 },
            { Name = 'Holy Maul +1', Level = 38, Rank = 99 },
            { Name = 'Holy Maul', Level = 38, Rank = 98 },
            { Name = 'Solid Wand', Level = 32, Rank = 97 },
            { Name = 'Yew Wand +1', Level = 18, Rank = 96 },
            { Name = 'Yew Wand', Level = 18, Rank = 95 },
            { Name = 'Willow Wand +1', Level = 9, Rank = 94 },
            { Name = 'Willow Wand', Level = 9, Rank = 93 },
            { Name = 'Maple Wand', Level = 1, Rank = 92 },
        },
        Sub = {
            { Name = 'Kaiser Shield', Level = 73, Rank = 100 },
            { Name = 'Koenig Shield', Level = 73, Rank = 99 },
            { Name = 'T.K. Shield +1', Level = 52, Rank = 98 },
            { Name = 'T.K. Shield', Level = 52, Rank = 97 },
            { Name = 'Oak Shield +1', Level = 36, Rank = 96 },
            { Name = 'Oak Shield', Level = 36, Rank = 95 },
            { Name = 'Fish Scale Shield', Level = 14, Rank = 94 },
            { Name = 'Maple Shield', Level = 8, Rank = 93 },
            { Name = 'Lauan Shield', Level = 1, Rank = 92 },
        },
        Range = {
            { Name = 'Lamian Kaman', Level = 75, Rank = 100 },
        },
        Head = {
            { Name = 'Gem Barbuta', Level = 73, Rank = 100 },
            { Name = 'Adaman Barbuta', Level = 73, Rank = 99 },
            { Name = 'Gallant Coronet +1', Level = 74, Rank = 98 },
            { Name = 'Glt. Coronet +1', Level = 74, Rank = 97 },
            { Name = 'Gallant Coronet', Level = 56, Rank = 96 },
            { Name = 'Irn.Msk. Armet +1', Level = 43, Rank = 95 },
            { Name = 'Irn.Msk. Armet', Level = 43, Rank = 94 },
            { Name = 'Kampfschaller', Level = 29, Rank = 93 },
            { Name = 'Eisenschaller', Level = 29, Rank = 92 },
            { Name = 'Emperor Hairpin', Level = 24, Rank = 91 },
            { Name = 'Beetle Mask +1', Level = 21, Rank = 90 },
            { Name = 'Beetle Mask', Level = 21, Rank = 89 },
            { Name = 'Bone Mask +1', Level = 16, Rank = 88 },
            { Name = 'Bone Mask', Level = 16, Rank = 87 },
            { Name = 'Ryl.Ftm. Bandana', Level = 10, Rank = 86 },
        },
        Neck = {
            { Name = 'Shield Torque', Level = 65, Rank = 100, Priority = 60 },
            { Name = 'Ryl.Grd. Collar', Level = 55, Rank = 99 },
            { Name = 'Ryl.Sqr. Collar', Level = 30, Rank = 98 },
            { Name = 'Holy Phial', Level = 26, Rank = 97 },
            { Name = 'Spike Necklace', Level = 21, Rank = 95 },
            { Name = 'Justice Badge', Level = 7, Rank = 94 },
        },
        Ear1 = {
            { Name = 'Drone Earring', Level = 35, Rank = 100, Priority = 30 },
            { Name = 'Wing Earring', Level = 35, Rank = 99, Priority = 30 },
            { Name = 'Beetle Earring +1', Level = 21, Rank = 98 },
            { Name = 'Beetle Earring', Level = 21, Rank = 97 },
            { Name = 'Bone Earring +1', Level = 16, Rank = 96 },
            { Name = 'Bone Earring', Level = 16, Rank = 95 },
            { Name = 'Hope Earring +1', Level = 10, Rank = 94 },
            { Name = 'Hope Earring', Level = 10, Rank = 93 },
        },
        Ear2 = {
            { Name = 'Buckler Earring', Level = 35, Rank = 100 },
            { Name = 'Beetle Earring +1', Level = 21, Rank = 99 },
            { Name = 'Beetle Earring', Level = 21, Rank = 98 },
            { Name = 'Bone Earring +1', Level = 16, Rank = 97 },
            { Name = 'Bone Earring', Level = 16, Rank = 96 },
            { Name = 'Hope Earring +1', Level = 10, Rank = 95 },
            { Name = 'Hope Earring', Level = 10, Rank = 94 },
        },
        Body = {
            { Name = 'Gem Cuirass', Level = 73, Rank = 100 },
            { Name = 'Adaman Cuirass', Level = 73, Rank = 99 },
            { Name = 'Gallant Surcoat +1', Level = 74, Rank = 98 },
            { Name = 'Glt. Surcoat +1', Level = 74, Rank = 97 },
            { Name = 'Gallant Surcoat', Level = 60, Rank = 96 },
            { Name = 'Ryl.Sqr. Chainmail', Level = 40, Rank = 95 },
            { Name = 'Kampfbrust', Level = 29, Rank = 94 },
            { Name = 'Eisenbrust', Level = 29, Rank = 93 },
            { Name = 'Beetle Harness +1', Level = 21, Rank = 92 },
            { Name = 'Beetle Harness', Level = 21, Rank = 91 },
            { Name = 'Bone Harness +1', Level = 16, Rank = 90 },
            { Name = 'Bone Harness', Level = 16, Rank = 89 },
            { Name = 'Lgn. Harness', Level = 10, Rank = 88 },
            { Name = 'Fsh. Tunica', Level = 1, Rank = 87 },
            { Name = 'Hume Tunic', Level = 1, Rank = 86 },
            { Name = 'Hume Vest', Level = 1, Rank = 85 },
            { Name = 'Elvaan Jerkin', Level = 1, Rank = 84 },
            { Name = 'Elvaan Bodice', Level = 1, Rank = 83 },
            { Name = 'Tarutaru Kaftan', Level = 1, Rank = 82 },
            { Name = 'Mithran Separates', Level = 1, Rank = 81 },
            { Name = 'Galkan Surcoat', Level = 1, Rank = 80 },
        },
        Hands = {
            { Name = 'King\'s Gauntlets', Level = 70, Rank = 100 },
            { Name = 'Gallant Gauntlets +1', Level = 74, Rank = 99 },
            { Name = 'Glt. Gauntlets +1', Level = 74, Rank = 98 },
            { Name = 'Gallant Gauntlets', Level = 54, Rank = 97 },
            { Name = 'Gauntlets +1', Level = 40, Rank = 96 },
            { Name = 'Gauntlets', Level = 40, Rank = 95 },
            { Name = 'Ryl.Sqr. Mufflers', Level = 30, Rank = 94 },
            { Name = 'Kampfhentzes', Level = 29, Rank = 93 },
            { Name = 'Eisenhentzes', Level = 29, Rank = 92 },
            { Name = 'Beetle Mittens +1', Level = 21, Rank = 91 },
            { Name = 'Beetle Mittens', Level = 21, Rank = 90 },
            { Name = 'Bone Mittens +1', Level = 16, Rank = 89 },
            { Name = 'Bone Mittens', Level = 16, Rank = 88 },
            { Name = 'Ryl.Ftm. Gloves', Level = 10, Rank = 87 },
            { Name = 'Fsh. Gloves', Level = 1, Rank = 86 },
            { Name = 'Hume M Gloves', Level = 1, Rank = 85 },
            { Name = 'Hume F Gloves', Level = 1, Rank = 84 },
            { Name = 'Elvaan Gloves', Level = 1, Rank = 83 },
            { Name = 'Elvaan Gauntlets', Level = 1, Rank = 82 },
            { Name = 'Tarutaru Mitts', Level = 1, Rank = 81 },
            { Name = 'Mithran Gauntlets', Level = 1, Rank = 80 },
            { Name = 'Galkan Bracers', Level = 1, Rank = 79 },
        },
        Ring1 = {
            { Name = 'Victory Ring +1', Level = 54, Rank = 100 },
            { Name = 'Victory Ring', Level = 54, Rank = 99 },
            { Name = 'Sun Ring', Level = 54, Rank = 98 },
            { Name = 'Verve Ring +1', Level = 36, Rank = 97 },
            { Name = 'Verve Ring', Level = 36, Rank = 96 },
            { Name = 'Sphene Ring', Level = 36, Rank = 95 },
            { Name = 'Balance Ring +1', Level = 14, Rank = 94 },
            { Name = 'Balance Ring', Level = 14, Rank = 93 },
            { Name = 'Bastokan Ring', Level = 1, Rank = 92 },
            { Name = 'San d\'Orian Ring', Level = 1, Rank = 91 },
            { Name = 'Windurstian Ring', Level = 1, Rank = 90 },
        },
        Ring2 = {
            { Name = 'Victory Ring +1', Level = 54, Rank = 100 },
            { Name = 'Victory Ring', Level = 54, Rank = 99 },
            { Name = 'Sun Ring', Level = 54, Rank = 98 },
            { Name = 'Verve Ring +1', Level = 36, Rank = 97 },
            { Name = 'Verve Ring', Level = 36, Rank = 96 },
            { Name = 'Sphene Ring', Level = 36, Rank = 95 },
            { Name = 'Balance Ring +1', Level = 14, Rank = 94 },
            { Name = 'Balance Ring', Level = 14, Rank = 93 },
        },
        Back = {
            { Name = 'Psilos Mantle', Level = 69, Rank = 100 },
            { Name = 'Ryl. Army Mantle', Level = 55, Rank = 99 },
            { Name = 'Mercen. Mantle', Level = 30, Rank = 98 },
            { Name = 'Traveler\'s Mantle', Level = 12, Rank = 97 },
            { Name = 'Rabbit Mantle +1', Level = 4, Rank = 96 },
            { Name = 'Rabbit Mantle', Level = 4, Rank = 95 },
        },
        Waist = {
            { Name = 'Astral Rope', Level = 51, Rank = 100 },
            { Name = 'Leather Belt +1', Level = 7, Rank = 99 },
            { Name = 'Leather Belt', Level = 7, Rank = 98 },
        },
        Legs = {
            { Name = 'Gem Cuisses', Level = 73, Rank = 100 },
            { Name = 'Adaman Cuisses', Level = 73, Rank = 99 },
            { Name = 'King\'s Cuisses', Level = 70, Rank = 98 },
            { Name = 'Lord\'s Cuisses', Level = 70, Rank = 97 },
            { Name = 'Gallant Breeches +1', Level = 74, Rank = 96 },
            { Name = 'Glt. Breeches +1', Level = 74, Rank = 95 },
            { Name = 'Gallant Breeches', Level = 58, Rank = 94 },
            { Name = 'Ryl.Sqr. Breeches', Level = 40, Rank = 93 },
            { Name = 'Kampfdiechlings', Level = 29, Rank = 92 },
            { Name = 'Eisendiechlings', Level = 29, Rank = 91 },
            { Name = 'Beetle Subligar +1', Level = 21, Rank = 90 },
            { Name = 'Beetle Subligar', Level = 21, Rank = 89 },
            { Name = 'Bone Subligar +1', Level = 16, Rank = 88 },
            { Name = 'Bone Subligar', Level = 16, Rank = 87 },
            { Name = 'Brass Subligar +1', Level = 11, Rank = 86 },
            { Name = 'Brass Subligar', Level = 11, Rank = 85 },
            { Name = 'Solid Cuisses', Level = 10, Rank = 84 },
            { Name = 'Scale Cuisses', Level = 10, Rank = 83 },
            { Name = 'Leather Trousers +1', Level = 7, Rank = 82 },
            { Name = 'Leather Trousers', Level = 7, Rank = 81 },
            { Name = 'Fisherman\'s Hose', Level = 1, Rank = 80 },
            { Name = 'Hume Slacks', Level = 1, Rank = 79 },
            { Name = 'Hume Pants', Level = 1, Rank = 78 },
            { Name = 'Elvaan M Chausses', Level = 1, Rank = 77 },
            { Name = 'Elvaan F Chausses', Level = 1, Rank = 76 },
            { Name = 'Tarutaru Braccae', Level = 1, Rank = 75 },
            { Name = 'Mithran Loincloth', Level = 1, Rank = 74 },
            { Name = 'Galkan Braguette', Level = 1, Rank = 73 },
        },
        Feet = {
            { Name = 'Gem Sabatons', Level = 73, Rank = 100 },
            { Name = 'Adaman Sabatons', Level = 73, Rank = 99 },
            { Name = 'Gallant Leggings +1', Level = 74, Rank = 98 },
            { Name = 'Glt. Leggings +1', Level = 74, Rank = 97 },
            { Name = 'Gallant Leggings', Level = 52, Rank = 96 },
            { Name = 'Ryl.Sqr. Sollerets', Level = 40, Rank = 95 },
            { Name = 'Kampfschuhs', Level = 29, Rank = 94 },
            { Name = 'Eisenschuhs', Level = 29, Rank = 93 },
            { Name = 'Beetle Leggings +1', Level = 21, Rank = 92 },
            { Name = 'Beetle Leggings', Level = 21, Rank = 91 },
            { Name = 'Bone Leggings +1', Level = 16, Rank = 90 },
            { Name = 'Bone Leggings', Level = 16, Rank = 89 },
            { Name = 'Leaping Boots', Level = 7, Rank = 88 },
            { Name = 'Fisherman\'s Boots', Level = 1, Rank = 87 },
            { Name = 'Hume M Boots', Level = 1, Rank = 86 },
            { Name = 'Hume F Boots', Level = 1, Rank = 85 },
            { Name = 'Elvaan M Ledelsens', Level = 1, Rank = 84 },
            { Name = 'Elvaan F Ledelsens', Level = 1, Rank = 83 },
            { Name = 'Tarutaru Clomps', Level = 1, Rank = 82 },
            { Name = 'Mithran Gaiters', Level = 1, Rank = 81 },
            { Name = 'Galkan Sandals', Level = 1, Rank = 80 },
        },
    },
    -- Same rules as Idle_Priority, layered on top of it when the Alternate idle set is selected.
    -- Only list slots that differ; none are defined, so Alternate uses the Idle_Priority pieces.
    IdleALT_Priority = {},
    IdleDT = { -- Disabled on horizon_safe_mode -- 1434
        Head = {
            { Name = 'Darksteel Cap +1', Level = 1, Rank = 100 },
        },
        Neck = {
            { Name = 'Shield Torque', Level = 1, Rank = 100, Priority = 60 },
        },
        Body = {
            { Name = 'Dst. Harness +1', Level = 1, Rank = 100 },
        },
        Ring1 = {
            { Name = 'Jelly Ring', Level = 1, Rank = 100 },
        },
    },
    IdleALTDT = { -- Disabled on horizon_safe_mode
        Head = {
            { Name = 'Kaiser Schaller', Level = 1, Rank = 100, Priority = 60 },
        },
        Neck = {
            { Name = 'Shield Torque', Level = 1, Rank = 100, Priority = 60 },
        },
        Body = {
            { Name = 'Kaiser Cuirass', Level = 1, Rank = 100, Priority = 60 },
        },
        Hands = {
            { Name = 'Kaiser Handschuhs', Level = 1, Rank = 100, Priority = 60 },
        },
        Ring1 = {
            { Name = 'Jelly Ring', Level = 1, Rank = 100 },
        },
        Feet = {
            { Name = 'Kaiser Schuhs', Level = 1, Rank = 100, Priority = 60 },
        },
    },
    Resting = {
        Main = {
            { Name = 'Pluto\'s Staff', Level = 1, Rank = 100 },
            { Name = 'Dark Staff', Level = 1, Rank = 99 },
        },
        Sub = {
            { Name = 'Displaced', Level = 1, Rank = 100 },
        },
        Neck = {
            { Name = 'Beak Necklace', Level = 1, Rank = 100 },
        },
        Waist = {
            { Name = 'Mohbwa Sash +1', Level = 1, Rank = 100 },
            { Name = 'Mohbwa Sash', Level = 1, Rank = 99 },
        },
    },
    Town = {},
    Movement = {},
    Movement_TP = {
        Hands = {
            { Name = 'Homam Manopolas', Level = 1, Rank = 100, Priority = 70 },
        },
        Feet = {
            { Name = 'Homam Gambieras', Level = 1, Rank = 100, Priority = 70 },
        },
    },

    DT = { -- 1434
        Main = {
            { Name = 'Terra\'s Staff', Level = 1, Rank = 100 },
        },
        Sub = {
            { Name = 'displaced', Level = 1, Rank = 100 },
        },
        Head = {
            { Name = 'Darksteel Cap +1', Level = 1, Rank = 100 },
        },
        Neck = {
            { Name = 'Shield Torque', Level = 1, Rank = 100, Priority = 60 },
        },
        Ear1 = {
            { Name = 'Merman\'s Earring', Level = 1, Rank = 100 },
        },
        Ear2 = {
            { Name = 'Cassie Earring', Level = 1, Rank = 100, Priority = 20 },
        },
        Body = {
            { Name = 'Dst. Harness +1', Level = 1, Rank = 100 },
        },
        Hands = {
            { Name = 'Heavy Gauntlets', Level = 1, Rank = 100 },
        },
        Ring1 = {
            { Name = 'Jelly Ring', Level = 1, Rank = 100 },
        },
        Ring2 = {
            { Name = 'Sattva Ring', Level = 1, Rank = 100, Priority = 60 },
        },
        Back = {
            { Name = 'Shadow Mantle', Level = 1, Rank = 100 },
        },
        Waist = {
            { Name = 'Powerful Rope', Level = 1, Rank = 100, Priority = 70 },
        },
        Legs = {
            { Name = 'Kaiser Diechlings', Level = 1, Rank = 100, Priority = 60 },
        },
        Feet = {
            { Name = 'Dst. Leggings +1', Level = 1, Rank = 100 },
        },
    },
    MDT = { -- 1415
        Main = {
            { Name = 'Terra\'s Staff', Level = 1, Rank = 100 },
        },
        Sub = {
            { Name = 'displaced', Level = 1, Rank = 100 },
        },
        Head = {
            { Name = 'Coral Visor +1', Level = 1, Rank = 100 },
        },
        Neck = {
            { Name = 'Jeweled Collar +1', Level = 1, Rank = 100 },
        },
        Ear1 = {
            { Name = 'Merman\'s Earring', Level = 1, Rank = 100 },
        },
        Ear2 = {
            { Name = 'Merman\'s Earring', Level = 1, Rank = 100 },
        },
        Body = {
            { Name = 'Cor. Scale Mail +1', Level = 1, Rank = 100 },
        },
        Hands = {
            { Name = 'Coral Fng. Gnt. +1', Level = 1, Rank = 100 },
        },
        Ring1 = {
            { Name = 'Shadow Ring', Level = 1, Rank = 100 },
        },
        Ring2 = {
            { Name = 'Sattva Ring', Level = 1, Rank = 100, Priority = 60 },
        },
        Back = {
            { Name = 'Gigant Mantle', Level = 1, Rank = 100, Priority = 60 },
        },
        Waist = {
            { Name = 'Powerful Rope', Level = 1, Rank = 100, Priority = 70 },
        },
        Legs = {
            { Name = 'Coral Cuisses +1', Level = 1, Rank = 100 },
        },
        Feet = {
            { Name = 'Coral Greaves +1', Level = 1, Rank = 100 },
        },
    },
    FireRes = {
        Main = { -- 15
            { Name = 'Hrotti', Level = 1, Rank = 100 },
        },
        Sub = { -- 15
            { Name = 'Nms. Shield +1', Level = 1, Rank = 100, Priority = 50 },
        },
        Head = { -- 12
            { Name = 'Black Ribbon', Level = 1, Rank = 100 },
        },
        Neck = { -- 10
            { Name = 'Jeweled Collar +1', Level = 1, Rank = 100 },
        },
        Ear1 = { -- 11
            { Name = 'Cmn. Earring', Level = 1, Rank = 100 },
        },
        Ear2 = { -- 11
            { Name = 'Cmn. Earring', Level = 1, Rank = 100 },
        },
        Body = { -- 15
            { Name = 'Assault Brstplate', Level = 1, Rank = 100 },
        },
        Hands = { -- 6
            { Name = 'Tarasque Mitts +1', Level = 1, Rank = 100 },
        },
        Ring1 = { -- 10
            { Name = 'Triumph Ring', Level = 1, Rank = 100 },
        },
        Ring2 = { -- 10
            { Name = 'Malflame Ring', Level = 1, Rank = 100 },
        },
        Back = { -- 4
            { Name = 'Dino Mantle', Level = 1, Rank = 100 },
        },
        Waist = { -- 20
            { Name = 'Water Belt', Level = 1, Rank = 100 },
        },
        Legs = { -- 21
            { Name = 'Blood Cuisses', Level = 1, Rank = 100, Priority = 70 },
        },
        Feet = { -- 7
            { Name = 'Power Sandals', Level = 1, Rank = 100 },
        },
    },
    IceRes = {
        Main = {
            { Name = 'Tutelary', Level = 1, Rank = 100, Priority = 60 },
        },
        Sub = { -- 25
            { Name = 'Ice Shield +1', Level = 1, Rank = 100 },
        },
        Head = { -- 12
            { Name = 'Black Ribbon', Level = 1, Rank = 100 },
        },
        Neck = { -- 10
            { Name = 'Jeweled Collar +1', Level = 1, Rank = 100 },
        },
        Ear1 = { -- 11
            { Name = 'Omn. Earring', Level = 1, Rank = 100 },
        },
        Ear2 = { -- 11
            { Name = 'Omn. Earring', Level = 1, Rank = 100 },
        },
        Body = { -- 15
            { Name = 'Assault Brstplate', Level = 1, Rank = 100 },
        },
        Hands = { -- 4
            { Name = 'Feral Gloves', Level = 1, Rank = 100 },
        },
        Ring1 = { -- 10
            { Name = 'Omniscient Ring', Level = 1, Rank = 100 },
        },
        Ring2 = { -- 10
            { Name = 'Malfrost Ring', Level = 1, Rank = 100 },
        },
        Back = { -- 6
            { Name = 'Ram Mantle +1', Level = 1, Rank = 100 },
        },
        Waist = { -- 20
            { Name = 'Fire Belt', Level = 1, Rank = 100 },
        },
        Legs = { -- 6
            { Name = 'Feral Trousers', Level = 1, Rank = 100 },
        },
        Feet = { -- 21
            { Name = 'Blood Greaves', Level = 1, Rank = 100, Priority = 70 },
        },
    },
    LightningRes = {
        Main = { -- 9
            { Name = 'Dynamis Sword', Level = 1, Rank = 100 },
        },
        Sub = { -- 15
            { Name = 'Nms. Shield +1', Level = 1, Rank = 100, Priority = 50 },
        },
        Range = { -- 7
            { Name = 'Lightning Bow +1', Level = 1, Rank = 100 },
        },
        Ammo = {
            { Name = 'displaced', Level = 1, Rank = 100 },
        },
        Head = { -- 12
            { Name = 'Black Ribbon', Level = 1, Rank = 100 },
        },
        Neck = { -- 10
            { Name = 'Jeweled Collar +1', Level = 1, Rank = 100 },
        },
        Ear1 = { -- 11
            { Name = 'Robust Earring', Level = 1, Rank = 100 },
        },
        Ear2 = { -- 11
            { Name = 'Robust Earring', Level = 1, Rank = 100 },
        },
        Body = { -- 15
            { Name = 'Assault Brstplate', Level = 1, Rank = 100 },
        },
        Hands = {
            { Name = 'Kaiser Handschuhs', Level = 1, Rank = 100, Priority = 60 },
        },
        Ring1 = { -- 10
            { Name = 'Adroit Ring', Level = 1, Rank = 100 },
        },
        Ring2 = { -- 10
            { Name = 'Malflash Ring', Level = 1, Rank = 100 },
        },
        Back = { -- 12
            { Name = 'Gaia Mantle +1', Level = 1, Rank = 100 },
        },
        Waist = { -- 20
            { Name = 'Earth Belt', Level = 1, Rank = 100 },
        },
        Legs = { -- 21
            { Name = 'Blood Cuisses', Level = 1, Rank = 100, Priority = 70 },
        },
        Feet = {
            { Name = 'Kaiser Schuhs', Level = 1, Rank = 100, Priority = 60 },
        },
    },
    LightningRes_NoBarthunder = {
        Head = {
            { Name = 'Dream Ribbon', Level = 1, Rank = 100 },
        },
    },
    LightningRes_WithBarthunderCarol = {
        Head = {
            { Name = 'Dream Ribbon', Level = 1, Rank = 100 },
        },
    },
    EarthRes = {
        Main = { -- 10
            { Name = 'Club of Trials', Level = 1, Rank = 100, Priority = 70 },
        },
        Sub = { -- 15
            { Name = 'Nms. Shield +1', Level = 1, Rank = 100, Priority = 50 },
        },
        Head = { -- 12
            { Name = 'Black Ribbon', Level = 1, Rank = 100 },
        },
        Neck = { -- 10
            { Name = 'Jeweled Collar +1', Level = 1, Rank = 100 },
        },
        Ear1 = { -- 11
            { Name = 'Robust Earring', Level = 1, Rank = 100 },
        },
        Ear2 = { -- 11
            { Name = 'Robust Earring', Level = 1, Rank = 100 },
        },
        Body = { -- 15
            { Name = 'Assault Brstplate', Level = 1, Rank = 100 },
        },
        Hands = { -- 11
            { Name = 'Sand Gloves', Level = 1, Rank = 100 },
        },
        Ring1 = { -- 10
            { Name = 'Robust Ring', Level = 1, Rank = 100 },
        },
        Ring2 = { -- 10
            { Name = 'Maldust Ring', Level = 1, Rank = 100 },
        },
        Back = { -- 10
            { Name = 'Gaia Mantle +1', Level = 1, Rank = 100 },
        },
        Waist = { -- 20
            { Name = 'Wind Belt', Level = 1, Rank = 100 },
        },
        Legs = { -- 7
            { Name = 'Beak Trousers +1', Level = 1, Rank = 100 },
        },
        Feet = { -- 21
            { Name = 'Blood Greaves', Level = 1, Rank = 100, Priority = 70 },
        },
    },
    WindRes = {
        Main = { -- 10
            { Name = 'Sapara Of Trials', Level = 1, Rank = 100, Priority = 60 },
        },
        Sub = { -- 15
            { Name = 'Nms. Shield +1', Level = 1, Rank = 100, Priority = 50 },
        },
        Head = { -- 12
            { Name = 'Black Ribbon', Level = 1, Rank = 100 },
        },
        Neck = { -- 10
            { Name = 'Jeweled Collar +1', Level = 1, Rank = 100 },
        },
        Ear1 = { -- 11
            { Name = 'Omn. Earring', Level = 1, Rank = 100 },
        },
        Ear2 = { -- 11
            { Name = 'Omn. Earring', Level = 1, Rank = 100 },
        },
        Body = { -- 15
            { Name = 'Assault Brstplate', Level = 1, Rank = 100 },
        },
        Hands = {
            { Name = 'Kaiser Handschuhs', Level = 1, Rank = 100, Priority = 60 },
        },
        Ring1 = { -- 10
            { Name = 'Nimble Ring', Level = 1, Rank = 100 },
        },
        Ring2 = { -- 10
            { Name = 'Malgust Ring', Level = 1, Rank = 100 },
        },
        Back = { -- 3
            { Name = 'Wolf Mantle +1', Level = 1, Rank = 100 },
        },
        Waist = { -- 20
            { Name = 'Ice Belt', Level = 1, Rank = 100 },
        },
        Legs = { -- 3
            { Name = 'Mythril Cuisses +1', Level = 1, Rank = 100 },
        },
        Feet = { -- 21
            { Name = 'Blood Greaves', Level = 1, Rank = 100, Priority = 70 },
        },
    },
    WaterRes = {
        Main = { -- 10
            { Name = 'Club of Trials', Level = 1, Rank = 100, Priority = 70 },
        },
        Sub = { -- 15
            { Name = 'Nms. Shield +1', Level = 1, Rank = 100, Priority = 50 },
        },
        Head = { -- 12
            { Name = 'Black Ribbon', Level = 1, Rank = 100 },
        },
        Neck = { -- 10
            { Name = 'Jeweled Collar +1', Level = 1, Rank = 100 },
        },
        Ear1 = { -- 11
            { Name = 'Cmn. Earring', Level = 1, Rank = 100 },
        },
        Ear2 = { -- 11
            { Name = 'Cmn. Earring', Level = 1, Rank = 100 },
        },
        Body = { -- 15
            { Name = 'Assault Brstplate', Level = 1, Rank = 100 },
        },
        Hands = { -- 7
            { Name = 'Scp. Mittens +1', Level = 1, Rank = 100, Priority = 60 },
        },
        Ring1 = { -- 10
            { Name = 'Communion Ring', Level = 1, Rank = 100 },
        },
        Ring2 = { -- 10
            { Name = 'Malflood Ring', Level = 1, Rank = 100 },
        },
        Back = { -- 3
            { Name = 'Wolf Mantle +1', Level = 1, Rank = 100 },
        },
        Waist = { -- 20
            { Name = 'Lightning Belt', Level = 1, Rank = 100 },
        },
        Legs = { -- 21
            { Name = 'Blood Cuisses', Level = 1, Rank = 100, Priority = 70 },
        },
        Feet = { -- 7
            { Name = 'Scp. Leggings +1', Level = 1, Rank = 100, Priority = 60 },
        },
    },
    Evasion = { -- Breath Damage Taken
        Main = {
            { Name = 'Hrotti', Level = 1, Rank = 100 },
        },
        Sub = {
            { Name = 'Palmerin\'s Shield', Level = 1, Rank = 100 },
        },
        Body = {
            { Name = 'Blood Scale Mail', Level = 1, Rank = 100, Priority = 70 },
        },
        Legs = {
            { Name = 'Bahamut\'s Hose', Level = 1, Rank = 100 },
        },
        Ring1 = {
            { Name = 'Shadow Ring', Level = 1, Rank = 100 },
        },
        Ring2 = {
            { Name = 'Sattva Ring', Level = 1, Rank = 100, Priority = 60 },
        },
    },
    Override = { -- An additional override set explicitly to be used for sets such as crafting, HELM, fishing, or any other special sets such as DRK 2HR, MNK Counter etc. n.b. Any unused Resist or Evasion set can be used similarly.
        Body = {
            { Name = 'Field Tunica', Level = 1, Rank = 100 },
        },
        Hands = {
            { Name = 'Field Gloves', Level = 1, Rank = 100 },
        },
        Legs = {
            { Name = 'Field Hose', Level = 1, Rank = 100 },
        },
        Feet = {
            { Name = 'Field Boots', Level = 1, Rank = 100 },
        },
    },

    Precast = {
        Ear1 = {
            { Name = 'Loquac. Earring', Level = 1, Rank = 100, Priority = 50 },
        },
        Legs = {
            { Name = 'Homam Cosciales', Level = 1, Rank = 100, Priority = 70 },
        },
    },
    SIRD = { -- Override sets (Resistance / Evasion) take precedence if in use. -- 1459
        Main = {
            { Name = 'Tutelary', Level = 1, Rank = 100, Priority = 60 },
        },
        Sub = {
            { Name = 'Light Buckler', Level = 1, Rank = 100 },
        },
        Head = {
            { Name = 'Kaiser Schaller', Level = 1, Rank = 100, Priority = 60 },
        },
        Neck = { -- 5
            { Name = 'Willpower Torque', Level = 1, Rank = 100 },
        },
        Ear1 = { -- 9
            { Name = 'Knightly Earring', Level = 1, Rank = 100 },
        },
        Ear2 = { -- 8
            { Name = 'Magnetic Earring', Level = 1, Rank = 100, Priority = 1 },
        },
        Body = {
            { Name = 'Kaiser Cuirass', Level = 1, Rank = 100, Priority = 60 },
        },
        Hands = {
            { Name = 'Heavy Gauntlets', Level = 1, Rank = 100 },
        },
        Ring1 = {
            { Name = 'Shadow Ring', Level = 1, Rank = 100 },
        },
        Ring2 = {
            { Name = 'Sattva Ring', Level = 1, Rank = 100, Priority = 60 },
        },
        Back = {
            { Name = 'Shadow Mantle', Level = 1, Rank = 100 },
        },
        Waist = { -- 8
            { Name = 'Silver Obi +1', Level = 1, Rank = 100 },
        },
        Legs = { -- 10
            { Name = 'Vlr. Breeches +1', Level = 1, Rank = 100, Priority = 1 },
        },
        Feet = {
            { Name = 'Mountain Gaiters', Level = 1, Rank = 100 },
        },
    },
    Haste = { -- 1478
        Main = {
            { Name = 'Capricorn Staff', Level = 1, Rank = 100, Priority = -100 },
        },
        Sub = {
            { Name = 'displaced', Level = 1, Rank = 100 },
        },
        Head = {
            { Name = 'Homam Zucchetto', Level = 1, Rank = 100, Priority = 1 },
        },
        Neck = {
            { Name = 'Willpower Torque', Level = 1, Rank = 100 },
        },
        Ear1 = {
            { Name = 'Loquac. Earring', Level = 1, Rank = 100, Priority = 50 },
        },
        Ear2 = {
            { Name = 'Magnetic Earring', Level = 1, Rank = 100, Priority = 1 },
        },
        Body = {
            { Name = 'Kaiser Cuirass', Level = 1, Rank = 100, Priority = 60 },
        },
        Hands = {
            { Name = 'Dusk Gloves +1', Level = 1, Rank = 100, Priority = 60 },
        },
        Ring1 = {
            { Name = 'Blitz Ring', Level = 1, Rank = 100 },
        },
        Ring2 = {
            { Name = 'Sattva Ring', Level = 1, Rank = 100, Priority = 60 },
        },
        Back = {
            { Name = 'Shadow Mantle', Level = 1, Rank = 100 },
        },
        Waist = {
            { Name = 'Sonic Belt', Level = 1, Rank = 100 },
        },
        Legs = {
            { Name = 'Homam Cosciales', Level = 1, Rank = 100, Priority = 70 },
        },
        Feet = {
            { Name = 'Homam Gambieras', Level = 1, Rank = 100, Priority = 70 },
        },
    },
    Haste_Ichi = { -- Optional, provided here only if you wish to mix in SIRD or other stats over max haste
        Main = {
            { Name = 'Durandal', Level = 1, Rank = 100, Priority = -100 },
        },
        Sub = {
            { Name = 'Light Buckler', Level = 1, Rank = 100 },
        },
    },
    Haste_Double_March = { -- Provided to avoid using Capricorn Staff etc. if recast is already capped.
        Main = {
            { Name = 'Durandal', Level = 1, Rank = 100, Priority = -100 },
        },
        Sub = {
            { Name = 'Aegis', Level = 1, Rank = 100 },
        },
    },
    Flash = { -- Set Hierarchy is Hate -> Haste -> Flash -- 1436
        Neck = {
            { Name = 'Harmonia\'s Torque', Level = 1, Rank = 100 },
        },
        Ear2 = {
            { Name = 'Hades Earring +1', Level = 1, Rank = 100, Priority = 50 },
        },
        Body = {
            { Name = 'Hydra Haubert', Level = 1, Rank = 100, Priority = -100 },
        },
        Ring1 = {
            { Name = 'Hercules\' Ring', Level = 1, Rank = 100 },
        },
        Back = {
            { Name = 'Valor Cape', Level = 1, Rank = 100, Priority = 60 },
        },
    },
    Flash_Double_March = { -- Provided to avoid using Capricorn Staff etc. if recast is already capped.
        Main = {
            { Name = 'Durandal', Level = 1, Rank = 100, Priority = -100 },
        },
        Sub = {
            { Name = 'Kaiser Shield', Level = 1, Rank = 100 },
            { Name = 'Koenig Shield', Level = 1, Rank = 99 },
        },
    },

    Hate = { -- 1435
        Main = {
            { Name = 'Tutelary', Level = 1, Rank = 100, Priority = 60 },
        },
        Sub = {
            { Name = 'Kaiser Shield', Level = 1, Rank = 100 },
        },
        Head = {
            { Name = 'Bahamut\'s Mask', Level = 1, Rank = 100 },
        },
        Neck = {
            { Name = 'Harmonia\'s Torque', Level = 1, Rank = 100 },
        },
        Ear1 = {
            { Name = 'Hades Earring +1', Level = 1, Rank = 100, Priority = 50 },
        },
        Ear2 = {
            { Name = 'Cassie Earring', Level = 1, Rank = 100, Priority = 20 },
        },
        Body = {
            { Name = 'Hydra Haubert', Level = 1, Rank = 100, Priority = -100 },
        },
        Hands = {
            { Name = 'Hydra Moufles', Level = 1, Rank = 100, Priority = 20 },
        },
        Ring1 = {
            { Name = 'Hercules\' Ring', Level = 1, Rank = 100 },
        },
        Ring2 = {
            { Name = 'Sattva Ring', Level = 1, Rank = 100, Priority = 60 },
        },
        Back = {
            { Name = 'Valor Cape', Level = 1, Rank = 100, Priority = 60 },
        },
        Waist = {
            { Name = 'Warwolf Belt', Level = 1, Rank = 100 },
        },
        Legs = {
            { Name = 'Vlr. Breeches +1', Level = 1, Rank = 100, Priority = 1 },
        },
        Feet = {
            { Name = 'Vlr. Leggings +1', Level = 1, Rank = 100, Priority = 60 },
        },
    },
    Cure = { -- 1349
        Main = {
            { Name = 'Holy Maul +1', Level = 1, Rank = 100 },
        },
        Ring1 = {
            { Name = 'Solace Ring +1', Level = 1, Rank = 100 },
        },
        Ring2 = {
            { Name = 'San d\'Orian Ring', Level = 1, Rank = 100 },
        },
        Back = {
            { Name = 'Ryl. Army Mantle', Level = 1, Rank = 100 },
        },
        Ear1 = {
            { Name = 'Hospitaler Earring', Level = 1, Rank = 100 },
        },
        Hands = {
            { Name = 'Vlr. Gauntlets +1', Level = 1, Rank = 100, Priority = 60 },
        },
    },

    Cheat_C3HPDown = { -- 1207
        Main = {
            { Name = 'Terra\'s Staff', Level = 1, Rank = 100 },
        },
        Sub = {
            { Name = 'displaced', Level = 1, Rank = 100 },
        },
        Range = {
            { Name = 'Lightning Bow +1', Level = 1, Rank = 100 },
        },
        Ammo = {
            { Name = 'displaced', Level = 1, Rank = 100 },
        },
        Head = {
            { Name = 'Darksteel Cap +1', Level = 1, Rank = 100 },
        },
        Body = {
            { Name = 'Hydra Haubert', Level = 1, Rank = 100, Priority = 20 },
        },
        Neck = {
            { Name = 'Willpower Torque', Level = 1, Rank = 100 },
        },
        Ear1 = {
            { Name = 'Knightly Earring', Level = 1, Rank = 100 },
        },
        Ear2 = {
            { Name = 'Magnetic Earring', Level = 1, Rank = 100, Priority = 50 },
        },
        Hands = {
            { Name = 'Hydra Moufles', Level = 1, Rank = 100, Priority = 20 },
        },
        Ring1 = {
            { Name = 'Shadow Ring', Level = 1, Rank = 100 },
        },
        Ring2 = {
            { Name = 'Serket Ring', Level = 1, Rank = 100, Priority = 20 },
        },
        Back = {
            { Name = 'Shadow Mantle', Level = 1, Rank = 100 },
        },
        Waist = {
            { Name = 'Silver Obi +1', Level = 1, Rank = 100 },
        },
        Legs = {
            { Name = 'Vlr. Breeches +1', Level = 1, Rank = 100, Priority = 60 },
        },
        Feet = {
            { Name = 'Mountain Gaiters', Level = 1, Rank = 100 },
        },
    },
    Cheat_C3HPUp = { -- 1430 (223)
        Main = {
            { Name = 'Apollo\'s Staff', Level = 1, Rank = 100 },
            { Name = 'Light Staff', Level = 1, Rank = 99 },
        },
        Sub = {
            { Name = 'displaced', Level = 1, Rank = 100 },
        },
        Range = {
            { Name = 'Rosenbogen', Level = 1, Rank = 100, Priority = 60 },
        },
        Ammo = {
            { Name = 'displaced', Level = 1, Rank = 100 },
        },
        Head = {
            { Name = 'Bahamut\'s Mask', Level = 1, Rank = 100 },
        },
        Neck = {
            { Name = 'Harmonia\'s Torque', Level = 1, Rank = 100 },
        },
        Ear1 = {
            { Name = 'Hospitaler Earring', Level = 1, Rank = 100 },
        },
        Ear2 = {
            { Name = 'Hades Earring +1', Level = 1, Rank = 100, Priority = 50 },
        },
        Body = {
            { Name = 'Hydra Haubert', Level = 1, Rank = 100, Priority = 20 },
        },
        Hands = {
            { Name = 'Hydra Moufles', Level = 1, Rank = 100, Priority = 20 },
        },
        Ring1 = {
            { Name = 'Bomb Queen Ring', Level = 1, Rank = 100, Priority = 60 },
        },
        Ring2 = {
            { Name = 'Sattva Ring', Level = 1, Rank = 100, Priority = 60 },
        },
        Back = {
            { Name = 'Valor Cape', Level = 1, Rank = 100, Priority = 60 },
        },
        Waist = {
            { Name = 'Warwolf Belt', Level = 1, Rank = 100 },
        },
        Legs = {
            { Name = 'Vlr. Breeches +1', Level = 1, Rank = 100, Priority = 60 },
        },
        Feet = {
            { Name = 'Vlr. Leggings +1', Level = 1, Rank = 100, Priority = 60 },
        },
    },
    Cheat_C4HPDown = { -- 1072
        Main = {
            { Name = 'Terra\'s Staff', Level = 1, Rank = 100 },
        },
        Sub = {
            { Name = 'displaced', Level = 1, Rank = 100 },
        },
        Range = {
            { Name = 'Lightning Bow +1', Level = 1, Rank = 100 },
        },
        Ammo = {
            { Name = 'displaced', Level = 1, Rank = 100 },
        },
        Head = {
            { Name = 'Faerie Hairpin', Level = 1, Rank = 100, Priority = 30 },
        },
        Neck = {
            { Name = 'Willpower Torque', Level = 1, Rank = 100 },
        },
        Ear1 = {
            { Name = 'Knightly Earring', Level = 1, Rank = 100 },
        },
        Ear2 = {
            { Name = 'Magnetic Earring', Level = 1, Rank = 100, Priority = 50 },
        },
        Body = {
            { Name = 'Hydra Haubert', Level = 1, Rank = 100, Priority = 20 },
        },
        Hands = {
            { Name = 'Hydra Moufles', Level = 1, Rank = 100, Priority = 20 },
        },
        Ring1 = {
            { Name = 'Ether Ring', Level = 1, Rank = 100, Priority = 20 },
        },
        Ring2 = {
            { Name = 'Serket Ring', Level = 1, Rank = 100, Priority = 20 },
        },
        Back = {
            { Name = 'Shadow Mantle', Level = 1, Rank = 100 },
        },
        Waist = {
            { Name = 'Silver Obi +1', Level = 1, Rank = 100 },
        },
        Legs = {
            { Name = 'Hydra Brayettes', Level = 1, Rank = 100, Priority = 20 },
        },
        Feet = {
            { Name = 'Hydra Sollerets', Level = 1, Rank = 100, Priority = 20 },
        },
    },
    Cheat_C4HPUp = { -- 1514 (442)
        Main = {
            { Name = 'Apollo\'s Staff', Level = 1, Rank = 100 },
            { Name = 'Light Staff', Level = 1, Rank = 99 },
        },
        Sub = {
            { Name = 'displaced', Level = 1, Rank = 100 },
        },
        Range = {
            { Name = 'Rosenbogen', Level = 1, Rank = 100, Priority = 60 },
        },
        Ammo = {
            { Name = 'displaced', Level = 1, Rank = 100 },
        },
        Head = {
            { Name = 'Bahamut\'s Mask', Level = 1, Rank = 100 },
        },
        Neck = {
            { Name = 'Harmonia\'s Torque', Level = 1, Rank = 100 },
        },
        Ear1 = {
            { Name = 'Hospitaler Earring', Level = 1, Rank = 100 },
        },
        Ear2 = {
            { Name = 'Hades Earring +1', Level = 1, Rank = 100, Priority = 50 },
        },
        Body = {
            { Name = 'Vlr. Surcoat +1', Level = 1, Rank = 100, Priority = 60 },
        },
        Hands = {
            { Name = 'Vlr. Gauntlets +1', Level = 1, Rank = 100, Priority = 60 },
        },
        Ring1 = {
            { Name = 'Bomb Queen Ring', Level = 1, Rank = 100, Priority = 60 },
        },
        Ring2 = {
            { Name = 'Sattva Ring', Level = 1, Rank = 100, Priority = 60 },
        },
        Back = {
            { Name = 'Valor Cape', Level = 1, Rank = 100, Priority = 60 },
        },
        Waist = {
            { Name = 'Warwolf Belt', Level = 1, Rank = 100 },
        },
        Legs = {
            { Name = 'Vlr. Breeches +1', Level = 1, Rank = 100, Priority = 60 },
        },
        Feet = {
            { Name = 'Vlr. Leggings +1', Level = 1, Rank = 100, Priority = 60 },
        },
    },

    Enlight = { -- Only used on dps mode
        Neck = {
            { Name = 'Divine Torque', Level = 1, Rank = 100 },
        },
        Ear1 = {
            { Name = 'Divine Earring', Level = 1, Rank = 100 },
        },
        Body = {
            { Name = 'Glt. Surcoat +1', Level = 1, Rank = 100, Priority = 60 },
        },
        Back = {
            { Name = 'Altruistic Cape', Level = 1, Rank = 100, Priority = 50 },
        },
    },
    Banish = {
        Main = {
            { Name = 'Apollo\'s Staff', Level = 1, Rank = 100 },
            { Name = 'Light Staff', Level = 1, Rank = 99 },
        },
        Sub = {
            { Name = 'displaced', Level = 1, Rank = 100 },
        },
        Head = {
            { Name = 'Maat\'s Cap', Level = 1, Rank = 100 },
        },
        Neck = {
            { Name = 'Promise Badge', Level = 1, Rank = 100, Priority = 60 },
        },
        Ear1 = {
            { Name = 'Moldavite Earring', Level = 1, Rank = 100 },
        },
        Ear2 = {
            { Name = 'Novio Earring', Level = 1, Rank = 100 },
        },
        Body = {
            { Name = 'Blood Scale Mail', Level = 1, Rank = 100, Priority = 70 },
        },
        Hands = {
            { Name = 'Dvt. Mitts +1', Level = 1, Rank = 100, Priority = 50 },
        },
        Ring1 = {
            { Name = 'Aqua Ring', Level = 1, Rank = 100 },
        },
        Ring2 = {
            { Name = 'Communion Ring', Level = 1, Rank = 100 },
        },
        Back = {
            { Name = 'Altruistic Cape', Level = 1, Rank = 100, Priority = 50 },
        },
        Waist = {
            { Name = 'Ryl.Kgt. Belt', Level = 1, Rank = 100 },
        },
        Legs = {
            { Name = 'Magic Cuisses', Level = 1, Rank = 100 },
        },
        Feet = {
            { Name = 'Vlr. Leggings +1', Level = 1, Rank = 100, Priority = 60 },
        },
    },

    Enhancing = {
        Neck = {
            { Name = 'Enhancing Torque', Level = 1, Rank = 100 },
        },
        Back = {
            { Name = 'Merciful Cape', Level = 1, Rank = 100, Priority = 50 },
        },
        Legs = {
            { Name = 'Glt. Breeches +1', Level = 1, Rank = 100, Priority = 60 },
        },
    },
    Stoneskin = {
        Main = {
            { Name = 'Tutelary', Level = 1, Rank = 100, Priority = 60 },
        },
        Sub = {
            { Name = 'Light Buckler', Level = 1, Rank = 100 },
        },
        Head = {
            { Name = 'Maat\'s Cap', Level = 1, Rank = 100 },
        },
        Neck = {
            { Name = 'Stone Gorget', Level = 1, Rank = 100 },
        },
        Ear1 = {
            { Name = 'Cmn. Earring', Level = 1, Rank = 100 },
        },
        Ear2 = {
            { Name = 'Cmn. Earring', Level = 1, Rank = 100 },
        },
        Body = {
            { Name = 'Blood Scale Mail', Level = 1, Rank = 100, Priority = 70 },
        },
        Hands = {
            { Name = 'Dvt. Mitts +1', Level = 1, Rank = 100, Priority = 50 },
        },
        Ring1 = {
            { Name = 'Aqua Ring', Level = 1, Rank = 100 },
        },
        Ring2 = {
            { Name = 'Communion Ring', Level = 1, Rank = 100 },
        },
        Back = {
            { Name = 'Shadow Mantle', Level = 1, Rank = 100 },
        },
        Waist = {
            { Name = 'Powerful Rope', Level = 1, Rank = 100, Priority = 70 },
        },
        Legs = {
            { Name = 'Kaiser Diechlings', Level = 1, Rank = 100, Priority = 60 },
        },
        Feet = {
            { Name = 'Vlr. Leggings +1', Level = 1, Rank = 100, Priority = 60 },
        },
    },

    TP_LowAcc = {
        Head = {
            { Name = 'Homam Zucchetto', Level = 1, Rank = 100, Priority = 70 },
        },
        Neck = {
            { Name = 'Fortitude Torque', Level = 1, Rank = 100 },
        },
        Ear1 = {
            { Name = 'Brutal Earring', Level = 1, Rank = 100 },
        },
        Ear2 = {
            { Name = 'Assault Earring', Level = 1, Rank = 100 },
        },
        Body = {
            { Name = 'Haubergeon +1', Level = 1, Rank = 100 },
        },
        Hands = {
            { Name = 'Dusk Gloves +1', Level = 1, Rank = 100, Priority = 60 },
        },
        Ring1 = {
            { Name = 'Flame Ring', Level = 1, Rank = 100 },
        },
        Ring2 = {
            { Name = 'Blitz Ring', Level = 1, Rank = 100 },
        },
        Back = {
            { Name = 'Forager\'s Mantle', Level = 1, Rank = 100 },
        },
        Waist = {
            { Name = 'Sonic Belt', Level = 1, Rank = 100 },
        },
        Legs = {
            { Name = 'Homam Cosciales', Level = 1, Rank = 100, Priority = 70 },
        },
        Feet = {
            { Name = 'Dusk Ledelsens +1', Level = 1, Rank = 100, Priority = 60 },
        },
    },
    TP_Aftermath = {},
    TP_Mjollnir_Haste = {},
    TP_HighAcc = {
        Head = {
            { Name = 'Optical Hat', Level = 1, Rank = 100 },
        },
        Neck = {
            { Name = 'Peacock Amulet', Level = 1, Rank = 100 },
        },
        Body = {
            { Name = 'Homam Corazza', Level = 1, Rank = 100, Priority = 70 },
        },
        Hands = {
            { Name = 'Homam Manopolas', Level = 1, Rank = 100, Priority = 70 },
        },
        Ring1 = {
            { Name = 'Toreador\'s Ring', Level = 1, Rank = 100, Priority = 60 },
        },
        Ring2 = {
            { Name = 'Toreador\'s Ring', Level = 1, Rank = 100, Priority = 60 },
        },
        Back = {
            { Name = 'Settler\'s Cape', Level = 1, Rank = 100 },
        },
        Feet = {
            { Name = 'Homam Gambieras', Level = 1, Rank = 100, Priority = 70 },
        },
    },

    Weapon_Loadout_1 = {
        Main = {
            { Name = 'Joyeuse', Level = 1, Rank = 100 },
        },
        Sub = {
            { Name = 'Palmerin\'s Shield', Level = 1, Rank = 100 },
        },
        Range = {
            { Name = 'Lightning Bow +1', Level = 1, Rank = 100 },
        },
        Ammo = {
            { Name = 'displaced', Level = 1, Rank = 100 },
        },
    },
    Weapon_Loadout_2 = {
        Main = {
            { Name = 'Justice Sword', Level = 1, Rank = 100 },
        },
        Sub = {
            { Name = 'Octave Club', Level = 1, Rank = 100 },
        },
        Range = {
            { Name = 'Lightning Bow +1', Level = 1, Rank = 100 },
        },
        Ammo = {
            { Name = 'Virtue Stone', Level = 1, Rank = 100 },
        },
        Neck = {
            { Name = 'Peacock Amulet', Level = 1, Rank = 100 },
        },
        Ear1 = {
            { Name = 'Stealth Earring', Level = 1, Rank = 100 },
        },
    },
    Weapon_Loadout_3 = {
        Main = {
            { Name = 'Martial Wand', Level = 1, Rank = 100 },
        },
        Sub = {
            { Name = 'Octave Club', Level = 1, Rank = 100 },
        },
        Range = {
            { Name = 'Lightning Bow +1', Level = 1, Rank = 100 },
        },
        Ammo = {
            { Name = 'displaced', Level = 1, Rank = 100 },
        },
        Neck = {
            { Name = 'Prudence Torque', Level = 1, Rank = 100 },
        },
        Ear1 = {
            { Name = 'Stealth Earring', Level = 1, Rank = 100 },
        },
    },

    WS = {
        Head = {
            { Name = 'Maat\'s Cap', Level = 1, Rank = 100 },
        },
        Neck = {
            { Name = 'Fortitude Torque', Level = 1, Rank = 100 },
        },
        Ear1 = {
            { Name = 'Brutal Earring', Level = 1, Rank = 100 },
        },
        Ear2 = {
            { Name = 'Assault Earring', Level = 1, Rank = 100 },
        },
        Body = {
            { Name = 'Hct. Harness +1', Level = 1, Rank = 100, Priority = 60 },
        },
        Hands = {
            { Name = 'Hct. Mittens +1', Level = 1, Rank = 100, Priority = 60 },
        },
        Ring1 = {
            { Name = 'Flame Ring', Level = 1, Rank = 100 },
        },
        Ring2 = {
            { Name = 'Triumph Ring', Level = 1, Rank = 100 },
        },
        Back = {
            { Name = 'Forager\'s Mantle', Level = 1, Rank = 100 },
        },
        Waist = {
            { Name = 'Warwolf Belt', Level = 1, Rank = 100 },
        },
        Legs = {
            { Name = 'Vlr. Breeches +1', Level = 1, Rank = 100, Priority = 60 },
        },
        Feet = {
            { Name = 'Hct. Leggings +1', Level = 1, Rank = 100, Priority = 60 },
        },
    },
    WS_HighAcc = {
        Ring1 = {
            { Name = 'Toreador\'s Ring', Level = 1, Rank = 100, Priority = 60 },
        },
        Ring2 = {
            { Name = 'Toreador\'s Ring', Level = 1, Rank = 100, Priority = 60 },
        },
        Waist = {
            { Name = 'Life Belt', Level = 1, Rank = 100 },
        },
    },
    WS_Vorpal = {},
    WS_Swift = {},
    WS_Savage = {
        Neck = {
            { Name = 'Soil Gorget', Level = 1, Rank = 100 },
        },
    },
    WS_KnightsOfRound = {
        Neck = {
            { Name = 'Light Gorget', Level = 1, Rank = 100 },
        },
        Ear2 = {
            { Name = 'Triumph Earring', Level = 1, Rank = 100 },
        },
        Hands = {
            { Name = 'Alkyoneus\'s Brc.', Level = 1, Rank = 100, Priority = 60 },
        },
        Ring1 = {
            { Name = 'Flame Ring', Level = 1, Rank = 100 },
        },
        Ring2 = {
            { Name = 'Triumph Ring', Level = 1, Rank = 100 },
        },
        Waist = {
            { Name = 'Warwolf Belt', Level = 1, Rank = 100 },
        },
    },
    WS_SpiritsWithin = {},

    Cover = {
        Head = {
            { Name = 'Glt. Coronet +1', Level = 1, Rank = 100, Priority = 60 },
        },
        Body = {
            { Name = 'Vlr. Surcoat +1', Level = 1, Rank = 100, Priority = 60 },
        },
    },
    Rampart = { -- Rampart gives VIT x2 damage shield in era
        Main = {
            { Name = 'Durandal', Level = 1, Rank = 100, Priority = -100 },
        },
        Sub = {
            { Name = 'Kaiser Shield', Level = 1, Rank = 100 },
        },
        Range = {
            { Name = 'Rosenbogen', Level = 1, Rank = 100, Priority = 60 },
        },
        Ammo = {
            { Name = 'displaced', Level = 1, Rank = 100 },
        },
        Head = {
            { Name = 'Kaiser Schaller', Level = 1, Rank = 100, Priority = 60 },
        },
        Neck = {
            { Name = 'Fortitude Torque', Level = 1, Rank = 100 },
        },
        Ear1 = {
            { Name = 'Robust Earring', Level = 1, Rank = 100 },
        },
        Ear2 = {
            { Name = 'Robust Earring', Level = 1, Rank = 100 },
        },
        Body = {
            { Name = 'Kaiser Cuirass', Level = 1, Rank = 100, Priority = 60 },
        },
        Hands = {
            { Name = 'Kaiser Handschuhs', Level = 1, Rank = 100, Priority = 60 },
        },
        Ring1 = {
            { Name = 'Robust Ring', Level = 1, Rank = 100 },
        },
        Ring2 = {
            { Name = 'Sattva Ring', Level = 1, Rank = 100, Priority = 60 },
        },
        Back = {
            { Name = 'Valor Cape', Level = 1, Rank = 100, Priority = 60 },
        },
        Waist = {
            { Name = 'Warwolf Belt', Level = 1, Rank = 100 },
        },
        Legs = {
            { Name = 'Kaiser Diechlings', Level = 1, Rank = 100, Priority = 60 },
        },
        Feet = {
            { Name = 'Kaiser Schuhs', Level = 1, Rank = 100, Priority = 60 },
        },
    },
    ShieldBash = {
        Main = {
            { Name = 'Tutelary', Level = 1, Rank = 100, Priority = 60 },
        },
        Sub = {
            { Name = 'Kaiser Shield', Level = 1, Rank = 100 },
        },
        Ear1 = {
            { Name = 'Knightly Earring', Level = 1, Rank = 100 },
        },
        Hands = {
            { Name = 'Vlr. Gauntlets +1', Level = 1, Rank = 100, Priority = 60 },
        },
    },
    HolyCircle = {
        Feet = {
            { Name = 'Glt. Leggings +1', Level = 1, Rank = 100, Priority = 60 },
        },
    },

    Preshot = {}, -- This set is pointless until ToAU+ when Snapshot on equipment is available
    Ranged = {},

    LockSet1 = {},
    LockSet2 = {},
    LockSet3 = {},

    VileElixir = {
        Main = {
            { Name = 'Tutelary', Level = 1, Rank = 100, Priority = 60 },
        },
        Sub = {
            { Name = 'Kaiser Shield', Level = 1, Rank = 100 },
        },
        Range = {
            { Name = 'Rosenbogen', Level = 1, Rank = 100, Priority = 60 },
        },
        Ammo = {
            { Name = 'displaced', Level = 1, Rank = 100 },
        },
        Head = {
            { Name = 'Homam Zucchetto', Level = 1, Rank = 100, Priority = 70 },
        },
        Neck = {
            { Name = 'Pch. Collar', Level = 1, Rank = 100, Priority = 70 },
        },
        Ear1 = {
            { Name = 'Loquac. Earring', Level = 1, Rank = 100, Priority = 50 },
        },
        Ear2 = {
            { Name = 'Magnetic Earring', Level = 1, Rank = 100, Priority = 50 },
        },
        Body = {
            { Name = 'Blood Scale Mail', Level = 1, Rank = 100, Priority = 70 },
        },
        Hands = {
            { Name = 'Blood Fng. Gnt.', Level = 1, Rank = 100, Priority = 70 },
        },
        Ring1 = {
            { Name = 'Bomb Queen Ring', Level = 1, Rank = 100, Priority = 60 },
        },
        Ring2 = {
            { Name = 'Sattva Ring', Level = 1, Rank = 100, Priority = 60 },
        },
        Back = {
            { Name = 'Gigant Mantle', Level = 1, Rank = 100, Priority = 60 },
        },
        Waist = {
            { Name = 'Powerful Rope', Level = 1, Rank = 100, Priority = 70 },
        },
        Legs = {
            { Name = 'Blood Cuisses', Level = 1, Rank = 100, Priority = 70 },
        },
        Feet = {
            { Name = 'Homam Gambieras', Level = 1, Rank = 100, Priority = 70 },
        },
    },

    WeaponBash = {
        Main = {
            { Name = 'Terra\'s Staff', Level = 1, Rank = 100 },
        },
    },
}

profile.SetMacroBook = function()
    AshitaCore:GetChatManager():QueueCommand(1, '/macro book 10')
    AshitaCore:GetChatManager():QueueCommand(1, '/macro set 1')
end

--[[
--------------------------------
Everything below can be ignored.
--------------------------------
]]

gcmelee = gFunc.LoadFile('common\\gcmelee.lua')

sets.parade_gorget = parade_gorget
sets.hercules_ring = hercules_ring
sets.valor_leggings = valor_leggings
sets.arco_de_velocidad = arco_de_velocidad
sets.warlocks_mantle = warlocks_mantle
sets.shadow_mantle = shadow_mantle
sets.resentment_cape_override = resentment_cape_override
sets.idle_weapons = idle_weapons

-- Pull every list-style (tiered) slot out of the plain sets. The plain set is left empty and is
-- refilled from your bags by RefreshTierSets. Idle_Priority / IdleALT_Priority / WS_Priority are handled by
-- BuildLevelSet directly, so they are skipped here.
local tierDefs = {}
for name, set in pairs(sets) do
    if (type(name) == 'string' and type(set) == 'table' and not string.find(name, '_Priority$')) then
        for slot, value in pairs(set) do
            if (type(value) == 'table' and value[1] ~= nil) then
                tierDefs[name] = tierDefs[name] or {}
                tierDefs[name][slot] = value
                set[slot] = nil
            end
        end
    end
end

profile.Sets = gcmelee.AppendSets(sets)

-- Builds a set from a priority table (sets.Idle_Priority / sets.WS_Priority / a tiered set)
-- for the given level. For each slot, the first entry (top to bottom) whose
-- Level is <= level, whose real equip level is <= level, that your main job can wear,
-- AND that you own (inventory or wardrobes) wins. Level is only an eligibility
-- threshold; list order decides preference. Missing items fall through to the
-- next entry.
-- Optional Rank on an entry reorders ranked entries among themselves (higher
-- Rank first) while keeping them in the list positions that ranked entries
-- occupy. Unranked entries never move.
-- Main/Sub are skipped at or above weapon_override_below_level (idle only) so idle
-- never forces a low-level weapon on you once you can use your real ones.
local EquippableContainers = { 0, 8, 10, 11, 12, 13, 14, 15, 16 } -- inventory + wardrobes
local SlotOrder = { 'Main','Sub','Range','Ammo','Head','Neck','Ear1','Ear2','Body','Hands','Ring1','Ring2','Back','Waist','Legs','Feet' }
local PlaceholderNames = { displaced = true, remove = true, empty = true, ignore = true }

-- Name -> resource lookups are cached because the tiered sets contain several hundred names.
local resourceCache = {}
local function GetResource(name)
    local cached = resourceCache[name]
    if (cached == nil) then
        cached = AshitaCore:GetResourceManager():GetItemByName(name, 0) or false
        resourceCache[name] = cached
    end
    return cached or nil
end

-- One scan of the bags gives counts for every item, refreshed at most every 2 seconds.
local ownedSnapshot, ownedSnapshotAt = nil, 0
local function GetOwnedSnapshot()
    local now = os.clock()
    if (ownedSnapshot == nil or (now - ownedSnapshotAt) >= 2) then
        local counts = {}
        local invMgr = AshitaCore:GetMemoryManager():GetInventory()
        for _, c in ipairs(EquippableContainers) do
            local ok, max = pcall(function() return invMgr:GetContainerCountMax(c) end)
            if (ok and max ~= nil and max > 0) then
                for i = 0, max do
                    local item = invMgr:GetContainerItem(c, i)
                    if (item ~= nil and item.Id ~= nil and item.Id ~= 0 and item.Id ~= 65535) then
                        counts[item.Id] = (counts[item.Id] or 0) + math.max(item.Count or 1, 1)
                    end
                end
            end
        end
        ownedSnapshot = counts
        ownedSnapshotAt = now
    end
    return ownedSnapshot
end

-- Counts how many copies of an item you own in Inventory + Wardrobes 1-8.
local function CountOwned(name)
    local resource = GetResource(name)
    if (resource == nil) then
        return 0
    end
    return GetOwnedSnapshot()[resource.Id] or 0
end

-- Without /NIN you can't dual wield, so skip 1h weapons in Sub (Sub is normally a shield for PLD)
local function CanUseInSub(name)
    local resource = GetResource(name)
    if (resource == nil or resource.Slots ~= 3) then return true end -- not a 1h weapon
    return gData.GetPlayer().SubJob == 'NIN'
end

-- Whether your main job can wear the item (job bit mask from the game data).
local function JobCanWear(resource)
    if (resource == nil or resource.Jobs == nil) then return true end
    local job = AshitaCore:GetMemoryManager():GetPlayer():GetMainJob()
    return bit.band(resource.Jobs, bit.lshift(1, job)) ~= 0
end

-- skipWeaponsAtLevel: true only for Idle_Priority (see weapon_override_below_level).
local function BuildLevelSet(priorityTable, level, skipWeaponsAtLevel)
    local out, used = {}, {}
    if (priorityTable == nil) then
        return out
    end
    for _, slot in ipairs(SlotOrder) do
        local entries = priorityTable[slot]
        local skipWeapon = (skipWeaponsAtLevel and (slot == 'Main' or slot == 'Sub') and level >= weapon_override_below_level)
        if (entries ~= nil and not skipWeapon) then
            -- List order wins. Entries with a Rank are reordered among
            -- themselves (higher Rank first) but stay in the list positions
            -- that ranked entries occupy; unranked entries never move.
            local ordered, ranked, positions = {}, {}, {}
            for i, e in ipairs(entries) do
                ordered[i] = e
                if (e.Rank ~= nil) then
                    ranked[#ranked + 1] = { e = e, i = i }
                    positions[#positions + 1] = i
                end
            end
            table.sort(ranked, function(a, b)
                if a.e.Rank ~= b.e.Rank then return a.e.Rank > b.e.Rank end
                return a.i < b.i
            end)
            for k, pos in ipairs(positions) do
                ordered[pos] = ranked[k].e
            end

            for _, e in ipairs(ordered) do
                local placeholder = PlaceholderNames[string.lower(e.Name)]
                -- Level is the threshold from the list; the item's real equip level is checked too.
                local resource = (not placeholder) and GetResource(e.Name) or nil
                local levelOK = (e.Level <= level) and (resource == nil or (resource.Level <= level and JobCanWear(resource)))
                if (levelOK) then
                    local owned = CountOwned(e.Name)
                    if (placeholder or (owned > (used[e.Name] or 0) and (slot ~= 'Sub' or CanUseInSub(e.Name)))) then
                        if (not placeholder) then used[e.Name] = (used[e.Name] or 0) + 1 end
                        if (e.Priority) then
                            out[slot] = { Name = e.Name, Priority = e.Priority }
                        else
                            out[slot] = e.Name
                        end
                        break
                    end
                end
            end
        end
    end
    return out
end

-- Scanning bags every cycle is wasteful, so rebuild on level change or every 5 seconds
local cachedIdle, cachedAlt, cachedLevel, cachedAt = nil, nil, 0, 0
local function RefreshLevelCache(level)
    local now = os.clock()
    if (cachedIdle == nil or level ~= cachedLevel or (now - cachedAt) >= 5) then
        cachedIdle = BuildLevelSet(sets.Idle_Priority, level, true)
        cachedAlt = BuildLevelSet(sets.IdleALT_Priority, level, true)
        cachedLevel = level
        cachedAt = now
    end
end

local function GetLevelIdle(level)
    RefreshLevelCache(level)
    return cachedIdle
end

-- Normal idle with the Alternate overrides layered on top.
local function GetLevelIdleALT(level)
    RefreshLevelCache(level)
    local out = {}
    for slot, item in pairs(cachedIdle) do out[slot] = item end
    for slot, item in pairs(cachedAlt) do out[slot] = item end
    return out
end

-- Rebuilds every tiered set (DT, MDT, TP_*, jumps, helper sets, ...) from the best tier you
-- own. Runs at most every 5 seconds or when your level changes. The result is written into
-- both the local sets table and profile.Sets so that lookups by set name and direct
-- sets.X / local table references all see it.
local tierBuiltLevel, tierBuiltAt = nil, 0
local function RefreshTierSets(force)
    local level = AshitaCore:GetMemoryManager():GetPlayer():GetMainJobLevel()
    local now = os.clock()
    if (not force and tierBuiltLevel == level and (now - tierBuiltAt) < 5) then
        return
    end
    tierBuiltLevel, tierBuiltAt = level, now

    for name, defs in pairs(tierDefs) do
        local built = BuildLevelSet(defs, level, false)
        for slot in pairs(defs) do
            if (sets[name] ~= nil) then sets[name][slot] = built[slot] end
            if (profile.Sets ~= nil and profile.Sets[name] ~= nil and profile.Sets[name] ~= sets[name]) then
                profile.Sets[name][slot] = built[slot]
            end
        end
    end
end

-- Returns a set containing only the level-based Main/Sub, and only while below
-- weapon_override_below_level. Returns an empty set otherwise. Applied after the
-- Weapon_Loadout sets so low-level weapons are never overwritten by loadout weapons.
-- Sub is only included when a Main was found, so a 'displaced' Sub never strips
-- your offhand while Main is left untouched.
local function GetLevelWeaponSet(level)
    local w = {}
    if (level < weapon_override_below_level) then
        local idle = GetLevelIdle(level)
        if (idle.Main) then
            w.Main = idle.Main
            if (idle.Sub) then w.Sub = idle.Sub end
        end
    end
    return w
end

profile.HandleAbility = function()
    RefreshTierSets()
    gcmelee.DoAbility()

    local action = gData.GetAction()

    if (action.Name == 'Chivalry') then
        return
    end

    gFunc.EquipSet(sets.Hate)

    if (action.Name == 'Holy Circle') then
        gFunc.EquipSet(sets.HolyCircle)
    elseif (action.Name == 'Rampart') then
        gFunc.EquipSet(sets.Rampart)
        local environment = gData.GetEnvironment()
        if (environment.DayElement == 'Dark') then
            gFunc.EquipSet('shadow_mantle')
        end
    elseif (action.Name == 'Shield Bash') then
        gFunc.EquipSet(sets.ShieldBash)
    elseif (action.Name == 'Sentinel') then
        gFunc.EquipSet(sets.valor_leggings)
    elseif (action.Name == 'Cover') then
        gFunc.EquipSet(sets.Cover)
    end

    gcmelee.DoWeaponBash()
end

profile.HandleItem = function()
    RefreshTierSets()
    gcinclude.DoItem()
end

profile.HandlePreshot = function()
    RefreshTierSets()
    gcmelee.DoPreshot(sets.Preshot, gFunc.Combine(sets.Preshot, sets.Ranged), snapShotValue)
end

profile.HandleMidshot = function()
    RefreshTierSets()
    gcmelee.DoMidshot(sets, gFunc.Combine(sets.Preshot, sets.Ranged))
end

profile.HandleWeaponskill = function()
    RefreshTierSets()
    gcmelee.DoWS()

    local action = gData.GetAction()
    if (action.Name == 'Vorpal Blade') then
        gFunc.EquipSet(sets.WS_Vorpal)
    elseif (action.Name == 'Swift Blade') then
        gFunc.EquipSet(sets.WS_Swift)
    elseif (action.Name == 'Savage Blade') then
        gFunc.EquipSet(sets.WS_Savage)
    elseif (action.Name == 'Knights of Round') then
        gFunc.EquipSet(sets.WS_KnightsOfRound)
    elseif (action.Name == 'Spirits Within') then
        gFunc.EquipSet(sets.WS_SpiritsWithin)
    end
end

profile.OnLoad = function()
    RefreshTierSets(true)
    gcmelee.Load(310)
    gcmelee.SetIsDPS(false)
    profile.SetMacroBook()
end

profile.OnUnload = function()
    gcmelee.Unload()
end

profile.HandleCommand = function(args)
    RefreshTierSets()
    gcmelee.DoCommands(args)

    if (args[1] == 'horizonmode') then
        profile.HandleDefault()
    end
end

profile.HandleDefault = function()
    RefreshTierSets()
    -- Equip level-appropriate idle gear first; everything after this
    -- (DoDefault, DT/MDT/resist sets, gorget, etc.) layers on top of it.
    local myLevel = AshitaCore:GetMemoryManager():GetPlayer():GetMainJobLevel()
    local levelIdle
    if (gcdisplay.IdleSet == 'Alternate') then
        levelIdle = GetLevelIdleALT(myLevel)
    else
        levelIdle = GetLevelIdle(myLevel)
    end
    gFunc.EquipSet(levelIdle)

    -- At/above weapon_override_below_level Idle_Priority leaves Main/Sub alone, so keep the
    -- original idle Main/Sub ladder. Weapon loadouts / TP sets applied below still win.
    if (myLevel >= weapon_override_below_level) then
        gFunc.EquipSet('idle_weapons')
    end

    gcmelee.DoDefault(max_hp_in_idle_with_regen_gear_equipped)

    local player = gData.GetPlayer()
    local cover = gData.GetBuffCount('Cover')

    if (cover >= 1) then
        gFunc.EquipSet(sets.Cover)
    end

    local environment = gData.GetEnvironment()
    if (environment.Time >= 6 and environment.Time < 18 and player.HPP < 100) then
        gFunc.EquipSet('arco_de_velocidad')
    end

    if (player.HPP >= 85) then
        gFunc.EquipSet('parade_gorget')
    end

    if (player.HPP <= 50) then
        gFunc.EquipSet('hercules_ring')
    end

    gcmelee.DoDefaultOverride()

    if (gcdisplay.IdleSet == 'MDT' and conquest:GetOutsideControl()) then
        gFunc.EquipSet('resentment_cape_override')
    end

    -- Equip Resting immediately (in addition to the delayed equip inside
    -- gcinclude.DoDefaultOverride) so it doesn't wait ~16 seconds to land.
    if (player.Status == 'Resting') then
        gFunc.EquipSet('Resting')
    end

    -- Re-apply last so nothing above (gorget etc.) can replace them:
    --  * Neck/Ear2 in normal idle
    --  * level-based Main/Sub while below weapon_override_below_level
    local final = {}
    if (player.Status == 'Idle' and (gcdisplay.IdleSet == 'Normal' or gcdisplay.IdleSet == 'Alternate')) then
        if (levelIdle.Neck) then final.Neck = levelIdle.Neck end
        if (levelIdle.Ear2) then final.Ear2 = levelIdle.Ear2 end
    end
    for slot, item in pairs(GetLevelWeaponSet(myLevel)) do
        final[slot] = item
    end
    gFunc.EquipSet(final)

    gFunc.EquipSet(gcinclude.BuildLockableSet(gData.GetEquipment()))
end

profile.HandlePrecast = function()
    RefreshTierSets()
    local player = gData.GetPlayer()
    local target = gData.GetActionTarget()
    local action = gData.GetAction()
    local me = AshitaCore:GetMemoryManager():GetParty():GetMemberName(0)

    local cheatDelay = 0
    if (player.SubJob == 'RDM' and warlocks_mantle.Back) then
        cheatDelay = gcmelee.DoPrecast(fastCastValue + 0.02)
        gFunc.EquipSet('warlocks_mantle')
    else
        cheatDelay = gcmelee.DoPrecast(fastCastValue)
    end

    local function delayCheat()
        if (target.Name == me) then
            if (action.Name == 'Cure III') then
                gFunc.ForceEquipSet(sets.Cheat_C3HPDown)
                gFunc.ForceEquipSet(sets.Cheat_C3HPUp)
            elseif (action.Name == 'Cure IV') then
                gFunc.ForceEquipSet(sets.Cheat_C4HPDown)
                gFunc.ForceEquipSet(sets.Cheat_C4HPUp)
            end
        end
    end

    if (cheatDelay <= 0) then
        delayCheat()
    else
        delayCheat:once(cheatDelay)
    end
end

profile.HandleMidcast = function()
    RefreshTierSets()
    gcmelee.DoMidcast(sets)

    -- DoMidcast re-applies Weapon_Loadout_N; keep the level-based weapon below the threshold
    local myLevel = AshitaCore:GetMemoryManager():GetPlayer():GetMainJobLevel()
    gFunc.EquipSet(GetLevelWeaponSet(myLevel))

    local target = gData.GetActionTarget()
    local action = gData.GetAction()
    local me = AshitaCore:GetMemoryManager():GetParty():GetMemberName(0)

    if (action.Skill == 'Healing Magic') then
        gFunc.EquipSet(sets.Hate)
        gFunc.EquipSet(sets.Cure)

        if (target.Name == me) then
            if (action.Name == 'Cure III') then
                gFunc.EquipSet(sets.Cheat_C3HPUp)
            elseif (action.Name == 'Cure IV') then
                gFunc.EquipSet(sets.Cheat_C4HPUp)
            end
        end
    elseif (action.Skill == 'Divine Magic') then
        if (action.Name == 'Flash') then
            gFunc.EquipSet(sets.Hate)
            gFunc.EquipSet(sets.Haste)
            gFunc.EquipSet(sets.Flash)
            local march = gData.GetBuffCount('March')
            if (march >= 2) then
                gFunc.EquipSet(sets.Flash_Double_March)
            end
        elseif (action.Name == 'Enlight') then
            if (gcmelee.GetIsDPS()) then
                gFunc.EquipSet(sets.Enlight)
            end
        else
            gFunc.EquipSet(sets.Banish)
        end
    elseif (action.Skill == 'Ninjutsu') then
        gFunc.EquipSet(sets.Haste)
        if (action.Name == 'Utusemi: Ichi') then
            gFunc.EquipSet(sets.Haste_Ichi)
        end
        local march = gData.GetBuffCount('March')
        if (march >= 2) then
            gFunc.EquipSet(sets.Haste_Double_March)
        end
    elseif (action.Skill == 'Enhancing Magic') then
        gFunc.EquipSet(sets.Enhancing)
        if (action.Name == 'Stoneskin') then
            gFunc.EquipSet(sets.Stoneskin)
        end
    end
end

return profile
