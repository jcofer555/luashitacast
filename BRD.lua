-- levelsync-tiers v1 (2026-12-15)
local profile = {}

local fastCastValue = 0.04 -- Only include Fast Cast i.e. Loquacious Earring, Rostrum Pumps
local fastCastValueSong = 0.38 -- Only include Song Spellcasting Time i.e. Minstrel's Ring, Sha'ir Manteel

local snapShotValue = 0.00 -- 0% from gear listed in Preshot set

-- The following are provided as convenient saved settings over using the /setmp command. Not all SJs will be covered. e.g. DRG and usage of the command in these cases is required.
local whmSJMaxMP = nil -- The Max MP you have when /whm in your idle set

-- Below this main job level, the level-based Main/Sub from Idle_Priority (staves) always wins
-- over the Weapon_Loadout sets. Set this to the level where you can actually equip your staves
-- and loadout weapons (elemental staves, Terra's Staff etc. = 51; raise it if your
-- Weapon_Loadout weapons need a higher level). At or above this level, Idle_Priority never touches
-- Main/Sub and sets.Idle / the loadouts work normally (the idle staff is then equipped via the idle_staff set).
local weapon_override_below_level = 51

--[[
TIERED SETS (read this once)
----------------------------
Every gear slot in every set below is a LIST of entries instead of a single item:

    Head = {
        { Name = 'Brd. Roundlet +1', Level = 1, Rank = 100, Priority = 60 },
        { Name = 'Brd. Roundlet',      Level = 1, Rank = 99, Priority = 60 },
    },

  * The highest Rank that you OWN wins (HQ above NQ, artifact/relic families ranked per slot).
  * Level is only an eligibility threshold. In addition, the item's real equip level from the game
    is checked (and that your main job can wear it), so an item above your (level-synced) main job
    level is skipped automatically.
  * Priority = <n> on an entry is passed straight through to LuAshitacast.
  * Names that don't exist on the server are skipped automatically, so extra guesses are harmless.
  * At load every list-style slot is pulled out of its set and the set is rebuilt from your bags
    (at most every 5 seconds, and whenever your level changes) by RefreshTierSets.
  * Idle_Priority / IdleALT_Priority work the same way but are built by BuildLevelSet.
  * 'displaced' entries are placeholders that remove the piece in that slot.
  * The Range slot of the Sing_* sets holds the instrument; list the best instrument first (+2 above +1 above NQ).
]]

-- Comment out the equipment within these sets if you do not have them or do not wish to use them
local warlocks_mantle = { -- Don't add 2% to fastCastValue for this as it is SJ dependant
    Back = {
        { Name = 'Warlock\'s Mantle', Level = 1, Rank = 100 },
    },
}
local gaudy_harness = {
    Body = {
        { Name = 'Gaudy Harness', Level = 1, Rank = 100 },
    },
}

-- Idle staff (original Idle Main). Equipped only at/above weapon_override_below_level; Weapon_Loadout_N still overrides it.
-- Below that level Idle_Priority's staves are used instead.
local idle_staff = {
    Main = {
        { Name = 'Terra\'s Staff', Level = 1, Rank = 100 },
        { Name = 'Earth Staff', Level = 1, Rank = 99 },
    },
}

-- Elemental staves and obis. gcmage.lua ships these as plain items (staves active, obis commented out); here they are
-- tiered, so the HQ staff is preferred when owned, the real equip level is respected, and an obi you own is used
-- automatically (nothing happens for obis you do not own). gcmage.AppendSets keeps its own tables under the same
-- set names, and RefreshTierSets fills those tables in place from the lists below.
local fire_staff = {
    Main = {
        { Name = 'Vulcan\'s Staff', Level = 51, Rank = 100 },
        { Name = 'Fire Staff', Level = 51, Rank = 99 },
    },
    Sub = {
        { Name = 'displaced', Level = 1, Rank = 100 },
    },
}
local earth_staff = {
    Main = {
        { Name = 'Terra\'s Staff', Level = 51, Rank = 100 },
        { Name = 'Earth Staff', Level = 51, Rank = 99 },
    },
    Sub = {
        { Name = 'displaced', Level = 1, Rank = 100 },
    },
}
local water_staff = {
    Main = {
        { Name = 'Neptune\'s Staff', Level = 51, Rank = 100 },
        { Name = 'Water Staff', Level = 51, Rank = 99 },
    },
    Sub = {
        { Name = 'displaced', Level = 1, Rank = 100 },
    },
}
local wind_staff = {
    Main = {
        { Name = 'Auster\'s Staff', Level = 51, Rank = 100 },
        { Name = 'Wind Staff', Level = 51, Rank = 99 },
    },
    Sub = {
        { Name = 'displaced', Level = 1, Rank = 100 },
    },
}
local ice_staff = {
    Main = {
        { Name = 'Aquilo\'s Staff', Level = 51, Rank = 100 },
        { Name = 'Ice Staff', Level = 51, Rank = 99 },
    },
    Sub = {
        { Name = 'displaced', Level = 1, Rank = 100 },
    },
}
local thunder_staff = {
    Main = {
        { Name = 'Jupiter\'s Staff', Level = 51, Rank = 100 },
        { Name = 'Thunder Staff', Level = 51, Rank = 99 },
    },
    Sub = {
        { Name = 'displaced', Level = 1, Rank = 100 },
    },
}
local light_staff = {
    Main = {
        { Name = 'Apollo\'s Staff', Level = 51, Rank = 100 },
        { Name = 'Light Staff', Level = 51, Rank = 99 },
    },
    Sub = {
        { Name = 'displaced', Level = 1, Rank = 100 },
    },
}
local dark_staff = {
    Main = {
        { Name = 'Pluto\'s Staff', Level = 51, Rank = 100 },
        { Name = 'Dark Staff', Level = 51, Rank = 99 },
    },
    Sub = {
        { Name = 'displaced', Level = 1, Rank = 100 },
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
        { Name = 'Anrin obi', Level = 1, Rank = 99 },
    },
}

-- Accessories used by gcmage.lua. These are commented out in gcmage.lua by default, so they stay commented out here;
-- uncomment the ones you own (same rules as above).
local uggalepih_pendant = {
    Neck = {
        { Name = 'Uggalepih Pendant', Level = 1, Rank = 100 },
    },
}
local master_casters_bracelets = {
    Hands = {
        { Name = 'Mst.Cst. Bracelets', Level = 1, Rank = 100 },
    },
}
local wizards_mantle = {
    Back = {
        { Name = 'Wizard\'s Mantle', Level = 1, Rank = 100 },
    },
}
local republic_gold_medal = { -- Note: Disabled for BRD
    Neck = {
        { Name = 'Rep.Gold Medal', Level = 1, Rank = 100 },
    },
}
local diabolos_earring = { -- Forces usage of this for NukeACC, EnfeebleACC, and Dark Magic
    Ear2 = {
        { Name = 'Diabolos\'s Earring', Level = 1, Rank = 100 },
    },
}
local diabolos_ring = {
    Ring2 = {
        { Name = 'Diabolos\'s Ring', Level = 1, Rank = 100 },
    },
}
local ice_ring = {
    Ring2 = {
        { Name = 'Ice Ring', Level = 1, Rank = 100 },
    },
}
local water_ring = {
    Ring2 = {
        { Name = 'Water Ring', Level = 1, Rank = 100 },
    },
}
local overlords_ring = {
    Ring1 = {
        { Name = 'Overlord\'s Ring', Level = 1, Rank = 100 },
    },
}
local tp_fenrirs_earring = { -- For Meleeing on BRD. Fenrir's Earring will be prioritised over Diabolos's Earring if using the same slot
    Ear2 = {
        { Name = 'Fenrir\'s Earring', Level = 1, Rank = 100 },
    },
}
local tp_diabolos_earring = {
    Ear2 = {
        { Name = 'Diabolos\'s Earring', Level = 1, Rank = 100 },
    },
}

