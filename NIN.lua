local profile = {}

local fastCastValue = 0.02 -- 0% from gear listed in Precast set
local snapShotValue = 0.00 -- 0% from gear listed in Preshot set

-- The following is provided as a convenient saved setting over using the /sethp command. HP will fluctuate with SJ and usage of the command for this is required.
local max_hp_in_idle_with_regen_gear_equipped = 0 -- Set this to 0 if you do not wish to ever use regen gear.

-- Disabled on horizon_safe_mode
local shinobiRingForced = false -- Default /sring value
local shinobiRingMaxHP = 983

-- Below this main job level, the level-based Main/Sub from Idle_Priority always wins
-- over the Weapon_Loadout sets (which request Senjuinrikio / Unji). Set this to the
-- level where you can actually equip your loadout weapons. At or above this level
-- the loadouts work normally.
local weapon_override_below_level = 72

--[[
TIERED SETS (read this once)
----------------------------
Every gear slot in every set below is a LIST of entries instead of a single item:

    Head = {
        { Name = 'Ninja Hatsuburi +1', Level = 74, Rank = 100 },
        { Name = 'Ninja Hatsuburi',    Level = 56, Rank = 99 },
    },

  * The highest Rank that you OWN wins (HQ above NQ, artifact/relic families ranked per slot).
  * Level is only an eligibility threshold. In addition, the item's real equip level from the game
    is checked, so an item above your (level-synced) main job level is skipped automatically.
  * Priority = <n> on an entry is passed straight through to LuAshitacast.
  * Names that don't exist on the server are skipped automatically, so extra guesses are harmless.
  * At load every list-style slot is pulled out of its set and the set is rebuilt from your bags
    (at most every 5 seconds, and whenever your level changes) by RefreshTierSets.
  * Idle_Priority / IdleALT_Priority work the same way but are built by BuildLevelSet for idle.
  * 'displaced' entries are placeholders that remove the piece in that slot.
]]


-- Comment out the equipment within these sets if you do not have them or do not wish to use them

local fire_staff = {
    Main = {
        { Name = 'Vulcan\'s Staff', Level = 51, Rank = 100 },
        { Name = 'Fire Staff', Level = 51, Rank = 99 },
    },
}
local earth_staff = {
    Main = {
        { Name = 'Terra\'s Staff', Level = 51, Rank = 100 },
        { Name = 'Earth Staff', Level = 51, Rank = 99 },
    },
}
local water_staff = {
    Main = {
        { Name = 'Neptune\'s Staff', Level = 51, Rank = 100 },
        { Name = 'Water Staff', Level = 51, Rank = 99 },
    },
}
local wind_staff = {
    Main = {
        { Name = 'Auster\'s Staff', Level = 51, Rank = 100 },
        { Name = 'Wind Staff', Level = 51, Rank = 99 },
    },
}
local ice_staff = {
    Main = {
        { Name = 'Aquilo\'s Staff', Level = 51, Rank = 100 },
        { Name = 'Ice Staff', Level = 51, Rank = 99 },
    },
}
local thunder_staff = {
    Main = {
        { Name = 'Jupiter\'s Staff', Level = 51, Rank = 100 },
        { Name = 'Thunder Staff', Level = 51, Rank = 99 },
    },
}
local light_staff = {
    Main = {
        { Name = 'Apollo\'s Staff', Level = 51, Rank = 100 },
        { Name = 'Light Staff', Level = 51, Rank = 99 },
    },
}
local dark_staff = {
    Main = {
        { Name = 'Pluto\'s Staff', Level = 51, Rank = 100 },
        { Name = 'Dark Staff', Level = 51, Rank = 99 },
    },
}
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
    },
}
local shinobi_ring = {
    Ring2 = {
        { Name = 'Shinobi Ring', Level = 1, Rank = 100 },
    },
}
local uggalepih_pendant = {
    Neck = {
        { Name = 'Uggalepih Pendant', Level = 1, Rank = 100, Priority = 50 },
    },
}
local warlocks_mantle = { -- Don't add 2% to fastCastValue for this as it is SJ dependant
    Back = {
        { Name = 'Warlock\'s Mantle', Level = 1, Rank = 100 },
    },
}
local fenrirs_stone = { -- Used for Evasion at night
    Range = {
        { Name = 'displaced', Level = 1, Rank = 100 },
    },
    Ammo = {
        { Name = 'Fenrir\'s Stone', Level = 1, Rank = 100 },
    },
}
local koga_tekko = { -- night 18-6 only (relic, no +1)
    Hands = {
        { Name = 'Koga Tekko', Level = 1, Rank = 100 },
    },
}
local koga_tekko_plus_one = { -- dusk to dawn 17-7 (relic +1)
    Hands = {
        { Name = 'Koga Tekko +1', Level = 75, Rank = 100 },
        { Name = 'Kog. Tekko +1', Level = 75, Rank = 99 },
    },
}
local koga_hakama = {
    Legs = {
        { Name = 'Koga Hakama', Level = 1, Rank = 100, Priority = 60 },
    },
}
local koga_hakama_plus_one = {
    Legs = {
        { Name = 'Koga Hakama +1', Level = 75, Rank = 100, Priority = 60 },
        { Name = 'Kog. Hakama +1', Level = 75, Rank = 99, Priority = 60 },
    },
}
local koga_kyahan = {
    Feet = {
        { Name = 'Koga Kyahan', Level = 1, Rank = 100 },
    },
}
local koga_kyahan_plus_one = {
    Feet = {
        { Name = 'Koga Kyahan +1', Level = 75, Rank = 100 },
        { Name = 'Kog. Kyahan +1', Level = 75, Rank = 99 },
    },
}
local ninja_kyahan = {
    Feet = {
        { Name = 'Ninja Kyahan', Level = 1, Rank = 100, Priority = 60 },
    },
}
local ninja_kyahan_plus_one = {
    Feet = {
        { Name = 'Ninja Kyahan +1', Level = 74, Rank = 100, Priority = 60 },
        { Name = 'Nin. Kyahan +1', Level = 74, Rank = 99, Priority = 60 },
    },
}
local blue_cotehardie = {
    Body = {
        { Name = 'Blue Cotehardie', Level = 1, Rank = 100, Priority = 10 },
    },
}
local blue_cotehardie_plus_one = {
    Body = {
        { Name = 'Blue Cotehardie +1', Level = 1, Rank = 100, Priority = 10 },
        { Name = 'Blue Cotehard. +1', Level = 1, Rank = 99, Priority = 10 },
    },
}
local diabolos_ring = {
    Ring1 = {
        { Name = 'Diabolos\'s Ring', Level = 1, Rank = 100 },
    },
}

local windRingMaxHP = 0
local wind_ring = {
    Ring2 = {
        { Name = 'Wind Ring', Level = 1, Rank = 100 },
    },
}
local bat_earrings = { -- Disabled on horizon_safe_mode
    Ear1 = {
        { Name = 'Bat Earring', Level = 1, Rank = 100 },
    },
    Ear2 = {
        { Name = 'Bat Earring', Level = 1, Rank = 100 },
    },
}

