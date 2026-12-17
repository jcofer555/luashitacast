-- levelsync-tiers v1 (2026-12-15)
local profile = {}

local fastCastValue = 0.07 -- 0% from gear listed in Precast set
local snapShotValue = 0.00 -- 0% from gear listed in Preshot set

-- The following is provided as a convenient saved setting over using the /sethp command. HP will fluctuate with SJ and usage of the command for this is required.
local max_hp_in_idle_with_regen_gear_equipped = 0 -- Set this to 0 if you do not wish to ever use regen gear.

-- Below this main job level, the level-based Main/Sub from Idle_Priority always wins
-- over the Weapon_Loadout sets (which request X's Knife / Blau Dolch, both level 72). Set this to the
-- level where you can actually equip your loadout weapons. At or above this level the loadouts work
-- normally and Idle_Priority never touches Main/Sub (the Alternate idle staff comes from idle_staff).
local weapon_override_below_level = 72

--[[
TIERED SETS (read this once)
----------------------------
Every gear slot in every set below is a LIST of entries instead of a single item:

    Hands = {
        { Name = 'Rogue's Armlets +1', Level = 1, Rank = 100, Priority = 60 },
        { Name = 'Rogue's Armlets',    Level = 1, Rank = 99, Priority = 60 },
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
local windRingMaxHP = 0
local wind_ring = {
    Ring2 = {
        { Name = 'Wind Ring', Level = 1, Rank = 100 },
    },
}
local evasion_master_casters_mitts = {
    Hands = {
        { Name = 'Mst.Cst. Mitts', Level = 1, Rank = 100 },
    },
}
local resentment_cape_override = { -- An additional override if resentment cape is active
    Head = {
        { Name = 'Homam Zucchetto', Level = 1, Rank = 99, Priority = 70 },
    },
}
local uggalepih_pendant = {
    Neck = {
        { Name = 'Uggalepih Pendant', Level = 1, Rank = 100, Priority = 50 },
    },
}
local idle_staff = { -- Alternate idle staff (original IdleALT Main). Equipped only at/above weapon_override_below_level; Weapon_Loadout_N still overrides it.
    Main = {
        { Name = 'Terra\'s Staff', Level = 1, Rank = 100 },
        { Name = 'Earth Staff', Level = 1, Rank = 99 },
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
    -- NOTE: Levels below are best guesses for the old Idle set; verify/adjust.
    -- Main/Sub are used below weapon_override_below_level (daggers only; Sub stays empty). Range/Ammo are
    -- handled by the None set / ammo cycle, so they are intentionally omitted.
    -- Every entry is ranked (100 = tried first); the +1 (HQ) version of an item sits directly
    -- above its NQ version.
    Idle_Priority = {
        Main = {
            { Name = 'Marauder\'s Knife', Level = 40, Rank = 100 },
            { Name = 'Knife +1', Level = 13, Rank = 99 },
            { Name = 'Knife', Level = 13, Rank = 98 },
            { Name = 'Dagger', Level = 12, Rank = 97 },
            { Name = 'Onion Knife', Level = 1, Rank = 96 },
        },
        Sub = {
            { Name = 'displaced', Level = 1, Rank = 100 },
        },
        Head = {
            { Name = 'Rogue\'s Bonnet +1', Level = 74, Rank = 100, Priority = 60 },
            { Name = 'Rog. Bonnet +1', Level = 74, Rank = 99, Priority = 60 },
            { Name = 'Rogue\'s Bonnet', Level = 54, Rank = 98, Priority = 60 },
            { Name = 'Rog. Bonnet', Level = 54, Rank = 97, Priority = 60 },
            { Name = 'Emperor Hairpin', Level = 24, Rank = 96 },
            { Name = 'Beetle Mask +1', Level = 21, Rank = 95 },
            { Name = 'Beetle Mask', Level = 21, Rank = 94 },
            { Name = 'Bone Mask +1', Level = 16, Rank = 93 },
            { Name = 'Bone Mask', Level = 16, Rank = 92 },
            { Name = 'Ryl.Ftm. Bandana', Level = 10, Rank = 91 },
        },
        Neck = {
            { Name = 'Jeweled Collar +1', Level = 1, Rank = 100 },
            { Name = 'Jeweled Collar', Level = 1, Rank = 99 },
            { Name = 'Spike Necklace', Level = 21, Rank = 97 },
            { Name = 'Justice Badge', Level = 7, Rank = 96 },
        },
        Ear1 = {
            { Name = 'Novia Earring', Level = 1, Rank = 100 },
            { Name = 'Beetle Earring +1', Level = 21, Rank = 99 },
            { Name = 'Beetle Earring', Level = 21, Rank = 98 },
            { Name = 'Bone Earring +1', Level = 16, Rank = 97 },
            { Name = 'Bone Earring', Level = 16, Rank = 96 },
            { Name = 'Hope Earring +1', Level = 10, Rank = 95 },
            { Name = 'Hope Earring', Level = 10, Rank = 94 },
        },
        Ear2 = {
            { Name = 'Triton Earring', Level = 1, Rank = 100 },
            { Name = 'Beetle Earring +1', Level = 21, Rank = 99 },
            { Name = 'Beetle Earring', Level = 21, Rank = 98 },
            { Name = 'Bone Earring +1', Level = 16, Rank = 97 },
            { Name = 'Bone Earring', Level = 16, Rank = 96 },
            { Name = 'Hope Earring +1', Level = 10, Rank = 95 },
            { Name = 'Hope Earring', Level = 10, Rank = 94 },
        },
        Body = {
            { Name = 'Scorpion Harness +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Scp. Harness +1', Level = 1, Rank = 99, Priority = 60 },
            { Name = 'Scorpion Harness', Level = 1, Rank = 98, Priority = 60 },
            { Name = 'Scp. Harness', Level = 1, Rank = 97, Priority = 60 },
            { Name = 'Haubergeon +1', Level = 59, Rank = 96 },
            { Name = 'Haubergeon', Level = 59, Rank = 95 },
            { Name = 'Ryl.Sqr. Chainmail', Level = 40, Rank = 94 },
            { Name = 'Beetle Harness +1', Level = 21, Rank = 93 },
            { Name = 'Beetle Harness', Level = 21, Rank = 92 },
            { Name = 'Bone Harness +1', Level = 16, Rank = 91 },
            { Name = 'Bone Harness', Level = 16, Rank = 90 },
            { Name = 'Lgn. Harness', Level = 10, Rank = 89 },
            { Name = 'Fsh. Tunica', Level = 1, Rank = 88 },
            { Name = 'Hume Tunic', Level = 1, Rank = 87 },
            { Name = 'Hume Vest', Level = 1, Rank = 86 },
            { Name = 'Elvaan Jerkin', Level = 1, Rank = 85 },
            { Name = 'Elvaan Bodice', Level = 1, Rank = 84 },
            { Name = 'Tarutaru Kaftan', Level = 1, Rank = 83 },
            { Name = 'Mithran Separates', Level = 1, Rank = 82 },
            { Name = 'Galkan Surcoat', Level = 1, Rank = 81 },
        },
        Hands = {
            { Name = 'War Gloves +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'War Gloves', Level = 1, Rank = 99, Priority = 60 },
            { Name = 'Ryl.Sqr. Mufflers', Level = 30, Rank = 98 },
            { Name = 'Beetle Mittens +1', Level = 21, Rank = 97 },
            { Name = 'Beetle Mittens', Level = 21, Rank = 96 },
            { Name = 'Bone Mittens +1', Level = 16, Rank = 95 },
            { Name = 'Bone Mittens', Level = 16, Rank = 94 },
            { Name = 'Ryl.Ftm. Gloves', Level = 10, Rank = 93 },
            { Name = 'Fsh. Gloves', Level = 1, Rank = 92 },
            { Name = 'Hume M Gloves', Level = 1, Rank = 91 },
            { Name = 'Hume F Gloves', Level = 1, Rank = 90 },
            { Name = 'Elvaan Gloves', Level = 1, Rank = 89 },
            { Name = 'Elvaan Gauntlets', Level = 1, Rank = 88 },
            { Name = 'Tarutaru Mitts', Level = 1, Rank = 87 },
            { Name = 'Mithran Gauntlets', Level = 1, Rank = 86 },
            { Name = 'Galkan Bracers', Level = 1, Rank = 85 },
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
            { Name = 'Boxer\'s Mantle', Level = 1, Rank = 100 },
            { Name = 'Nomad\'s Mantle', Level = 24, Rank = 99 },
            { Name = 'Traveler\'s Mantle', Level = 12, Rank = 98 },
            { Name = 'Rabbit Mantle +1', Level = 4, Rank = 97 },
            { Name = 'Rabbit Mantle', Level = 4, Rank = 96 },
        },
        Waist = {
            { Name = 'Scouter\'s Rope', Level = 1, Rank = 100, Priority = -20 },
            { Name = 'Warrior\'s Belt +1', Level = 15, Rank = 99 },
            { Name = 'Warrior\'s Belt', Level = 15, Rank = 98 },
            { Name = 'Leather Belt +1', Level = 7, Rank = 97 },
            { Name = 'Leather Belt', Level = 7, Rank = 96 },
        },
        Legs = {
            { Name = 'Raven Hose', Level = 1, Rank = 100 },
            { Name = 'Ryl.Sqr. Breeches', Level = 40, Rank = 99 },
            { Name = 'Republic Subligar', Level = 25, Rank = 98 },
            { Name = 'Beetle Subligar +1', Level = 21, Rank = 97 },
            { Name = 'Beetle Subligar', Level = 21, Rank = 96 },
            { Name = 'Bone Subligar +1', Level = 16, Rank = 95 },
            { Name = 'Bone Subligar', Level = 16, Rank = 94 },
            { Name = 'Brass Subligar +1', Level = 11, Rank = 93 },
            { Name = 'Brass Subligar', Level = 11, Rank = 92 },
            { Name = 'Leather Trousers +1', Level = 7, Rank = 91 },
            { Name = 'Leather Trousers', Level = 7, Rank = 90 },
            { Name = 'Fisherman\'s Hose', Level = 1, Rank = 89 },
            { Name = 'Hume Slacks', Level = 1, Rank = 88 },
            { Name = 'Hume Pants', Level = 1, Rank = 87 },
            { Name = 'Elvaan M Chausses', Level = 1, Rank = 86 },
            { Name = 'Elvaan F Chausses', Level = 1, Rank = 85 },
            { Name = 'Tarutaru Braccae', Level = 1, Rank = 84 },
            { Name = 'Mithran Loincloth', Level = 1, Rank = 83 },
            { Name = 'Galkan Braguette', Level = 1, Rank = 82 },
        },
        Feet = {
            { Name = 'Dance Shoes +1', Level = 1, Rank = 100 },
            { Name = 'Dance Shoes', Level = 1, Rank = 99 },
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
    -- (Main: Terra's Staff is handled by the idle_staff set at/above weapon_override_below_level.)
    IdleALT_Priority = {
        Neck = {
            { Name = 'Evasion Torque', Level = 1, Rank = 100, Priority = 60 },
        },
        Ring2 = {
            { Name = 'Sattva Ring', Level = 1, Rank = 99, Priority = 60 },
            { Name = 'Jelly Ring', Level = 1, Rank = 97 },
        },
    },
    Resting = {
        Neck = {
            { Name = 'Paisley Scarf', Level = 1, Rank = 100, Priority = 60 },
        },
        Ear1 = {
            { Name = 'Sanative Earring', Level = 1, Rank = 99 },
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
        Feet = {
            { Name = 'Trotter Boots', Level = 1, Rank = 100 },
        },
    },
    Movement_TP = {
        Hands = {
            { Name = 'Homam Manopolas', Level = 1, Rank = 99, Priority = 70 },
        },
    },

    DT = {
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
        Hands = {
            { Name = 'Dst. Mittens +1', Level = 1, Rank = 100 },
            { Name = 'Dst. Mittens', Level = 1, Rank = 99 },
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
            { Name = 'Merman\'s Cap', Level = 1, Rank = 100, Priority = 20 },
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
            { Name = 'Merman\'s Harness', Level = 1, Rank = 100, Priority = 20 },
        },
        Hands = {
            { Name = 'Merman\'s Bangles', Level = 1, Rank = 100 },
        },
        Ring1 = {
            { Name = 'Shadow Ring', Level = 1, Rank = 99 },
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
            { Name = 'Merman\'s Subligar', Level = 1, Rank = 100, Priority = 20 },
        },
        Feet = {
            { Name = 'Merman\'s Leggings', Level = 1, Rank = 100, Priority = 20 },
            { Name = 'Mmn. Leggings', Level = 1, Rank = 99, Priority = 20 },
        },
    },
    FireRes = {},
    IceRes = {},
    LightningRes = {},
    LightningRes_NoBarthunder = {},
    LightningRes_WithBarthunderCarol = {},
    EarthRes = {},
    WindRes = {},
    WaterRes = {},
    Evasion = {
        Head = {
            { Name = 'Optical Hat', Level = 1, Rank = 99 },
        },
        Neck = {
            { Name = 'Evasion Torque', Level = 1, Rank = 100, Priority = 60 },
        },
        Ear1 = {
            { Name = 'Novia Earring', Level = 1, Rank = 100 },
        },
        Ear2 = {
            { Name = 'Musical Earring', Level = 1, Rank = 100 },
        },
        Body = {
            { Name = 'Scorpion Harness +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Scp. Harness +1', Level = 1, Rank = 99, Priority = 60 },
            { Name = 'Scorpion Harness', Level = 1, Rank = 98, Priority = 60 },
            { Name = 'Scp. Harness', Level = 1, Rank = 97, Priority = 60 },
        },
        Hands = {
            { Name = 'War Gloves +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'War Gloves', Level = 1, Rank = 99, Priority = 60 },
        },
        Ring1 = {
            { Name = 'Breeze Ring', Level = 1, Rank = 100 },
        },
        Ring2 = {
            { Name = 'Nimble Ring', Level = 1, Rank = 100 },
        },
        Back = {
            { Name = 'Boxer\'s Mantle', Level = 1, Rank = 100 },
        },
        Waist = {
            { Name = 'Scouter\'s Rope', Level = 1, Rank = 100, Priority = -20 },
        },
        Legs = {
            { Name = 'Raven Hose', Level = 1, Rank = 100 },
        },
        Feet = {
            { Name = 'Dance Shoes +1', Level = 1, Rank = 100 },
            { Name = 'Dance Shoes', Level = 1, Rank = 99 },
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
        Ear2 = {
            { Name = 'Loquac. Earring', Level = 1, Rank = 99, Priority = 50 },
        },
        Legs = {
            { Name = 'Homam Cosciales', Level = 1, Rank = 99, Priority = 70 },
        },
    },
    SIRD = { -- Override sets (Resistance / Evasion) take precedence if in use.
        Head = {
            { Name = 'Optical Hat', Level = 1, Rank = 99 },
        },
        Neck = {
            { Name = 'Evasion Torque', Level = 1, Rank = 100, Priority = 60 },
        },
        Ear1 = {
            { Name = 'Novia Earring', Level = 1, Rank = 100 },
        },
        Ear2 = {
            { Name = 'Triton Earring', Level = 1, Rank = 100 },
        },
        Body = {
            { Name = 'Scorpion Harness +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Scp. Harness +1', Level = 1, Rank = 99, Priority = 60 },
            { Name = 'Scorpion Harness', Level = 1, Rank = 98, Priority = 60 },
            { Name = 'Scp. Harness', Level = 1, Rank = 97, Priority = 60 },
        },
        Hands = {
            { Name = 'War Gloves +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'War Gloves', Level = 1, Rank = 99, Priority = 60 },
        },
        Ring1 = {
            { Name = 'Breeze Ring', Level = 1, Rank = 100 },
        },
        Ring2 = {
            { Name = 'Nimble Ring', Level = 1, Rank = 100 },
        },
        Back = {
            { Name = 'Boxer\'s Mantle', Level = 1, Rank = 100 },
        },
        Waist = {
            { Name = 'Scouter\'s Rope', Level = 1, Rank = 100, Priority = -20 },
        },
        Legs = {
            { Name = 'Raven Hose', Level = 1, Rank = 100 },
        },
        Feet = {
            { Name = 'Dance Shoes +1', Level = 1, Rank = 100 },
            { Name = 'Dance Shoes', Level = 1, Rank = 99 },
        },
    },
    Haste = {
        Head = {
            { Name = 'Homam Zucchetto', Level = 1, Rank = 99, Priority = 70 },
        },
        Ear2 = {
            { Name = 'Loquac. Earring', Level = 1, Rank = 99, Priority = 50 },
        },
        Body = {
            { Name = 'Rapparee Harness', Level = 1, Rank = 100 },
        },
        Hands = {
            { Name = 'Dusk Gloves +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Dusk Gloves', Level = 1, Rank = 99, Priority = 60 },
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

    TP_LowAcc = {
        Head = {
            { Name = 'Homam Zucchetto', Level = 1, Rank = 99, Priority = 70 },
        },
        Neck = {
            { Name = 'Love Torque', Level = 1, Rank = 100 },
        },
        Ear1 = {
            { Name = 'Brutal Earring', Level = 1, Rank = 99 },
        },
        Ear2 = {
            { Name = 'Merman\'s Earring', Level = 1, Rank = 99 },
        },
        Body = {
            { Name = 'Rapparee Harness', Level = 1, Rank = 100, Priority = -100 },
        },
        Hands = {
            { Name = 'Dusk Gloves +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Dusk Gloves', Level = 1, Rank = 99, Priority = 60 },
        },
        Ring1 = {
            { Name = 'Flame Ring', Level = 1, Rank = 99 },
        },
        Ring2 = {
            { Name = 'Triumph Ring', Level = 1, Rank = 100 },
        },
        Back = {
            { Name = 'Forager\'s Mantle', Level = 1, Rank = 99 },
        },
        Waist = {
            { Name = 'Sonic Belt +1', Level = 1, Rank = 100, Priority = 100 },
            { Name = 'Sonic Belt', Level = 1, Rank = 99, Priority = 100 },
        },
        Legs = {
            { Name = 'Homam Cosciales', Level = 1, Rank = 99, Priority = 70 },
        },
        Feet = {
            { Name = 'Dusk Ledelsens +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Dusk Ledelsens', Level = 1, Rank = 99, Priority = 60 },
        },
    },
    TP_Aftermath = {},
    TP_Mjollnir_Haste = {
        Head = {
            { Name = 'Maat\'s Cap', Level = 1, Rank = 100 },
        },
    },
    TP_HighAcc = {
        Body = {
            { Name = 'Homam Corazza', Level = 1, Rank = 99, Priority = 70 },
        },
        Ring1 = {
            { Name = 'Toreador\'s Ring', Level = 1, Rank = 99, Priority = 60 },
        },
        Ring2 = {
            { Name = 'Toreador\'s Ring', Level = 1, Rank = 99, Priority = 60 },
        },
        Waist = {
            { Name = 'Life Belt', Level = 1, Rank = 99 },
        },
        Feet = {
            { Name = 'Homam Gambieras', Level = 1, Rank = 99, Priority = 70 },
        },
    },
    TP_NIN = {
        Ear2 = {
            { Name = 'Stealth Earring', Level = 1, Rank = 99 },
        },
    },

    Weapon_Loadout_1 = {
        Main = {
            { Name = 'X\'s Knife', Level = 1, Rank = 100 },
        },
        Sub = {
            { Name = 'Blau Dolch', Level = 1, Rank = 100 },
        },
    },
    Weapon_Loadout_2 = {
        Main = {
            { Name = 'Blau Dolch', Level = 1, Rank = 100 },
        },
        Sub = {
            { Name = 'Sirocco Kukri', Level = 1, Rank = 100 },
        },
    },
    Weapon_Loadout_3 = {
        Main = {
            { Name = 'Blau Dolch', Level = 1, Rank = 100 },
        },
        Sub = {
            { Name = 'Viking Shield', Level = 1, Rank = 100 },
        },
    },

    -- Note that these sets are for naked SA/TA/SATAs without WS
    SA = {
        Head = {
            { Name = 'Maat\'s Cap', Level = 1, Rank = 100 },
        },
        Neck = {
            { Name = 'Love Torque', Level = 1, Rank = 100 },
        },
        Ear1 = {
            { Name = 'Brutal Earring', Level = 1, Rank = 99 },
        },
        Ear2 = {
            { Name = 'Pixie Earring', Level = 1, Rank = 100 },
        },
        Body = {
            { Name = 'Dragon Harness +1', Level = 1, Rank = 100 },
            { Name = 'Dragon Harness', Level = 1, Rank = 99 },
        },
        Hands = {
            { Name = 'Dusk Gloves +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Dusk Gloves', Level = 1, Rank = 99, Priority = 60 },
        },
        Ring1 = {
            { Name = 'Thunder Ring', Level = 1, Rank = 100 },
        },
        Ring2 = {
            { Name = 'Adroit Ring', Level = 1, Rank = 100 },
        },
        Back = {
            { Name = 'Forager\'s Mantle', Level = 1, Rank = 99 },
        },
        Waist = {
            { Name = 'Warwolf Belt', Level = 1, Rank = 100 },
        },
        Legs = {
            { Name = 'Dusk Trousers +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Dusk Trousers', Level = 1, Rank = 99, Priority = 60 },
        },
        Feet = {
            { Name = 'Dusk Ledelsens +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Dusk Ledelsens', Level = 1, Rank = 99, Priority = 60 },
        },
    },
    TA = {
        Head = {
            { Name = 'Maat\'s Cap', Level = 1, Rank = 100 },
        },
        Neck = {
            { Name = 'Hope Torque', Level = 1, Rank = 100 },
        },
        Ear1 = {
            { Name = 'Drone Earring', Level = 1, Rank = 100 },
        },
        Ear2 = {
            { Name = 'Drone Earring', Level = 1, Rank = 100 },
        },
        Body = {
            { Name = 'Dragon Harness +1', Level = 1, Rank = 100 },
            { Name = 'Dragon Harness', Level = 1, Rank = 99 },
        },
        Hands = {
            { Name = 'Rogue\'s Armlets +1', Level = 74, Rank = 100, Priority = 60 },
            { Name = 'Rog. Armlets +1', Level = 74, Rank = 99, Priority = 60 },
            { Name = 'Rogue\'s Armlets', Level = 52, Rank = 98, Priority = 60 },
            { Name = 'Rog. Armlets', Level = 52, Rank = 97, Priority = 60 },
        },
        Ring1 = {
            { Name = 'Breeze Ring', Level = 1, Rank = 100 },
        },
        Ring2 = {
            { Name = 'Nimble Ring', Level = 1, Rank = 100 },
        },
        Back = {
            { Name = 'Forager\'s Mantle', Level = 1, Rank = 99 },
        },
        Waist = {
            { Name = 'Sonic Belt +1', Level = 1, Rank = 100 },
            { Name = 'Sonic Belt', Level = 1, Rank = 99 },
        },
        Legs = {
            { Name = 'Dusk Trousers +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Dusk Trousers', Level = 1, Rank = 99, Priority = 60 },
        },
        Feet = {
            { Name = 'Dusk Ledelsens +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Dusk Ledelsens', Level = 1, Rank = 99, Priority = 60 },
        },
    },
    SATA = {
        Head = {
            { Name = 'Maat\'s Cap', Level = 1, Rank = 100 },
        },
        Neck = {
            { Name = 'Love Torque', Level = 1, Rank = 100 },
        },
        Ear1 = {
            { Name = 'Pixie Earring', Level = 1, Rank = 100 },
        },
        Ear2 = {
            { Name = 'Drone Earring', Level = 1, Rank = 100 },
        },
        Body = {
            { Name = 'Dragon Harness +1', Level = 1, Rank = 100 },
            { Name = 'Dragon Harness', Level = 1, Rank = 99 },
        },
        Hands = {
            { Name = 'Rogue\'s Armlets +1', Level = 74, Rank = 100, Priority = 60 },
            { Name = 'Rog. Armlets +1', Level = 74, Rank = 99, Priority = 60 },
            { Name = 'Rogue\'s Armlets', Level = 52, Rank = 98, Priority = 60 },
            { Name = 'Rog. Armlets', Level = 52, Rank = 97, Priority = 60 },
        },
        Ring1 = {
            { Name = 'Thunder Ring', Level = 1, Rank = 100 },
        },
        Ring2 = {
            { Name = 'Adroit Ring', Level = 1, Rank = 100 },
        },
        Back = {
            { Name = 'Forager\'s Mantle', Level = 1, Rank = 99 },
        },
        Waist = {
            { Name = 'Warwolf Belt', Level = 1, Rank = 100 },
        },
        Legs = {
            { Name = 'Dusk Trousers +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Dusk Trousers', Level = 1, Rank = 99, Priority = 60 },
        },
        Feet = {
            { Name = 'Drn. Leggings +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Drn. Leggings', Level = 1, Rank = 99, Priority = 60 },
        },
    },

    -- The following demonstrates layering of WS sets that should cover all debatable major WS combinations
    WS = {}, -- filled from WS_Priority in HandleWeaponskill
    WS_Priority = {
        Head = {
            { Name = 'Maat\'s Cap', Level = 1, Rank = 100 },
        },
        Neck = {
            { Name = 'Love Torque', Level = 1, Rank = 100 },
        },
        Ear1 = {
            { Name = 'Brutal Earring', Level = 1, Rank = 99 },
        },
        Ear2 = {
            { Name = 'Merman\'s Earring', Level = 1, Rank = 99 },
        },
        Body = {
            { Name = 'Dragon Harness +1', Level = 1, Rank = 100 },
            { Name = 'Dragon Harness', Level = 1, Rank = 99 },
        },
        Hands = {
            { Name = 'Hecatomb Mittens +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Hct. Mittens +1', Level = 1, Rank = 99, Priority = 60 },
            { Name = 'Hecatomb Mittens', Level = 1, Rank = 98, Priority = 60 },
        },
        Ring1 = {
            { Name = 'Thunder Ring', Level = 1, Rank = 100 },
        },
        Ring2 = {
            { Name = 'Adroit Ring', Level = 1, Rank = 100 },
        },
        Back = {
            { Name = 'Forager\'s Mantle', Level = 1, Rank = 99 },
        },
        Waist = {
            { Name = 'Warwolf Belt', Level = 1, Rank = 100 },
        },
        Legs = {
            { Name = 'Hecatomb Subligar +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Hct. Subligar +1', Level = 1, Rank = 99, Priority = 60 },
            { Name = 'Hecatomb Subligar', Level = 1, Rank = 98, Priority = 60 },
        },
        Feet = {
            { Name = 'Hecatomb Leggings +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Hct. Leggings +1', Level = 1, Rank = 99, Priority = 60 },
            { Name = 'Hecatomb Leggings', Level = 1, Rank = 98, Priority = 60 },
        },
    },
    WS_HighAcc = {
        Body = {
            { Name = 'Hecatomb Harness +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Hct. Harness +1', Level = 1, Rank = 99, Priority = 60 },
            { Name = 'Hecatomb Harness', Level = 1, Rank = 98, Priority = 60 },
        },
        Ring1 = {
            { Name = 'Toreador\'s Ring', Level = 1, Rank = 99, Priority = 60 },
        },
        Ring2 = {
            { Name = 'Toreador\'s Ring', Level = 1, Rank = 99, Priority = 60 },
        },
        Waist = {
            { Name = 'Life Belt', Level = 1, Rank = 99 },
        },
    },

    WS_Evisceration = {},
    WS_DancingEdge = {},
    WS_SharkBite = {
        Feet = {
            { Name = 'Drn. Leggings +1', Level = 1, Rank = 100 },
            { Name = 'Drn. Leggings', Level = 1, Rank = 99 },
        },
    },
    WS_MercyStroke = {
        Head = {
            { Name = 'Hecatomb Cap +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Hecatomb Cap', Level = 1, Rank = 99, Priority = 60 },
        },
        Neck = {
            { Name = 'Soil Gorget', Level = 1, Rank = 100 },
        },
        Ear2 = {
            { Name = 'Triumph Earring', Level = 1, Rank = 100 },
        },
        Body = {
            { Name = 'Hecatomb Harness +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Hct. Harness +1', Level = 1, Rank = 99, Priority = 60 },
            { Name = 'Hecatomb Harness', Level = 1, Rank = 98, Priority = 60 },
        },
        Ring1 = {
            { Name = 'Flame Ring', Level = 1, Rank = 99 },
        },
        Ring2 = {
            { Name = 'Triumph Ring', Level = 1, Rank = 100 },
        },
        Waist = {
            { Name = 'Warwolf Belt', Level = 1, Rank = 100 },
        },
    },
    WS_EnergyDrain = {
        Head = {
            { Name = 'Hecatomb Cap +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Hecatomb Cap', Level = 1, Rank = 99, Priority = 60 },
        },
        Ear2 = {
            { Name = 'Triumph Earring', Level = 1, Rank = 100 },
        },
        Body = {
            { Name = 'Hecatomb Harness +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Hct. Harness +1', Level = 1, Rank = 99, Priority = 60 },
            { Name = 'Hecatomb Harness', Level = 1, Rank = 98, Priority = 60 },
        },
        Ring1 = {
            { Name = 'Flame Ring', Level = 1, Rank = 99 },
        },
        Ring2 = {
            { Name = 'Triumph Ring', Level = 1, Rank = 100 },
        },
        Waist = {
            { Name = 'Warwolf Belt', Level = 1, Rank = 100 },
        },
    },

    -- The following are applied on both SA WS and SATA WS
    WS_SA = {
        Neck = {
            { Name = 'Love Torque', Level = 1, Rank = 100 },
        },
        Feet = {
            { Name = 'Hecatomb Leggings +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Hct. Leggings +1', Level = 1, Rank = 99, Priority = 60 },
            { Name = 'Hecatomb Leggings', Level = 1, Rank = 98, Priority = 60 },
        },
    },
    WS_SA_SharkBite = {
        Ear2 = {
            { Name = 'Pixie Earring', Level = 1, Rank = 100 },
        },
        Feet = {
            { Name = 'Drn. Leggings +1', Level = 1, Rank = 100 },
            { Name = 'Drn. Leggings', Level = 1, Rank = 99 },
        },
    },
    WS_SA_MercyStroke = {
        Ear2 = {
            { Name = 'Pixie Earring', Level = 1, Rank = 100 },
        },
    },
    WS_SA_EnergyDrain = {
        Ear2 = {
            { Name = 'Pixie Earring', Level = 1, Rank = 100 },
        },
        Ring1 = {
            { Name = 'Thunder Ring', Level = 1, Rank = 100 },
        },
        Ring2 = {
            { Name = 'Adroit Ring', Level = 1, Rank = 100 },
        },
    },

    WS_SATA_SharkBite = {
        Hands = {
            { Name = 'Rogue\'s Armlets +1', Level = 74, Rank = 100, Priority = 60 },
            { Name = 'Rog. Armlets +1', Level = 74, Rank = 99, Priority = 60 },
            { Name = 'Rogue\'s Armlets', Level = 52, Rank = 98, Priority = 60 },
            { Name = 'Rog. Armlets', Level = 52, Rank = 97, Priority = 60 },
        },
    },

    -- The following are only applied on TA WS and are NOT applied on SATA WS
    WS_TA = {
        Feet = {
            { Name = 'Drn. Leggings +1', Level = 1, Rank = 100 },
            { Name = 'Drn. Leggings', Level = 1, Rank = 99 },
        },
    },
    WS_TA_SharkBite = {
        Neck = {
            { Name = 'Hope Torque', Level = 1, Rank = 100 },
        },
        Ear2 = {
            { Name = 'Drone Earring', Level = 1, Rank = 100 },
        },
        Hands = {
            { Name = 'Rogue\'s Armlets +1', Level = 74, Rank = 100, Priority = 60 },
            { Name = 'Rog. Armlets +1', Level = 74, Rank = 99, Priority = 60 },
            { Name = 'Rogue\'s Armlets', Level = 52, Rank = 98, Priority = 60 },
            { Name = 'Rog. Armlets', Level = 52, Rank = 97, Priority = 60 },
        },
        Ring1 = {
            { Name = 'Breeze Ring', Level = 1, Rank = 100 },
        },
        Ring2 = {
            { Name = 'Nimble Ring', Level = 1, Rank = 100 },
        },
        Waist = {
            { Name = 'Scouter\'s Rope', Level = 1, Rank = 100, Priority = -20 },
        },
    },
    WS_TA_MercyStroke = {
        Neck = {
            { Name = 'Soil Gorget', Level = 1, Rank = 100 },
        },
        Ear2 = {
            { Name = 'Drone Earring', Level = 1, Rank = 100 },
        },
        Hands = {
            { Name = 'Hecatomb Mittens +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Hct. Mittens +1', Level = 1, Rank = 99, Priority = 60 },
            { Name = 'Hecatomb Mittens', Level = 1, Rank = 98, Priority = 60 },
        },
    },
    WS_TA_EnergyDrain = {
        Ear2 = {
            { Name = 'Drone Earring', Level = 1, Rank = 100 },
        },
        Ring1 = {
            { Name = 'Breeze Ring', Level = 1, Rank = 100 },
        },
        Ring2 = {
            { Name = 'Nimble Ring', Level = 1, Rank = 100 },
        },
    },

    WS_Cyclone = {
        Head = {
            { Name = 'Maat\'s Cap', Level = 1, Rank = 100 },
        },
        Neck = {
            { Name = 'Prudence Torque', Level = 1, Rank = 100 },
        },
        Ear1 = {
            { Name = 'Novio Earring', Level = 1, Rank = 100 },
        },
        Ear2 = {
            { Name = 'Moldavite Earring', Level = 1, Rank = 100 },
        },
        Body = {
            { Name = 'Blue Cotehardie +1', Level = 1, Rank = 100, Priority = 10 },
            { Name = 'Blue Cotehard. +1', Level = 1, Rank = 99, Priority = 10 },
            { Name = 'Blue Cotehardie', Level = 1, Rank = 98, Priority = 10 },
        },
        Hands = {
            { Name = 'Hecatomb Mittens +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Hct. Mittens +1', Level = 1, Rank = 99, Priority = 60 },
            { Name = 'Hecatomb Mittens', Level = 1, Rank = 98, Priority = 60 },
        },
        Ring1 = {
            { Name = 'Snow Ring', Level = 1, Rank = 100 },
        },
        Ring2 = {
            { Name = 'Omniscient Ring', Level = 1, Rank = 100 },
        },
        Back = {
            { Name = 'Assassin\'s Cape', Level = 70, Rank = 100 },
        },
        Waist = {
            { Name = 'Ryl.Kgt. Belt +1', Level = 1, Rank = 100 },
            { Name = 'Ryl.Kgt. Belt', Level = 1, Rank = 99 },
        },
        Legs = {
            { Name = 'Hecatomb Subligar +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Hct. Subligar +1', Level = 1, Rank = 99, Priority = 60 },
            { Name = 'Hecatomb Subligar', Level = 1, Rank = 98, Priority = 60 },
        },
        Feet = {
            { Name = 'Hecatomb Leggings +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Hct. Leggings +1', Level = 1, Rank = 99, Priority = 60 },
            { Name = 'Hecatomb Leggings', Level = 1, Rank = 98, Priority = 60 },
        },
    },

    Flee = {
        Feet = {
            { Name = 'Rogue\'s Poulaines +1', Level = 74, Rank = 100 },
            { Name = 'Rogue\'s Poulaines', Level = 60, Rank = 99 },
        },
    },
    Hide = {
        Body = {
            { Name = 'Rogue\'s Vest +1', Level = 74, Rank = 100, Priority = 60 },
            { Name = 'Rogue\'s Vest', Level = 58, Rank = 99, Priority = 60 },
        },
    },
    Mug = {
        Head = {
            { Name = 'Assassin\'s Bonnet +1', Level = 75, Rank = 100, Priority = 60 },
            { Name = 'Asn. Bonnet +1', Level = 75, Rank = 99, Priority = 60 },
            { Name = 'Assassin\'s Bonnet', Level = 71, Rank = 98, Priority = 60 },
            { Name = 'Asn. Bonnet', Level = 71, Rank = 97, Priority = 60 },
        },
        Hands = {
            { Name = 'Andvaranauts', Level = 1, Rank = 100 },
        },
        Legs = {
            { Name = 'Assassin\'s Culottes +1', Level = 75, Rank = 100, Priority = 60 },
            { Name = 'Asn. Culottes +1', Level = 75, Rank = 99, Priority = 60 },
            { Name = 'Assassin\'s Culottes', Level = 74, Rank = 98, Priority = 60 },
            { Name = 'Asn. Culottes', Level = 74, Rank = 97, Priority = 60 },
        },
    },
    Bully = {},
    TH = {
        Neck = {
            { Name = 'Nanaa\'s Charm', Level = 1, Rank = 100 },
        },
        Hands = {
            { Name = 'Assassin\'s Armlets +1', Level = 75, Rank = 100, Priority = 60 },
            { Name = 'Asn. Armlets +1', Level = 75, Rank = 99, Priority = 60 },
            { Name = 'Assassin\'s Armlets', Level = 75, Rank = 98, Priority = 60 },
            { Name = 'Asn. Armlets', Level = 75, Rank = 97, Priority = 60 },
        },
    },
    Steal_HPDown = {
        Head = {
            { Name = 'Optical Hat', Level = 1, Rank = 99 },
        },
        Neck = {
            { Name = 'Jeweled Collar +1', Level = 1, Rank = 100 },
            { Name = 'Jeweled Collar', Level = 1, Rank = 99 },
        },
        Ear1 = {
            { Name = 'Novia Earring', Level = 1, Rank = 100 },
        },
        Ear2 = {
            { Name = 'Triton Earring', Level = 1, Rank = 100 },
        },
        Body = {
            { Name = 'Rapparee Harness', Level = 1, Rank = 100 },
        },
        Hands = {
            { Name = 'Merman\'s Bangles', Level = 1, Rank = 100 },
        },
        Ring1 = {
            { Name = 'Shadow Ring', Level = 1, Rank = 99 },
        },
        Ring2 = {
            { Name = 'Ether Ring', Level = 1, Rank = 100, Priority = 10 },
        },
        Back = {
            { Name = 'Boxer\'s Mantle', Level = 1, Rank = 100 },
        },
        Waist = {
            { Name = 'Scouter\'s Rope', Level = 1, Rank = 100, Priority = -20 },
        },
        Legs = {
            { Name = 'Raven Hose', Level = 1, Rank = 100 },
        },
        Feet = {
            { Name = 'Dance Shoes +1', Level = 1, Rank = 100 },
            { Name = 'Dance Shoes', Level = 1, Rank = 99 },
        },
    },
    Steal = {
        Head = {
            { Name = 'Rogue\'s Bonnet +1', Level = 74, Rank = 100, Priority = 60 },
            { Name = 'Rog. Bonnet +1', Level = 74, Rank = 99, Priority = 60 },
            { Name = 'Rogue\'s Bonnet', Level = 54, Rank = 98, Priority = 60 },
            { Name = 'Rog. Bonnet', Level = 54, Rank = 97, Priority = 60 },
        },
        Neck = {
            { Name = 'Rabbit Charm', Level = 1, Rank = 100 },
        },
        Ear1 = {
            { Name = 'Cassie Earring', Level = 1, Rank = 100, Priority = 20 },
        },
        Ear2 = {
            { Name = 'Pigeon Earring +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Pigeon Earring', Level = 1, Rank = 99, Priority = 60 },
        },
        Body = {
            { Name = 'Homam Corazza', Level = 1, Rank = 99, Priority = 70 },
        },
        Hands = {
            { Name = 'Thief\'s Kote', Level = 1, Rank = 100 },
        },
        Ring1 = {
            { Name = 'Rogue\'s Ring', Level = 1, Rank = 100 },
        },
        Ring2 = {
            { Name = 'Bomb Queen Ring', Level = 1, Rank = 99, Priority = 60 },
        },
        Back = {
            { Name = 'Gigant Mantle', Level = 1, Rank = 99, Priority = 60 },
        },
        Waist = {
            { Name = 'Powerful Rope', Level = 1, Rank = 99, Priority = 70 },
        },
        Legs = {
            { Name = 'Assassin\'s Culottes +1', Level = 75, Rank = 100, Priority = 60 },
            { Name = 'Asn. Culottes +1', Level = 75, Rank = 99, Priority = 60 },
            { Name = 'Assassin\'s Culottes', Level = 74, Rank = 98, Priority = 60 },
            { Name = 'Asn. Culottes', Level = 74, Rank = 97, Priority = 60 },
        },
        Feet = {
            { Name = 'Rogue\'s Poulaines +1', Level = 74, Rank = 100, Priority = 60 },
            { Name = 'Rogue\'s Poulaines', Level = 60, Rank = 99, Priority = 60 },
        },
    },

    Preshot = {}, -- This set is pointless until ToAU+ when Snapshot on equipment is available
    Ranged = {
        Range = {
            { Name = 'Ziska\'s Crossbow', Level = 1, Rank = 100 },
        },
        Head = {
            { Name = 'Optical Hat', Level = 1, Rank = 99 },
        },
        Neck = {
            { Name = 'Peacock Amulet', Level = 1, Rank = 100 },
        },
        Ear1 = {
            { Name = 'Drone Earring', Level = 1, Rank = 100 },
        },
        Ear2 = {
            { Name = 'Drone Earring', Level = 1, Rank = 100 },
        },
        Body = {
            { Name = 'Dragon Harness +1', Level = 1, Rank = 100 },
            { Name = 'Dragon Harness', Level = 1, Rank = 99 },
        },
        Hands = {
            { Name = 'Dragon Mittens +1', Level = 1, Rank = 100 },
            { Name = 'Dragon Mittens', Level = 1, Rank = 99 },
        },
        Ring1 = {
            { Name = 'Behemoth Ring +1', Level = 1, Rank = 100 },
            { Name = 'Behemoth Ring', Level = 1, Rank = 99 },
        },
        Ring2 = {
            { Name = 'Behemoth Ring +1', Level = 1, Rank = 100 },
            { Name = 'Behemoth Ring', Level = 1, Rank = 99 },
        },
        Back = {
            { Name = 'Jaeger Mantle', Level = 1, Rank = 100 },
        },
        Waist = {
            { Name = 'Scouter\'s Rope', Level = 1, Rank = 100, Priority = -20 },
        },
        Legs = {
            { Name = 'Dusk Trousers +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Dusk Trousers', Level = 1, Rank = 99, Priority = 60 },
        },
        Feet = {
            { Name = 'Homam Gambieras', Level = 1, Rank = 99, Priority = 70 },
        },
    },
    Ranged_INT = {
        Head = {
            { Name = 'Maat\'s Cap', Level = 1, Rank = 100 },
        },
        Neck = {
            { Name = 'Prudence Torque', Level = 1, Rank = 100 },
        },
        Ear1 = {
            { Name = 'Omn. Earring', Level = 1, Rank = 100 },
        },
        Ear2 = {
            { Name = 'Omn. Earring', Level = 1, Rank = 100 },
        },
        Body = {
            { Name = 'Blue Cotehardie +1', Level = 1, Rank = 100, Priority = 10 },
            { Name = 'Blue Cotehard. +1', Level = 1, Rank = 99, Priority = 10 },
            { Name = 'Blue Cotehardie', Level = 1, Rank = 98, Priority = 10 },
        },
        Hands = {
            { Name = 'Engineer\'s Gloves', Level = 1, Rank = 100 },
        },
        Ring1 = {
            { Name = 'Snow Ring', Level = 1, Rank = 100 },
        },
        Ring2 = {
            { Name = 'Omniscient Ring', Level = 1, Rank = 100 },
        },
        Back = {
            { Name = 'Fed. Army Mantle', Level = 1, Rank = 100, Priority = 50 },
        },
        Waist = {
            { Name = 'Ryl.Kgt. Belt +1', Level = 1, Rank = 100 },
            { Name = 'Ryl.Kgt. Belt', Level = 1, Rank = 99 },
        },
        Feet = {
            { Name = 'Mountain Gaiters', Level = 1, Rank = 99 },
        },
    },

    None = { -- Default range / ammo equipment while idle
        Range = {
            { Name = 'displaced', Level = 1, Rank = 100 },
        },
        Ammo = {
            { Name = 'Bomb Core', Level = 1, Rank = 100 },
        },
    },
    None_RA = { -- Used for ranged attacks when None set is being used instead of the bolt sets defined below
        Range = {
            { Name = 'displaced', Level = 1, Rank = 100 },
        },
        Ammo = {
            { Name = 'Dart', Level = 1, Rank = 100 },
        },
    },

    Acid = {
        Range = {
            { Name = 'Ziska\'s Crossbow', Level = 1, Rank = 100 },
        },
        Ammo = {
            { Name = 'Acid Bolt', Level = 1, Rank = 100 },
        },
    },
    Sleep = {
        Range = {
            { Name = 'Ziska\'s Crossbow', Level = 1, Rank = 100 },
        },
        Ammo = {
            { Name = 'Sleep Bolt', Level = 1, Rank = 100 },
        },
    },
    Bloody = {
        Range = {
            { Name = 'Ziska\'s Crossbow', Level = 1, Rank = 100 },
        },
        Ammo = {
            { Name = 'Bloody Bolt', Level = 1, Rank = 100 },
        },
    },
    Blind = {
        Range = {
            { Name = 'Ziska\'s Crossbow', Level = 1, Rank = 100 },
        },
        Ammo = {
            { Name = 'Blind Bolt', Level = 1, Rank = 100 },
        },
    },
    Venom = {
        Range = {
            { Name = 'Ziska\'s Crossbow', Level = 1, Rank = 100 },
        },
        Ammo = {
            { Name = 'Venom Bolt', Level = 1, Rank = 100 },
        },
    },

    LockSet1 = { -- Slug Shot THF 2H Zerg
        Head = {
            { Name = 'Hecatomb Cap +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Hecatomb Cap', Level = 1, Rank = 99, Priority = 60 },
        },
        Ear1 = {
            { Name = 'Triumph Earring', Level = 1, Rank = 100 },
        },
        Ear2 = {
            { Name = 'Drone Earring', Level = 1, Rank = 100 },
        },
        Body = {
            { Name = 'Hecatomb Harness +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Hct. Harness +1', Level = 1, Rank = 99, Priority = 60 },
            { Name = 'Hecatomb Harness', Level = 1, Rank = 98, Priority = 60 },
        },
        Hands = {
            { Name = 'Hecatomb Mittens +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Hct. Mittens +1', Level = 1, Rank = 99, Priority = 60 },
            { Name = 'Hecatomb Mittens', Level = 1, Rank = 98, Priority = 60 },
        },
        Ring1 = {
            { Name = 'Triumph Ring', Level = 1, Rank = 100 },
        },
        Ring2 = {
            { Name = 'Nimble Ring', Level = 1, Rank = 100 },
        },
        Back = {
            { Name = 'Amemet Mantle +1', Level = 1, Rank = 100 },
            { Name = 'Amemet Mantle', Level = 1, Rank = 99 },
        },
        Waist = {
            { Name = 'Warwolf Belt', Level = 1, Rank = 100 },
        },
        Legs = {
            { Name = 'Republic Subligar', Level = 1, Rank = 100 },
        },
        Feet = {
            { Name = 'Hecatomb Leggings +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Hct. Leggings +1', Level = 1, Rank = 99, Priority = 60 },
            { Name = 'Hecatomb Leggings', Level = 1, Rank = 98, Priority = 60 },
        },
    },
    LockSet2 = {},
    LockSet3 = {},

    VileElixir = {
        Head = {
            { Name = 'Homam Zucchetto', Level = 1, Rank = 99, Priority = 70 },
        },
        Neck = {
            { Name = 'Shield Pendant', Level = 1, Rank = 99, Priority = 20 },
        },
        Ear1 = {
            { Name = 'Cassie Earring', Level = 1, Rank = 100, Priority = 20 },
        },
        Ear2 = {
            { Name = 'Pigeon Earring +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Pigeon Earring', Level = 1, Rank = 99, Priority = 60 },
        },
        Body = {
            { Name = 'Homam Corazza', Level = 1, Rank = 99, Priority = 70 },
        },
        Hands = {
            { Name = 'Feronia\'s Bangles', Level = 1, Rank = 100, Priority = 60 },
        },
        Ring1 = {
            { Name = 'Bomb Queen Ring', Level = 1, Rank = 99, Priority = 60 },
        },
        Ring2 = {
            { Name = 'Bloodbead Ring', Level = 1, Rank = 99, Priority = 40 },
        },
        Back = {
            { Name = 'Gigant Mantle', Level = 1, Rank = 99, Priority = 60 },
        },
        Waist = {
            { Name = 'Powerful Rope', Level = 1, Rank = 99, Priority = 70 },
        },
        Legs = {
            { Name = 'Dusk Trousers +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Dusk Trousers', Level = 1, Rank = 99, Priority = 60 },
        },
        Feet = {
            { Name = 'Homam Gambieras', Level = 1, Rank = 99, Priority = 70 },
        },
    },

    WeaponBash = {
        Main = {
            { Name = 'Terra\'s Staff', Level = 1, Rank = 100 },
            { Name = 'Earth Staff', Level = 1, Rank = 99 },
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

sets.evasion_master_casters_mitts = evasion_master_casters_mitts
sets.wind_ring = wind_ring
sets.resentment_cape_override = resentment_cape_override
sets.uggalepih_pendant = uggalepih_pendant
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

-- Without /NIN you can't dual wield, so skip 1h weapons in Sub (Sub is normally 'displaced' for THF)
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

local ammo = T{'aacid','asleep','abloody','ablind','avenom','anone'}

local AmmoTable1 = {
    [1] = 'None',
    [2] = 'Acid',
    [3] = 'Sleep',
    [4] = 'Bloody',
    [5] = 'Blind',
    [6] = 'Venom',
}
local AmmoTable2 = {
    ['none'] = 1,
    ['acid'] = 2,
    ['sleep'] = 3,
    ['bloody'] = 4,
    ['blind'] = 5,
    ['venom'] = 6,
}

local saOverride = 0
local taOverride = 0
local taggedMobs = {}

actionpacket = gFunc.LoadFile('common\\actionpacket.lua')

profile.HandleAbility = function()
    RefreshTierSets()
    gcmelee.DoAbility()

    local action = gData.GetAction()
    if (action.Name == 'Flee') then
        gFunc.EquipSet(sets.Flee)
    elseif (action.Name == 'Hide') then
        gFunc.EquipSet(sets.Hide)
    elseif (action.Name == 'Steal') then
        gFunc.ForceEquipSet(sets.Steal_HPDown)
        gFunc.EquipSet(sets.Steal)
    elseif (action.Name == 'Mug') then
        gFunc.EquipSet(sets.Mug)
    elseif (action.Name == 'Bully') then
        gFunc.EquipSet(sets.Bully)
    elseif (action.Name == 'Sneak Attack') then
        saOverride = os.clock() + 2
    elseif (action.Name == 'Trick Attack') then
        taOverride = os.clock() + 2
    end

    if (profile.NeedTH()) then
        gFunc.EquipSet(sets.TH)
    end

    gcmelee.DoWeaponBash()
end

profile.HandleItem = function()
    RefreshTierSets()
    gcinclude.DoItem()
end

profile.getRangedSet = function()
    local rangedSet = gFunc.Combine(sets.Preshot, sets.Ranged)

    if (gcdisplay.GetCycle('Ammo') == 'Bloody') then
        rangedSet = gFunc.Combine(rangedSet, sets.Ranged_INT)
    elseif (gcdisplay.GetCycle('Ammo') == 'None') then
        return sets.None_RA
    end

    return gFunc.Combine(rangedSet, sets[gcdisplay.GetCycle('Ammo')])
end

profile.HandlePreshot = function()
    RefreshTierSets()
    gcmelee.DoPreshot(sets.Preshot, profile.getRangedSet(), snapShotValue)
end

profile.HandleMidshot = function()
    RefreshTierSets()
    gcmelee.DoMidshot(sets, profile.getRangedSet())
    if (profile.NeedTH()) then
        gFunc.EquipSet(sets.TH)
    end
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

    local action = gData.GetAction()
    if (action.Name == 'Evisceration') then
        gFunc.EquipSet(sets.WS_Evisceration)
    elseif (action.Name == 'Shark Bite') then
        gFunc.EquipSet(sets.WS_SharkBite)
    elseif (action.Name == 'Dancing Edge') then
        gFunc.EquipSet(sets.WS_DancingEdge)
    elseif (action.Name == 'Mercy Stroke') then
        gFunc.EquipSet(sets.WS_MercyStroke)
    elseif (action.Name == 'Energy Drain') then
        gFunc.EquipSet(sets.WS_EnergyDrain)
    end

    local sa = gData.GetBuffCount('Sneak Attack')
    local ta = gData.GetBuffCount('Trick Attack')

    if (sa == 1) or (os.clock() < saOverride) then
        gFunc.EquipSet(sets.WS_SA)
        if (action.Name == 'Shark Bite') then
            gFunc.EquipSet(sets.WS_SA_SharkBite)
        elseif (action.Name == 'Mercy Stroke') then
            gFunc.EquipSet(sets.WS_SA_MercyStroke)
        elseif (action.Name == 'Energy Drain') then
            gFunc.EquipSet(sets.WS_SA_EnergyDrain)
        end
    end

    if (sa == 1 and ta == 1) or (os.clock() < saOverride and os.clock() < taOverride) then
        if (action.Name == 'Shark Bite') then
            gFunc.EquipSet(sets.WS_SATA_SharkBite)
        end
    elseif (ta == 1) or (os.clock() < taOverride) then
        gFunc.EquipSet(sets.WS_TA)
        if (action.Name == 'Shark Bite') then
            gFunc.EquipSet(sets.WS_TA_SharkBite)
        elseif (action.Name == 'Mercy Stroke') then
            gFunc.EquipSet(sets.WS_TA_MercyStroke)
        elseif (action.Name == 'Energy Drain') then
            gFunc.EquipSet(sets.WS_TA_EnergyDrain)
        end
    end

    if (action.Name == 'Cyclone') then
        gFunc.EquipSet(sets.WS_Cyclone)
        local player = gData.GetPlayer()
        if (player.MPP < 51 and player.MaxMP > 0) then
            gFunc.EquipSet('uggalepih_pendant')
        end
    end

    if (profile.NeedTH()) then
        gFunc.EquipSet(sets.TH)
    end
end

profile.OnLoad = function()
    RefreshTierSets(true)
    gcinclude.SetAlias(ammo)
    gcdisplay.CreateCycle('Ammo', AmmoTable1)
    gcinclude.SetAlias(T{'ammo'})
    gcinclude.SetAlias(T{'th'})
    gcdisplay.CreateCycle('TH', {[1] = 'Auto', [2] = 'On', [3] = 'Off'})
    gcmelee.Load(310)
    profile.SetMacroBook()
    profile.WatchTreasureHunter()
end

profile.OnUnload = function()
    gcmelee.Unload()
    gcinclude.ClearAlias(ammo)
    gcinclude.ClearAlias(T{'ammo'})
    gcinclude.ClearAlias(T{'th'})
    ashita.events.unregister('packet_in', 'watch_treasure_hunter');
end

profile.HandleCommand = function(args)
    RefreshTierSets()
    if (args[1] == 'th') then
        gcdisplay.AdvanceCycle('TH')
        gcinclude.Message('TH', gcdisplay.GetCycle('TH'))
    elseif (args[1] == 'ammo') then
        gcdisplay.AdvanceCycle('Ammo')
        gcinclude.Message('Ammo', gcdisplay.GetCycle('Ammo'))
    elseif (ammo:contains(args[1])) then
        gcdisplay.SetCycleIndex('Ammo', AmmoTable2[args[1]:sub(2)])
        gcinclude.Message('Ammo', gcdisplay.GetCycle('Ammo'))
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
    -- original Alternate idle staff (Terra's Staff). Weapon loadouts / TP sets applied below still win.
    if (gcdisplay.IdleSet == 'Alternate' and myLevel >= weapon_override_below_level) then
        gFunc.EquipSet('idle_staff')
    end

    gcmelee.DoDefault(max_hp_in_idle_with_regen_gear_equipped)

    local player = gData.GetPlayer()
    if (player.SubJob == 'NIN' and player.Status == 'Engaged') then
        local sub = gData.GetEquipment().Sub
        if (sub ~= nil) then
            if (sub.Resource.Slots == 3) then -- if this is a 1h weapon
                gFunc.EquipSet('TP_NIN')
            end
        end
    end

    gFunc.EquipSet(sets[gcdisplay.GetCycle('Ammo')])

    gcmelee.DoDefaultOverride()

    if (gcdisplay.IdleSet == 'Evasion') then
        if (conquest:GetOutsideControl()) then
            gFunc.EquipSet('evasion_master_casters_mitts')
        end

        local environment = gData.GetEnvironment()
        if (environment.DayElement == 'Wind' and player.HP <= windRingMaxHP) then
            gFunc.EquipSet(sets.wind_ring)
        end
    end

    if (gcdisplay.IdleSet == 'MDT' and conquest:GetOutsideControl()) then
        gFunc.EquipSet('resentment_cape_override')
    end

    -- Equip Resting immediately (in addition to the delayed equip inside
    -- gcinclude.DoDefaultOverride) so it doesn't wait ~16 seconds to land.
    if (player.Status == 'Resting') then
        gFunc.EquipSet('Resting')
    end

    -- Re-apply so nothing above can replace them:
    --  * Neck/Ear2 in normal idle
    --  * level-based Main/Sub while below weapon_override_below_level
    -- (The Sneak Attack / Trick Attack sets below are applied after this on purpose, so they still win.)
    local final = {}
    if (player.Status == 'Idle' and (gcdisplay.IdleSet == 'Normal' or gcdisplay.IdleSet == 'Alternate')) then
        if (levelIdle.Neck) then final.Neck = levelIdle.Neck end
        if (levelIdle.Ear2) then final.Ear2 = levelIdle.Ear2 end
    end
    for slot, item in pairs(GetLevelWeaponSet(myLevel)) do
        final[slot] = item
    end
    gFunc.EquipSet(final)

    local sa = gData.GetBuffCount('Sneak Attack')
    local ta = gData.GetBuffCount('Trick Attack')

    if (sa == 1 and ta == 1) or (os.clock() < saOverride and os.clock() < taOverride) then
        gFunc.EquipSet(sets.SATA)
    elseif (sa == 1) or (os.clock() < saOverride) then
        gFunc.EquipSet(sets.SA)
    elseif (ta == 1) or (os.clock() < taOverride) then
        gFunc.EquipSet(sets.TA)
    end

    gFunc.EquipSet(gcinclude.BuildLockableSet(gData.GetEquipment()))

    if (player.Status == 'Engaged' and profile.NeedTH()) then
        gFunc.EquipSet(sets.TH)
    end
end

profile.HandlePrecast = function()
    RefreshTierSets()
    gcmelee.DoPrecast(fastCastValue)
end

profile.HandleMidcast = function()
    RefreshTierSets()
    gcmelee.DoMidcast(sets)

    -- DoMidcast re-applies Weapon_Loadout_N; keep the level-based weapon below the threshold
    local myLevel = AshitaCore:GetMemoryManager():GetPlayer():GetMainJobLevel()
    gFunc.EquipSet(GetLevelWeaponSet(myLevel))

    local action = gData.GetAction()
    if (action.Skill ~= 'Ninjutsu' and profile.NeedTH()) then
        gFunc.EquipSet(sets.TH)
    end
end

profile.NeedTH = function()
    if (gcdisplay.GetCycle('TH') == 'Auto') then
        local targetId
        local actionTarget = gData.GetActionTarget()

        if (actionTarget ~= nil) then
            targetId = actionTarget.Id
        else
            local targetIndex = gData.GetTargetIndex()
            if (targetIndex == 0) then
                return false
            end

            targetId = AshitaCore:GetMemoryManager():GetEntity():GetServerId(targetIndex)
        end

        if bit.band(targetId, 0xFF000000) ~= 0 then  -- isMob
            return taggedMobs[targetId] == nil
        end

        return false
    end

    return gcdisplay.GetCycle('TH') == 'On'
end

profile.WatchTreasureHunter = function()
    ashita.events.register('packet_in', 'watch_treasure_hunter', function(e)
        local playerEntity = GetPlayerEntity();
        if (not playerEntity) then
            return
        end

        if (e.id == 0x28) then
            local type = {
                [1] = true, -- Attack
                [2] = true, -- Ranged Attack
                [3] = true, -- WS
                [4] = true, -- Spell
                [6] = true -- JA
            };
            local packet = actionpacket:parse(e);
            if (packet.UserId == playerEntity.ServerId) then
                if (type[packet.Type]) then
                    local reaction = {
                        [0] = true, -- Spell Hit / ???
                        [8] = true, -- Attack Hit/Miss
                        [9] = true, -- Legacy
                        [16] = true, -- Range Attack Hit / JA
                        [17] = true, -- Range Attack Miss
                    }
                    for _, target in ipairs(packet.Targets) do
                        for i = 1, #target.Actions do
                            local action = target.Actions[1]
                            if bit.band(target.Id, 0xFF000000) ~= 0 then -- isMob, also triggers on NPC
                                if (packet.Type == 6 and packet.Id == 69) then
                                    -- Skip Fight when /BST. Screw /SMN.
                                elseif (packet.Type == 3 or reaction[action.Reaction]) and target.Id then
                                    taggedMobs[target.Id] = true;
                                end
                            end
                        end
                    end
                end
            end
        elseif (e.id == 0x29) then
            local deathMes = T { 6, 20, 97, 113, 406, 605, 646 };
            -- Mob died, clear from table
            local message = struct.unpack('i2', e.data, 0x18 + 1);
            if (deathMes:contains(message)) then
                local target = struct.unpack('i4', e.data, 0x08 + 1);
                taggedMobs[target] = nil;
            end
        elseif (e.id == 0x0A or e.id == 0x0B) then
            -- Changed zone, clear all TH
            taggedMobs = {};
        end
    end)
end

return profile
