-- levelsync-tiers v1 (2026-12-15)
local profile = {}

local fastCastValue = 0.07 -- 7% from gear listed in Precast set
local snapShotValue = 0.00 -- 0% from gear listed in Preshot set

-- The following is provided as a convenient saved setting over using the /sethp command. HP will fluctuate with SJ and usage of the command for this is required.
local max_hp_in_idle_with_regen_gear_equipped = 0 -- Set this to 0 if you do not wish to ever use regen gear.

local use_souleater_set_for_tp = false

-- Below this main job level, the level-based Main/Sub from Idle_Priority always wins
-- over the Weapon_Loadout sets. Set this to the level where you can actually
-- equip your loadout weapons (Tredecim Scythe = 74, Subduer = see wiki; adjust to taste).
-- At or above this level, Idle_Priority never touches Main/Sub and the loadouts work normally
-- (Terra's Staff is then equipped as the idle weapon via the idle_staff set).
local weapon_override_below_level = 75

--[[
TIERED SETS (read this once)
----------------------------
Every gear slot in every set below is a LIST of entries instead of a single item:

    Head = {
        { Name = 'Chs. Burgeonet +1', Level = 1, Rank = 100, Priority = 60 },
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
local karin_obi = {
    Waist = {
        { Name = 'Karin Obi', Level = 1, Rank = 100 },
    },
}
local dorin_obi = {
    Waist = {
        { Name = 'Dorin Obi', Level = 1, Rank = 100 },
    },
}
local suirin_obi = {
    Waist = {
        { Name = 'Suirin Obi', Level = 1, Rank = 100 },
    },
}
local furin_obi = {
    Waist = {
        { Name = 'Furin Obi', Level = 1, Rank = 100 },
    },
}
local hyorin_obi = {
    Waist = {
        { Name = 'Hyorin Obi', Level = 1, Rank = 100 },
    },
}
local rairin_obi = {
    Waist = {
        { Name = 'Rairin Obi', Level = 1, Rank = 100 },
    },
}
local korin_obi = {
    Waist = {
        { Name = 'Korin Obi', Level = 1, Rank = 100 },
    },
}
local anrin_obi = {
    Waist = {
        { Name = 'Anrin Obi', Level = 1, Rank = 100 },
        { Name = 'Anrin obi', Level = 1, Rank = 99 },
    },
}
local parade_gorget = {
    Neck = {
        { Name = 'Parade Gorget', Level = 1, Rank = 100 },
    },
}
local fenrirs_stone = { -- Used on /evasion for Zergs. See Evasion set / README.md
    Ammo = {
        { Name = 'Fenrir\'s Stone', Level = 1, Rank = 100 },
    },
}
local diabolos_ring = {
    Ring2 = {
        { Name = 'Diabolos\'s Ring', Level = 1, Rank = 100 },
    },
}
local master_casters_bracelets = {
    Hands = {
        { Name = 'Mst.Cst. Bracelets', Level = 1, Rank = 100 },
    },
}
local idle_staff = { -- Idle staff (original Idle Main). Equipped only at/above weapon_override_below_level; Weapon_Loadout_N still overrides it.
    Main = {
        { Name = 'Terra\'s Staff', Level = 1, Rank = 100 },
        { Name = 'Earth Staff', Level = 1, Rank = 99 },
    },
    Sub = {
        { Name = 'displaced', Level = 1, Rank = 100 },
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
    -- fallbacks (racial starter gear, Bronze Zaghnal) sit at the bottom of the lists.
    -- Main is only used below weapon_override_below_level (Terra's Staff is the idle
    -- weapon at/above it, see idle_staff). Range is Rosenbogen as before.
    -- Every entry is ranked (100 = tried first); the +1 (HQ) version of an item sits directly
    -- above its NQ version.
    Idle_Priority = {
        Main = {
            { Name = 'Tredecim Scythe', Level = 74, Rank = 100 },
            { Name = 'Darksteel Scythe +1', Level = 65, Rank = 99 },
            { Name = 'Darksteel Scythe', Level = 65, Rank = 98 },
            { Name = 'Smiting Scythe +1', Level = 54, Rank = 97 },
            { Name = 'Smiting Scythe', Level = 54, Rank = 96 },
            { Name = 'Bone Scythe +1', Level = 53, Rank = 95 },
            { Name = 'Bone Scythe', Level = 53, Rank = 94 },
            { Name = 'Mythril Zaghnal +1', Level = 42, Rank = 93 },
            { Name = 'Mythril Zaghnal', Level = 42, Rank = 92 },
            { Name = 'Raven Scythe', Level = 40, Rank = 91 },
            { Name = 'Mythril Scythe +1', Level = 40, Rank = 90 },
            { Name = 'Mythril Scythe', Level = 40, Rank = 89 },
            { Name = 'Zaghnal +1', Level = 20, Rank = 88 },
            { Name = 'Zaghnal', Level = 20, Rank = 87 },
            { Name = 'Scythe +1', Level = 18, Rank = 86 },
            { Name = 'Scythe', Level = 18, Rank = 85 },
            { Name = 'Serpette +1', Level = 12, Rank = 84 },
            { Name = 'Serpette', Level = 12, Rank = 83 },
            { Name = 'Brass Zaghnal +1', Level = 10, Rank = 82 },
            { Name = 'Brass Zaghnal', Level = 10, Rank = 81 },
            { Name = 'Bronze Zaghnal +1', Level = 1, Rank = 80 },
            { Name = 'Bronze Zaghnal', Level = 1, Rank = 79 },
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
            { Name = 'Emperor Hairpin', Level = 24, Rank = 100 },
            { Name = 'Beetle Mask +1', Level = 21, Rank = 99 },
            { Name = 'Beetle Mask', Level = 21, Rank = 98 },
            { Name = 'Bone Mask +1', Level = 16, Rank = 97 },
            { Name = 'Bone Mask', Level = 16, Rank = 96 },
            { Name = 'Ryl.Ftm. Bandana', Level = 10, Rank = 95 },
            { Name = 'displaced', Level = 1, Rank = 94 },
        },
        Neck = {
            { Name = 'Jeweled Collar +1', Level = 1, Rank = 100 },
            { Name = 'Jeweled Collar', Level = 1, Rank = 99 },
            { Name = 'Ryl.Grd. Collar', Level = 55, Rank = 98 },
            { Name = 'Ryl.Sqr. Collar', Level = 30, Rank = 97 },
            { Name = 'Spike Necklace', Level = 21, Rank = 95 },
            { Name = 'Justice Badge', Level = 7, Rank = 94 },
        },
        Ear1 = {
            { Name = 'Merman\'s Earring', Level = 1, Rank = 99 },
            { Name = 'Beetle Earring +1', Level = 21, Rank = 98 },
            { Name = 'Beetle Earring', Level = 21, Rank = 97 },
            { Name = 'Bone Earring +1', Level = 16, Rank = 96 },
            { Name = 'Bone Earring', Level = 16, Rank = 95 },
            { Name = 'Hope Earring +1', Level = 10, Rank = 94 },
            { Name = 'Hope Earring', Level = 10, Rank = 93 },
        },
        Ear2 = {
            { Name = 'Merman\'s Earring', Level = 1, Rank = 99 },
            { Name = 'Beetle Earring +1', Level = 21, Rank = 98 },
            { Name = 'Beetle Earring', Level = 21, Rank = 97 },
            { Name = 'Bone Earring +1', Level = 16, Rank = 96 },
            { Name = 'Bone Earring', Level = 16, Rank = 95 },
            { Name = 'Hope Earring +1', Level = 10, Rank = 94 },
            { Name = 'Hope Earring', Level = 10, Rank = 93 },
        },
        Body = {
            { Name = 'Vampire Cloak', Level = 1, Rank = 100 },
            { Name = 'Haubergeon +1', Level = 59, Rank = 99 },
            { Name = 'Haubergeon', Level = 59, Rank = 98 },
            { Name = 'Ryl.Sqr. Chainmail', Level = 40, Rank = 97 },
            { Name = 'Beetle Harness +1', Level = 21, Rank = 96 },
            { Name = 'Beetle Harness', Level = 21, Rank = 95 },
            { Name = 'Bone Harness +1', Level = 16, Rank = 94 },
            { Name = 'Bone Harness', Level = 16, Rank = 93 },
            { Name = 'Lgn. Harness', Level = 10, Rank = 92 },
            { Name = 'Fsh. Tunica', Level = 1, Rank = 91 },
            { Name = 'Hume Tunic', Level = 1, Rank = 90 },
            { Name = 'Hume Vest', Level = 1, Rank = 89 },
            { Name = 'Elvaan Jerkin', Level = 1, Rank = 88 },
            { Name = 'Elvaan Bodice', Level = 1, Rank = 87 },
            { Name = 'Tarutaru Kaftan', Level = 1, Rank = 86 },
            { Name = 'Mithran Separates', Level = 1, Rank = 85 },
            { Name = 'Galkan Surcoat', Level = 1, Rank = 84 },
        },
        Hands = {
            { Name = 'Heavy Gauntlets', Level = 1, Rank = 100 },
            { Name = 'Ryl.Sqr. Mufflers', Level = 30, Rank = 99 },
            { Name = 'Beetle Mittens +1', Level = 21, Rank = 98 },
            { Name = 'Beetle Mittens', Level = 21, Rank = 97 },
            { Name = 'Bone Mittens +1', Level = 16, Rank = 96 },
            { Name = 'Bone Mittens', Level = 16, Rank = 95 },
            { Name = 'Ryl.Ftm. Gloves', Level = 10, Rank = 94 },
            { Name = 'Fsh. Gloves', Level = 1, Rank = 93 },
            { Name = 'Hume M Gloves', Level = 1, Rank = 92 },
            { Name = 'Hume F Gloves', Level = 1, Rank = 91 },
            { Name = 'Elvaan Gloves', Level = 1, Rank = 90 },
            { Name = 'Elvaan Gauntlets', Level = 1, Rank = 89 },
            { Name = 'Tarutaru Mitts', Level = 1, Rank = 88 },
            { Name = 'Mithran Gauntlets', Level = 1, Rank = 87 },
            { Name = 'Galkan Bracers', Level = 1, Rank = 86 },
        },
        Ring1 = {
            { Name = 'Shadow Ring', Level = 1, Rank = 99 },
            { Name = 'Victory Ring +1', Level = 54, Rank = 98 },
            { Name = 'Victory Ring', Level = 54, Rank = 97 },
            { Name = 'Sun Ring', Level = 54, Rank = 96 },
            { Name = 'Verve Ring +1', Level = 36, Rank = 95 },
            { Name = 'Verve Ring', Level = 36, Rank = 94 },
            { Name = 'Sphene Ring', Level = 36, Rank = 93 },
            { Name = 'Balance Ring +1', Level = 14, Rank = 92 },
            { Name = 'Balance Ring', Level = 14, Rank = 91 },
            { Name = 'Bastokan Ring', Level = 1, Rank = 90 },
            { Name = 'San d\'Orian Ring', Level = 1, Rank = 89 },
            { Name = 'Windurstian Ring', Level = 1, Rank = 88 },
        },
        Ring2 = {
            { Name = 'Sattva Ring', Level = 1, Rank = 99, Priority = 60 },
            { Name = 'Victory Ring +1', Level = 54, Rank = 98 },
            { Name = 'Victory Ring', Level = 54, Rank = 97 },
            { Name = 'Sun Ring', Level = 54, Rank = 96 },
            { Name = 'Verve Ring +1', Level = 36, Rank = 95 },
            { Name = 'Verve Ring', Level = 36, Rank = 94 },
            { Name = 'Sphene Ring', Level = 36, Rank = 93 },
            { Name = 'Balance Ring +1', Level = 14, Rank = 92 },
            { Name = 'Balance Ring', Level = 14, Rank = 91 },
        },
        Back = {
            { Name = 'Shadow Mantle', Level = 1, Rank = 99 },
            { Name = 'Nomad\'s Mantle', Level = 24, Rank = 98 },
            { Name = 'Traveler\'s Mantle', Level = 12, Rank = 97 },
            { Name = 'Rabbit Mantle +1', Level = 4, Rank = 96 },
            { Name = 'Rabbit Mantle', Level = 4, Rank = 95 },
        },
        Waist = {
            { Name = 'Powerful Rope', Level = 1, Rank = 99, Priority = 70 },
            { Name = 'Warrior\'s Belt +1', Level = 15, Rank = 98 },
            { Name = 'Warrior\'s Belt', Level = 15, Rank = 97 },
            { Name = 'Leather Belt +1', Level = 7, Rank = 96 },
            { Name = 'Leather Belt', Level = 7, Rank = 95 },
        },
        Legs = {
            { Name = 'Dst. Subligar +1', Level = 1, Rank = 100 },
            { Name = 'Dst. Subligar', Level = 1, Rank = 99 },
            { Name = 'Ryl.Sqr. Breeches', Level = 40, Rank = 98 },
            { Name = 'Republic Subligar', Level = 25, Rank = 97 },
            { Name = 'Beetle Subligar +1', Level = 21, Rank = 96 },
            { Name = 'Beetle Subligar', Level = 21, Rank = 95 },
            { Name = 'Bone Subligar +1', Level = 16, Rank = 94 },
            { Name = 'Bone Subligar', Level = 16, Rank = 93 },
            { Name = 'Brass Subligar +1', Level = 11, Rank = 92 },
            { Name = 'Brass Subligar', Level = 11, Rank = 91 },
            { Name = 'Leather Trousers +1', Level = 7, Rank = 90 },
            { Name = 'Leather Trousers', Level = 7, Rank = 89 },
            { Name = 'Fisherman\'s Hose', Level = 1, Rank = 88 },
            { Name = 'Hume Slacks', Level = 1, Rank = 87 },
            { Name = 'Hume Pants', Level = 1, Rank = 86 },
            { Name = 'Elvaan M Chausses', Level = 1, Rank = 85 },
            { Name = 'Elvaan F Chausses', Level = 1, Rank = 84 },
            { Name = 'Tarutaru Braccae', Level = 1, Rank = 83 },
            { Name = 'Mithran Loincloth', Level = 1, Rank = 82 },
            { Name = 'Galkan Braguette', Level = 1, Rank = 81 },
        },
        Feet = {
            { Name = 'Dst. Leggings +1', Level = 1, Rank = 100 },
            { Name = 'Dst. Leggings', Level = 1, Rank = 99 },
            { Name = 'Leaping Boots', Level = 7, Rank = 98 },
            { Name = 'Bounding Boots', Level = 7, Rank = 97 },
            { Name = 'Fisherman\'s Boots', Level = 1, Rank = 96 },
            { Name = 'Hume M Boots', Level = 1, Rank = 95 },
            { Name = 'Hume F Boots', Level = 1, Rank = 94 },
            { Name = 'Elvaan M Ledelsens', Level = 1, Rank = 93 },
            { Name = 'Elvaan F Ledelsens', Level = 1, Rank = 92 },
            { Name = 'Tarutaru Clomps', Level = 1, Rank = 91 },
            { Name = 'Mithran Gaiters', Level = 1, Rank = 90 },
            { Name = 'Galkan Sandals', Level = 1, Rank = 89 },
        },
    },
    -- Same rules as Idle_Priority, layered on top of it when the Alternate idle set is selected.
    -- Only list slots that differ; any slot with no qualifying entry falls back to the Idle_Priority piece.
    IdleALT_Priority = {
        Ear2 = {
            { Name = 'Cassie Earring', Level = 1, Rank = 100, Priority = 20 },
        },
    },
    IdleDT = { -- Disabled on horizon_safe_mode
        Head = {
            { Name = 'Darksteel Cap +1', Level = 1, Rank = 100 },
            { Name = 'Darksteel Cap', Level = 1, Rank = 99 },
        },
        Neck = {
            { Name = 'Evasion Torque', Level = 1, Rank = 100, Priority = 60 },
        },
        Body = {
            { Name = 'Dst. Harness +1', Level = 1, Rank = 100 },
            { Name = 'Dst. Harness', Level = 1, Rank = 99 },
        },
        Ring1 = {
            { Name = 'Jelly Ring', Level = 1, Rank = 99 },
        },
    },
    IdleALTDT = { -- Disabled on horizon_safe_mode
        Head = {
            { Name = 'Darksteel Cap +1', Level = 1, Rank = 100 },
            { Name = 'Darksteel Cap', Level = 1, Rank = 99 },
        },
        Neck = {
            { Name = 'Evasion Torque', Level = 1, Rank = 100, Priority = 60 },
        },
        Body = {
            { Name = 'Dst. Harness +1', Level = 1, Rank = 100 },
            { Name = 'Dst. Harness', Level = 1, Rank = 99 },
        },
        Ring1 = {
            { Name = 'Jelly Ring', Level = 1, Rank = 99 },
        },
    },
    Resting = {
        Main = {
            { Name = 'Pluto\'s Staff', Level = 1, Rank = 100 },
            { Name = 'Dark Staff', Level = 1, Rank = 99 },
        },
        Sub = {
            { Name = 'displaced', Level = 1, Rank = 100 },
        },
        Neck = {
            { Name = 'Pch. Collar', Level = 1, Rank = 99, Priority = 70 },
        },
        Ear1 = {
            { Name = 'Relaxing Earring', Level = 1, Rank = 99 },
        },
        Ear2 = {
            { Name = 'Magnetic Earring', Level = 1, Rank = 99, Priority = 50 },
        },
        Body = {
            { Name = 'Nomad\'s Tunica', Level = 1, Rank = 99 },
        },
        Hands = {
            { Name = 'Nomad\'s Gloves', Level = 1, Rank = 100 },
        },
        Legs = {
            { Name = 'Nomad\'s Hose', Level = 1, Rank = 100 },
        },
        Feet = {
            { Name = 'Nomad\'s Boots', Level = 1, Rank = 99 },
        },
    },
    Town = {},
    Movement = {
        Legs = {
            { Name = 'Blood Cuisses', Level = 1, Rank = 100, Priority = 70 },
        },
    },
    Movement_TP = {
        Hands = {
            { Name = 'Homam Manopolas', Level = 1, Rank = 99, Priority = 70 },
        },
        Feet = {
            { Name = 'Homam Gambieras', Level = 1, Rank = 99, Priority = 70 },
        },
    },
    DT = {
        Main = {
            { Name = 'Terra\'s Staff', Level = 1, Rank = 100 },
            { Name = 'Earth Staff', Level = 1, Rank = 99 },
        },
        Sub = {
            { Name = 'displaced', Level = 1, Rank = 100 },
        },
        Head = {
            { Name = 'Darksteel Cap +1', Level = 1, Rank = 100 },
            { Name = 'Darksteel Cap', Level = 1, Rank = 99 },
        },
        Neck = {
            { Name = 'Evasion Torque', Level = 1, Rank = 100, Priority = 60 },
        },
        Ear1 = {
            { Name = 'Merman\'s Earring', Level = 1, Rank = 99 },
        },
        Ear2 = {
            { Name = 'Cassie Earring', Level = 1, Rank = 100, Priority = 20 },
        },
        Body = {
            { Name = 'Dst. Harness +1', Level = 1, Rank = 100 },
            { Name = 'Dst. Harness', Level = 1, Rank = 99 },
        },
        Hands = {
            { Name = 'Heavy Gauntlets', Level = 1, Rank = 100 },
        },
        Ring1 = {
            { Name = 'Jelly Ring', Level = 1, Rank = 99 },
        },
        Ring2 = {
            { Name = 'Sattva Ring', Level = 1, Rank = 99, Priority = 60 },
        },
        Back = {
            { Name = 'Shadow Mantle', Level = 1, Rank = 99 },
        },
        Waist = {
            { Name = 'Powerful Rope', Level = 1, Rank = 99, Priority = 70 },
        },
        Legs = {
            { Name = 'Dst. Subligar +1', Level = 1, Rank = 100 },
            { Name = 'Dst. Subligar', Level = 1, Rank = 99 },
        },
        Feet = {
            { Name = 'Dst. Leggings +1', Level = 1, Rank = 100 },
            { Name = 'Dst. Leggings', Level = 1, Rank = 99 },
        },
    },
    MDT = {
        Head = {
            { Name = 'Coral Visor +1', Level = 1, Rank = 100 },
            { Name = 'Coral Visor', Level = 1, Rank = 99 },
        },
        Neck = {
            { Name = 'Jeweled Collar +1', Level = 1, Rank = 100 },
            { Name = 'Jeweled Collar', Level = 1, Rank = 99 },
        },
        Ear1 = {
            { Name = 'Merman\'s Earring', Level = 1, Rank = 99 },
        },
        Ear2 = {
            { Name = 'Merman\'s Earring', Level = 1, Rank = 99 },
        },
        Body = {
            { Name = 'Cor. Scale Mail +1', Level = 1, Rank = 100 },
            { Name = 'Cor. Scale Mail', Level = 1, Rank = 99 },
        },
        Hands = {
            { Name = 'Coral Fng. Gnt. +1', Level = 1, Rank = 100 },
            { Name = 'Coral Fng. Gnt.', Level = 1, Rank = 99 },
        },
        Ring1 = {
            { Name = 'Shadow Ring', Level = 1, Rank = 99 },
        },
        Ring2 = {
            { Name = 'Sattva Ring', Level = 1, Rank = 99, Priority = 60 },
        },
        Back = {
            { Name = 'Gigant Mantle', Level = 1, Rank = 99, Priority = 60 },
        },
        Waist = {
            { Name = 'Powerful Rope', Level = 1, Rank = 99, Priority = 70 },
        },
        Legs = {
            { Name = 'Coral Cuisses +1', Level = 1, Rank = 100 },
            { Name = 'Coral Cuisses', Level = 1, Rank = 99 },
        },
        Feet = {
            { Name = 'Coral Greaves +1', Level = 1, Rank = 100 },
            { Name = 'Coral Greaves', Level = 1, Rank = 99 },
        },
    },
    FireRes = {
        Main = { -- 20
            { Name = 'Neptune\'s Staff', Level = 1, Rank = 100 },
            { Name = 'Water Staff', Level = 1, Rank = 99 },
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
        Head = { -- 12
            { Name = 'Black Ribbon', Level = 1, Rank = 100 },
        },
        Neck = { -- 10
            { Name = 'Jeweled Collar +1', Level = 1, Rank = 100 },
            { Name = 'Jeweled Collar', Level = 1, Rank = 99 },
        },
        Ear1 = { -- 11
            { Name = 'Triumph Earring', Level = 1, Rank = 100 },
        },
        Ear2 = { -- 11
            { Name = 'Triumph Earring', Level = 1, Rank = 100 },
        },
        Body = { -- 15
            { Name = 'Assault Brstplate', Level = 1, Rank = 100 },
        },
        Hands = { -- 6
            { Name = 'Tarasque Mitts +1', Level = 1, Rank = 100 },
            { Name = 'Tarasque Mitts', Level = 1, Rank = 99 },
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
        Main = { -- 20
            { Name = 'Vulcan\'s Staff', Level = 1, Rank = 100 },
            { Name = 'Fire Staff', Level = 1, Rank = 99 },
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
        Head = { -- 12
            { Name = 'Black Ribbon', Level = 1, Rank = 100 },
        },
        Neck = { -- 10
            { Name = 'Jeweled Collar +1', Level = 1, Rank = 100 },
            { Name = 'Jeweled Collar', Level = 1, Rank = 99 },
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
            { Name = 'Ram Mantle', Level = 1, Rank = 99 },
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
        Main = {
            { Name = 'Terra\'s Staff', Level = 1, Rank = 100 },
            { Name = 'Earth Staff', Level = 1, Rank = 99 },
        },
        Sub = {
            { Name = 'displaced', Level = 1, Rank = 100 },
        },
        Range = { -- 7
            { Name = 'Lightning Bow +1', Level = 1, Rank = 100 },
            { Name = 'Lightning Bow', Level = 1, Rank = 99 },
        },
        Ammo = {
            { Name = 'displaced', Level = 1, Rank = 100 },
        },
        Head = { -- 12
            { Name = 'Black Ribbon', Level = 1, Rank = 100 },
        },
        Neck = { -- 10
            { Name = 'Jeweled Collar +1', Level = 1, Rank = 100 },
            { Name = 'Jeweled Collar', Level = 1, Rank = 99 },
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
            { Name = 'Feronia\'s Bangles', Level = 1, Rank = 100, Priority = 60 },
        },
        Ring1 = { -- 10
            { Name = 'Adroit Ring', Level = 1, Rank = 100 },
        },
        Ring2 = { -- 10
            { Name = 'Malflash Ring', Level = 1, Rank = 100 },
        },
        Back = { -- 12
            { Name = 'Gaia Mantle +1', Level = 1, Rank = 100 },
            { Name = 'Gaia Mantle', Level = 1, Rank = 99 },
        },
        Waist = { -- 20
            { Name = 'Earth Belt', Level = 1, Rank = 100 },
        },
        Legs = { -- 21
            { Name = 'Blood Cuisses', Level = 1, Rank = 100, Priority = 70 },
        },
        Feet = {
            { Name = 'Root Sabots', Level = 1, Rank = 100, Priority = 60 },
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
        Main = { -- 20
            { Name = 'Auster\'s Staff', Level = 1, Rank = 100 },
            { Name = 'Wind Staff', Level = 1, Rank = 99 },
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
        Head = { -- 12
            { Name = 'Black Ribbon', Level = 1, Rank = 100 },
        },
        Neck = { -- 10
            { Name = 'Jeweled Collar +1', Level = 1, Rank = 100 },
            { Name = 'Jeweled Collar', Level = 1, Rank = 99 },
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
            { Name = 'Gaia Mantle', Level = 1, Rank = 99 },
        },
        Waist = { -- 20
            { Name = 'Wind Belt', Level = 1, Rank = 100 },
        },
        Legs = { -- 7
            { Name = 'Beak Trousers +1', Level = 1, Rank = 100 },
            { Name = 'Beak Trousers', Level = 1, Rank = 99 },
        },
        Feet = { -- 21
            { Name = 'Blood Greaves', Level = 1, Rank = 100, Priority = 70 },
        },
    },
    WindRes = {
        Main = { -- 20
            { Name = 'Aquilo\'s Staff', Level = 1, Rank = 100 },
            { Name = 'Ice Staff', Level = 1, Rank = 99 },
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
        Head = { -- 12
            { Name = 'Black Ribbon', Level = 1, Rank = 100 },
        },
        Neck = { -- 10
            { Name = 'Jeweled Collar +1', Level = 1, Rank = 100 },
            { Name = 'Jeweled Collar', Level = 1, Rank = 99 },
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
        Hands = { -- 5
            { Name = 'Mage\'s Cuffs', Level = 1, Rank = 100 },
        },
        Ring1 = { -- 10
            { Name = 'Nimble Ring', Level = 1, Rank = 100 },
        },
        Ring2 = { -- 10
            { Name = 'Malgust Ring', Level = 1, Rank = 100 },
        },
        Back = { -- 3
            { Name = 'Wolf Mantle +1', Level = 1, Rank = 100 },
            { Name = 'Wolf Mantle', Level = 1, Rank = 99 },
        },
        Waist = { -- 20
            { Name = 'Ice Belt', Level = 1, Rank = 100 },
        },
        Legs = { -- 3
            { Name = 'Mythril Cuisses +1', Level = 1, Rank = 100 },
            { Name = 'Mythril Cuisses', Level = 1, Rank = 99 },
        },
        Feet = { -- 21
            { Name = 'Blood Greaves', Level = 1, Rank = 100, Priority = 70 },
        },
    },
    WaterRes = {
        Main = { -- 20
            { Name = 'Jupiter\'s Staff', Level = 1, Rank = 100 },
            { Name = 'Thunder Staff', Level = 1, Rank = 99 },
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
        Head = { -- 12
            { Name = 'Black Ribbon', Level = 1, Rank = 100 },
        },
        Neck = { -- 10
            { Name = 'Jeweled Collar +1', Level = 1, Rank = 100 },
            { Name = 'Jeweled Collar', Level = 1, Rank = 99 },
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
            { Name = 'Scp. Mittens', Level = 1, Rank = 99, Priority = 60 },
        },
        Ring1 = { -- 10
            { Name = 'Communion Ring', Level = 1, Rank = 100 },
        },
        Ring2 = { -- 10
            { Name = 'Malflood Ring', Level = 1, Rank = 100 },
        },
        Back = { -- 3
            { Name = 'Wolf Mantle +1', Level = 1, Rank = 100 },
            { Name = 'Wolf Mantle', Level = 1, Rank = 99 },
        },
        Waist = { -- 20
            { Name = 'Lightning Belt', Level = 1, Rank = 100 },
        },
        Legs = { -- 21
            { Name = 'Blood Cuisses', Level = 1, Rank = 100, Priority = 70 },
        },
        Feet = { -- 7
            { Name = 'Scp. Leggings +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Scp. Leggings', Level = 1, Rank = 99, Priority = 60 },
        },
    },
    Evasion = { -- Currently using this as a set for 2H Zergs. See README.md
        Main = {
            { Name = 'Octave Club', Level = 1, Rank = 100 },
        },
        Sub = {
            { Name = 'Wyvern Targe', Level = 1, Rank = 100 },
        },
        Range = {
            { Name = 'displaced', Level = 1, Rank = 100 },
        },
        Ammo = {
            { Name = 'Happy Egg', Level = 1, Rank = 100, Priority = 60 },
        },
        Head = {
            { Name = 'Homam Zucchetto', Level = 1, Rank = 99, Priority = 70 },
        },
        Neck = {
            { Name = 'Shield Pendant', Level = 1, Rank = 99, Priority = 20 },
        },
        Ear1 = {
            { Name = 'Wyvern Earring', Level = 1, Rank = 100 },
        },
        Ear2 = {
            { Name = 'Cassie Earring', Level = 1, Rank = 100, Priority = 20 },
        },
        Body = {
            { Name = 'Gloom Breastplate', Level = 1, Rank = 100 },
        },
        Hands = {
            { Name = 'Dusk Gloves +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Dusk Gloves', Level = 1, Rank = 99, Priority = 60 },
        },
        Ring1 = {
            { Name = 'Bomb Queen Ring', Level = 1, Rank = 99, Priority = 60 },
        },
        Ring2 = {
            { Name = 'Sattva Ring', Level = 1, Rank = 99, Priority = 60 },
        },
        Back = {
            { Name = 'Gigant Mantle', Level = 1, Rank = 99, Priority = 60 },
        },
        Waist = {
            { Name = 'Sonic Belt +1', Level = 1, Rank = 100 },
            { Name = 'Sonic Belt', Level = 1, Rank = 99 },
        },
        Legs = {
            { Name = 'Homam Cosciales', Level = 1, Rank = 99, Priority = 70 },
        },
        Feet = {
            { Name = 'Homam Gambieras', Level = 1, Rank = 99, Priority = 70 },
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
            { Name = 'Loquac. Earring', Level = 1, Rank = 99, Priority = 50 },
        },
        Legs = {
            { Name = 'Homam Cosciales', Level = 1, Rank = 99, Priority = 70 },
        },
    },
    SIRD = { -- Override sets (Resistance / Evasion) take precedence if in use.
        Head = {
            { Name = 'Aegishjalmr', Level = 1, Rank = 100, Priority = 100 },
        },
        Neck = { -- 5
            { Name = 'Willpower Torque', Level = 1, Rank = 99 },
        },
        Ear1 = { -- 9
            { Name = 'Knightly Earring', Level = 1, Rank = 100 },
        },
        Ear2 = { -- 8
            { Name = 'Magnetic Earring', Level = 1, Rank = 99, Priority = 1 },
        },
        Body = {
            { Name = 'Dst. Harness +1', Level = 1, Rank = 100 },
            { Name = 'Dst. Harness', Level = 1, Rank = 99 },
        },
        Back = {
            { Name = 'Shadow Mantle', Level = 1, Rank = 99 },
        },
        Legs = {
            { Name = 'Homam Cosciales', Level = 1, Rank = 99, Priority = 70 },
        },
        Feet = { -- 5
            { Name = 'Mountain Gaiters', Level = 1, Rank = 99 },
        },
    },
    Haste = {
        Head = {
            { Name = 'Ace\'s Helm', Level = 1, Rank = 100, Priority = -100 },
        },
        Neck = {
            { Name = 'Willpower Torque', Level = 1, Rank = 99 },
        },
        Ear1 = {
            { Name = 'Loquac. Earring', Level = 1, Rank = 99, Priority = 50 },
        },
        Ear2 = {
            { Name = 'Magnetic Earring', Level = 1, Rank = 99, Priority = 50 },
        },
        Body = {
            { Name = 'Dst. Harness +1', Level = 1, Rank = 100 },
            { Name = 'Dst. Harness', Level = 1, Rank = 99 },
        },
        Hands = {
            { Name = 'Dusk Gloves +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Dusk Gloves', Level = 1, Rank = 99, Priority = 60 },
        },
        Ring1 = {
            { Name = 'Blitz Ring', Level = 1, Rank = 99 },
        },
        Ring2 = {
            { Name = 'Sattva Ring', Level = 1, Rank = 99, Priority = 60 },
        },
        Back = {
            { Name = 'Shadow Mantle', Level = 1, Rank = 99 },
        },
        Waist = {
            { Name = 'Sonic Belt +1', Level = 1, Rank = 100 },
            { Name = 'Sonic Belt', Level = 1, Rank = 99 },
        },
        Legs = {
            { Name = 'Homam Cosciales', Level = 1, Rank = 99, Priority = 70 },
        },
        Feet = {
            { Name = 'Homam Gambieras', Level = 1, Rank = 99, Priority = 70 },
        },
    },
    Haste_Stun = {
        Main = {
            { Name = 'Jupiter\'s Staff', Level = 1, Rank = 100 },
            { Name = 'Thunder Staff', Level = 1, Rank = 99 },
        },
        Sub = {
            { Name = 'displaced', Level = 1, Rank = 100 },
        },
        Range = {
            { Name = 'displaced', Level = 1, Rank = 100 },
        },
        Ammo = {
            { Name = 'Phtm. Tathlum', Level = 1, Rank = 100, Priority = 50 },
        },
        Neck = {
            { Name = 'Dark Torque', Level = 1, Rank = 100 },
        },
        Ear2 = {
            { Name = 'Dark Earring', Level = 1, Rank = 100 },
        },
        Body = {
            { Name = 'Demon\'s Harness', Level = 1, Rank = 100, Priority = 10 },
        },
        Ring2 = {
            { Name = 'Omniscient Ring', Level = 1, Rank = 100 },
        },
        Back = {
            { Name = 'Merciful Cape', Level = 1, Rank = 100, Priority = 50 },
        },
    },
    Haste_Hate = {
        Main = {
            { Name = 'Octave Club', Level = 1, Rank = 100 },
        },
        Sub = {
            { Name = 'Kaiser Shield', Level = 1, Rank = 100 },
            { Name = 'Koenig Shield', Level = 1, Rank = 99 },
        },
        Neck = {
            { Name = 'Harmonia\'s Torque', Level = 1, Rank = 100 },
        },
        Ear1 = {
            { Name = 'Hades Earring +1', Level = 1, Rank = 100, Priority = 50 },
            { Name = 'Hades Earring', Level = 1, Rank = 99, Priority = 50 },
        },
        Ear2 = {
            { Name = 'Cassie Earring', Level = 1, Rank = 100, Priority = 20 },
        },
        Body = {
            { Name = 'Hydra Haubert', Level = 1, Rank = 100, Priority = -100 },
        },
        Back = {
            { Name = 'Resentment Cape', Level = 1, Rank = 100 },
        },
    },
    Hate = {
        Main = {
            { Name = 'Octave Club', Level = 1, Rank = 100 },
        },
        Sub = {
            { Name = 'Kaiser Shield', Level = 1, Rank = 100 },
            { Name = 'Koenig Shield', Level = 1, Rank = 99 },
        },
        Head = {
            { Name = 'Aegishjalmr', Level = 1, Rank = 100, Priority = 60 },
        },
        Neck = {
            { Name = 'Harmonia\'s Torque', Level = 1, Rank = 100 },
        },
        Ear1 = {
            { Name = 'Hades Earring +1', Level = 1, Rank = 100, Priority = 50 },
            { Name = 'Hades Earring', Level = 1, Rank = 99, Priority = 50 },
        },
        Ear2 = {
            { Name = 'Cassie Earring', Level = 1, Rank = 100, Priority = 20 },
        },
        Body = {
            { Name = 'Hydra Haubert', Level = 1, Rank = 100, Priority = -100 },
        },
        Hands = {
            { Name = 'Hydra Moufles', Level = 1, Rank = 100, Priority = -100 },
        },
        Ring1 = {
            { Name = 'Mermaid Ring', Level = 1, Rank = 100 },
        },
        Ring2 = {
            { Name = 'Sattva Ring', Level = 1, Rank = 99, Priority = 60 },
        },
        Back = {
            { Name = 'Gigant Mantle', Level = 1, Rank = 99, Priority = 60 },
        },
        Waist = {
            { Name = 'Warwolf Belt', Level = 1, Rank = 100 },
        },
        Legs = {
            { Name = 'Hydra Brayettes', Level = 1, Rank = 100, Priority = -100 },
        },
        Feet = {
            { Name = 'Hydra Sollerets', Level = 1, Rank = 100, Priority = -100 },
        },
    },
    TP_LowAcc = {
        Head = {
            { Name = 'Ace\'s Helm', Level = 1, Rank = 100 },
        },
        Neck = {
            { Name = 'Justice Torque', Level = 1, Rank = 100 },
        },
        Ear1 = {
            { Name = 'Brutal Earring', Level = 1, Rank = 99 },
        },
        Ear2 = {
            { Name = 'Assault Earring', Level = 1, Rank = 99 },
        },
        Body = {
            { Name = 'Armada Hauberk', Level = 1, Rank = 99 },
        },
        Hands = {
            { Name = 'Dusk Gloves +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Dusk Gloves', Level = 1, Rank = 99, Priority = 60 },
        },
        Ring1 = {
            { Name = 'Triumph Ring', Level = 1, Rank = 100 },
        },
        Ring2 = {
            { Name = 'Blitz Ring', Level = 1, Rank = 99 },
        },
        Back = {
            { Name = 'Forager\'s Mantle', Level = 1, Rank = 99 },
        },
        Waist = {
            { Name = 'Sonic Belt +1', Level = 1, Rank = 100 },
            { Name = 'Sonic Belt', Level = 1, Rank = 99 },
        },
        Legs = {
            { Name = 'Homam Cosciales', Level = 1, Rank = 99, Priority = 70 },
        },
        Feet = {
            { Name = 'Dusk Ledelsens +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Dusk Ledelsens', Level = 1, Rank = 99, Priority = 60 },
        },
    },
    TP_Aftermath = {
        Head = {
            { Name = 'Horus\'s Helm', Level = 1, Rank = 100 },
        },
        Hands = {
            { Name = 'Armada Mufflers', Level = 1, Rank = 99 },
        },
        Ring2 = {
            { Name = 'Triumph Ring', Level = 1, Rank = 100 },
        },
        Legs = {
            { Name = 'Armada Breeches', Level = 1, Rank = 99, Priority = -10 },
        },
        Feet = {
            { Name = 'Armada Sollerets', Level = 1, Rank = 99, Priority = -20 },
        },
    },
    TP_Mjollnir_Haste = {
        Ring2 = {
            { Name = 'Triumph Ring', Level = 1, Rank = 100 },
        },
    },
    TP_Aftermath_Mjollnir_Haste = {
        Head = {
            { Name = 'Maat\'s Cap', Level = 1, Rank = 100 },
        },
        Legs = {
            { Name = 'Onyx Cuisses', Level = 1, Rank = 100 },
        },
    },
    TP_HighAcc = {
        Head = {
            { Name = 'Optical Hat', Level = 1, Rank = 99 },
        },
        Neck = {
            { Name = 'Peacock Amulet', Level = 1, Rank = 100 },
        },
        Hands = {
            { Name = 'Homam Manopolas', Level = 1, Rank = 99, Priority = 70 },
        },
        Ring1 = {
            { Name = 'Toreador\'s Ring', Level = 1, Rank = 99, Priority = 60 },
        },
        Ring2 = {
            { Name = 'Toreador\'s Ring', Level = 1, Rank = 99, Priority = 60 },
        },
        Back = {
            { Name = 'Settler\'s Cape', Level = 1, Rank = 99 },
        },
        Waist = {
            { Name = 'Life Belt', Level = 1, Rank = 99 },
        },
        Legs = {
            { Name = 'Armada Breeches', Level = 1, Rank = 99, Priority = -10 },
        },
        Feet = {
            { Name = 'Homam Gambieras', Level = 1, Rank = 99, Priority = 70 },
        },
    },
    TP_DRG = {
        Ear2 = {
            { Name = 'Wyvern Earring', Level = 1, Rank = 100 },
        },
        Ring2 = {
            { Name = 'Triumph Ring', Level = 1, Rank = 100 },
        },
    },
    TP_DRG_Aftermath = {},
    TP_DRG_Mjollnir_Haste = {},
    TP_DRG_Aftermath_Mjollnir_Haste = {},
    TP_THF = {
        Ear2 = {
            { Name = 'Pilferer\'s Earring', Level = 1, Rank = 100 },
        },
    },
    Weapon_Loadout_1 = {
        Main = {
            { Name = 'Tredecim Scythe', Level = 1, Rank = 100 },
        },
        Sub = {
            { Name = 'displaced', Level = 1, Rank = 100 },
        },
        Range = {
            { Name = 'displaced', Level = 1, Rank = 100 },
        },
        Ammo = {
            { Name = 'Bomb Core', Level = 1, Rank = 100 },
        },
    },
    Weapon_Loadout_2 = {
        Main = {
            { Name = 'Subduer', Level = 1, Rank = 100 },
        },
        Sub = {
            { Name = 'displaced', Level = 1, Rank = 100 },
        },
        Range = {
            { Name = 'displaced', Level = 1, Rank = 100 },
        },
        Ammo = {
            { Name = 'Bomb Core', Level = 1, Rank = 100 },
        },
    },
    Weapon_Loadout_3 = {},
    WS = {},
    WS_Priority = {
        Head = {
            { Name = 'Hecatomb Cap +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Hecatomb Cap', Level = 1, Rank = 99, Priority = 60 },
        },
        Neck = {
            { Name = 'Snow Gorget', Level = 1, Rank = 100 },
        },
        Ear1 = {
            { Name = 'Brutal Earring', Level = 1, Rank = 99 },
        },
        Ear2 = {
            { Name = 'Triumph Earring', Level = 1, Rank = 100 },
        },
        Body = {
            { Name = 'Armada Hauberk', Level = 1, Rank = 99 },
        },
        Hands = {
            { Name = 'Alkyoneus\'s Brc.', Level = 1, Rank = 99, Priority = 60 },
        },
        Ring1 = {
            { Name = 'Triumph Ring', Level = 1, Rank = 100 },
        },
        Ring2 = {
            { Name = 'Triumph Ring', Level = 1, Rank = 100 },
        },
        Back = {
            { Name = 'Forager\'s Mantle', Level = 1, Rank = 99 },
        },
        Waist = {
            { Name = 'Warwolf Belt', Level = 1, Rank = 100 },
        },
        Legs = {
            { Name = 'Onyx Cuisses', Level = 1, Rank = 100 },
        },
        Feet = {
            { Name = 'Chaos Sollerets +1', Level = 74, Rank = 100, Priority = 70 },
            { Name = 'Chs. Sollerets +1', Level = 74, Rank = 99, Priority = 70 },
            { Name = 'Chaos Sollerets', Level = 52, Rank = 98, Priority = 70 },
        },
    },
    WS_HighAcc = {
        Back = {
            { Name = 'Abyss Cape', Level = 1, Rank = 100 },
        },
    },
    WS_THF = {
        Ear2 = {
            { Name = 'Pilferer\'s Earring', Level = 1, Rank = 100 },
        },
    },
    WS_Guillotine = {
        Neck = {
            { Name = 'Justice Torque', Level = 1, Rank = 100 },
        },
    },
    WS_CrossReaper = {},
    WS_Catastrophe = {
        Back = {
            { Name = 'Forager\'s Mantle', Level = 1, Rank = 99 },
        },
    },
    WS_SpinningSlash = {
        Neck = {
            { Name = 'Breeze Gorget', Level = 1, Rank = 100 },
        },
        Back = {
            { Name = 'Forager\'s Mantle', Level = 1, Rank = 99 },
        },
        Feet = {
            { Name = 'Hecatomb Leggings +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Hct. Leggings +1', Level = 1, Rank = 99, Priority = 60 },
            { Name = 'Hecatomb Leggings', Level = 1, Rank = 98, Priority = 60 },
        },
    },
    WS_Scourge = {
        Neck = {
            { Name = 'Breeze Gorget', Level = 1, Rank = 100 },
        },
        Back = {
            { Name = 'Forager\'s Mantle', Level = 1, Rank = 99 },
        },
    },
    WeaponBash = {
        Main = {
            { Name = 'Tredecim Scythe', Level = 1, Rank = 100 },
        },
        Hands = {
            { Name = 'Chaos Gauntlets +1', Level = 74, Rank = 100, Priority = 70 },
            { Name = 'Chs. Gauntlets +1', Level = 74, Rank = 99, Priority = 70 },
            { Name = 'Chaos Gauntlets', Level = 54, Rank = 98, Priority = 70 },
        },
    },
    ArcaneCircle = {
        Feet = {
            { Name = 'Chaos Sollerets +1', Level = 74, Rank = 100, Priority = 70 },
            { Name = 'Chs. Sollerets +1', Level = 74, Rank = 99, Priority = 70 },
            { Name = 'Chaos Sollerets', Level = 52, Rank = 98, Priority = 70 },
        },
    },
    SoulEater = {
        Head = {
            { Name = 'Chaos Burgeonet +1', Level = 74, Rank = 100, Priority = 70 },
            { Name = 'Chs. Burgeonet +1', Level = 74, Rank = 99, Priority = 70 },
            { Name = 'Chaos Burgeonet', Level = 60, Rank = 98, Priority = 70 },
        },
        Ear2 = {
            { Name = 'Cassie Earring', Level = 1, Rank = 100, Priority = 20 },
        },
    },
    Jump = {
        Head = {
            { Name = 'Maat\'s Cap', Level = 1, Rank = 100 },
        },
        Neck = {
            { Name = 'Justice Torque', Level = 1, Rank = 100 },
        },
        Ear1 = {
            { Name = 'Brutal Earring', Level = 1, Rank = 99 },
        },
        Ear2 = {
            { Name = 'Robust Earring', Level = 1, Rank = 100 },
        },
        Body = {
            { Name = 'Armada Hauberk', Level = 1, Rank = 99 },
        },
        Hands = {
            { Name = 'Hecatomb Mittens +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Hct. Mittens +1', Level = 1, Rank = 99, Priority = 60 },
            { Name = 'Hecatomb Mittens', Level = 1, Rank = 98, Priority = 60 },
        },
        Ring1 = {
            { Name = 'Rajas Ring', Level = 1, Rank = 100 },
        },
        Ring2 = {
            { Name = 'Robust Ring', Level = 1, Rank = 100 },
        },
        Back = {
            { Name = 'Wyvern Mantle', Level = 1, Rank = 100 },
        },
        Waist = {
            { Name = 'Warwolf Belt', Level = 1, Rank = 100 },
        },
        Legs = {
            { Name = 'Onyx Cuisses', Level = 1, Rank = 100 },
        },
        Feet = {
            { Name = 'Hecatomb Leggings +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Hct. Leggings +1', Level = 1, Rank = 99, Priority = 60 },
            { Name = 'Hecatomb Leggings', Level = 1, Rank = 98, Priority = 60 },
        },
    },
    HighJump = {
        Ear2 = {
            { Name = 'Merman\'s Earring', Level = 1, Rank = 99 },
        },
        Ring2 = {
            { Name = 'Toreador\'s Ring', Level = 1, Rank = 99, Priority = 60 },
        },
    },
    Nuke = {},
    Enfeebling = {},
    Drain = {
        Main = {
            { Name = 'Pluto\'s Staff', Level = 1, Rank = 100 },
            { Name = 'Dark Staff', Level = 1, Rank = 99 },
        },
        Sub = {
            { Name = 'displaced', Level = 1, Rank = 100 },
        },
        Range = {
            { Name = 'displaced', Level = 1, Rank = 100 },
        },
        Ammo = {
            { Name = 'Phtm. Tathlum', Level = 1, Rank = 100, Priority = 50 },
        },
        Head = {
            { Name = 'Chaos Burgeonet +1', Level = 74, Rank = 100, Priority = 70 },
            { Name = 'Chs. Burgeonet +1', Level = 74, Rank = 99, Priority = 70 },
            { Name = 'Chaos Burgeonet', Level = 60, Rank = 98, Priority = 70 },
        },
        Neck = {
            { Name = 'Dark Torque', Level = 1, Rank = 100 },
        },
        Ear1 = {
            { Name = 'Dark Earring', Level = 1, Rank = 100 },
        },
        Ear2 = {
            { Name = 'Omn. Earring', Level = 1, Rank = 100 },
        },
        Body = {
            { Name = 'Demon\'s Harness', Level = 1, Rank = 100, Priority = 10 },
        },
        Hands = {
            { Name = 'Blood Fng. Gnt.', Level = 1, Rank = 100, Priority = 70 },
        },
        Ring1 = {
            { Name = 'Omniscient Ring', Level = 1, Rank = 100 },
        },
        Ring2 = {
            { Name = 'Overlord\'s Ring', Level = 1, Rank = 100 },
        },
        Back = {
            { Name = 'Merciful Cape', Level = 1, Rank = 100, Priority = 50 },
        },
        Waist = {
            { Name = 'Sonic Belt +1', Level = 1, Rank = 100 },
            { Name = 'Sonic Belt', Level = 1, Rank = 99 },
        },
        Legs = {
            { Name = 'Abyss Flanchard +1', Level = 75, Rank = 100, Priority = 70 },
            { Name = 'Abs. Flanchard +1', Level = 75, Rank = 99, Priority = 70 },
            { Name = 'Abyss Flanchard', Level = 73, Rank = 98, Priority = 70 },
        },
        Feet = {
            { Name = 'Mountain Gaiters', Level = 1, Rank = 99 },
        },
    },
    Absorb = {
        Ring2 = {
            { Name = 'Snow Ring', Level = 1, Rank = 100 },
        },
    },
    Preshot = {}, -- This set is pointless until ToAU+ when Snapshot on equipment is available
    Ranged = {
        Ammo = {
            { Name = 'Dart', Level = 1, Rank = 100 },
        },
    },
    LockSet1 = {},
    LockSet2 = {},
    LockSet3 = {},
    VileElixir = {
        Range = {
            { Name = 'Rosenbogen', Level = 1, Rank = 100, Priority = 60 },
        },
        Ammo = {
            { Name = 'displaced', Level = 1, Rank = 100 },
        },
        Head = {
            { Name = 'Homam Zucchetto', Level = 1, Rank = 99, Priority = 70 },
        },
        Neck = {
            { Name = 'Pch. Collar', Level = 1, Rank = 99, Priority = 70 },
        },
        Ear1 = {
            { Name = 'Loquac. Earring', Level = 1, Rank = 99, Priority = 50 },
        },
        Ear2 = {
            { Name = 'Magnetic Earring', Level = 1, Rank = 99, Priority = 50 },
        },
        Body = {
            { Name = 'Blood Scale Mail', Level = 1, Rank = 100, Priority = 70 },
        },
        Hands = {
            { Name = 'Blood Fng. Gnt.', Level = 1, Rank = 100, Priority = 70 },
        },
        Ring1 = {
            { Name = 'Bomb Queen Ring', Level = 1, Rank = 99, Priority = 60 },
        },
        Ring2 = {
            { Name = 'Sattva Ring', Level = 1, Rank = 99, Priority = 60 },
        },
        Back = {
            { Name = 'Gigant Mantle', Level = 1, Rank = 99, Priority = 60 },
        },
        Waist = {
            { Name = 'Powerful Rope', Level = 1, Rank = 99, Priority = 70 },
        },
        Legs = {
            { Name = 'Blood Cuisses', Level = 1, Rank = 100, Priority = 70 },
        },
        Feet = {
            { Name = 'Homam Gambieras', Level = 1, Rank = 99, Priority = 70 },
        },
    },
}

profile.SetMacroBook = function()
    -- AshitaCore:GetChatManager():QueueCommand(1, '/macro book 1')
    -- AshitaCore:GetChatManager():QueueCommand(1, '/macro set 1')
end

--[[
--------------------------------
Everything below can be ignored.
--------------------------------
]]

gcmelee = gFunc.LoadFile('common\\gcmelee.lua')

sets.karin_obi = karin_obi
sets.dorin_obi = dorin_obi
sets.suirin_obi = suirin_obi
sets.furin_obi = furin_obi
sets.hyorin_obi = hyorin_obi
sets.rairin_obi = rairin_obi
sets.korin_obi = korin_obi
sets.anrin_obi = anrin_obi
sets.parade_gorget = parade_gorget
sets.fenrirs_stone = fenrirs_stone
sets.diabolos_ring = diabolos_ring
sets.master_casters_bracelets = master_casters_bracelets
sets.idle_staff = idle_staff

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

-- Without /NIN you can't dual wield, so skip 1h weapons in Sub (Sub is normally 'displaced' for DRK)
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


local NukeObiOwnedTable = {
    ['Fire'] = 'karin_obi',
    ['Earth'] = 'dorin_obi',
    ['Water'] = 'suirin_obi',
    ['Wind'] = 'furin_obi',
    ['Ice'] = 'hyorin_obi',
    ['Thunder'] = 'rairin_obi',
    ['Light'] = 'korin_obi',
    ['Dark'] = 'anrin_obi'
}

profile.HandleAbility = function()
    RefreshTierSets()
    gcmelee.DoAbility()

    local action = gData.GetAction()

    if (gcdisplay.GetToggle('Hate')) then
        gFunc.EquipSet(sets.Hate)
    end

    if (action.Name == 'Weapon Bash') then
        gFunc.EquipSet(sets.WeaponBash)
    elseif (action.Name == 'Arcane Circle') then
        gFunc.EquipSet(sets.ArcaneCircle)
    elseif (action.Name == 'Jump') then
        gFunc.EquipSet(sets.Jump)
    elseif (action.Name == 'High Jump') then
        gFunc.EquipSet(sets.Jump)
        gFunc.EquipSet(sets.HighJump)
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
    local myLevel = AshitaCore:GetMemoryManager():GetPlayer():GetMainJobLevel()
    local ws = BuildLevelSet(sets.WS_Priority, myLevel, false)

    -- Fill the level-based slots into WS before gcmelee equips it
    for slot in pairs(sets.WS_Priority) do
        profile.Sets.WS[slot] = ws[slot]
    end

    gcmelee.DoWS()

    local player = gData.GetPlayer()
    if (player.SubJob == 'THF') then
        gFunc.EquipSet(sets.WS_THF)
    end

    gcmelee.DoFenrirsEarring()

    local action = gData.GetAction()
    if (action.Name == 'Guillotine') then
        gFunc.EquipSet(sets.WS_Guillotine)
    elseif (action.Name == 'Cross Reaper') then
        gFunc.EquipSet(sets.WS_CrossReaper)
    elseif (action.Name == 'Catastrophe') then
        gFunc.EquipSet(sets.WS_Catastrophe)
    elseif (action.Name == 'Spinning Slash') then
        gFunc.EquipSet(sets.WS_SpinningSlash)
    elseif (action.Name == 'Scourge') then
        gFunc.EquipSet(sets.WS_Scourge)
    end

    local souleater = gData.GetBuffCount('Souleater')
    if (souleater > 0) then
        gFunc.EquipSet(sets.SoulEater)
    end
end

profile.OnLoad = function()
    RefreshTierSets(true)
    gcinclude.SetAlias(T{'hate'})
    gcdisplay.CreateToggle('Hate', false)
    gcmelee.Load(310)
    profile.SetMacroBook()
end

profile.OnUnload = function()
    gcmelee.Unload()
    gcinclude.ClearAlias(T{'hate'})
end

profile.HandleCommand = function(args)
    if (args[1] == 'hate') then
        gcdisplay.AdvanceToggle('Hate')
        gcinclude.Message('Hate', gcdisplay.GetToggle('Hate'))
    else
        gcmelee.DoCommands(args)
    end

    if (args[1] == 'horizonmode') then
        profile.HandleDefault()
    end
end

profile.HandleDefault = function()
    RefreshTierSets()
    -- Equip level-appropriate idle gear first; everything after this
    -- (DoDefault, DT/MDT/resist sets, etc.) layers on top of it.
    local myLevel = AshitaCore:GetMemoryManager():GetPlayer():GetMainJobLevel()
    local levelIdle
    if (gcdisplay.IdleSet == 'Alternate') then
        levelIdle = GetLevelIdleALT(myLevel)
    else
        levelIdle = GetLevelIdle(myLevel)
    end
    gFunc.EquipSet(levelIdle)

    -- At/above weapon_override_below_level Idle_Priority leaves Main/Sub alone, so keep the
    -- original idle staff (Terra's Staff). Weapon loadouts / TP sets applied below still win.
    if (myLevel >= weapon_override_below_level) then
        gFunc.EquipSet('idle_staff')
    end

    gcmelee.DoDefault(max_hp_in_idle_with_regen_gear_equipped)

    local paradeOn = false
    local player = gData.GetPlayer()
    if (player.Status == 'Engaged') then
        if (player.SubJob == 'DRG') then
            gFunc.EquipSet(sets.TP_DRG)

            local aftermath = gData.GetBuffCount('Aftermath') > 0
            local mjollnirHaste = gData.GetBuffCount(580) > 0 -- Horizon Mjollnir Haste Buff

            if aftermath then
                gFunc.EquipSet(sets.TP_DRG_Aftermath)
            end
            if mjollnirHaste then
                gFunc.EquipSet(sets.TP_DRG_Mjollnir_Haste)
            end
            if aftermath and mjollnirHaste then
                gFunc.EquipSet(sets.TP_DRG_Aftermath_Mjollnir_Haste)
            end
        elseif (player.SubJob == 'THF') then
            gFunc.EquipSet(sets.TP_THF)
        end

        local souleater = gData.GetBuffCount('Souleater')
        if (souleater > 0 and use_souleater_set_for_tp) then
            gFunc.EquipSet(sets.SoulEater)
        end
    elseif (player.HPP >= 85) then
        gFunc.EquipSet('parade_gorget')
        paradeOn = (sets.parade_gorget.Neck ~= nil)
    end

    gcmelee.DoDefaultOverride()

    local environment = gData.GetEnvironment()
    if (gcdisplay.IdleSet == 'Evasion' and (environment.Time >= 6 and environment.Time < 18)) then
        gFunc.EquipSet('fenrirs_stone')
    end

    -- Equip Resting immediately (in addition to the delayed equip inside
    -- gcinclude.DoDefaultOverride) so it doesn't wait ~16 seconds to land.
    if (player.Status == 'Resting') then
        gFunc.EquipSet('Resting')
    end

    -- Re-apply last so nothing above can replace them:
    --  * Neck/Ear2 in normal idle (Neck is left alone while Parade Gorget is on)
    --  * level-based Main/Sub while below weapon_override_below_level
    local final = {}
    if (player.Status == 'Idle' and (gcdisplay.IdleSet == 'Normal' or gcdisplay.IdleSet == 'Alternate')) then
        if (levelIdle.Neck and not paradeOn) then final.Neck = levelIdle.Neck end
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
    gcmelee.DoPrecast(fastCastValue)
end

profile.HandleMidcast = function()
    RefreshTierSets()
    gcmelee.DoMidcast(sets)

    -- DoMidcast re-applies Weapon_Loadout_N; keep the level-based weapon below the threshold.
    -- Drain / Haste_Stun staves equipped further down still take priority.
    local myLevel = AshitaCore:GetMemoryManager():GetPlayer():GetMainJobLevel()
    gFunc.EquipSet(GetLevelWeaponSet(myLevel))

    local action = gData.GetAction()
    if (action.Skill == 'Elemental Magic') then
        gFunc.EquipSet(sets.Nuke)
    elseif (action.Skill == 'Enfeebling Magic') then
        gFunc.EquipSet(sets.Enfeebling)
        if (conquest:GetOutsideControl()) then
            gFunc.EquipSet('master_casters_bracelets')
        end
    elseif (action.Skill == 'Dark Magic') then
        gFunc.EquipSet(sets.Drain)
        if (string.contains(action.Name, 'Absorb')) then
            gFunc.EquipSet(sets.Absorb)
        end

        local player = gData.GetPlayer()
        local environment = gData.GetEnvironment()
        if (environment.DayElement == 'Dark') then
            if (player.MPP <= 85 and action.Name == 'Drain') then
                gFunc.EquipSet('diabolos_ring')
            elseif (player.MPP <= 72 and action.Name == 'Aspir') then
                gFunc.EquipSet('diabolos_ring')
            end
        end
    end

    if (ObiCheck(action)) then
        local obiOwned = NukeObiOwnedTable[action.Element]
        gFunc.EquipSet(obiOwned)
    end

    if (string.contains(action.Name, 'Stun')) then
        gFunc.EquipSet(sets.Haste)
        gFunc.EquipSet(sets.Haste_Stun)
    end

    if (action.Skill ~= 'Ninjutsu' and gcdisplay.GetToggle('Hate') and action.Name ~= 'Drain') then
        gFunc.EquipSet(sets.Haste)
        gFunc.EquipSet(sets.Haste_Hate)
    end
end

function ObiCheck(action)
    local element = action.Element
    local environment = gData.GetEnvironment()

    return environment.WeatherElement == element or environment.DayElement == element
end

return profile