local sets = {
    -- Intentionally empty: normal idle gear is built from Idle_Priority
    -- (and IdleALT_Priority for the Alternate idle set) by BuildLevelSet
    -- (see HandleDefault) based on your current level.
    Idle = {},
    IdleALT = {},
    -- Level-aware idle gear. For each slot, the first entry (top to bottom)
    -- whose Level is <= your current (level-synced) main job level AND that
    -- you own is equipped.
    --   * Level is only an eligibility threshold ("don't use below this level").
    --     It never affects which entry is preferred.
    --   * List order decides the winner: entries higher in the list are tried first.
    --   * Optional Rank = <number> on an entry reorders the ranked entries
    --     among themselves (higher Rank first). Ranked entries keep the list
    --     positions that ranked entries occupy; unranked entries never move.
    --   * Priority = <number> is NOT used for choosing entries. It is only
    --     passed through to LuAshitacast as the slot priority.
    -- If no entry qualifies for a slot, that slot is left untouched. Add a
    -- Level = 1 entry at the bottom of a slot's list to always have a fallback.
    -- Main/Sub are used below weapon_override_below_level. Add low-level
    -- katanas/daggers under Main/Sub so you have weapons while synced down.
    -- Every entry is ranked (100 = tried first); the +1 (HQ) version of an item sits directly
    -- above its NQ version, and BCNM twins sit directly below the non-BCNM item.
    Idle_Priority = {
        Main = {
            { Name = 'Hibari', Level = 24, Rank = 100 },
            { Name = 'Mokuto +1', Level = 16, Rank = 99 },
            { Name = 'Mokuto', Level = 16, Rank = 98 },
            { Name = 'Kyofu', Level = 13, Rank = 97 },
            { Name = 'Beestinger', Level = 7, Rank = 96 },
        },
        Sub = {
            { Name = 'Hibari', Level = 24, Rank = 100 },
            { Name = 'Mokuto +1', Level = 16, Rank = 99 },
            { Name = 'Mokuto', Level = 16, Rank = 98 },
            { Name = 'Kyofu', Level = 13, Rank = 97 },
            { Name = 'Ryl.Arc. Sword', Level = 10, Rank = 96 },
        },
        Head = {
            { Name = 'Emperor Hairpin', Level = 24, Rank = 100 },
            { Name = 'Beetle Mask +1', Level = 21, Rank = 99 },
            { Name = 'Beetle Mask', Level = 21, Rank = 98 },
            { Name = 'Bone Mask +1', Level = 16, Rank = 97 },
            { Name = 'Bone Mask', Level = 16, Rank = 96 },
            { Name = 'Cmp. Eye Circlet', Level = 9, Rank = 95 },
            { Name = 'Ryl.Ftm. Bandana', Level = 10, Rank = 94 },
        },
        Neck = {
            { Name = 'Ryl.Grd. Collar', Level = 55, Rank = 100 },
            { Name = 'Ryl.Sqr. Collar', Level = 30, Rank = 99 },
            { Name = 'Spike Necklace', Level = 21, Rank = 97 },
            { Name = 'Justice Badge', Level = 7, Rank = 96 },
        },
        Ear1 = {
            { Name = 'Beetle Earring +1', Level = 21, Rank = 100 },
            { Name = 'Beetle Earring', Level = 21, Rank = 99 },
            { Name = 'Bone Earring +1', Level = 16, Rank = 98 },
            { Name = 'Bone Earring', Level = 16, Rank = 97 },
            { Name = 'Hope Earring +1', Level = 10, Rank = 96 },
            { Name = 'Hope Earring', Level = 10, Rank = 95 },
        },
        Ear2 = {
            { Name = 'Beetle Earring +1', Level = 21, Rank = 100 },
            { Name = 'Beetle Earring', Level = 21, Rank = 99 },
            { Name = 'Bone Earring +1', Level = 16, Rank = 98 },
            { Name = 'Bone Earring', Level = 16, Rank = 97 },
            { Name = 'Hope Earring +1', Level = 10, Rank = 96 },
            { Name = 'Hope Earring', Level = 10, Rank = 95 },
        },
        Body = {
            { Name = 'Haubergeon +1', Level = 59, Rank = 100 },
            { Name = 'Haubergeon', Level = 59, Rank = 99 },
            { Name = 'Ryl.Sqr. Chainmail', Level = 40, Rank = 98 },
            { Name = 'Soil Gi +1', Level = 29, Rank = 97 },
            { Name = 'Soil Gi', Level = 29, Rank = 96 },
            { Name = 'Beetle Harness +1', Level = 21, Rank = 95 },
            { Name = 'Beetle Harness', Level = 21, Rank = 94 },
            { Name = 'Bone Harness +1', Level = 16, Rank = 93 },
            { Name = 'Bone Harness', Level = 16, Rank = 92 },
            { Name = 'Power Gi', Level = 13, Rank = 91 },
            { Name = 'Lgn. Harness', Level = 10, Rank = 90 },
            { Name = 'Fsh. Tunica', Level = 1, Rank = 89 },
            { Name = 'Hume Tunic', Level = 1, Rank = 88 },
            { Name = 'Hume Vest', Level = 1, Rank = 87 },
            { Name = 'Elvaan Jerkin', Level = 1, Rank = 86 },
            { Name = 'Elvaan Bodice', Level = 1, Rank = 85 },
            { Name = 'Tarutaru Kaftan', Level = 1, Rank = 84 },
            { Name = 'Mithran Separates', Level = 1, Rank = 83 },
            { Name = 'Galkan Surcoat', Level = 1, Rank = 82 },
        },
        Hands = {
            { Name = 'Ryl.Sqr. Mufflers', Level = 30, Rank = 100 },
            { Name = 'Beetle Mittens +1', Level = 21, Rank = 99 },
            { Name = 'Beetle Mittens', Level = 21, Rank = 98 },
            { Name = 'Bone Mittens +1', Level = 16, Rank = 97 },
            { Name = 'Bone Mittens', Level = 16, Rank = 96 },
            { Name = 'Ryl.Ftm. Gloves', Level = 10, Rank = 95 },
            { Name = 'Fsh. Gloves', Level = 1, Rank = 94 },
            { Name = 'Hume M Gloves', Level = 1, Rank = 93 },
            { Name = 'Hume F Gloves', Level = 1, Rank = 92 },
            { Name = 'Elvaan Gloves', Level = 1, Rank = 91 },
            { Name = 'Elvaan Gauntlets', Level = 1, Rank = 90 },
            { Name = 'Tarutaru Mitts', Level = 1, Rank = 89 },
            { Name = 'Mithran Gauntlets', Level = 1, Rank = 88 },
            { Name = 'Galkan Bracers', Level = 1, Rank = 87 },
        },
        Ring1 = {
            { Name = 'Victory Ring +1', Level = 54, Rank = 101 },
            { Name = 'Victory Ring', Level = 54, Rank = 100 },
            { Name = 'Sun Ring', Level = 54, Rank = 99 },
            { Name = 'Verve Ring +1', Level = 36, Rank = 98 },
            { Name = 'Verve Ring', Level = 36, Rank = 97 },
            { Name = 'Sphene Ring', Level = 36, Rank = 96 },
			{ Name = 'Venerer Ring', Level = 34, Rank = 95 },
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
            { Name = 'Nomad\'s Mantle', Level = 24, Rank = 100 },
            { Name = 'Traveler\'s Mantle', Level = 12, Rank = 99 },
            { Name = 'Rabbit Mantle +1', Level = 4, Rank = 98 },
            { Name = 'Rabbit Mantle', Level = 4, Rank = 97 },
        },
        Waist = {
            { Name = 'Warrior\'s Belt +1', Level = 15, Rank = 100 },
            { Name = 'Warrior\'s Belt', Level = 15, Rank = 99 },
            { Name = 'Leather Belt +1', Level = 7, Rank = 98 },
            { Name = 'Leather Belt', Level = 7, Rank = 97 },
        },
        Legs = {
            { Name = 'Ryl.Sqr. Breeches', Level = 40, Rank = 100 },
            { Name = 'Republic Subligar', Level = 25, Rank = 99 },
            { Name = 'Beetle Subligar +1', Level = 21, Rank = 98 },
            { Name = 'Beetle Subligar', Level = 21, Rank = 97 },
            { Name = 'Bone Subligar +1', Level = 16, Rank = 96 },
            { Name = 'Bone Subligar', Level = 16, Rank = 95 },
            { Name = 'Brass Subligar +1', Level = 11, Rank = 94 },
            { Name = 'Brass Subligar', Level = 11, Rank = 93 },
            { Name = 'Leather Trousers +1', Level = 7, Rank = 92 },
            { Name = 'Leather Trousers', Level = 7, Rank = 91 },
            { Name = 'Fisherman\'s Hose', Level = 1, Rank = 90 },
            { Name = 'Hume Slacks', Level = 1, Rank = 89 },
            { Name = 'Hume Pants', Level = 1, Rank = 88 },
            { Name = 'Elvaan M Chausses', Level = 1, Rank = 87 },
            { Name = 'Elvaan F Chausses', Level = 1, Rank = 86 },
            { Name = 'Tarutaru Braccae', Level = 1, Rank = 85 },
            { Name = 'Mithran Loincloth', Level = 1, Rank = 84 },
            { Name = 'Galkan Braguette', Level = 1, Rank = 83 },
        },
        Feet = {
            { Name = 'Leaping Boots', Level = 7, Rank = 100 },
            { Name = 'Bounding Boots', Level = 7, Rank = 99 },
            { Name = 'Fisherman\'s Boots', Level = 1, Rank = 98 },
            { Name = 'Hume M Boots', Level = 1, Rank = 97 },
            { Name = 'Hume F Boots', Level = 1, Rank = 96 },
            { Name = 'Elvaan M Ledelsens', Level = 1, Rank = 95 },
            { Name = 'Elvaan F Ledelsens', Level = 1, Rank = 94 },
            { Name = 'Tarutaru Clomps', Level = 1, Rank = 93 },
            { Name = 'Mithran Gaiters', Level = 1, Rank = 92 },
            { Name = 'Galkan Sandals', Level = 1, Rank = 91 },
        },
    },

    -- Same rules as Idle_Priority, layered on top of it when the Alternate
    -- idle set is selected. Only list slots that differ; any slot with no
    -- qualifying entry here falls back to the normal Idle_Priority piece.
    IdleALT_Priority = {
        Neck = {
            { Name = 'Evasion Torque', Level = 65, Rank = 100, Priority = 60 },
        },
        Ring1 = {
            { Name = 'Nimble Ring', Level = 72, Rank = 100 },
        },
    },
    IdleDT = {},
    IdleALTDT = {},
    Resting = {
        Neck = {
            { Name = 'Pch. Collar', Level = 1, Rank = 100, Priority = 70 },
        },
        Ear1 = {
            { Name = 'Sanative Earring', Level = 1, Rank = 100 },
        },
        Ear2 = {
            { Name = 'Relaxing Earring', Level = 1, Rank = 100 },
        },
        Body = {
            { Name = 'Nomad\'s Tunica', Level = 1, Rank = 100 },
        },
        Hands = {
            { Name = 'Nomad\'s Gloves', Level = 1, Rank = 100 },
        },
        Legs = {
            { Name = 'Nomad\'s Hose', Level = 1, Rank = 100 },
        },
        Feet = {
            { Name = 'Nomad\'s Boots', Level = 1, Rank = 100 },
        },
    },
    Town = {},
    Movement = {},
    Movement_TP = {
        Hands = {
            { Name = 'Ninja Tekko +1', Level = 74, Rank = 100, Priority = 60 },
            { Name = 'Nin. Tekko +1', Level = 74, Rank = 99, Priority = 60 },
            { Name = 'Ninja Tekko', Level = 60, Rank = 98, Priority = 60 },
            { Name = 'Koga Tekko +1', Level = 75, Rank = 97, Priority = 60 },
            { Name = 'Kog. Tekko +1', Level = 75, Rank = 96, Priority = 60 },
            { Name = 'Koga Tekko', Level = 75, Rank = 95, Priority = 60 },
        },
        Feet = {
            { Name = 'Fuma Sune-Ate', Level = 1, Rank = 100, Priority = 60 },
        },
    },
    DT = {
        Main = {
            { Name = 'Terra\'s Staff', Level = 51, Rank = 100 },
            { Name = 'Earth Staff', Level = 51, Rank = 99 },
        },
        Sub = {
            { Name = 'displaced', Level = 1, Rank = 100 },
        },
        Head = {
            { Name = 'Arhat\'s Jinpachi +1', Level = 1, Rank = 100 },
            { Name = 'Arhat\'s Jinpachi', Level = 1, Rank = 99 },
        },
        Body = {
            { Name = 'Arhat\'s Gi +1', Level = 1, Rank = 100 },
            { Name = 'Arhat\'s Gi', Level = 1, Rank = 99 },
        },
        Hands = {
            { Name = 'Dst. Mittens +1', Level = 1, Rank = 100 },
            { Name = 'Dst. Mittens', Level = 1, Rank = 99 },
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
        Legs = {
            { Name = 'Dst. Subligar +1', Level = 1, Rank = 100 },
            { Name = 'Dst. Subligar', Level = 1, Rank = 99 },
        },
        Feet = {
            { Name = 'Ninja Kyahan +1', Level = 74, Rank = 100, Priority = 60 },
            { Name = 'Nin. Kyahan +1', Level = 74, Rank = 99, Priority = 60 },
            { Name = 'Ninja Kyahan', Level = 54, Rank = 98, Priority = 60 },
            { Name = 'Koga Kyahan +1', Level = 75, Rank = 97, Priority = 60 },
            { Name = 'Kog. Kyahan +1', Level = 75, Rank = 96, Priority = 60 },
            { Name = 'Koga Kyahan', Level = 72, Rank = 95, Priority = 60 },
        },
    },
    MDT = {
        Main = {
            { Name = 'Terra\'s Staff', Level = 51, Rank = 100 },
            { Name = 'Earth Staff', Level = 51, Rank = 99 },
        },
        Sub = {
            { Name = 'displaced', Level = 1, Rank = 100 },
        },
        Range = {
            { Name = 'displaced', Level = 1, Rank = 100 },
        },
        Ammo = {
            { Name = 'Phtm. Tathlum', Level = 1, Rank = 100 },
        },
        Head = {
            { Name = 'Arhat\'s Jinpachi +1', Level = 1, Rank = 100 },
            { Name = 'Arhat\'s Jinpachi', Level = 1, Rank = 99 },
        },
        Neck = {
            { Name = 'Jeweled Collar +1', Level = 1, Rank = 100 },
            { Name = 'Jeweled Collar', Level = 1, Rank = 99 },
        },
        Ear1 = {
            { Name = 'Merman\'s Earring', Level = 1, Rank = 100 },
        },
        Ear2 = {
            { Name = 'Merman\'s Earring', Level = 1, Rank = 100 },
        },
        Body = {
            { Name = 'Arhat\'s Gi +1', Level = 1, Rank = 100 },
            { Name = 'Arhat\'s Gi', Level = 1, Rank = 99 },
        },
        Hands = {
            { Name = 'Dst. Mittens +1', Level = 1, Rank = 100 },
            { Name = 'Dst. Mittens', Level = 1, Rank = 99 },
        },
        Ring1 = {
            { Name = 'Shadow Ring', Level = 1, Rank = 100 },
        },
        Ring2 = {
            { Name = 'Sattva Ring', Level = 1, Rank = 100, Priority = 60 },
        },
        Back = {
            { Name = 'Gramary Cape', Level = 1, Rank = 100 },
        },
        Waist = {
            { Name = 'Ryl.Kgt. Belt', Level = 1, Rank = 100 },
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
    FireRes = { -- 20 Water Staff, belts 20, etc.
        Main = {
            { Name = 'Neptune\'s Staff', Level = 51, Rank = 100 },
            { Name = 'Water Staff', Level = 51, Rank = 99 },
        },
        Sub = {
            { Name = 'displaced', Level = 1, Rank = 100 },
        },
        Ammo = {
            { Name = 'Phtm. Tathlum', Level = 1, Rank = 100, Priority = 50 },
        },
        Head = {
            { Name = 'Black Ribbon', Level = 1, Rank = 100 },
        },
        Neck = {
            { Name = 'Jeweled Collar +1', Level = 1, Rank = 100 },
            { Name = 'Jeweled Collar', Level = 1, Rank = 99 },
        },
        Ear1 = {
            { Name = 'Triumph Earring', Level = 1, Rank = 100 },
        },
        Ear2 = {
            { Name = 'Triumph Earring', Level = 1, Rank = 100 },
        },
        Body = {
            { Name = 'Republic Harness', Level = 1, Rank = 100, Priority = 70 },
        },
        Hands = {
            { Name = 'Tarasque Mitts +1', Level = 1, Rank = 100 },
            { Name = 'Tarasque Mitts', Level = 1, Rank = 99 },
        },
        Ring1 = {
            { Name = 'Triumph Ring', Level = 1, Rank = 100 },
        },
        Ring2 = {
            { Name = 'Malflame Ring', Level = 1, Rank = 100 },
        },
        Back = {
            { Name = 'Dino Mantle', Level = 1, Rank = 100 },
        },
        Waist = {
            { Name = 'Water Belt', Level = 1, Rank = 100 },
        },
        Legs = {
            { Name = 'Dino Trousers', Level = 1, Rank = 100 },
        },
        Feet = {
            { Name = 'Suzaku\'s Sune-Ate', Level = 1, Rank = 100 },
        },
    },
    IceRes = {
        Main = {
            { Name = 'Vulcan\'s Staff', Level = 51, Rank = 100 },
            { Name = 'Fire Staff', Level = 51, Rank = 99 },
        },
        Sub = {
            { Name = 'displaced', Level = 1, Rank = 100 },
        },
        Ammo = {
            { Name = 'Phtm. Tathlum', Level = 1, Rank = 100, Priority = 50 },
        },
        Head = {
            { Name = 'Black Ribbon', Level = 1, Rank = 100 },
        },
        Neck = {
            { Name = 'Jeweled Collar +1', Level = 1, Rank = 100 },
            { Name = 'Jeweled Collar', Level = 1, Rank = 99 },
        },
        Ear1 = {
            { Name = 'Omn. Earring', Level = 1, Rank = 100 },
        },
        Ear2 = {
            { Name = 'Omn. Earring', Level = 1, Rank = 100 },
        },
        Body = {
            { Name = 'Tundra Jerkin', Level = 1, Rank = 100 },
        },
        Hands = {
            { Name = 'Hailst. Tekko +1', Level = 1, Rank = 100 },
            { Name = 'Hailst. Tekko', Level = 1, Rank = 99 },
        },
        Ring1 = {
            { Name = 'Omniscient Ring', Level = 1, Rank = 100 },
        },
        Ring2 = {
            { Name = 'Malfrost Ring', Level = 1, Rank = 100 },
        },
        Back = {
            { Name = 'Aurora Mantle +1', Level = 1, Rank = 100 },
            { Name = 'Aurora Mantle', Level = 1, Rank = 99 },
        },
        Waist = {
            { Name = 'Fire Belt', Level = 1, Rank = 100 },
        },
        Legs = {
            { Name = 'Feral Trousers', Level = 1, Rank = 100 },
        },
        Feet = {
            { Name = 'Feral Ledelsens', Level = 1, Rank = 100 },
        },
    },
    LightningRes = {
        Main = {
            { Name = 'Jupiter\'s Staff', Level = 51, Rank = 100 },
            { Name = 'Thunder Staff', Level = 51, Rank = 99 },
        },
        Sub = {
            { Name = 'displaced', Level = 1, Rank = 100 },
        },
        Range = {
            { Name = 'Lightning Bow +1', Level = 1, Rank = 100 },
            { Name = 'Lightning Bow', Level = 1, Rank = 99 },
        },
        Ammo = {
            { Name = 'displaced', Level = 1, Rank = 100 },
        },
        Head = {
            { Name = 'Black Ribbon', Level = 1, Rank = 100 },
        },
        Neck = {
            { Name = 'Jeweled Collar +1', Level = 1, Rank = 100 },
            { Name = 'Jeweled Collar', Level = 1, Rank = 99 },
        },
        Ear1 = {
            { Name = 'Robust Earring', Level = 1, Rank = 100 },
        },
        Ear2 = {
            { Name = 'Robust Earring', Level = 1, Rank = 100 },
        },
        Body = {
            { Name = 'Flora Cotehardie', Level = 1, Rank = 100, Priority = 10 },
        },
        Hands = {
            { Name = 'Soil Tekko +1', Level = 1, Rank = 100 },
            { Name = 'Soil Tekko', Level = 1, Rank = 99 },
        },
        Ring1 = {
            { Name = 'Adroit Ring', Level = 1, Rank = 100 },
        },
        Ring2 = {
            { Name = 'Malflash Ring', Level = 1, Rank = 100 },
        },
        Back = {
            { Name = 'Lightning Mantle', Level = 1, Rank = 100 },
        },
        Waist = {
            { Name = 'Earth Belt', Level = 1, Rank = 100 },
        },
        Legs = {
            { Name = 'Byakko\'s Haidate', Level = 1, Rank = 100 },
        },
        Feet = {
            { Name = 'Soil Kyahan +1', Level = 1, Rank = 100 },
            { Name = 'Soil Kyahan', Level = 1, Rank = 99 },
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
        Main = {
            { Name = 'Terra\'s Staff', Level = 51, Rank = 100 },
            { Name = 'Earth Staff', Level = 51, Rank = 99 },
        },
        Sub = {
            { Name = 'displaced', Level = 1, Rank = 100 },
        },
        Ammo = {
            { Name = 'Phtm. Tathlum', Level = 1, Rank = 100, Priority = 50 },
        },
        Head = {
            { Name = 'Black Ribbon', Level = 1, Rank = 100 },
        },
        Neck = {
            { Name = 'Jeweled Collar +1', Level = 1, Rank = 100 },
            { Name = 'Jeweled Collar', Level = 1, Rank = 99 },
        },
        Ear1 = {
            { Name = 'Robust Earring', Level = 1, Rank = 100 },
        },
        Ear2 = {
            { Name = 'Robust Earring', Level = 1, Rank = 100 },
        },
        Body = {
            { Name = 'Beak Jerkin +1', Level = 1, Rank = 100 },
            { Name = 'Beak Jerkin', Level = 1, Rank = 99 },
        },
        Hands = {
            { Name = 'Sand Gloves', Level = 1, Rank = 100 },
        },
        Ring1 = {
            { Name = 'Robust Ring', Level = 1, Rank = 100 },
        },
        Ring2 = {
            { Name = 'Maldust Ring', Level = 1, Rank = 100 },
        },
        Back = {
            { Name = 'Beak Mantle +1', Level = 1, Rank = 100 },
            { Name = 'Beak Mantle', Level = 1, Rank = 99 },
        },
        Waist = {
            { Name = 'Wind Belt', Level = 1, Rank = 100 },
        },
        Legs = {
            { Name = 'Beak Trousers +1', Level = 1, Rank = 100 },
            { Name = 'Beak Trousers', Level = 1, Rank = 99 },
        },
        Feet = {
            { Name = 'Fed. Kyahan', Level = 1, Rank = 100 },
        },
    },
    WindRes = {
        Main = {
            { Name = 'Auster\'s Staff', Level = 51, Rank = 100 },
            { Name = 'Wind Staff', Level = 51, Rank = 99 },
        },
        Sub = {
            { Name = 'displaced', Level = 1, Rank = 100 },
        },
        Range = {
            { Name = 'Ungur Boomerang', Level = 1, Rank = 100, Priority = 70 },
        },
        Ammo = {
            { Name = 'displaced', Level = 1, Rank = 100 },
        },
        Head = {
            { Name = 'Black Ribbon', Level = 1, Rank = 100 },
        },
        Neck = {
            { Name = 'Jeweled Collar +1', Level = 1, Rank = 100 },
            { Name = 'Jeweled Collar', Level = 1, Rank = 99 },
        },
        Ear1 = {
            { Name = 'Omn. Earring', Level = 1, Rank = 100 },
        },
        Ear2 = {
            { Name = 'Omn. Earring', Level = 1, Rank = 100 },
        },
        Body = {
            { Name = 'Tundra Jerkin', Level = 1, Rank = 100 },
        },
        Hands = {
            { Name = 'Seiryu\'s Kote', Level = 1, Rank = 100, Priority = 60 },
        },
        Ring1 = {
            { Name = 'Nimble Ring', Level = 1, Rank = 100 },
        },
        Ring2 = {
            { Name = 'Malgust Ring', Level = 1, Rank = 100 },
        },
        Back = {
            { Name = 'Aurora Mantle +1', Level = 1, Rank = 100 },
            { Name = 'Aurora Mantle', Level = 1, Rank = 99 },
        },
        Waist = {
            { Name = 'Ice Belt', Level = 1, Rank = 100 },
        },
        Legs = {
            { Name = 'Yasha Hakama +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Yasha Hakama', Level = 1, Rank = 99, Priority = 60 },
        },
        Feet = {
            { Name = 'Republic Leggings', Level = 1, Rank = 100, Priority = 70 },
        },
    },
    WaterRes = {
        Main = {
            { Name = 'Auster\'s Staff', Level = 51, Rank = 100 },
            { Name = 'Wind Staff', Level = 51, Rank = 99 },
        },
        Sub = {
            { Name = 'displaced', Level = 1, Rank = 100 },
        },
        Range = {
            { Name = 'Pirate\'s Gun +1', Level = 1, Rank = 100 },
            { Name = 'Pirate\'s Gun', Level = 1, Rank = 99 },
        },
        Ammo = {
            { Name = 'displaced', Level = 1, Rank = 100 },
        },
        Head = {
            { Name = 'Genbu\'s Kabuto', Level = 1, Rank = 100, Priority = 60 },
        },
        Neck = {
            { Name = 'Jeweled Collar +1', Level = 1, Rank = 100 },
            { Name = 'Jeweled Collar', Level = 1, Rank = 99 },
        },
        Ear1 = {
            { Name = 'Cmn. Earring', Level = 1, Rank = 100 },
        },
        Ear2 = {
            { Name = 'Cmn. Earring', Level = 1, Rank = 100 },
        },
        Body = {
            { Name = 'Scp. Harness +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Scp. Harness', Level = 1, Rank = 99, Priority = 60 },
        },
        Hands = {
            { Name = 'Scp. Mittens +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Scp. Mittens', Level = 1, Rank = 99, Priority = 60 },
        },
        Ring1 = {
            { Name = 'Communion Ring', Level = 1, Rank = 100 },
        },
        Ring2 = {
            { Name = 'Malflood Ring', Level = 1, Rank = 100 },
        },
        Back = {
            { Name = 'Wolf Mantle +1', Level = 1, Rank = 100 },
            { Name = 'Wolf Mantle', Level = 1, Rank = 99 },
        },
        Waist = {
            { Name = 'Lightning Belt', Level = 1, Rank = 100 },
        },
        Legs = {
            { Name = 'Scp. Subligar +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Scp. Subligar', Level = 1, Rank = 99, Priority = 60 },
        },
        Feet = {
            { Name = 'Scp. Leggings +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Scp. Leggings', Level = 1, Rank = 99, Priority = 60 },
        },
    },
    Evasion = {
        Main = {
            { Name = 'Terra\'s Staff', Level = 51, Rank = 100 },
            { Name = 'Earth Staff', Level = 51, Rank = 99 },
        },
        Sub = {
            { Name = 'displaced', Level = 1, Rank = 100 },
        },
        Range = {
            { Name = 'Ungur Boomerang', Level = 1, Rank = 100, Priority = 70 },
        },
        Ammo = {
            { Name = 'displaced', Level = 1, Rank = 100 },
        },
        Head = {
            { Name = 'Ninja Hatsuburi +1', Level = 74, Rank = 100, Priority = 60 },
            { Name = 'Nin. Hatsuburi +1', Level = 74, Rank = 99, Priority = 60 },
            { Name = 'Ninja Hatsuburi', Level = 56, Rank = 98, Priority = 60 },
            { Name = 'Koga Hatsuburi +1', Level = 75, Rank = 97, Priority = 60 },
            { Name = 'Kog. Hatsuburi +1', Level = 75, Rank = 96, Priority = 60 },
            { Name = 'Koga Hatsuburi', Level = 73, Rank = 95, Priority = 60 },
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
            { Name = 'Scp. Harness +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Scp. Harness', Level = 1, Rank = 99, Priority = 60 },
        },
        Hands = {
            { Name = 'Rasetsu Tekko +1', Level = 1, Rank = 100 },
            { Name = 'Rasetsu Tekko', Level = 1, Rank = 99 },
        },
        Ring1 = {
            { Name = 'Nimble Ring', Level = 1, Rank = 100 },
        },
        Ring2 = {
            { Name = 'Sattva Ring', Level = 1, Rank = 100, Priority = 60 },
        },
        Back = {
            { Name = 'Boxer\'s Mantle', Level = 1, Rank = 100 },
        },
        Waist = {
            { Name = 'Scouter\'s Rope', Level = 1, Rank = 100, Priority = -20 },
        },
        Legs = {
            { Name = 'Arhat\'s Hakama +1', Level = 1, Rank = 100 },
            { Name = 'Arhat\'s Hakama', Level = 1, Rank = 99 },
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
            { Name = 'Loquac. Earring', Level = 1, Rank = 100, Priority = 50 },
        },
    },
    SIRD = { -- Override sets (Resistance / Evasion) take precedence if in use.
        Main = {
            { Name = 'Nikkariaoe', Level = 1, Rank = 100 },
        },
        Sub = {
            { Name = 'Republic Dagger', Level = 1, Rank = 100 },
        },
        Head = {
            { Name = 'Yasha Jinpachi +1', Level = 1, Rank = 100 },
            { Name = 'Yasha Jinpachi', Level = 1, Rank = 99 },
        },
        Neck = {
            { Name = 'Willpower Torque', Level = 1, Rank = 100 },
        },
        Ear1 = {
            { Name = 'Novia Earring', Level = 1, Rank = 100 },
        },
        Ear2 = {
            { Name = 'Magnetic Earring', Level = 1, Rank = 100, Priority = 50 },
        },
        Body = {
            { Name = 'Yasha Samue +1', Level = 1, Rank = 100 },
            { Name = 'Yasha Samue', Level = 1, Rank = 99 },
        },
        Hands = {
            { Name = 'Yasha Tekko +1', Level = 1, Rank = 100 },
            { Name = 'Yasha Tekko', Level = 1, Rank = 99 },
        },
        Ring1 = {
            { Name = 'Nimble Ring', Level = 1, Rank = 100 },
        },
        Ring2 = {
            { Name = 'Sattva Ring', Level = 1, Rank = 100, Priority = 60 },
        },
        Back = {
            { Name = 'Shadow Mantle', Level = 1, Rank = 100 },
        },
        Waist = {
            { Name = 'Druid\'s Rope', Level = 1, Rank = 100 },
        },
        Legs = {
            { Name = 'Yasha Hakama +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Yasha Hakama', Level = 1, Rank = 99, Priority = 60 },
        },
        Feet = {
            { Name = 'Yasha Sune-Ate +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Yasha Sune-Ate', Level = 1, Rank = 99, Priority = 60 },
        },
    },
    Haste = {
        Head = {
            { Name = 'Panther Mask +1', Level = 1, Rank = 100 },
            { Name = 'Panther Mask', Level = 1, Rank = 99 },
        },
        Ear1 = {
            { Name = 'Loquac. Earring', Level = 1, Rank = 100, Priority = 50 },
        },
        Hands = {
            { Name = 'Dusk Gloves +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Dusk Gloves', Level = 1, Rank = 99, Priority = 60 },
        },
        Back = {
            { Name = 'Shadow Mantle', Level = 1, Rank = 100 },
        },
        Waist = {
            { Name = 'Sonic Belt', Level = 1, Rank = 100 },
        },
        Legs = {
            { Name = 'Byakko\'s Haidate', Level = 1, Rank = 100 },
        },
        Feet = {
            { Name = 'Dusk Ledelsens +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Dusk Ledelsens', Level = 1, Rank = 99, Priority = 60 },
        },
    },
    Flash = { -- Set Hierarchy is Hate -> Haste -> Flash
        Back = {
            { Name = 'Toreador\'s Cape', Level = 1, Rank = 100 },
        },
    },
    Hate = {
        Ammo = {
            { Name = 'Nokizaru Shuriken', Level = 1, Rank = 100 },
        },
        Head = {
            { Name = 'Yasha Jinpachi +1', Level = 1, Rank = 100 },
            { Name = 'Yasha Jinpachi', Level = 1, Rank = 99 },
        },
        Neck = {
            { Name = 'Harmonia\'s Torque', Level = 1, Rank = 100 },
        },
        Ear1 = {
            { Name = 'Eris\' Earring +1', Level = 1, Rank = 100 },
            { Name = 'Eris\' Earring', Level = 1, Rank = 99 },
        },
        Ear2 = {
            { Name = 'Eris\' Earring +1', Level = 1, Rank = 100 },
            { Name = 'Eris\' Earring', Level = 1, Rank = 99 },
        },
        Body = {
            { Name = 'Yasha Samue +1', Level = 1, Rank = 100 },
            { Name = 'Yasha Samue', Level = 1, Rank = 99 },
        },
        Hands = {
            { Name = 'Yasha Tekko +1', Level = 1, Rank = 100 },
            { Name = 'Yasha Tekko', Level = 1, Rank = 99 },
        },
        Ring1 = {
            { Name = 'Mermaid Ring', Level = 1, Rank = 100 },
        },
        Ring2 = {
            { Name = 'Sattva Ring', Level = 1, Rank = 100, Priority = 60 },
        },
        Back = {
            { Name = 'Toreador\'s Cape', Level = 1, Rank = 100 },
        },
        Waist = {
            { Name = 'Warwolf Belt', Level = 1, Rank = 100 },
        },
        Legs = {
            { Name = 'Yasha Hakama +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Yasha Hakama', Level = 1, Rank = 99, Priority = 60 },
        },
        Feet = {
            { Name = 'Yasha Sune-Ate +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Yasha Sune-Ate', Level = 1, Rank = 99, Priority = 60 },
        },
    },
    Cure = {
        Main = {
            { Name = 'Pluto\'s Staff', Level = 51, Rank = 100 },
            { Name = 'Dark Staff', Level = 51, Rank = 99 },
        },
        Sub = {
            { Name = 'displaced', Level = 1, Rank = 100 },
        },
    },
    Cheat_C3HPDown = {
        Main = {
            { Name = 'Jupiter\'s Staff', Level = 51, Rank = 100 },
            { Name = 'Thunder Staff', Level = 51, Rank = 99 },
        },
        Sub = {
            { Name = 'displaced', Level = 1, Rank = 100 },
        },
        Ammo = {
            { Name = 'Tiphia Sting', Level = 1, Rank = 100, Priority = -20 },
        },
        Head = {
            { Name = 'Arhat\'s Jinpachi +1', Level = 1, Rank = 100 },
            { Name = 'Arhat\'s Jinpachi', Level = 1, Rank = 99 },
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
            { Name = 'Arhat\'s Gi +1', Level = 1, Rank = 100 },
            { Name = 'Arhat\'s Gi', Level = 1, Rank = 99 },
        },
        Hands = {
            { Name = 'Dst. Mittens +1', Level = 1, Rank = 100 },
            { Name = 'Dst. Mittens', Level = 1, Rank = 99 },
        },
        Ring1 = {
            { Name = 'Shadow Ring', Level = 1, Rank = 100 },
        },
        Ring2 = {
            { Name = 'Serket Ring', Level = 1, Rank = 100, Priority = 10 },
        },
        Back = {
            { Name = 'Shadow Mantle', Level = 1, Rank = 100 },
        },
        Waist = {
            { Name = 'Scouter\'s Rope', Level = 1, Rank = 100, Priority = -20 },
        },
        Legs = {
            { Name = 'Dst. Subligar +1', Level = 1, Rank = 100 },
            { Name = 'Dst. Subligar', Level = 1, Rank = 99 },
        },
        Feet = {
            { Name = 'Shr. Sune-Ate +1', Level = 1, Rank = 100, Priority = -20 },
            { Name = 'Shr. Sune-Ate', Level = 1, Rank = 99, Priority = -20 },
        },
    },
    Cheat_C3HPUp = {
        Main = {
            { Name = 'Pluto\'s Staff', Level = 51, Rank = 100 },
            { Name = 'Dark Staff', Level = 51, Rank = 99 },
        },
        Sub = {
            { Name = 'displaced', Level = 1, Rank = 100 },
        },
        Ammo = {
            { Name = 'Nokizaru Shuriken', Level = 1, Rank = 100 },
        },
        Head = {
            { Name = 'Yasha Jinpachi +1', Level = 1, Rank = 100 },
            { Name = 'Yasha Jinpachi', Level = 1, Rank = 99 },
        },
        Neck = {
            { Name = 'Harmonia\'s Torque', Level = 1, Rank = 100 },
        },
        Ear1 = {
            { Name = 'Eris\' Earring +1', Level = 1, Rank = 100 },
            { Name = 'Eris\' Earring', Level = 1, Rank = 99 },
        },
        Ear2 = {
            { Name = 'Eris\' Earring +1', Level = 1, Rank = 100 },
            { Name = 'Eris\' Earring', Level = 1, Rank = 99 },
        },
        Body = {
            { Name = 'Yasha Samue +1', Level = 1, Rank = 100 },
            { Name = 'Yasha Samue', Level = 1, Rank = 99 },
        },
        Hands = {
            { Name = 'Yasha Tekko +1', Level = 1, Rank = 100 },
            { Name = 'Yasha Tekko', Level = 1, Rank = 99 },
        },
        Ring1 = {
            { Name = 'Mermaid Ring', Level = 1, Rank = 100 },
        },
        Ring2 = {
            { Name = 'Sattva Ring', Level = 1, Rank = 100, Priority = 60 },
        },
        Back = {
            { Name = 'Toreador\'s Cape', Level = 1, Rank = 100 },
        },
        Waist = {
            { Name = 'Warwolf Belt', Level = 1, Rank = 100 },
        },
        Legs = {
            { Name = 'Yasha Hakama +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Yasha Hakama', Level = 1, Rank = 99, Priority = 60 },
        },
        Feet = {
            { Name = 'Yasha Sune-Ate +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Yasha Sune-Ate', Level = 1, Rank = 99, Priority = 60 },
        },
    },
    NinDebuff = {
        Range = {
            { Name = 'displaced', Level = 1, Rank = 100 },
        },
        Ammo = {
            { Name = 'Ensorcelled Shard', Level = 1, Rank = 100 },
        },
        Head = {
            { Name = 'Ninja Hatsuburi +1', Level = 74, Rank = 100, Priority = 60 },
            { Name = 'Nin. Hatsuburi +1', Level = 74, Rank = 99, Priority = 60 },
            { Name = 'Ninja Hatsuburi', Level = 56, Rank = 98, Priority = 60 },
            { Name = 'Koga Hatsuburi +1', Level = 75, Rank = 97, Priority = 60 },
            { Name = 'Kog. Hatsuburi +1', Level = 75, Rank = 96, Priority = 60 },
            { Name = 'Koga Hatsuburi', Level = 73, Rank = 95, Priority = 60 },
        },
        Neck = {
            { Name = 'Ninjutsu Torque', Level = 1, Rank = 100 },
        },
        Ear1 = {
            { Name = 'Ninjutsu Earring', Level = 1, Rank = 100 },
        },
        Ear2 = {
            { Name = 'Stealth Earring', Level = 1, Rank = 100 },
        },
        Body = {
            { Name = 'Kirin\'s Osode', Level = 1, Rank = 100, Priority = 50 },
        },
        Hands = {
            { Name = 'Koga Tekko +1', Level = 75, Rank = 100 },
            { Name = 'Kog. Tekko +1', Level = 75, Rank = 99 },
            { Name = 'Koga Tekko', Level = 75, Rank = 98 },
            { Name = 'Ninja Tekko +1', Level = 74, Rank = 97 },
            { Name = 'Nin. Tekko +1', Level = 74, Rank = 96 },
            { Name = 'Ninja Tekko', Level = 60, Rank = 95 },
        },
        Ring1 = {
            { Name = 'Snow Ring', Level = 1, Rank = 100 },
        },
        Ring2 = {
            { Name = 'Omniscient Ring', Level = 1, Rank = 100 },
        },
        Back = {
            { Name = 'Astute Cape', Level = 1, Rank = 100, Priority = 50 },
        },
        Waist = {
            { Name = 'Koga Sarashi', Level = 1, Rank = 100 },
        },
        Legs = {
            { Name = 'Yasha Hakama +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Yasha Hakama', Level = 1, Rank = 99, Priority = 60 },
        },
        Feet = {
            { Name = 'Koga Kyahan +1', Level = 75, Rank = 100 },
            { Name = 'Kog. Kyahan +1', Level = 75, Rank = 99 },
            { Name = 'Koga Kyahan', Level = 72, Rank = 98 },
            { Name = 'Ninja Kyahan +1', Level = 74, Rank = 97 },
            { Name = 'Nin. Kyahan +1', Level = 74, Rank = 96 },
            { Name = 'Ninja Kyahan', Level = 54, Rank = 95 },
        },
    },
    NinElemental = {
        Range = {
            { Name = 'displaced', Level = 1, Rank = 100 },
        },
        Ammo = {
            { Name = 'Ensorcelled Shard', Level = 1, Rank = 100 },
        },
        Head = {
            { Name = 'Yasha Jinpachi +1', Level = 1, Rank = 100 },
            { Name = 'Yasha Jinpachi', Level = 1, Rank = 99 },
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
            { Name = 'Kirin\'s Osode', Level = 1, Rank = 100, Priority = 50 },
        },
        Hands = {
            { Name = 'Koga Tekko +1', Level = 75, Rank = 100 },
            { Name = 'Kog. Tekko +1', Level = 75, Rank = 99 },
            { Name = 'Koga Tekko', Level = 75, Rank = 98 },
            { Name = 'Ninja Tekko +1', Level = 74, Rank = 97 },
            { Name = 'Nin. Tekko +1', Level = 74, Rank = 96 },
            { Name = 'Ninja Tekko', Level = 60, Rank = 95 },
        },
        Ring1 = {
            { Name = 'Snow Ring', Level = 1, Rank = 100 },
        },
        Ring2 = {
            { Name = 'Omniscient Ring', Level = 1, Rank = 100 },
        },
        Back = {
            { Name = 'Astute Cape', Level = 1, Rank = 100, Priority = 50 },
        },
        Waist = {
            { Name = 'Koga Sarashi', Level = 1, Rank = 100 },
        },
        Legs = {
            { Name = 'Yasha Hakama +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Yasha Hakama', Level = 1, Rank = 99, Priority = 60 },
        },
        Feet = {
            { Name = 'Koga Kyahan +1', Level = 75, Rank = 100 },
            { Name = 'Kog. Kyahan +1', Level = 75, Rank = 99 },
            { Name = 'Koga Kyahan', Level = 72, Rank = 98 },
            { Name = 'Ninja Kyahan +1', Level = 74, Rank = 97 },
            { Name = 'Nin. Kyahan +1', Level = 74, Rank = 96 },
            { Name = 'Ninja Kyahan', Level = 54, Rank = 95 },
        },
    },
    NinElemental_Accuracy = {
        Head = {
            { Name = 'Ninja Hatsuburi +1', Level = 74, Rank = 100, Priority = 60 },
            { Name = 'Nin. Hatsuburi +1', Level = 74, Rank = 99, Priority = 60 },
            { Name = 'Ninja Hatsuburi', Level = 56, Rank = 98, Priority = 60 },
            { Name = 'Koga Hatsuburi +1', Level = 75, Rank = 97, Priority = 60 },
            { Name = 'Kog. Hatsuburi +1', Level = 75, Rank = 96, Priority = 60 },
            { Name = 'Koga Hatsuburi', Level = 73, Rank = 95, Priority = 60 },
        },
        Neck = {
            { Name = 'Ninjutsu Torque', Level = 1, Rank = 100 },
        },
        Ear1 = {
            { Name = 'Ninjutsu Earring', Level = 1, Rank = 100 },
        },
        Ear2 = {
            { Name = 'Stealth Earring', Level = 1, Rank = 100 },
        },
    },
    DrkDarkMagic = {
        Range = {
            { Name = 'displaced', Level = 1, Rank = 100 },
        },
        Ammo = {
            { Name = 'Nokizaru Shuriken', Level = 1, Rank = 100 },
        },
        Head = {
            { Name = 'Panther Mask +1', Level = 1, Rank = 100 },
            { Name = 'Panther Mask', Level = 1, Rank = 99 },
        },
        Neck = {
            { Name = 'Harmonia\'s Torque', Level = 1, Rank = 100 },
        },
        Ear1 = {
            { Name = 'Eris\' Earring +1', Level = 1, Rank = 100 },
            { Name = 'Eris\' Earring', Level = 1, Rank = 99 },
        },
        Ear2 = {
            { Name = 'Eris\' Earring +1', Level = 1, Rank = 100 },
            { Name = 'Eris\' Earring', Level = 1, Rank = 99 },
        },
        Body = {
            { Name = 'Yasha Samue +1', Level = 1, Rank = 100 },
            { Name = 'Yasha Samue', Level = 1, Rank = 99 },
        },
        Hands = {
            { Name = 'Dusk Gloves +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Dusk Gloves', Level = 1, Rank = 99, Priority = 60 },
        },
        Ring1 = {
            { Name = 'Mermaid Ring', Level = 1, Rank = 100 },
        },
        Ring2 = {
            { Name = 'Sattva Ring', Level = 1, Rank = 100, Priority = 60 },
        },
        Back = {
            { Name = 'Toreador\'s Cape', Level = 1, Rank = 100 },
        },
        Waist = {
            { Name = 'Sonic Belt', Level = 1, Rank = 100 },
        },
        Legs = {
            { Name = 'Byakko\'s Haidate', Level = 1, Rank = 100 },
        },
        Feet = {
            { Name = 'Dusk Ledelsens +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Dusk Ledelsens', Level = 1, Rank = 99, Priority = 60 },
        },
    },
    DrkDarkMagic_Drain = {
        Range = {
            { Name = 'displaced', Level = 1, Rank = 100 },
        },
        Ammo = {
            { Name = 'Ensorcelled Shard', Level = 1, Rank = 100 },
        },
        Head = {
            { Name = 'Yasha Jinpachi +1', Level = 1, Rank = 100 },
            { Name = 'Yasha Jinpachi', Level = 1, Rank = 99 },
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
            { Name = 'Kirin\'s Osode', Level = 1, Rank = 100, Priority = 50 },
        },
        Hands = {
            { Name = 'Garrison Gloves', Level = 1, Rank = 100 },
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
            { Name = 'Koga Sarashi', Level = 1, Rank = 100 },
        },
        Legs = {
            { Name = 'Yasha Hakama +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Yasha Hakama', Level = 1, Rank = 99, Priority = 60 },
        },
        Feet = {
            { Name = 'Ninja Kyahan +1', Level = 74, Rank = 100, Priority = 60 },
            { Name = 'Nin. Kyahan +1', Level = 74, Rank = 99, Priority = 60 },
            { Name = 'Ninja Kyahan', Level = 54, Rank = 98, Priority = 60 },
            { Name = 'Koga Kyahan +1', Level = 75, Rank = 97, Priority = 60 },
            { Name = 'Kog. Kyahan +1', Level = 75, Rank = 96, Priority = 60 },
            { Name = 'Koga Kyahan', Level = 72, Rank = 95, Priority = 60 },
        },
    },
    DrkDarkMagic_Aspir = {},
    Enhancing = {
        Neck = {
            { Name = 'Enhancing Torque', Level = 1, Rank = 100 },
        },
        Back = {
            { Name = 'Merciful Cape', Level = 1, Rank = 100, Priority = 50 },
        },
    },
    Stoneskin = {
        Main = {
            { Name = 'Faith Baghnakhs', Level = 1, Rank = 100 },
        },
        Sub = {
            { Name = 'displaced', Level = 1, Rank = 100 },
        },
        Ammo = {
            { Name = 'Nokizaru Shuriken', Level = 1, Rank = 100 },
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
            { Name = 'Kirin\'s Osode', Level = 1, Rank = 100, Priority = 50 },
        },
        Hands = {
            { Name = 'Dusk Gloves +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Dusk Gloves', Level = 1, Rank = 99, Priority = 60 },
        },
        Ring1 = {
            { Name = 'Aqua Ring', Level = 1, Rank = 100 },
        },
        Ring2 = {
            { Name = 'Communion Ring', Level = 1, Rank = 100 },
        },
        Back = {
            { Name = 'Ryl. Army Mantle', Level = 1, Rank = 100 },
        },
        Waist = {
            { Name = 'Ryl.Kgt. Belt', Level = 1, Rank = 100 },
        },
        Legs = {
            { Name = 'Byakko\'s Haidate', Level = 1, Rank = 100 },
        },
        Feet = {
            { Name = 'Suzaku\'s Sune-Ate', Level = 1, Rank = 100 },
        },
    },
    TP_LowAcc = {
        Head = {
            { Name = 'Panther Mask +1', Level = 1, Rank = 100 },
            { Name = 'Panther Mask', Level = 1, Rank = 99 },
        },
        Neck = {
            { Name = 'Hope Torque', Level = 1, Rank = 100 },
        },
        Ear1 = {
            { Name = 'Brutal Earring', Level = 1, Rank = 100 },
        },
        Ear2 = {
            { Name = 'Stealth Earring', Level = 1, Rank = 100 },
        },
        Body = {
            { Name = 'Ninja Chainmail +1', Level = 74, Rank = 100, Priority = 60 },
            { Name = 'Nin. Chainmail +1', Level = 74, Rank = 99, Priority = 60 },
            { Name = 'Ninja Chainmail', Level = 58, Rank = 98, Priority = 60 },
            { Name = 'Koga Chainmail +1', Level = 75, Rank = 97, Priority = 60 },
            { Name = 'Kog. Chainmail +1', Level = 75, Rank = 96, Priority = 60 },
            { Name = 'Koga Chainmail', Level = 74, Rank = 95, Priority = 60 },
        },
        Hands = {
            { Name = 'Dusk Gloves +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Dusk Gloves', Level = 1, Rank = 99, Priority = 60 },
        },
        Ring1 = {
            { Name = 'Toreador\'s Ring', Level = 1, Rank = 100, Priority = 60 },
        },
        Ring2 = {
            { Name = 'Toreador\'s Ring', Level = 1, Rank = 100, Priority = 60 },
        },
        Back = {
            { Name = 'Forager\'s Mantle', Level = 1, Rank = 100 },
        },
        Waist = {
            { Name = 'Sonic Belt', Level = 1, Rank = 100 },
        },
        Legs = {
            { Name = 'Byakko\'s Haidate', Level = 1, Rank = 100 },
        },
        Feet = {
            { Name = 'Dusk Ledelsens +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Dusk Ledelsens', Level = 1, Rank = 99, Priority = 60 },
        },
    },
    TP_Aftermath = {
        Ammo = {
            { Name = 'Nokizaru Shuriken', Level = 1, Rank = 100 },
        },
        Back = {
            { Name = 'Amemet Mantle +1', Level = 1, Rank = 100 },
            { Name = 'Amemet Mantle', Level = 1, Rank = 99 },
        },
    },
    TP_Mjollnir_Haste = {
        Legs = {
            { Name = 'Koga Hakama +1', Level = 75, Rank = 100, Priority = 60 },
            { Name = 'Kog. Hakama +1', Level = 75, Rank = 99, Priority = 60 },
            { Name = 'Koga Hakama', Level = 71, Rank = 98, Priority = 60 },
            { Name = 'Ninja Hakama +1', Level = 74, Rank = 97, Priority = 60 },
            { Name = 'Nin. Hakama +1', Level = 74, Rank = 96, Priority = 60 },
            { Name = 'Ninja Hakama', Level = 52, Rank = 95, Priority = 60 },
        },
    },
    TP_HighAcc = {
        Body = {
            { Name = 'Haubergeon +1', Level = 1, Rank = 100 },
            { Name = 'Haubergeon', Level = 1, Rank = 99 },
        },
    },
    Weapon_Loadout_1 = {},
    Weapon_Loadout_2 = {
        Main = {
            { Name = 'Senjuinrikio', Level = 1, Rank = 100 },
        },
        Sub = {
            { Name = 'Unji', Level = 1, Rank = 100 },
        },
        Range = {
            { Name = 'displaced', Level = 1, Rank = 100 },
        },
        Ammo = {
            { Name = 'Bomb Core', Level = 1, Rank = 100 },
        },
    },
    Weapon_Loadout_3 = {
        Main = {
            { Name = 'Senjuinrikio', Level = 1, Rank = 100 },
        },
        Sub = {
            { Name = 'Unji', Level = 1, Rank = 100 },
        },
        Range = {
            { Name = 'displaced', Level = 1, Rank = 100 },
        },
        Ammo = {
            { Name = 'Bailathorn', Level = 1, Rank = 100 },
        },
    },
    WS = {
        Ammo = {
            { Name = 'Bomb Core', Level = 1, Rank = 100 },
        },
        Head = {
            { Name = 'Maat\'s Cap', Level = 1, Rank = 100 },
        },
        Neck = {
            { Name = 'Hope Torque', Level = 1, Rank = 100 },
        },
        Ear1 = {
            { Name = 'Brutal Earring', Level = 1, Rank = 100 },
        },
        Ear2 = {
            { Name = 'Merman\'s Earring', Level = 1, Rank = 100 },
        },
        Body = {
            { Name = 'Kirin\'s Osode', Level = 1, Rank = 100, Priority = 50 },
        },
        Hands = {
            { Name = 'Bandomusha Kote', Level = 1, Rank = 100, Priority = 60 },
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
            { Name = 'Byakko\'s Haidate', Level = 1, Rank = 100 },
        },
        Feet = {
            { Name = 'Shr. Sune-Ate +1', Level = 1, Rank = 100, Priority = -20 },
            { Name = 'Shr. Sune-Ate', Level = 1, Rank = 99, Priority = -20 },
        },
    },
    WS_HighAcc = {
        Body = {
            { Name = 'Haubergeon +1', Level = 1, Rank = 100 },
            { Name = 'Haubergeon', Level = 1, Rank = 99 },
        },
    },
    WS_Jin = {},
    WS_Ku = {},
    WS_Metsu = {
        Ring1 = {
            { Name = 'Thunder Ring', Level = 1, Rank = 100 },
        },
        Ring2 = {
            { Name = 'Adroit Ring', Level = 1, Rank = 100 },
        },
    },
    ShinobiRingHPDown = { -- Set to force HP to or below shinobiRingMaxHP -- 970
        Ammo = {
            { Name = 'Tiphia Sting', Level = 1, Rank = 100, Priority = -20 },
        },
        Head = {
            { Name = 'Shr.Znr.Kabuto', Level = 1, Rank = 100, Priority = -20 },
        },
        Neck = {
            { Name = 'Star Necklace', Level = 1, Rank = 100, Priority = 10 },
        },
        Ear1 = {
            { Name = 'Novia Earring', Level = 1, Rank = 100 },
        },
        Ear2 = {
            { Name = 'Triton Earring', Level = 1, Rank = 100 },
        },
        Body = {
            { Name = 'Flora Cotehardie', Level = 1, Rank = 100, Priority = 10 },
        },
        Hands = {
            { Name = 'Dst. Mittens +1', Level = 1, Rank = 100 },
            { Name = 'Dst. Mittens', Level = 1, Rank = 99 },
        },
        Ring1 = {
            { Name = 'Ether Ring', Level = 1, Rank = 100, Priority = 10 },
        },
        Ring2 = {
            { Name = 'Serket Ring', Level = 1, Rank = 100, Priority = 10 },
        },
        Back = {
            { Name = 'Shadow Mantle', Level = 1, Rank = 100 },
        },
        Waist = {
            { Name = 'Scouter\'s Rope', Level = 1, Rank = 100, Priority = -20 },
        },
        Legs = {
            { Name = 'Shura Haidate', Level = 1, Rank = 100, Priority = -20 },
        },
        Feet = {
            { Name = 'Shr. Sune-Ate +1', Level = 1, Rank = 100, Priority = -20 },
            { Name = 'Shr. Sune-Ate', Level = 1, Rank = 99, Priority = -20 },
        },
    },
    Preshot = {},
    Ranged = {},
    LockSet1 = {},
    LockSet2 = {},
    LockSet3 = {},
    VileElixir = {
        Head = {
            { Name = 'Genbu\'s Kabuto', Level = 1, Rank = 100, Priority = 60 },
        },
        Neck = {
            { Name = 'Shield Pendant', Level = 1, Rank = 100, Priority = 20 },
        },
        Ear1 = {
            { Name = 'Pigeon Earring +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Pigeon Earring', Level = 1, Rank = 99, Priority = 60 },
        },
        Ear2 = {
            { Name = 'Pigeon Earring +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Pigeon Earring', Level = 1, Rank = 99, Priority = 60 },
        },
        Body = {
            { Name = 'Scp. Harness +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Scp. Harness', Level = 1, Rank = 99, Priority = 60 },
        },
        Hands = {
            { Name = 'Seiryu\'s Kote', Level = 1, Rank = 100, Priority = 60 },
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
            { Name = 'Powerful Rope', Level = 1, Rank = 100, Priority = 60 },
        },
        Legs = {
            { Name = 'Koga Hakama +1', Level = 75, Rank = 100, Priority = 60 },
            { Name = 'Kog. Hakama +1', Level = 75, Rank = 99, Priority = 60 },
            { Name = 'Koga Hakama', Level = 71, Rank = 98, Priority = 60 },
            { Name = 'Ninja Hakama +1', Level = 74, Rank = 97, Priority = 60 },
            { Name = 'Nin. Hakama +1', Level = 74, Rank = 96, Priority = 60 },
            { Name = 'Ninja Hakama', Level = 52, Rank = 95, Priority = 60 },
        },
        Feet = {
            { Name = 'Dusk Ledelsens +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Dusk Ledelsens', Level = 1, Rank = 99, Priority = 60 },
        },
    },
    WeaponBash = {
        Main = {
            { Name = 'Jupiter\'s Staff', Level = 51, Rank = 100 },
            { Name = 'Thunder Staff', Level = 51, Rank = 99 },
        },
    },
}

profile.SetMacroBook = function()
    AshitaCore:GetChatManager():QueueCommand(1, '/macro book 12')
    AshitaCore:GetChatManager():QueueCommand(1, '/macro set 1')
end

--[[
--------------------------------
Everything below can be ignored.
--------------------------------
]]

gcmelee = gFunc.LoadFile('common\\gcmelee.lua')

sets.fire_staff = fire_staff
sets.earth_staff = earth_staff
sets.water_staff = water_staff
sets.wind_staff = wind_staff
sets.ice_staff = ice_staff
sets.thunder_staff = thunder_staff
sets.light_staff = light_staff
sets.dark_staff = dark_staff
sets.karin_obi = karin_obi
sets.dorin_obi = dorin_obi
sets.suirin_obi = suirin_obi
sets.furin_obi = furin_obi
sets.hyorin_obi = hyorin_obi
sets.rairin_obi = rairin_obi
sets.korin_obi = korin_obi
sets.anrin_obi = anrin_obi
sets.shinobi_ring = shinobi_ring
sets.koga_tekko = koga_tekko
sets.koga_tekko_plus_one = koga_tekko_plus_one
sets.uggalepih_pendant = uggalepih_pendant
sets.warlocks_mantle = warlocks_mantle
sets.fenrirs_stone = fenrirs_stone
sets.koga_hakama = koga_hakama
sets.koga_hakama_plus_one = koga_hakama_plus_one
sets.koga_kyahan = koga_kyahan
sets.koga_kyahan_plus_one = koga_kyahan_plus_one
sets.ninja_kyahan = ninja_kyahan
sets.ninja_kyahan_plus_one = ninja_kyahan_plus_one
sets.blue_cotehardie = blue_cotehardie
sets.blue_cotehardie_plus_one = blue_cotehardie_plus_one
sets.wind_ring = wind_ring
sets.bat_earrings = bat_earrings
sets.diabolos_ring = diabolos_ring

-- Pull every list-style (tiered) slot out of the plain sets. The plain set is left empty and is
-- refilled from your bags by RefreshTierSets. Idle_Priority / IdleALT_Priority are handled by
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

-- Builds a set from a priority table (sets.Idle_Priority / sets.IdleALT_Priority / a tiered set)
-- for the given level. For each slot, the first entry (top to bottom) whose
-- Level is <= level AND that you own (inventory or wardrobes) wins. Level is
-- only an eligibility threshold; list order decides preference. Missing items
-- fall through to the next entry.
-- Optional Rank on an entry reorders ranked entries among themselves (higher
-- Rank first) while keeping them in the list positions that ranked entries
-- occupy. Unranked entries never move.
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

local function BuildLevelSet(priorityTable, level)
    local out, used = {}, {}
    if (priorityTable == nil) then
        return out
    end
    for _, slot in ipairs(SlotOrder) do
        local entries = priorityTable[slot]
        if (entries ~= nil) then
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
                local levelOK = (e.Level <= level) and (resource == nil or resource.Level <= level)
                if (levelOK) then
                    local owned = CountOwned(e.Name)
                    if (placeholder or owned > (used[e.Name] or 0)) then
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
        cachedIdle = BuildLevelSet(sets.Idle_Priority, level)
        cachedAlt = BuildLevelSet(sets.IdleALT_Priority, level)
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

-- Rebuilds every tiered set (DT, MDT, TP_*, Hate, staves, obis, AF/relic pieces, ...) from the
-- best tier you own. Runs at most every 5 seconds or when your level changes. The result is
-- written into both the local sets table and profile.Sets so that lookups by set name and
-- direct sets.X / local table references all see it.
local tierBuiltLevel, tierBuiltAt = nil, 0
local function RefreshTierSets(force)
    local level = AshitaCore:GetMemoryManager():GetPlayer():GetMainJobLevel()
    local now = os.clock()
    if (not force and tierBuiltLevel == level and (now - tierBuiltAt) < 5) then
        return
    end
    tierBuiltLevel, tierBuiltAt = level, now

    for name, defs in pairs(tierDefs) do
        local built = BuildLevelSet(defs, level)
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
-- Weapon_Loadout sets so low-level weapons are never overwritten by gear you
-- can't equip yet. Sub is only included when a Main was found, so a 'displaced'
-- Sub never strips your offhand while Main is left untouched.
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

-- Equips a named set (e.g. 'koga_hakama_plus_one') but only the pieces whose
-- level requirement is met at your current (level-synced) main job level.
-- Without this, an item above your level still wins the slot in LuAshitacast's
-- pending set, the game refuses it, and the level-based idle piece is lost.
local function EquipSetIfLevel(setName)
    local set = sets[setName]
    if (set == nil) then
        return
    end
    local level = AshitaCore:GetMemoryManager():GetPlayer():GetMainJobLevel()
    local allowed = {}
    for slot, item in pairs(set) do
        local name = item
        if (type(item) == 'table') then name = item.Name end
        local resource = (name ~= nil) and AshitaCore:GetResourceManager():GetItemByName(name, 0) or nil
        if (resource ~= nil and resource.Level <= level) then
            allowed[slot] = item
        end
    end
    gFunc.EquipSet(allowed)
end

-- gcmelee/gcinclude layer high-level sets (TP, WS, Haste, Hate, DT, ...) on top of
-- the level-based idle gear. If you own an item above your level, LuAshitacast
-- still requests it, the game refuses it, and the level-based piece is lost.
-- For each slot listed here, every set's piece is removed while it is above your
-- current (level-synced) main job level, and restored when your level allows it.
-- Add more slots (e.g. 'Head', 'Body') to extend this; weapons are handled by
-- weapon_override_below_level instead. Tiered slots are already level-checked in
-- BuildLevelSet, so this only affects plain (non-list) slots.
local LevelFilteredSlots = { 'Legs' }
local levelFilterEntries = {}
for _, set in pairs(profile.Sets) do
    if (type(set) == 'table') then
        for _, slot in ipairs(LevelFilteredSlots) do
            if (set[slot] ~= nil and (type(set[slot]) == 'string' or set[slot].Name ~= nil)) then
                levelFilterEntries[#levelFilterEntries + 1] = { set = set, slot = slot, item = set[slot] }
            end
        end
    end
end

local levelFilterAppliedFor = nil
local function SyncSetsToLevel()
    local level = AshitaCore:GetMemoryManager():GetPlayer():GetMainJobLevel()
    if (level == nil or level < 1 or level == levelFilterAppliedFor) then
        return
    end
    levelFilterAppliedFor = level
    for _, entry in ipairs(levelFilterEntries) do
        local name = entry.item
        if (type(name) == 'table') then name = name.Name end
        local keep = true
        if (type(name) == 'string' and not PlaceholderNames[string.lower(name)]) then
            local resource = AshitaCore:GetResourceManager():GetItemByName(name, 0)
            if (resource ~= nil and resource.Level > level) then
                keep = false
            end
        end
        if (keep) then
            entry.set[entry.slot] = entry.item
        else
            entry.set[entry.slot] = nil
        end
    end
end

local nextShinobiRingCheck = 0

local NinDebuffs = T{ 'Kurayami: Ni', 'Hojo: Ni', 'Jubaku: Ichi', 'Dokumori: Ichi', 'Kurayami: Ichi', 'Hojo: Ichi' }
local HateDebuffs = T{ 'Bind', 'Sleep', 'Poison', 'Blind' }
local NinElemental = T{
    'Hyoton: Ni', 'Katon: Ni', 'Huton: Ni', 'Doton: Ni', 'Raiton: Ni', 'Suiton: Ni',
    'Hyoton: Ichi', 'Katon: Ichi', 'Huton: Ichi', 'Doton: Ichi', 'Raiton: Ichi', 'Suiton: Ichi',
    'Hyoton: San', 'Katon: San', 'Huton: San', 'Doton: San', 'Raiton: San', 'Suiton: San'
}

local ElementalStaffTable = {
    ['Fire'] = 'fire_staff',
    ['Earth'] = 'earth_staff',
    ['Water'] = 'water_staff',
    ['Wind'] = 'wind_staff',
    ['Ice'] = 'ice_staff',
    ['Thunder'] = 'thunder_staff',
    ['Light'] = 'light_staff',
    ['Dark'] = 'dark_staff'
}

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
    SyncSetsToLevel()
    gcmelee.DoAbility()

    gFunc.EquipSet(sets.Hate)

    gcmelee.DoWeaponBash()
end

profile.HandleItem = function()
    gcinclude.DoItem()
end

profile.HandlePreshot = function()
    RefreshTierSets()
    SyncSetsToLevel()
    gcmelee.DoPreshot(sets.Preshot, gFunc.Combine(sets.Preshot, sets.Ranged), snapShotValue)
end

profile.HandleMidshot = function()
    RefreshTierSets()
    SyncSetsToLevel()
    gcmelee.DoMidshot(sets, gFunc.Combine(sets.Preshot, sets.Ranged))
end

profile.HandleWeaponskill = function()
    RefreshTierSets()
    SyncSetsToLevel()
    gcmelee.DoWS()

    local action = gData.GetAction()
    if (action.Name == 'Blade: Jin') then
        gFunc.EquipSet(sets.WS_Jin)
    elseif (action.Name == 'Blade: Ku') then
        gFunc.EquipSet(sets.WS_Ku)
    elseif (action.Name == 'Blade: Metsu') then
        gFunc.EquipSet(sets.WS_Metsu)
    end

    local environment = gData.GetEnvironment()
    if (environment.Time < 6 or environment.Time >= 18) then
        EquipSetIfLevel('koga_tekko')
        EquipSetIfLevel('koga_kyahan')
    end
    if (environment.Time < 7 or environment.Time >= 17) then
        EquipSetIfLevel('koga_tekko_plus_one')
        EquipSetIfLevel('koga_kyahan_plus_one')
    end
end

profile.OnLoad = function()
    RefreshTierSets(true)
    if (not gcinclude.horizon_safe_mode) then
        gcinclude.SetAlias(T{'sring'})
        gcdisplay.CreateToggle('S-Ring', shinobiRingForced)
    else
        gcinclude.SetAlias(T{'bat'})
        gcdisplay.CreateToggle('Bat', false)
    end

    gcinclude.SetAlias(T{'nuke'})
    gcdisplay.CreateCycle('Nuke', {[1] = 'Potency', [2] = 'Accuracy',})
    gcinclude.SetAlias(T{'staff'})
    gcdisplay.CreateCycle('Staff', {[1] = 'Enabled', [2] = 'Disabled',})
    gcmelee.Load(310)
    profile.SetMacroBook()
end

profile.OnUnload = function()
    gcmelee.Unload()
    gcinclude.ClearAlias(T{'nuke'})
    gcinclude.ClearAlias(T{'staff'})

    if (not gcinclude.horizon_safe_mode) then
        gcinclude.ClearAlias(T{'sring'})
    else
        gcinclude.ClearAlias(T{'bat'})
    end
end

profile.HandleCommand = function(args)
    if (args[1] == 'sring') then
        gcdisplay.AdvanceToggle('S-Ring')
        gcinclude.Message('Shinobi Ring', gcdisplay.GetToggle('S-Ring'))
    elseif (args[1] == 'bat') then
        gcdisplay.AdvanceToggle('Bat')
        gcinclude.Message('Bat', gcdisplay.GetToggle('Bat'))
    elseif (args[1] == 'nuke') then
        gcdisplay.AdvanceCycle('Nuke')
        gcinclude.Message('Nuke', gcdisplay.GetCycle('Nuke'))
    elseif (args[1] == 'staff') then
        gcdisplay.AdvanceCycle('Staff')
        gcinclude.Message('Staff', gcdisplay.GetCycle('Staff'))
    else
        gcmelee.DoCommands(args)
    end

    if (args[1] == 'horizonmode') then
        profile.HandleDefault()
    end
end

profile.HandleDefault = function()
    RefreshTierSets()
    SyncSetsToLevel()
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

    local player = gData.GetPlayer()
    local environment = gData.GetEnvironment()

    if (not gcinclude.horizon_safe_mode) then
        if (gcdisplay.GetToggle('S-Ring') and player.HP > shinobiRingMaxHP and player.Status == 'Engaged') then
            local time = os.clock()
            if (time > nextShinobiRingCheck) then
                nextShinobiRingCheck = time + 2 -- only recheck again after 2 seconds to prevent spam if set up incorrectly
                gFunc.ForceEquipSet('ShinobiRingHPDown')
                local ignoreTP = {
                    Main = 'ignore',
                    Sub = 'ignore',
                    Range = 'ignore',
                    Ammo = 'ignore',
                }
                local dtTP = gFunc.Combine(sets.DT, ignoreTP)
                gFunc.ForceEquipSet(dtTP)
            end
        end
    end

    gcmelee.DoDefault(max_hp_in_idle_with_regen_gear_equipped)

    if (player.SubJob == 'RDM' or player.SubJob == 'WHM' or player.SubJob == 'DRK' or player.SubJob == 'PLD') then
        if (player.MP <= 40) then
            gFunc.EquipSet('blue_cotehardie')
        end
        if (player.MP <= 50) then
            gFunc.EquipSet('blue_cotehardie_plus_one')
        end
    end

    if (player.Status == 'Engaged') then
        if (player.HPP <= 75 and player.TP <= 1000) then
            gFunc.EquipSet('shinobi_ring')
        end
        if (environment.Time < 6 or environment.Time >= 18) then
            EquipSetIfLevel('koga_tekko')
        end
        if (environment.Time < 7 or environment.Time >= 17) then
            EquipSetIfLevel('koga_tekko_plus_one')
        end
    end

    -- DoDefaultOverride equips Weapon_Loadout_N (Senjuinrikio etc.) on top of the idle set
    gcmelee.DoDefaultOverride()

    -- Re-apply so the sets above can't replace them:
    --  * Neck/Ear2 in normal idle
    --  * level-based Main/Sub while below weapon_override_below_level
    -- Done before the NIN night/movement/bat-earring pieces below so those still win.
    local final = {}
    if (player.Status == 'Idle' and (gcdisplay.IdleSet == 'Normal' or gcdisplay.IdleSet == 'Alternate')) then
        if (levelIdle.Neck) then final.Neck = levelIdle.Neck end
        if (levelIdle.Ear2) then final.Ear2 = levelIdle.Ear2 end
    end
    for slot, item in pairs(GetLevelWeaponSet(myLevel)) do
        final[slot] = item
    end
    gFunc.EquipSet(final)

    if (player.IsMoving == true) then
        if (gcdisplay.IdleSet == 'Normal'
            or gcdisplay.IdleSet == 'Alternate'
            or gcdisplay.IdleSet == 'DT'
            or gcdisplay.IdleSet == 'Evasion'
            or player.Status == 'Engaged'
        ) then
            if (environment.Time < 6 or environment.Time >= 18) then
                EquipSetIfLevel('ninja_kyahan')
            end
            if (environment.Time < 7 or environment.Time >= 17) then
                EquipSetIfLevel('ninja_kyahan_plus_one')
            end
        end
    end

    if (gcdisplay.IdleSet == 'Normal' or gcdisplay.IdleSet == 'Alternate' or gcdisplay.IdleSet == 'Evasion') then
        if (environment.Time < 6 or environment.Time >= 18) then
            gFunc.EquipSet('fenrirs_stone')
        end
        if (environment.Time < 6 or environment.Time >= 18) then
            EquipSetIfLevel('koga_hakama')
        end
        if (environment.Time < 7 or environment.Time >= 17) then
            EquipSetIfLevel('koga_hakama_plus_one')
        end

        if (environment.DayElement == 'Wind' and player.HP <= windRingMaxHP) then
            gFunc.EquipSet(sets.wind_ring)
        end

        if (gcdisplay.GetToggle('Bat')) then
            gFunc.EquipSet('bat_earrings')
        elseif (not gcinclude.horizon_safe_mode) then
            local blindness = gData.GetBuffCount('Blindness')
            if (blindness == 1) then
                gFunc.EquipSet('bat_earrings')
            end
        end
    end

    -- Repply aftermath set just for NIN
    if (player.Status == 'Engaged') then
        local aftermath = gData.GetBuffCount('Aftermath') > 0
        if aftermath then
            gFunc.EquipSet('TP_Aftermath')
        end
    end

    gFunc.EquipSet(gcinclude.BuildLockableSet(gData.GetEquipment()))
end

profile.HandlePrecast = function()
    RefreshTierSets()
    SyncSetsToLevel()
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
    SyncSetsToLevel()
    gcmelee.DoMidcast(sets)

    -- DoMidcast re-applies Weapon_Loadout_N; keep the level-based weapon below the threshold.
    -- Elemental staves equipped further down for nukes/debuffs still take priority.
    local myLevel = AshitaCore:GetMemoryManager():GetPlayer():GetMainJobLevel()
    gFunc.EquipSet(GetLevelWeaponSet(myLevel))

    local player = gData.GetPlayer()
    local environment = gData.GetEnvironment()

    if (player.HPP <= 75 and player.TP <= 1000) then
        gFunc.EquipSet('shinobi_ring')
    end
    if (environment.Time < 6 or environment.Time >= 18) then
        EquipSetIfLevel('koga_tekko') -- You can comment this out if you have Dusk Gloves +1 and would prefer +22 HP
    end
    if (environment.Time < 7 or environment.Time >= 17) then
        EquipSetIfLevel('koga_tekko_plus_one') -- You can comment this out if you have Dusk Gloves +1 and would prefer +22 HP
    end

    local target = gData.GetActionTarget()
    local action = gData.GetAction()
    local me = AshitaCore:GetMemoryManager():GetParty():GetMemberName(0)

    if (action.Skill == 'Ninjutsu') then
        if (NinDebuffs:contains(action.Name)) then
            gFunc.EquipSet(sets.Hate)
            gFunc.EquipSet(sets.NinDebuff)
            EquipStaffAndObi(action)
        elseif (NinElemental:contains(action.Name)) then
            gFunc.EquipSet(sets.NinElemental)
            if (gcdisplay.GetCycle('Nuke') == 'Accuracy') then
                gFunc.EquipSet(sets.NinElemental_Accuracy)
            end
            if (action.MppAftercast < 51) then
                gFunc.EquipSet('uggalepih_pendant')
            end
            EquipStaffAndObi(action)
        end
    elseif (action.Skill == 'Enfeebling Magic') then
        if (HateDebuffs:contains(action.Name)) then
            gFunc.EquipSet(sets.Hate)
        end
        EquipStaff(action)
    elseif (action.Skill == 'Dark Magic') then
        gFunc.EquipSet(sets.Hate)
        gFunc.EquipSet(sets.DrkDarkMagic)
        if (action.Name == 'Drain') then
            gFunc.EquipSet(sets.DrkDarkMagic_Drain)
            if (environment.DayElement == 'Dark') then
                if (player.MPP <= 85) then
                    gFunc.EquipSet('diabolos_ring')
                end
            end
        elseif (action.Name == 'Aspir') then
            gFunc.EquipSet(sets.DrkDarkMagic_Aspir)
            if (environment.DayElement == 'Dark') then
                if (player.MPP <= 72) then
                    gFunc.EquipSet('diabolos_ring')
                end
            end
        end
        EquipStaffAndObi(action)
    elseif (action.Skill == 'Enhancing Magic') then
        gFunc.EquipSet(sets.Enhancing)
        if (action.Name == 'Stoneskin') then
            gFunc.EquipSet(sets.Stoneskin)
        end
    elseif (action.Skill == 'Healing Magic') then
        gFunc.EquipSet(sets.Hate)
        gFunc.EquipSet(sets.Cure)

        if (target.Name == me) then
            if (action.Name == 'Cure III') then
                gFunc.EquipSet(sets.Cheat_C3HPUp)
            end
        end
        EquipStaffAndObi(action)
    elseif (action.Skill == 'Divine Magic') then
        gFunc.EquipSet(sets.Hate)
        gFunc.EquipSet(sets.Haste)
        gFunc.EquipSet(sets.Flash)
        EquipStaff(action)
    end
end

function EquipStaffAndObi(action)
    EquipStaff(action)

    if (ObiCheck(action)) then
        local obiOwned = NukeObiOwnedTable[action.Element]
        gFunc.EquipSet(obiOwned)
    end
end

function EquipStaff(action)
    if (gcdisplay.GetCycle('Staff') == 'Enabled') then
        local staff = ElementalStaffTable[action.Element]
        gFunc.EquipSet(staff)
    end
end

function ObiCheck(action)
    local element = action.Element
    local environment = gData.GetEnvironment()

    return environment.WeatherElement == element or environment.DayElement == element
end

return profile