local sets = {
    -- Intentionally empty: normal idle gear is built from Idle_Priority (and IdleALT_Priority for
    -- the Alternate idle set) by BuildLevelSet (see HandleDefault) based on your current level and what you
    -- actually own. The original idle staff (Terra's Staff) now comes from the idle_staff set at the top.
    Idle = {}, -- 1176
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
    -- Main/Sub are only used below weapon_override_below_level (staves; BRD cannot use wands). From that level on the
    -- idle staff (Terra's Staff, as before) comes from the idle_staff set instead. Range is intentionally omitted
    -- (it holds your instrument).
    -- Every entry is ranked (100 = tried first); the +1 (HQ) version of an item sits directly
    -- above its NQ version.
    Idle_Priority = {
        Main = {
            { Name = 'Walrus Staff', Level = 50, Rank = 100 },
            { Name = 'Qi Staff +1', Level = 43, Rank = 99 },
            { Name = 'Qi Staff', Level = 43, Rank = 98 },
            { Name = 'Oak Staff +1', Level = 39, Rank = 97 },
            { Name = 'Oak Staff', Level = 39, Rank = 96 },
            { Name = 'Whale Staff +1', Level = 32, Rank = 95 },
            { Name = 'Whale Staff', Level = 32, Rank = 94 },
            { Name = 'Elm Staff +1', Level = 23, Rank = 93 },
            { Name = 'Elm Staff', Level = 23, Rank = 92 },
            { Name = 'Holly Staff +1', Level = 11, Rank = 91 },
            { Name = 'Holly Staff', Level = 11, Rank = 90 },
            { Name = 'Ash Staff +1', Level = 1, Rank = 89 },
            { Name = 'Ash Staff', Level = 1, Rank = 88 },
        },
        Sub = {
            { Name = 'displaced', Level = 1, Rank = 100 },
        },
        Ammo = {
            { Name = 'Hedgehog Bomb', Level = 1, Rank = 100, Priority = 50 },
        },
        Head = {
            { Name = 'Genbu\'s Kabuto', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Darksteel Cap +1', Level = 1, Rank = 99 },
            { Name = 'Darksteel Cap', Level = 1, Rank = 98 },
            { Name = 'Electrum Hairpin', Level = 40, Rank = 97 },
            { Name = 'Silver Hairpin', Level = 20, Rank = 96 },
            { Name = 'Brass Hairpin +1', Level = 10, Rank = 95 },
            { Name = 'Brass Hairpin', Level = 10, Rank = 94 },
            { Name = 'Bone Hairpin +1', Level = 5, Rank = 93 },
            { Name = 'Bone Hairpin', Level = 5, Rank = 92 },
        },
        Neck = {
            { Name = 'Jeweled Collar +1', Level = 1, Rank = 100 },
            { Name = 'Jeweled Collar', Level = 1, Rank = 99 },
            { Name = 'Holy Phial', Level = 26, Rank = 98 },
            { Name = 'Justice Badge', Level = 7, Rank = 97 },
        },
        Ear1 = {
            { Name = 'Merman\'s Earring', Level = 1, Rank = 99 },
            { Name = 'Morion Earring', Level = 30, Rank = 98 },
            { Name = 'Energy Earring +1', Level = 10, Rank = 97 },
            { Name = 'Onyx Earring', Level = 10, Rank = 96 },
        },
        Ear2 = {
            { Name = 'Merman\'s Earring', Level = 1, Rank = 99 },
            { Name = 'Morion Earring', Level = 30, Rank = 98 },
            { Name = 'Energy Earring +1', Level = 10, Rank = 97 },
            { Name = 'Onyx Earring', Level = 10, Rank = 96 },
        },
        Body = {
            { Name = 'Dalmatica', Level = 1, Rank = 100, Priority = 10 },
            { Name = 'Darksteel Harness +1', Level = 1, Rank = 99 },
            { Name = 'Dst. Harness +1', Level = 1, Rank = 98 },
            { Name = 'Darksteel Harness', Level = 1, Rank = 97 },
            { Name = 'Dst. Harness', Level = 1, Rank = 96 },
            { Name = 'Baron\'s Saio', Level = 20, Rank = 95 },
            { Name = 'Linen Robe +1', Level = 12, Rank = 94 },
            { Name = 'Linen Robe', Level = 12, Rank = 93 },
            { Name = 'Fsh. Tunica', Level = 1, Rank = 92 },
            { Name = 'Hume Tunic', Level = 1, Rank = 91 },
            { Name = 'Hume Vest', Level = 1, Rank = 90 },
            { Name = 'Elvaan Jerkin', Level = 1, Rank = 89 },
            { Name = 'Elvaan Bodice', Level = 1, Rank = 88 },
            { Name = 'Tarutaru Kaftan', Level = 1, Rank = 87 },
            { Name = 'Mithran Separates', Level = 1, Rank = 86 },
            { Name = 'Galkan Surcoat', Level = 1, Rank = 85 },
        },
        Hands = {
            { Name = 'Merman\'s Bangles', Level = 1, Rank = 100 },
            { Name = 'Darksteel Mittens +1', Level = 1, Rank = 99 },
            { Name = 'Dst. Mittens +1', Level = 1, Rank = 98 },
            { Name = 'Darksteel Mittens', Level = 1, Rank = 97 },
            { Name = 'Dst. Mittens', Level = 1, Rank = 96 },
            { Name = 'Baron\'s Cuffs', Level = 20, Rank = 95 },
            { Name = 'Mitts', Level = 8, Rank = 94 },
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
            { Name = 'Astral Ring', Level = 10, Rank = 98 },
            { Name = 'Bastokan Ring', Level = 1, Rank = 97 },
            { Name = 'San d\'Orian Ring', Level = 1, Rank = 96 },
            { Name = 'Windurstian Ring', Level = 1, Rank = 95 },
        },
        Ring2 = {
            { Name = 'Sattva Ring', Level = 1, Rank = 99, Priority = 60 },
            { Name = 'Ether Ring', Level = 40, Rank = 98 },
            { Name = 'Astral Ring', Level = 10, Rank = 97 },
        },
        Back = {
            { Name = 'Hexerei Cape', Level = 1, Rank = 100, Priority = 50 },
            { Name = 'Red Cape +1', Level = 43, Rank = 99 },
            { Name = 'Red Cape', Level = 43, Rank = 98 },
            { Name = 'White Cape +1', Level = 32, Rank = 97 },
            { Name = 'White Cape', Level = 32, Rank = 96 },
            { Name = 'Cape +1', Level = 7, Rank = 95 },
            { Name = 'Cape', Level = 7, Rank = 94 },
        },
        Waist = {
            { Name = 'Penitent\'s Rope', Level = 1, Rank = 100, Priority = -10 },
            { Name = 'Mohbwa Sash +1', Level = 20, Rank = 99 },
            { Name = 'Mohbwa Sash', Level = 20, Rank = 98 },
            { Name = 'Friar\'s Rope', Level = 14, Rank = 97 },
        },
        Legs = {
            { Name = 'Darksteel Subligar +1', Level = 1, Rank = 100 },
            { Name = 'Dst. Subligar +1', Level = 1, Rank = 99 },
            { Name = 'Darksteel Subligar', Level = 1, Rank = 98 },
            { Name = 'Dst. Subligar', Level = 1, Rank = 97 },
            { Name = 'Baron\'s Slops', Level = 20, Rank = 96 },
            { Name = 'Linen Slops +1', Level = 12, Rank = 95 },
            { Name = 'Linen Slops', Level = 12, Rank = 94 },
            { Name = 'Slacks', Level = 8, Rank = 93 },
            { Name = 'Fisherman\'s Hose', Level = 1, Rank = 92 },
            { Name = 'Hume Slacks', Level = 1, Rank = 91 },
            { Name = 'Hume Pants', Level = 1, Rank = 90 },
            { Name = 'Elvaan M Chausses', Level = 1, Rank = 89 },
            { Name = 'Elvaan F Chausses', Level = 1, Rank = 88 },
            { Name = 'Tarutaru Braccae', Level = 1, Rank = 87 },
            { Name = 'Mithran Loincloth', Level = 1, Rank = 86 },
            { Name = 'Galkan Braguette', Level = 1, Rank = 85 },
        },
        Feet = {
            { Name = 'Darksteel Leggings +1', Level = 1, Rank = 100 },
            { Name = 'Dst. Leggings +1', Level = 1, Rank = 99 },
            { Name = 'Darksteel Leggings', Level = 1, Rank = 98 },
            { Name = 'Dst. Leggings', Level = 1, Rank = 97 },
            { Name = 'Mage\'s Sandals', Level = 20, Rank = 96 },
            { Name = 'Holly Clogs +1', Level = 12, Rank = 95 },
            { Name = 'Holly Clogs', Level = 12, Rank = 94 },
            { Name = 'Fisherman\'s Boots', Level = 1, Rank = 93 },
            { Name = 'Hume M Boots', Level = 1, Rank = 92 },
            { Name = 'Hume F Boots', Level = 1, Rank = 91 },
            { Name = 'Elvaan M Ledelsens', Level = 1, Rank = 90 },
            { Name = 'Elvaan F Ledelsens', Level = 1, Rank = 89 },
            { Name = 'Tarutaru Clomps', Level = 1, Rank = 88 },
            { Name = 'Mithran Gaiters', Level = 1, Rank = 87 },
            { Name = 'Galkan Sandals', Level = 1, Rank = 86 },
        },
    },
    -- Same rules as Idle_Priority, layered on top of it when the Alternate idle set is selected.
    -- Only list slots that differ; any slot with no qualifying entry falls back to the Idle_Priority piece.
    IdleALT_Priority = {
        Body = {
            { Name = 'Darksteel Harness +1', Level = 1, Rank = 100 },
            { Name = 'Dst. Harness +1', Level = 1, Rank = 99 },
            { Name = 'Darksteel Harness', Level = 1, Rank = 98 },
            { Name = 'Dst. Harness', Level = 1, Rank = 97 },
        },
        Hands = {
            { Name = 'Darksteel Mittens +1', Level = 1, Rank = 100 },
            { Name = 'Dst. Mittens +1', Level = 1, Rank = 99 },
            { Name = 'Darksteel Mittens', Level = 1, Rank = 98 },
            { Name = 'Dst. Mittens', Level = 1, Rank = 97 },
        },
        Back = {
            { Name = 'Umbra Cape', Level = 1, Rank = 100 },
        },
    },

    IdleMaxMP = { -- 1176
        Neck = {
            { Name = 'Pch. Collar', Level = 1, Rank = 99, Priority = 70 },
        },
        Ear1 = {
            { Name = 'Loquac. Earring', Level = 1, Rank = 99, Priority = 50 },
        },
        Ear2 = {
            { Name = 'Magnetic Earring', Level = 1, Rank = 99, Priority = 50 },
        },
        Hands = {
            { Name = 'Seiryu\'s Kote', Level = 1, Rank = 100, Priority = 60 },
        },
        Ring1 = {
            { Name = 'Serket Ring', Level = 1, Rank = 100, Priority = 10 },
        },
        Back = {
            { Name = 'Mahatma Cape', Level = 1, Rank = 100, Priority = 50 },
        },
        Waist = {
            { Name = 'Powerful Rope', Level = 1, Rank = 99, Priority = 70 },
        },
        Feet = {
            { Name = 'Rostrum Pumps', Level = 1, Rank = 100, Priority = 10 },
        },
    },
    Resting = {
        Main = {
            { Name = 'Pluto\'s Staff', Level = 1, Rank = 100 },
            { Name = 'Dark Staff', Level = 1, Rank = 99 },
        },
        Ammo = {
            { Name = 'Hedgehog Bomb', Level = 1, Rank = 100, Priority = 50 },
        },
        Head = {
            { Name = 'Hydra Beret', Level = 1, Rank = 100 },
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
            { Name = 'Mahatma Hpl.', Level = 1, Rank = 100 },
        },
        Hands = {
            { Name = 'Hydra Gloves', Level = 1, Rank = 100 },
        },
        Ring1 = {
            { Name = 'Serene Ring', Level = 1, Rank = 100, Priority = 10 },
        },
        Ring2 = {
            { Name = 'Serene Ring', Level = 1, Rank = 100, Priority = 10 },
        },
        Back = {
            { Name = 'Mahatma Cape', Level = 1, Rank = 100, Priority = 50 },
        },
        Waist = {
            { Name = 'Powerful Rope', Level = 1, Rank = 99, Priority = 70 },
        },
        Legs = {
            { Name = 'Hydra Brais', Level = 1, Rank = 100 },
        },
        Feet = {
            { Name = 'Hydra Gaiters', Level = 1, Rank = 100 },
        },
    },
    Town = {},
    Movement = {},
    Movement_TP = {
        Hands = {
            { Name = 'Hydra Gloves', Level = 1, Rank = 100 },
        },
        Feet = {
            { Name = 'Hydra Gaiters', Level = 1, Rank = 100 },
        },
    },

    DT = {
        Main = {
            { Name = 'Terra\'s Staff', Level = 1, Rank = 100 },
            { Name = 'Earth Staff', Level = 1, Rank = 99 },
        },
        Head = {
            { Name = 'Darksteel Cap +1', Level = 1, Rank = 100 },
            { Name = 'Darksteel Cap', Level = 1, Rank = 99 },
        },
        Body = {
            { Name = 'Darksteel Harness +1', Level = 1, Rank = 100 },
            { Name = 'Dst. Harness +1', Level = 1, Rank = 99 },
            { Name = 'Darksteel Harness', Level = 1, Rank = 98 },
            { Name = 'Dst. Harness', Level = 1, Rank = 97 },
        },
        Hands = {
            { Name = 'Darksteel Mittens +1', Level = 1, Rank = 100 },
            { Name = 'Dst. Mittens +1', Level = 1, Rank = 99 },
            { Name = 'Darksteel Mittens', Level = 1, Rank = 98 },
            { Name = 'Dst. Mittens', Level = 1, Rank = 97 },
        },
        Ring1 = {
            { Name = 'Shadow Ring', Level = 1, Rank = 99 },
        },
        Ring2 = {
            { Name = 'Sattva Ring', Level = 1, Rank = 99, Priority = 60 },
        },
        Back = {
            { Name = 'Umbra Cape', Level = 1, Rank = 100 },
        },
        Legs = {
            { Name = 'Darksteel Subligar +1', Level = 1, Rank = 100 },
            { Name = 'Dst. Subligar +1', Level = 1, Rank = 99 },
            { Name = 'Darksteel Subligar', Level = 1, Rank = 98 },
            { Name = 'Dst. Subligar', Level = 1, Rank = 97 },
        },
        Feet = {
            { Name = 'Darksteel Leggings +1', Level = 1, Rank = 100 },
            { Name = 'Dst. Leggings +1', Level = 1, Rank = 99 },
            { Name = 'Darksteel Leggings', Level = 1, Rank = 98 },
            { Name = 'Dst. Leggings', Level = 1, Rank = 97 },
        },
    },
    MDT = {
        Head = {
            { Name = 'Dream Ribbon', Level = 1, Rank = 100 },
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
            { Name = 'Dalmatica', Level = 1, Rank = 100, Priority = 10 },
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
            { Name = 'Hexerei Cape', Level = 1, Rank = 100, Priority = 50 },
        },
        Waist = {
            { Name = 'Powerful Rope', Level = 1, Rank = 99, Priority = 70 },
        },
        Legs = {
            { Name = 'Silk Slacks +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Silk Slacks', Level = 1, Rank = 99, Priority = 60 },
        },
        Feet = {
            { Name = 'Root Sabots', Level = 1, Rank = 100, Priority = 60 },
        },
    },
    FireRes = {
        Main = { -- 20
            { Name = 'Neptune\'s Staff', Level = 1, Rank = 100 },
            { Name = 'Water Staff', Level = 1, Rank = 99 },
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
        Body = { -- 10
            { Name = 'Scorpion Breastplate +1', Level = 1, Rank = 100 },
            { Name = 'Scp. Brstplate +1', Level = 1, Rank = 99 },
            { Name = 'Scorpion Breastplate', Level = 1, Rank = 98 },
            { Name = 'Scp. Brstplate', Level = 1, Rank = 97 },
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
        Legs = { -- 4
            { Name = 'Dino Trousers', Level = 1, Rank = 100 },
        },
        Feet = { -- 50
            { Name = 'Suzaku\'s Sune-Ate', Level = 1, Rank = 100 },
        },
    },
    IceRes = {
        Main = { -- 20
            { Name = 'Vulcan\'s Staff', Level = 1, Rank = 100 },
            { Name = 'Fire Staff', Level = 1, Rank = 99 },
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
        Body = { -- 7
            { Name = 'Tundra Jerkin', Level = 1, Rank = 100 },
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
        Back = { -- 8
            { Name = 'Aurora Mantle +1', Level = 1, Rank = 100 },
            { Name = 'Aurora Mantle', Level = 1, Rank = 99 },
        },
        Waist = { -- 20
            { Name = 'Fire Belt', Level = 1, Rank = 100 },
        },
        Legs = { -- 6
            { Name = 'Feral Trousers', Level = 1, Rank = 100 },
        },
        Feet = { -- 4
            { Name = 'Feral Ledelsens', Level = 1, Rank = 100 },
        },
    },
    LightningRes = {
        Main = { -- 20
            { Name = 'Terra\'s Staff', Level = 1, Rank = 100 },
            { Name = 'Earth Staff', Level = 1, Rank = 99 },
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
        Body = { -- 5
            { Name = 'Flora Cotehardie', Level = 1, Rank = 100, Priority = 10 },
        },
        Hands = {
            { Name = 'Seiryu\'s Kote', Level = 1, Rank = 100, Priority = 60 },
        },
        Ring1 = { -- 10
            { Name = 'Adroit Ring', Level = 1, Rank = 100 },
        },
        Ring2 = { -- 10
            { Name = 'Malflash Ring', Level = 1, Rank = 100 },
        },
        Back = { -- 6
            { Name = 'Lightning Mantle', Level = 1, Rank = 100 },
        },
        Waist = { -- 20
            { Name = 'Earth Belt', Level = 1, Rank = 100 },
        },
        Legs = { -- 50
            { Name = 'Byakko\'s Haidate', Level = 1, Rank = 100 },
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
            { Name = 'Goblin Masque', Level = 1, Rank = 100 },
        },
    },
    EarthRes = {
        Main = { -- 20
            { Name = 'Auster\'s Staff', Level = 1, Rank = 100 },
            { Name = 'Wind Staff', Level = 1, Rank = 99 },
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
        Body = { -- 12
            { Name = 'Gaia Doublet +1', Level = 1, Rank = 100 },
            { Name = 'Gaia Doublet', Level = 1, Rank = 99 },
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
        Back = { -- 7
            { Name = 'Beak Mantle +1', Level = 1, Rank = 100 },
            { Name = 'Beak Mantle', Level = 1, Rank = 99 },
        },
        Waist = { -- 20
            { Name = 'Wind Belt', Level = 1, Rank = 100 },
        },
        Legs = { -- 7
            { Name = 'Beak Trousers +1', Level = 1, Rank = 100 },
            { Name = 'Beak Trousers', Level = 1, Rank = 99 },
        },
        Feet = { -- 4
            { Name = 'Cmb.Cst. Shoes', Level = 1, Rank = 100 },
        },
    },
    WindRes = {
        Main = { -- 20
            { Name = 'Aquilo\'s Staff', Level = 1, Rank = 100 },
            { Name = 'Ice Staff', Level = 1, Rank = 99 },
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
        Body = { -- 7
            { Name = 'Tundra Jerkin', Level = 1, Rank = 100 },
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
        Back = { -- 8
            { Name = 'Aurora Mantle +1', Level = 1, Rank = 100 },
            { Name = 'Aurora Mantle', Level = 1, Rank = 99 },
        },
        Waist = { -- 20
            { Name = 'Ice Belt', Level = 1, Rank = 100 },
        },
        Legs = {
            { Name = 'Silk Slacks +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Silk Slacks', Level = 1, Rank = 99, Priority = 60 },
        },
        Feet = { -- 4
            { Name = 'Air Solea +1', Level = 1, Rank = 100 },
            { Name = 'Air Solea', Level = 1, Rank = 99 },
        },
    },
    WaterRes = {
        Main = { -- 20
            { Name = 'Jupiter\'s Staff', Level = 1, Rank = 100 },
            { Name = 'Thunder Staff', Level = 1, Rank = 99 },
        },
        Head = { -- 50
            { Name = 'Genbu\'s Kabuto', Level = 1, Rank = 100, Priority = 60 },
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
        Body = { -- 20
            { Name = 'Scorpion Harness +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Scp. Harness +1', Level = 1, Rank = 99, Priority = 60 },
            { Name = 'Scorpion Harness', Level = 1, Rank = 98, Priority = 60 },
            { Name = 'Scp. Harness', Level = 1, Rank = 97, Priority = 60 },
        },
        Hands = { -- 7
            { Name = 'Scorpion Mittens +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Scp. Mittens +1', Level = 1, Rank = 99, Priority = 60 },
            { Name = 'Scorpion Mittens', Level = 1, Rank = 98, Priority = 60 },
            { Name = 'Scp. Mittens', Level = 1, Rank = 97, Priority = 60 },
        },
        Ring1 = { -- 10
            { Name = 'Communion Ring', Level = 1, Rank = 100 },
        },
        Ring2 = { -- 10
            { Name = 'Malflood Ring', Level = 1, Rank = 100 },
        },
        Back = { -- 7
            { Name = 'Blue Cape +1', Level = 1, Rank = 100, Priority = 30 },
            { Name = 'Blue Cape', Level = 1, Rank = 99, Priority = 30 },
        },
        Waist = { -- 20
            { Name = 'Lightning Belt', Level = 1, Rank = 100 },
        },
        Legs = { -- 7
            { Name = 'Scorpion Subligar +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Scp. Subligar +1', Level = 1, Rank = 99, Priority = 60 },
            { Name = 'Scorpion Subligar', Level = 1, Rank = 98, Priority = 60 },
            { Name = 'Scp. Subligar', Level = 1, Rank = 97, Priority = 60 },
        },
        Feet = { -- 7
            { Name = 'Scorpion Leggings +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Scp. Leggings +1', Level = 1, Rank = 99, Priority = 60 },
            { Name = 'Scorpion Leggings', Level = 1, Rank = 98, Priority = 60 },
            { Name = 'Scp. Leggings', Level = 1, Rank = 97, Priority = 60 },
        },
    },
    Evasion = {},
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

    Precast_Songs_HPDown = { -- This set will equip even before precast for songs in case you require HP Down equipment to trigger Minstrel's Ring
    },
    Precast = {
        Ear1 = {
            { Name = 'Loquac. Earring', Level = 1, Rank = 99, Priority = 50 },
        },
        Hands = {
            { Name = 'Seiryu\'s Kote', Level = 1, Rank = 100, Priority = 60 },
        },
        Feet = {
            { Name = 'Rostrum Pumps', Level = 1, Rank = 100, Priority = 10 },
        },
    },
    Precast_Songs = { -- 1548
        Main = {
            { Name = 'Tutelary', Level = 1, Rank = 100, Priority = 60 },
        },
        Sub = {
            { Name = 'Genbu\'s Shield', Level = 1, Rank = 100 },
        },
        Head = {
            { Name = 'Genbu\'s Kabuto', Level = 1, Rank = 100, Priority = 60 },
        },
        Neck = {
            { Name = 'Pch. Collar', Level = 1, Rank = 99, Priority = 70 },
        },
        Ear1 = {
            { Name = 'Loquac. Earring', Level = 1, Rank = 99, Priority = 100 },
        },
        Ear2 = {
            { Name = 'Cassie Earring', Level = 1, Rank = 100, Priority = 20 },
        },
        Body = {
            { Name = 'Sheikh Manteel', Level = 1, Rank = 100, Priority = 50 },
        },
        Hands = {
            { Name = 'Seiryu\'s Kote', Level = 1, Rank = 100, Priority = 60 },
        },
        Ring1 = {
            { Name = 'Minstrel\'s Ring', Level = 1, Rank = 100 },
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
            { Name = 'Dusk Trousers +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Dusk Trousers', Level = 1, Rank = 99, Priority = 60 },
        },
        Feet = {
            { Name = 'Rostrum Pumps', Level = 1, Rank = 100, Priority = 10 },
        },
    },
    SIRD = { -- Override sets (Resistance / Evasion) take precedence if in use.
        Head = {
            { Name = 'Genbu\'s Kabuto', Level = 1, Rank = 100, Priority = 60 },
        },
        Neck = { -- 5
            { Name = 'Willpower Torque', Level = 1, Rank = 99 },
        },
        Ear1 = {
            { Name = 'Loquac. Earring', Level = 1, Rank = 99, Priority = 100 },
        },
        Ear2 = { -- 8
            { Name = 'Magnetic Earring', Level = 1, Rank = 99, Priority = 100 },
        },
        Body = {
            { Name = 'Dalmatica', Level = 1, Rank = 100, Priority = 10 },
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
        Waist = { -- 10
            { Name = 'Druid\'s Rope', Level = 1, Rank = 100 },
        },
        Legs = {
            { Name = 'Darksteel Subligar +1', Level = 1, Rank = 100 },
            { Name = 'Dst. Subligar +1', Level = 1, Rank = 99 },
            { Name = 'Darksteel Subligar', Level = 1, Rank = 98 },
            { Name = 'Dst. Subligar', Level = 1, Rank = 97 },
        },
        Feet = { -- 5
            { Name = 'Mountain Gaiters', Level = 1, Rank = 99 },
        },
    },
    Haste = {
        Range = {
            { Name = 'Angel Lyre', Level = 1, Rank = 100 },
        },
        Head = {
            { Name = 'Patroclus\'s Helm', Level = 1, Rank = 100 },
        },
        Neck = {
            { Name = 'Uggalepih Pendant', Level = 1, Rank = 100, Priority = 100 },
        },
        Ear1 = {
            { Name = 'Loquac. Earring', Level = 1, Rank = 99, Priority = 100 },
        },
        Ear2 = {
            { Name = 'Magnetic Earring', Level = 1, Rank = 99, Priority = 100 },
        },
        Body = {
            { Name = 'Sheikh Manteel', Level = 1, Rank = 100, Priority = 50 },
        },
        Hands = {
            { Name = 'Dusk Gloves +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Dusk Gloves', Level = 1, Rank = 99, Priority = 60 },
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
            { Name = 'Sonic Belt +1', Level = 1, Rank = 100 },
            { Name = 'Sonic Belt', Level = 1, Rank = 99 },
        },
        Legs = {
            { Name = 'Byakko\'s Haidate', Level = 1, Rank = 100 },
        },
        Feet = {
            { Name = 'Dusk Ledelsens +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Dusk Ledelsens', Level = 1, Rank = 99, Priority = 60 },
        },
    },
    ConserveMP = {
        Ammo = {
            { Name = 'Dream Sand', Level = 1, Rank = 100, Priority = 50 },
        },
        Ear2 = {
            { Name = 'Magnetic Earring', Level = 1, Rank = 99, Priority = 50 },
        },
    },

    Sing_Default = { -- Defaulting to Wind and Debuffs just because we have to default to something
        Range = { -- Realistically pointless to fill out if you have defined instruments for every song
            { Name = 'Ryl.Spr. Horn', Level = 1, Rank = 100 },
        },
        Head = {
            { Name = 'Bard\'s Roundlet +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Brd. Roundlet +1', Level = 1, Rank = 99, Priority = 60 },
            { Name = 'Bard\'s Roundlet', Level = 1, Rank = 98, Priority = 60 },
            { Name = 'Brd. Roundlet', Level = 1, Rank = 97, Priority = 60 },
        },
        Neck = {
            { Name = 'Wind Torque', Level = 1, Rank = 100 },
        },
        Ear1 = {
            { Name = 'Musical Earring', Level = 1, Rank = 100 },
        },
        Ear2 = {
            { Name = 'Singing Earring', Level = 1, Rank = 100 },
        },
        Body = {
            { Name = 'Mahatma Hpl.', Level = 1, Rank = 100 },
        },
        Hands = {
            { Name = 'Choral Cuffs +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Chl. Cuffs +1', Level = 1, Rank = 99, Priority = 60 },
            { Name = 'Choral Cuffs', Level = 1, Rank = 98, Priority = 60 },
            { Name = 'Chl. Cuffs', Level = 1, Rank = 97, Priority = 60 },
        },
        Ring1 = {
            { Name = 'Heavens Ring', Level = 1, Rank = 100 },
        },
        Ring2 = {
            { Name = 'Heavens Ring', Level = 1, Rank = 100 },
        },
        Back = {
            { Name = 'Astute Cape', Level = 1, Rank = 100, Priority = 50 },
        },
        Waist = {
            { Name = 'Gleeman\'s Belt', Level = 1, Rank = 100 },
        },
        Legs = {
            { Name = 'Choral Cannions +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Chl. Cannions +1', Level = 1, Rank = 99, Priority = 60 },
            { Name = 'Choral Cannions', Level = 1, Rank = 98, Priority = 60 },
            { Name = 'Chl. Cannions', Level = 1, Rank = 97, Priority = 60 },
        },
        Feet = {
            { Name = 'Sheikh Crackows', Level = 1, Rank = 100, Priority = 50 },
        },
    },
    Sing_Buff = {
        Main = {
            { Name = 'Chanter\'s Staff', Level = 1, Rank = 100 },
        },
        Body = {
            { Name = 'Minstrel\'s Coat', Level = 1, Rank = 100, Priority = 60 },
        },
        Ring1 = {
            { Name = 'Shadow Ring', Level = 1, Rank = 99, Priority = 10 },
        },
        Ring2 = {
            { Name = 'Serene Ring', Level = 1, Rank = 100, Priority = 10 },
        },
        Waist = {
            { Name = 'Powerful Rope', Level = 1, Rank = 99, Priority = 70 },
        },
        Feet = {
            { Name = 'Rostrum Pumps', Level = 1, Rank = 100, Priority = 10 },
        },
    },
    Sing_Debuff = {
    },

    Sing_Recast = {
        Hands = {
            { Name = 'Sheikh Gages', Level = 1, Rank = 100, Priority = 50 },
        },
    },

    Sing_Ballad_Large = {
        Range = {
            { Name = 'Balladier\'s Harp', Level = 1, Rank = 100 },
        },
    },
    Sing_Ballad_Small = {
        Range = {
            { Name = 'Ryl.Spr. Horn', Level = 1, Rank = 100 },
        },
    },
    Sing_Paeon = {
        Range = {
            { Name = 'Ebony Harp +2', Level = 1, Rank = 100 },
            { Name = 'Ebony Harp +1', Level = 1, Rank = 99 },
            { Name = 'Ebony Harp', Level = 1, Rank = 98 },
        },
    },
    Sing_Mazurka = {
        Range = {
            { Name = 'Harlequin\'s Horn', Level = 1, Rank = 100 },
        },
    },
    Sing_Minuet = {
        Range = {
            { Name = 'Cornette +2', Level = 1, Rank = 100 },
            { Name = 'Cornette +1', Level = 1, Rank = 99 },
            { Name = 'Cornette', Level = 1, Rank = 98 },
        },
    },
    Sing_March = {
        Range = {
            { Name = 'Faerie Piccolo', Level = 1, Rank = 100 },
        },
    },
    Sing_Madrigal = {
        Range = {
            { Name = 'Traversiere +2', Level = 1, Rank = 100 },
            { Name = 'Traversiere +1', Level = 1, Rank = 99 },
            { Name = 'Traversiere', Level = 1, Rank = 98 },
        },
    },
    Sing_Elegy = {
        Range = {
            { Name = 'Horn +1', Level = 1, Rank = 100 },
            { Name = 'Horn', Level = 1, Rank = 99 },
        },
    },

    Sing_Lullaby = {
        Range = { -- Increases duration at potentially a cost to m.acc depending on your server.
            { Name = 'Nursemaid\'s Harp', Level = 1, Rank = 100 },
        },
        Neck = {
            { Name = 'String Torque', Level = 1, Rank = 100 },
        },
        Body = {
            { Name = 'Choral Justaucorps +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Chl. Jstcorps +1', Level = 1, Rank = 99, Priority = 60 },
            { Name = 'Choral Justaucorps', Level = 1, Rank = 98, Priority = 60 },
            { Name = 'Chl. Jstcorps', Level = 1, Rank = 97, Priority = 60 },
        },
        Legs = {
            { Name = 'Mahatma Slops', Level = 1, Rank = 100 },
        },
    },
    Sing_HordeLullaby_Large = {
        Range = {
            { Name = 'Nursemaid\'s Harp', Level = 1, Rank = 100 },
        },
        Neck = {
            { Name = 'String Torque', Level = 1, Rank = 100 },
        },
        Body = {
            { Name = 'Choral Justaucorps +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Chl. Jstcorps +1', Level = 1, Rank = 99, Priority = 60 },
            { Name = 'Choral Justaucorps', Level = 1, Rank = 98, Priority = 60 },
            { Name = 'Chl. Jstcorps', Level = 1, Rank = 97, Priority = 60 },
        },
        Legs = {
            { Name = 'Mahatma Slops', Level = 1, Rank = 100 },
        },
    },
    Sing_HordeLullaby_Small = {
        Range = {
            { Name = 'Mary\'s Horn', Level = 1, Rank = 100 },
        },
        Neck = {
            { Name = 'Wind Torque', Level = 1, Rank = 100 },
        },
        Body = {
            { Name = 'Mahatma Hpl.', Level = 1, Rank = 100 },
        },
        Legs = {
            { Name = 'Choral Cannions +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Chl. Cannions +1', Level = 1, Rank = 99, Priority = 60 },
            { Name = 'Choral Cannions', Level = 1, Rank = 98, Priority = 60 },
            { Name = 'Chl. Cannions', Level = 1, Rank = 97, Priority = 60 },
        },
    },
    Sing_Finale = {
        Range = { -- Military Harp is the fallback below the horn ("potentially an incredibly slim upgrade or massive downgrade depending on your server")
            { Name = 'Ryl.Spr. Horn', Level = 1, Rank = 100 },
            { Name = 'Military Harp', Level = 1, Rank = 99 },
        },
        Neck = {
            { Name = 'String Torque', Level = 1, Rank = 100 },
        },
        Body = {
            { Name = 'Choral Justaucorps +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Chl. Jstcorps +1', Level = 1, Rank = 99, Priority = 60 },
            { Name = 'Choral Justaucorps', Level = 1, Rank = 98, Priority = 60 },
            { Name = 'Chl. Jstcorps', Level = 1, Rank = 97, Priority = 60 },
        },
        Legs = {
            { Name = 'Mahatma Slops', Level = 1, Rank = 100 },
        },
    },
    Sing_Requiem = {
        Range = {
            { Name = 'Shofar +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Shofar', Level = 1, Rank = 99, Priority = 60 },
        },
    },
    Sing_Carol = {
        Range = {
            { Name = 'Crumhorn +2', Level = 1, Rank = 100 },
            { Name = 'Crumhorn +1', Level = 1, Rank = 99 },
            { Name = 'Crumhorn', Level = 1, Rank = 98 },
        },
    },
    Sing_Mambo = {
        Range = {
            { Name = 'Gemshorn +1', Level = 1, Rank = 100 },
            { Name = 'Gemshorn', Level = 1, Rank = 99 },
        },
    },
    Sing_Prelude = {
        Range = {
            { Name = 'Angel\'s Flute +1', Level = 1, Rank = 100 },
            { Name = 'Angel\'s Flute', Level = 1, Rank = 99 },
        },
    },
    Sing_Threnody = {
        Range = { -- Piccolo +1 may be preferable depending on your server.
            { Name = 'Sorrowful Harp', Level = 1, Rank = 100 },
        },
        Neck = {
            { Name = 'String Torque', Level = 1, Rank = 100 },
        },
        Body = {
            { Name = 'Choral Justaucorps +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Chl. Jstcorps +1', Level = 1, Rank = 99, Priority = 60 },
            { Name = 'Choral Justaucorps', Level = 1, Rank = 98, Priority = 60 },
            { Name = 'Chl. Jstcorps', Level = 1, Rank = 97, Priority = 60 },
        },
        Legs = {
            { Name = 'Mahatma Slops', Level = 1, Rank = 100 },
        },
    },
    Sing_Hymnus = {
        Range = {
            { Name = 'Angel Lyre', Level = 1, Rank = 100 },
        },
        Head = {
            { Name = 'Darksteel Cap +1', Level = 1, Rank = 100 },
            { Name = 'Darksteel Cap', Level = 1, Rank = 99 },
        },
        Neck = { -- 5
            { Name = 'Willpower Torque', Level = 1, Rank = 99 },
        },
        Ear1 = {
            { Name = 'Merman\'s Earring', Level = 1, Rank = 99 },
        },
        Ear2 = { -- 8
            { Name = 'Magnetic Earring', Level = 1, Rank = 99, Priority = 100 },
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
        Waist = { -- 10
            { Name = 'Druid\'s Rope', Level = 1, Rank = 100 },
        },
        Legs = {
            { Name = 'Darksteel Subligar +1', Level = 1, Rank = 100 },
            { Name = 'Dst. Subligar +1', Level = 1, Rank = 99 },
            { Name = 'Darksteel Subligar', Level = 1, Rank = 98 },
            { Name = 'Dst. Subligar', Level = 1, Rank = 97 },
        },
        Feet = { -- 5
            { Name = 'Mountain Gaiters', Level = 1, Rank = 99 },
        },

    },
    Sing_Etude = {
        Range = {
            { Name = 'Mythic Harp +1', Level = 1, Rank = 100 },
            { Name = 'Mythic Harp', Level = 1, Rank = 99 },
        },
        Neck = {
            { Name = 'String Torque', Level = 1, Rank = 100 },
        },
        Body = {
            { Name = 'Choral Justaucorps +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Chl. Jstcorps +1', Level = 1, Rank = 99, Priority = 60 },
            { Name = 'Choral Justaucorps', Level = 1, Rank = 98, Priority = 60 },
            { Name = 'Chl. Jstcorps', Level = 1, Rank = 97, Priority = 60 },
        },
        Legs = {
            { Name = 'Dusk Trousers +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Dusk Trousers', Level = 1, Rank = 99, Priority = 60 },
        },
    },
    Sing_Minne = {
        Range = {
            { Name = 'Harp +1', Level = 1, Rank = 100 },
            { Name = 'Harp', Level = 1, Rank = 99 },
        },
        Neck = {
            { Name = 'String Torque', Level = 1, Rank = 100 },
        },
        Body = {
            { Name = 'Choral Justaucorps +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Chl. Jstcorps +1', Level = 1, Rank = 99, Priority = 60 },
            { Name = 'Choral Justaucorps', Level = 1, Rank = 98, Priority = 60 },
            { Name = 'Chl. Jstcorps', Level = 1, Rank = 97, Priority = 60 },
        },
        Legs = {
            { Name = 'Dusk Trousers +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Dusk Trousers', Level = 1, Rank = 99, Priority = 60 },
        },
    },
    Sing_Virelai = {
        Range = { -- Cyt. Anglica is the fallback below the horn ("potentially an incredibly slim upgrade or massive downgrade depending on your server")
            { Name = 'Ryl.Spr. Horn', Level = 1, Rank = 100 },
            { Name = 'Cyt. Anglica +1', Level = 1, Rank = 99 },
            { Name = 'Cyt. Anglica', Level = 1, Rank = 98 },
        },
        Neck = {
            { Name = 'String Torque', Level = 1, Rank = 100 },
        },
        Body = {
            { Name = 'Choral Justaucorps +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Chl. Jstcorps +1', Level = 1, Rank = 99, Priority = 60 },
            { Name = 'Choral Justaucorps', Level = 1, Rank = 98, Priority = 60 },
            { Name = 'Chl. Jstcorps', Level = 1, Rank = 97, Priority = 60 },
        },
        Legs = {
            { Name = 'Mahatma Slops', Level = 1, Rank = 100 },
        },
    },

    Cure = {
        Ammo = { -- 1
            { Name = 'Hedgehog Bomb', Level = 1, Rank = 100, Priority = 50 },
        },
        Head = { -- 8
            { Name = 'Hydra Beret', Level = 1, Rank = 100 },
        },
        Neck = { -- 2
            { Name = 'Benign Necklace', Level = 1, Rank = 100 },
        },
        Ear1 = { -- 7
            { Name = 'Novia Earring', Level = 1, Rank = 100 },
        },
        Ear2 = {
            { Name = 'Magnetic Earring', Level = 1, Rank = 99, Priority = 50 },
        },
        Body = { -- 9
            { Name = 'Hydra Doublet', Level = 1, Rank = 100, Priority = 50 },
        },
        Hands = { -- 5
            { Name = 'Hydra Gloves', Level = 1, Rank = 100 },
        },
        Ring1 = { -- 2
            { Name = 'Serene Ring', Level = 1, Rank = 100, Priority = 10 },
        },
        Ring2 = { -- 2
            { Name = 'Serene Ring', Level = 1, Rank = 100, Priority = 10 },
        },
        Back = { -- 6
            { Name = 'Mahatma Cape', Level = 1, Rank = 100, Priority = 50 },
        },
        Waist = { -- 3
            { Name = 'Penitent\'s Rope', Level = 1, Rank = 100, Priority = -10 },
        },
        Legs = { -- 6
            { Name = 'Hydra Brais', Level = 1, Rank = 100 },
        },
        Feet = { -- 5
            { Name = 'Hydra Gaiters', Level = 1, Rank = 100 },
        },
    },
    Cursna = {
        Main = {
            { Name = 'Prelatic Pole', Level = 1, Rank = 100 },
        },
        Neck = {
            { Name = 'Healing Torque', Level = 1, Rank = 100 },
        },
        Ear2 = {
            { Name = 'Healing Earring', Level = 1, Rank = 100 },
        },
        Back = {
            { Name = 'Altruistic Cape', Level = 1, Rank = 100, Priority = 50 },
        },
        Legs = {
            { Name = 'Druid\'s Slops', Level = 1, Rank = 100 },
        },
    },

    Enhancing = {
        Range = {
            { Name = 'Angel Lyre', Level = 1, Rank = 100 },
        },
        Head = {
            { Name = 'Patroclus\'s Helm', Level = 1, Rank = 100 },
        },
        Neck = {
            { Name = 'Enhancing Torque', Level = 1, Rank = 100 },
        },
        Ear1 = {
            { Name = 'Augment. Earring', Level = 1, Rank = 100 },
        },
        Ear2 = {
            { Name = 'Magnetic Earring', Level = 1, Rank = 99, Priority = 100 },
        },
        Body = {
            { Name = 'Sheikh Manteel', Level = 1, Rank = 100, Priority = 50 },
        },
        Hands = {
            { Name = 'Dusk Gloves +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Dusk Gloves', Level = 1, Rank = 99, Priority = 60 },
        },
        Ring1 = {
            { Name = 'Shadow Ring', Level = 1, Rank = 99 },
        },
        Ring2 = {
            { Name = 'Sattva Ring', Level = 1, Rank = 99, Priority = 60 },
        },
        Back = {
            { Name = 'Merciful Cape', Level = 1, Rank = 100, Priority = 50 },
        },
        Waist = {
            { Name = 'Sonic Belt +1', Level = 1, Rank = 100 },
            { Name = 'Sonic Belt', Level = 1, Rank = 99 },
        },
        Legs = {
            { Name = 'Byakko\'s Haidate', Level = 1, Rank = 100 },
        },
        Feet = {
            { Name = 'Dusk Ledelsens +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Dusk Ledelsens', Level = 1, Rank = 99, Priority = 60 },
        },
    },
    Stoneskin = {
        Main = {
            { Name = 'Chanter\'s Staff', Level = 1, Rank = 100 },
        },
        Range = {
            { Name = 'Angel Lyre', Level = 1, Rank = 100 },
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
            { Name = 'Mahatma Hpl.', Level = 1, Rank = 100 },
        },
        Hands = {
            { Name = 'Devotee\'s Mitts +1', Level = 1, Rank = 100, Priority = 100 },
            { Name = 'Dvt. Mitts +1', Level = 1, Rank = 99, Priority = 100 },
            { Name = 'Devotee\'s Mitts', Level = 1, Rank = 98, Priority = 100 },
        },
        Ring1 = {
            { Name = 'Aqua Ring', Level = 1, Rank = 100 },
        },
        Ring2 = {
            { Name = 'Communion Ring', Level = 1, Rank = 100 },
        },
        Back = {
            { Name = 'Prism Cape', Level = 1, Rank = 100 },
        },
        Waist = {
            { Name = 'Penitent\'s Rope', Level = 1, Rank = 100, Priority = -10 },
        },
        Legs = {
            { Name = 'Mahatma Slops', Level = 1, Rank = 100 },
        },
        Feet = {
            { Name = 'Suzaku\'s Sune-ate', Level = 1, Rank = 100 },
        },
    },
    Spikes = {
        Main = {
            { Name = 'Aquilo\'s Staff', Level = 1, Rank = 100 },
            { Name = 'Ice Staff', Level = 1, Rank = 99 },
        },
        Ammo = {
            { Name = 'Phtm. Tathlum', Level = 1, Rank = 100, Priority = 50 },
        },
        Head = {
            { Name = 'Maat\'s Cap', Level = 1, Rank = 100 },
        },
        Ear1 = {
            { Name = 'Novio Earring', Level = 1, Rank = 100 },
        },
        Ear2 = {
            { Name = 'Moldavite Earring', Level = 1, Rank = 100 },
        },
        Body = {
            { Name = 'Mahatma Hpl.', Level = 1, Rank = 100 },
        },
        Hands = {
            { Name = 'Zenith Mitts +1', Level = 1, Rank = 100, Priority = 10 },
            { Name = 'Zenith Mitts', Level = 1, Rank = 99, Priority = 10 },
        },
        Ring1 = {
            { Name = 'Snow Ring', Level = 1, Rank = 100 },
        },
        Ring2 = {
            { Name = 'Omniscient Ring', Level = 1, Rank = 100 },
        },
        Waist = {
            { Name = 'Penitent\'s Rope', Level = 1, Rank = 100, Priority = -10 },
        },
        Legs = {
            { Name = 'Mahatma Slops', Level = 1, Rank = 100 },
        },
        Feet = {
            { Name = 'Rostrum Pumps', Level = 1, Rank = 100, Priority = 10 },
        },
    },

    Enfeebling = {},
    EnfeeblingMND = {},
    EnfeeblingINT = {},
    EnfeeblingACC = {},

    Banish = {},
    Dark = {},
    Stun = {},

    Nuke = {},
    NukeACC = {},
    NukeDOT = {},

    LockSet1 = {},
    LockSet2 = {},
    LockSet3 = {},

    TP = {
        Range = {
            { Name = 'Angel Lyre', Level = 1, Rank = 100 },
        },
        Ammo = {
            { Name = 'displaced', Level = 1, Rank = 100 },
        },
        Head = {
            { Name = 'Patroclus\'s Helm', Level = 1, Rank = 100 },
        },
        Neck = {
            { Name = 'Peacock Amulet', Level = 1, Rank = 100 },
        },
        Ear1 = {
            { Name = 'Brutal Earring', Level = 1, Rank = 99 },
        },
        Ear2 = {
            { Name = 'Merman\'s Earring', Level = 1, Rank = 99 },
        },
        Body = {
            { Name = 'Sheikh Manteel', Level = 1, Rank = 100, Priority = 50 },
        },
        Hands = {
            { Name = 'Dusk Gloves +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Dusk Gloves', Level = 1, Rank = 99, Priority = 60 },
        },
        Ring1 = {
            { Name = 'Toreador\'s Ring', Level = 1, Rank = 99, Priority = 60 },
        },
        Ring2 = {
            { Name = 'Toreador\'s Ring', Level = 1, Rank = 99, Priority = 60 },
        },
        Back = {
            { Name = 'Bard\'s Cape', Level = 1, Rank = 100 },
        },
        Waist = {
            { Name = 'Sonic Belt +1', Level = 1, Rank = 100 },
            { Name = 'Sonic Belt', Level = 1, Rank = 99 },
        },
        Legs = {
            { Name = 'Byakko\'s Haidate', Level = 1, Rank = 100 },
        },
        Feet = {
            { Name = 'Dusk Ledelsens +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Dusk Ledelsens', Level = 1, Rank = 99, Priority = 60 },
        },
    },
    TP_Mjollnir_Haste = {},
    TP_HighAcc = {},
    TP_NIN = {
        Ear1 = {
            { Name = 'Stealth Earring', Level = 1, Rank = 100 },
        },
    },

    Weapon_Loadout_1 = {
        Main = {
            { Name = 'Blau Dolch', Level = 1, Rank = 100 },
        },
        Sub = {
            { Name = 'Octave Club', Level = 1, Rank = 100 },
        },
        -- Do not place a Ranged weapon or Ammo in these slots or instrument switching will be disabled entirely
        Ammo = {
            { Name = 'displaced', Level = 1, Rank = 100 },
        },
    },
    Weapon_Loadout_2 = {},
    Weapon_Loadout_3 = {},

    WS = {
        Range = {
            { Name = 'Oliphant', Level = 1, Rank = 100 },
        },
        Ammo = {
            { Name = 'displaced', Level = 1, Rank = 100 },
        },
        Head = {
            { Name = 'Hecatomb Cap +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Hecatomb Cap', Level = 1, Rank = 99, Priority = 60 },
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
            { Name = 'Bard\'s Justaucorps +1', Level = 1, Rank = 100 },
            { Name = 'Brd. Jstcorps +1', Level = 1, Rank = 99 },
            { Name = 'Bard\'s Justaucorps', Level = 1, Rank = 98 },
            { Name = 'Brd. Jstcorps', Level = 1, Rank = 97 },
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
    WS_HighAcc = {},

    Preshot = {}, -- This set is pointless until ToAU+ when Snapshot on equipment is available
    Ranged = {
        Ammo = {
            { Name = 'Pebble', Level = 1, Rank = 100 },
        },
    },

    VileElixir = {
        Main = {
            { Name = 'Tutelary', Level = 1, Rank = 100, Priority = 60 },
        },
        Sub = {
            { Name = 'Genbu\'s Shield', Level = 1, Rank = 100 },
        },
        Ammo = {
            { Name = 'Hedgehog Bomb', Level = 1, Rank = 100, Priority = 50 },
        },
        Head = {
            { Name = 'Genbu\'s Kabuto', Level = 1, Rank = 100, Priority = 60 },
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
            { Name = 'Dalmatica', Level = 1, Rank = 100, Priority = 10 },
        },
        Hands = {
            { Name = 'Seiryu\'s Kote', Level = 1, Rank = 100, Priority = 60 },
        },
        Ring1 = {
            { Name = 'Serket Ring', Level = 1, Rank = 100, Priority = 10 },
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
            { Name = 'Dusk Trousers +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Dusk Trousers', Level = 1, Rank = 99, Priority = 60 },
        },
        Feet = {
            { Name = 'Rostrum Pumps', Level = 1, Rank = 100, Priority = 10 },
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

gcmage = gFunc.LoadFile('common\\gcmage.lua')

sets.warlocks_mantle = warlocks_mantle
sets.gaudy_harness = gaudy_harness
sets.idle_staff = idle_staff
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
sets.uggalepih_pendant = uggalepih_pendant
sets.master_casters_bracelets = master_casters_bracelets
sets.wizards_mantle = wizards_mantle
sets.republic_gold_medal = republic_gold_medal
sets.diabolos_earring = diabolos_earring
sets.diabolos_ring = diabolos_ring
sets.ice_ring = ice_ring
sets.water_ring = water_ring
sets.overlords_ring = overlords_ring
sets.tp_fenrirs_earring = tp_fenrirs_earring
sets.tp_diabolos_earring = tp_diabolos_earring

-- NOTE: gcmage.AppendSets (called below, after the tier lists are extracted) puts gcmage's own helper tables
-- (staves, obis, uggalepih_pendant, ...) under the same set names. RefreshTierSets then fills those tables in place.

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

profile.Sets = gcmage.AppendSets(sets)

-- Builds a set from a priority table (sets.Idle_Priority / a tiered set)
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

-- Without /NIN you can't dual wield, so skip 1h weapons in Sub (Sub is normally 'displaced' for BRD; /NIN allows 1h weapons)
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

-- Rebuilds every tiered set (DT, MDT, Sing_*, TP, WS, staves/obis, ...) from the best tier you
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
    gcmage.DoAbility()
    gcmage.DoWeaponBash()
end

profile.HandleItem = function()
    RefreshTierSets()
    gcinclude.DoItem()
end

profile.HandlePreshot = function()
    RefreshTierSets()
    gcmage.DoPreshot(sets.Preshot, gFunc.Combine(sets.Preshot, sets.Ranged), snapShotValue)
end

profile.HandleMidshot = function()
    RefreshTierSets()
    gcmage.DoMidshot(sets, gFunc.Combine(sets.Preshot, sets.Ranged))
end

profile.HandleWeaponskill = function()
    RefreshTierSets()
    gFunc.EquipSet(sets.WS)
    if (gcdisplay.GetCycle('TP') == 'HighAcc') then
        gFunc.EquipSet('WS_HighAcc')
    end
    gcmage.DoFenrirsEarring()
end

profile.OnLoad = function()
    RefreshTierSets(true)
    gcinclude.SetAlias(T{'sballad','shorde','srecast'})
    gcdisplay.CreateToggle('SmallBallad', false)
    gcdisplay.CreateToggle('SmallHorde', false)
    gcdisplay.CreateToggle('SleepRecast', true)
    gcmage.Load(310)
    profile.SetMacroBook()
end

profile.OnUnload = function()
    gcmage.Unload()
    gcinclude.ClearAlias(T{'sballad','shorde','srecast'})
end

profile.HandleCommand = function(args)
    RefreshTierSets()
    if (args[1] == 'sballad') then
        gcdisplay.AdvanceToggle('SmallBallad')
        gcinclude.Message('SmallBallad', gcdisplay.GetToggle('SmallBallad'))
    elseif (args[1] == 'shorde') then
        gcdisplay.AdvanceToggle('SmallHorde')
        gcinclude.Message('SmallHorde', gcdisplay.GetToggle('SmallHorde'))
    elseif (args[1] == 'srecast') then
        gcdisplay.AdvanceToggle('SleepRecast')
        gcinclude.Message('SleepRecast', gcdisplay.GetToggle('SleepRecast'))
    else
        gcmage.DoCommands(args, sets)
    end

    if (args[1] == 'horizonmode') then
        profile.HandleDefault()
    end
end

local MPJobs = T{ 'RDM','BLM','WHM','SMN' }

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

    gcmage.DoDefault(sets, nil, whmSJMaxMP, nil, nil, nil)

    local player = gData.GetPlayer()
    local isMPSJ = MPJobs:contains(player.SubJob)
    if (player.MP < 50 and isMPSJ) then
        gFunc.EquipSet('gaudy_harness')
    end

    gcmage.DoDefaultOverride()

    -- Equip Resting immediately (in addition to the delayed equip inside
    -- gcinclude.DoDefaultOverride) so it doesn't wait ~16 seconds to land.
    if (player.Status == 'Resting') then
        gFunc.EquipSet('Resting')
    end

    -- Re-apply last so nothing above can replace them:
    --  * Neck/Ear2 in normal idle, except for slots that IdleMaxMP / Town deliberately use
    --    (so gcmage's MaxMP idle keeps working)
    --  * level-based Main/Sub while below weapon_override_below_level
    local function slotClaimed(slot)
        return (sets.IdleMaxMP[slot] ~= nil or sets.Town[slot] ~= nil)
    end
    local final = {}
    if (player.Status == 'Idle' and (gcdisplay.IdleSet == 'Normal' or gcdisplay.IdleSet == 'Alternate')) then
        if (levelIdle.Neck and not slotClaimed('Neck')) then final.Neck = levelIdle.Neck end
        if (levelIdle.Ear2 and not slotClaimed('Ear2')) then final.Ear2 = levelIdle.Ear2 end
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
    local action = gData.GetAction()

    local fcv = fastCastValue
    if (player.SubJob == 'RDM' and warlocks_mantle.Back) then
       fcv = fastCastValue + 0.02
    end

    local totalfcv = fcv
    if (action.Type == 'Bard Song') then
        totalfcv = 1 - (1 - fastCastValueSong) * (1 - fcv)
    end

    gcmage.DoPrecast(sets, totalfcv, 0)
    if (fcv ~= fastCastValue) then
        gFunc.EquipSet('warlocks_mantle')
    end

    -- DoPrecast re-applies Weapon_Loadout_N; keep the level-based weapon below the threshold
    local myLevel = AshitaCore:GetMemoryManager():GetPlayer():GetMainJobLevel()
    gFunc.EquipSet(GetLevelWeaponSet(myLevel))
end

profile.HandleMidcast = function()
    RefreshTierSets()
    gcmage.DoMidcast(sets, nil, whmSJMaxMP, nil, nil, nil)

    -- DoMidcast re-applies Weapon_Loadout_N; keep the level-based weapon below the threshold
    local myLevel = AshitaCore:GetMemoryManager():GetPlayer():GetMainJobLevel()
    gFunc.EquipSet(GetLevelWeaponSet(myLevel))

    local action = gData.GetAction()
    if (action.Type == 'Bard Song') then
        gFunc.EquipSet(sets.Sing_Default)

        if string.match(action.Name, 'Threnody') then
            gFunc.EquipSet(sets.Sing_Debuff)
            gFunc.EquipSet(sets.Sing_Threnody)
        elseif string.match(action.Name, 'Elegy') then
            gFunc.EquipSet(sets.Sing_Debuff)
            gFunc.EquipSet(sets.Sing_Elegy)
        elseif string.match(action.Name, 'Foe Lullaby') then
            gFunc.EquipSet(sets.Sing_Debuff)
            gFunc.EquipSet(sets.Sing_Lullaby)
            if (gcdisplay.GetToggle('SleepRecast')) then
                gFunc.EquipSet(sets.Sing_Recast)
            end
        elseif string.match(action.Name, 'Horde Lullaby') then
            gFunc.EquipSet(sets.Sing_Debuff)
            gFunc.EquipSet(sets.Sing_HordeLullaby_Large)
            if (gcdisplay.GetToggle('SmallHorde')) then
                gFunc.EquipSet(sets.Sing_HordeLullaby_Small)
            end
            if (gcdisplay.GetToggle('SleepRecast')) then
                gFunc.EquipSet(sets.Sing_Recast)
            end
        elseif (action.Name == 'Magic Finale') then
            gFunc.EquipSet(sets.Sing_Debuff)
            gFunc.EquipSet(sets.Haste)
            gFunc.EquipSet(sets.Sing_Recast)
            gFunc.EquipSet(sets.Sing_Finale)
        elseif string.match(action.Name, 'Requiem') then
            gFunc.EquipSet(sets.Sing_Debuff)
            gFunc.EquipSet(sets.Sing_Requiem)
        elseif string.match(action.Name, 'Carol') then
            gFunc.EquipSet(sets.Sing_Buff)
            gFunc.EquipSet(sets.Sing_Carol)
        elseif string.match(action.Name, 'Ballad') then
            gFunc.EquipSet(sets.Sing_Buff)
            gFunc.EquipSet(sets.MDT)
            gFunc.EquipSet(sets.Haste)
            gFunc.EquipSet(sets.Sing_Recast)
            gFunc.EquipSet(sets.Sing_Ballad_Large)
            if (gcdisplay.GetToggle('SmallBallad')) then
                gFunc.EquipSet(sets.Sing_Ballad_Small)
            end
        elseif string.match(action.Name, 'Minuet') then
            gFunc.EquipSet(sets.Sing_Buff)
            gFunc.EquipSet(sets.Sing_Minuet)
        elseif string.match(action.Name, 'March') then
            gFunc.EquipSet(sets.Sing_Buff)
            gFunc.EquipSet(sets.Sing_March)
        elseif string.match(action.Name, 'Madrigal') then
            gFunc.EquipSet(sets.Sing_Buff)
            gFunc.EquipSet(sets.Sing_Madrigal)
        elseif string.match(action.Name, 'Mambo') then
            gFunc.EquipSet(sets.Sing_Buff)
            gFunc.EquipSet(sets.Sing_Mambo)
        elseif string.match(action.Name, 'Prelude') then
            gFunc.EquipSet(sets.Sing_Buff)
            gFunc.EquipSet(sets.Sing_Prelude)
        elseif string.match(action.Name, 'Hymnus') then
            gFunc.EquipSet(sets.Sing_Buff)
            gFunc.EquipSet(sets.Haste)
            gFunc.EquipSet(sets.Sing_Recast)
            gFunc.EquipSet(sets.Sing_Hymnus)
        elseif (action.Name == 'Chocobo Mazurka') then
            gFunc.EquipSet(sets.Sing_Buff)
            gFunc.EquipSet(sets.MDT)
            gFunc.EquipSet(sets.Haste)
            gFunc.EquipSet(sets.Sing_Recast)
            gFunc.EquipSet(sets.Sing_Mazurka)
        elseif string.match(action.Name, 'Paeon') then
            gFunc.EquipSet(sets.Sing_Buff)
            gFunc.EquipSet(sets.MDT)
            gFunc.EquipSet(sets.Haste)
            gFunc.EquipSet(sets.Sing_Recast)
            gFunc.EquipSet(sets.Sing_Paeon)
        elseif string.match(action.Name, 'Etude') then
            gFunc.EquipSet(sets.Sing_Buff)
            gFunc.EquipSet(sets.Sing_Etude)
        elseif string.match(action.Name, 'Minne') then
            gFunc.EquipSet(sets.Sing_Buff)
            gFunc.EquipSet(sets.Sing_Minne)
        elseif string.match(action.Name, 'Virelai') then
            gFunc.EquipSet(sets.Sing_Debuff)
            gFunc.EquipSet(sets.Sing_Virelai)
        end
    end
end

return profile
