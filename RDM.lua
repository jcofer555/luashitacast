-- levelsync-tiers v1 (2026-12-15)
local profile = {}

local fastCastValue = 0.42 -- 20% from traits 22% from gear listed in Precast set
local snapShotValue = 0.00 -- 0% from gear listed in Preshot set

-- The following are provided as convenient saved settings over using the /setmp command. Not all SJs will be covered. e.g. DRG and usage of the command in these cases is required.
local ninSJMaxMP = nil -- The Max MP you have when /nin in your idle set
local whmSJMaxMP = nil -- The Max MP you have when /whm in your idle set
local blmSJMaxMP = nil -- The Max MP you have when /blm in your idle set
local drkSJMaxMP = nil -- The Max MP you have when /drk in your idle set

local extraThreshold = 999 -- The minimum MP for which NukeExtra StoneskinExtra, and PhalanxExtra set will be used instead of regular sets (to allow additional nukes using max mp sets or specific defensive buffing above idle max mp thresholds)

-- Disabled on horizon_safe_mode
local fencersRingForced = true -- Default /fring value
local fencersRingMaxHP = 930

-- Below this main job level, the level-based Main/Sub from Idle_Priority (wands) always wins
-- over the Weapon_Loadout sets. Set this to the level where you can actually equip your staves
-- and loadout weapons (elemental staves, Dark Staff, Terra's Staff etc. = 51; raise it if your
-- Weapon_Loadout weapons need a higher level). At or above this level, Idle_Priority never touches
-- Main/Sub and the loadouts work normally (the idle staff + grip are then equipped via the idle_staff set).
local weapon_override_below_level = 51

--[[
TIERED SETS (read this once)
----------------------------
Every gear slot in every set below is a LIST of entries instead of a single item:

    Head = {
        { Name = 'Wlk. Chapeau +1', Level = 1, Rank = 100, Priority = 50 },
        { Name = 'Warlock\'s Chapeau',    Level = 1, Rank = 99, Priority = 50 },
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
]]


-- Comment out the equipment within these sets if you do not have them or do not wish to use them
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
local dilation_ring = {
    Ring2 = {
        { Name = 'Dilation Ring', Level = 1, Rank = 100 },
    },
}
local tp_fencers_ring = {
    Ring1 = {
        { Name = 'Fencer\'s Ring', Level = 1, Rank = 100 },
    },
}
local resentment_cape_override = { -- An additional override if resentment cape is active
    Head = {
        { Name = 'Duelist\'s Chapeau +1', Level = 1, Rank = 100, Priority = 70 },
        { Name = 'Dls. Chapeau +1', Level = 1, Rank = 99, Priority = 70 },
        { Name = 'Duelist\'s Chapeau', Level = 1, Rank = 98, Priority = 70 },
        { Name = 'Dls. Chapeau', Level = 1, Rank = 97, Priority = 70 },
    },
}

-- Idle staff + grip (original Idle_Priority Main/Sub at level 51+). Equipped only at/above weapon_override_below_level;
-- Weapon_Loadout_N still overrides it. Below that level Idle_Priority's wands are used instead.
local idle_staff = {
    Main = {
        { Name = 'Pluto\'s Staff', Level = 51, Rank = 100 },
        { Name = 'Dark Staff', Level = 51, Rank = 99 },
    },
    Sub = {
        { Name = 'Raptor Strap +1', Level = 55, Rank = 100 },
        { Name = 'Raptor Strap', Level = 55, Rank = 99 },
        { Name = 'displaced', Level = 1, Rank = 98 },
    },
}

-- Elemental staves and obis. gcmage.lua ships these as plain items (staves active, obis commented out); here they are
-- tiered, so the HQ staff is preferred when owned, the real equip level is respected, and an obi you own is used
-- automatically (nothing happens for obis you do not own). gcmage.AppendSets keeps its own tables under the same
-- set names, and RefreshTierSets fills them in place from the lists below.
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
local republic_gold_medal = {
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
local tp_fenrirs_earring = { -- For meleeing on RDM. Prioritised over Diabolos's Earring if using the same slot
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
    -- Intentionally empty: normal idle gear is built from Idle_Priority by BuildLevelSet (see
    -- HandleDefault) based on your current level and what you actually own.
    Idle = {},
    -- The Alternate idle set had no active gear in the original (only the commented-out lines below),
    -- so there is no IdleALT_Priority. To use one, add an IdleALT_Priority table with the same rules as
    -- Idle_Priority; it is layered on top of Idle_Priority when the Alternate idle set is selected.
    IdleALT = {
        Body = {
            { Name = 'Blood Scale Mail', Level = 1, Rank = 100, Priority = 70 },
        },
        Legs = {
            { Name = 'Bahamut\'s Hose', Level = 1, Rank = 100 },
        },
    },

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
    -- Main/Sub are used below weapon_override_below_level (wands; Sub stays empty). From that level on the
    -- idle staff + grip come from the idle_staff set instead. Range/Ammo are intentionally omitted.
    -- Every entry is ranked (100 = tried first); the +1 (HQ) version of an item sits directly
    -- above its NQ version.
    Idle_Priority = {
        Main = {
            { Name = 'Solid Wand', Level = 32, Rank = 100 },
            { Name = 'Yew Wand +1', Level = 18, Rank = 99 },
            { Name = 'Yew Wand', Level = 18, Rank = 98 },
            { Name = 'Willow Wand +1', Level = 9, Rank = 97 },
            { Name = 'Willow Wand', Level = 9, Rank = 96 },
            { Name = 'Maple Wand', Level = 1, Rank = 95 },
        },
        Sub = {
            { Name = 'displaced', Level = 1, Rank = 100 },
        },
        Head = {
            { Name = 'Electrum Hairpin', Level = 40, Rank = 100 },
            { Name = 'Silver Hairpin', Level = 20, Rank = 99 },
            { Name = 'Brass Hairpin +1', Level = 10, Rank = 98 },
            { Name = 'Brass Hairpin', Level = 10, Rank = 97 },
            { Name = 'Bone Hairpin +1', Level = 5, Rank = 96 },
            { Name = 'Bone Hairpin', Level = 5, Rank = 95 },
        },
        Neck = {
            { Name = 'Promise Badge', Level = 48, Rank = 101 },
            { Name = 'Holy Phial', Level = 26, Rank = 100 },
            { Name = 'Justice Badge', Level = 7, Rank = 99 },
        },
        Ear1 = {
            { Name = 'Morion Earring', Level = 30, Rank = 100 },
            { Name = 'Energy Earring +1', Level = 10, Rank = 99 },
            { Name = 'Onyx Earring', Level = 10, Rank = 98 },
        },
        Ear2 = {
            { Name = 'Morion Earring', Level = 30, Rank = 100 },
            { Name = 'Energy Earring +1', Level = 10, Rank = 99 },
            { Name = 'Onyx Earring', Level = 10, Rank = 98 },
        },
        Body = {
            { Name = 'Baron\'s Saio', Level = 20, Rank = 100 },
            { Name = 'Linen Robe +1', Level = 12, Rank = 99 },
            { Name = 'Linen Robe', Level = 12, Rank = 98 },
            { Name = 'Fsh. Tunica', Level = 1, Rank = 97 },
            { Name = 'Hume Tunic', Level = 1, Rank = 96 },
            { Name = 'Hume Vest', Level = 1, Rank = 95 },
            { Name = 'Elvaan Jerkin', Level = 1, Rank = 94 },
            { Name = 'Elvaan Bodice', Level = 1, Rank = 93 },
            { Name = 'Tarutaru Kaftan', Level = 1, Rank = 92 },
            { Name = 'Mithran Separates', Level = 1, Rank = 91 },
            { Name = 'Galkan Surcoat', Level = 1, Rank = 90 },
        },
        Hands = {
            { Name = 'Devotee\'s Mitts +1', Level = 27, Rank = 100 },
            { Name = 'Dvt. Mitts +1', Level = 27, Rank = 99 },
            { Name = 'Devotee\'s Mitts', Level = 27, Rank = 98 },
            { Name = 'Baron\'s Cuffs', Level = 20, Rank = 97 },
            { Name = 'Mitts', Level = 8, Rank = 96 },
            { Name = 'Fsh. Gloves', Level = 1, Rank = 95 },
            { Name = 'Hume M Gloves', Level = 1, Rank = 94 },
            { Name = 'Hume F Gloves', Level = 1, Rank = 93 },
            { Name = 'Elvaan Gloves', Level = 1, Rank = 92 },
            { Name = 'Elvaan Gauntlets', Level = 1, Rank = 91 },
            { Name = 'Tarutaru Mitts', Level = 1, Rank = 90 },
            { Name = 'Mithran Gauntlets', Level = 1, Rank = 89 },
            { Name = 'Galkan Bracers', Level = 1, Rank = 88 },
        },
        Ring1 = {
            { Name = 'Knowledge Ring', Level = 14, Rank = 100 },
            { Name = 'Eremite\'s Ring', Level = 10, Rank = 99 },
            { Name = 'Astral Ring', Level = 10, Rank = 98 },
            { Name = 'Bastokan Ring', Level = 1, Rank = 97 },
            { Name = 'San d\'Orian Ring', Level = 1, Rank = 96 },
            { Name = 'Windurstian Ring', Level = 1, Rank = 95 },
        },
        Ring2 = {
            { Name = 'Ether Ring', Level = 40, Rank = 100 },
            { Name = 'Eremite\'s Ring', Level = 10, Rank = 99 },
            { Name = 'Astral Ring', Level = 10, Rank = 98 },
        },
        Back = {
            { Name = 'Red Cape +1', Level = 43, Rank = 100 },
            { Name = 'Red Cape', Level = 43, Rank = 99 },
            { Name = 'White Cape +1', Level = 32, Rank = 98 },
            { Name = 'White Cape', Level = 32, Rank = 97 },
            { Name = 'Cape +1', Level = 7, Rank = 96 },
            { Name = 'Cape', Level = 7, Rank = 95 },
        },
        Waist = {
            { Name = 'Mohbwa Sash +1', Level = 20, Rank = 100 },
            { Name = 'Mohbwa Sash', Level = 20, Rank = 99 },
            { Name = 'Friar\'s Rope', Level = 14, Rank = 98 },
        },
        Legs = {
            { Name = 'Baron\'s Slops', Level = 20, Rank = 100 },
            { Name = 'Linen Slops +1', Level = 12, Rank = 99 },
            { Name = 'Linen Slops', Level = 12, Rank = 98 },
            { Name = 'Slacks', Level = 8, Rank = 97 },
            { Name = 'Fisherman\'s Hose', Level = 1, Rank = 96 },
            { Name = 'Hume Slacks', Level = 1, Rank = 95 },
            { Name = 'Hume Pants', Level = 1, Rank = 94 },
            { Name = 'Elvaan M Chausses', Level = 1, Rank = 93 },
            { Name = 'Elvaan F Chausses', Level = 1, Rank = 92 },
            { Name = 'Tarutaru Braccae', Level = 1, Rank = 91 },
            { Name = 'Mithran Loincloth', Level = 1, Rank = 90 },
            { Name = 'Galkan Braguette', Level = 1, Rank = 89 },
        },
        Feet = {
            { Name = 'Mage\'s Sandals', Level = 20, Rank = 100 },
            { Name = 'Holly Clogs +1', Level = 12, Rank = 99 },
            { Name = 'Holly Clogs', Level = 12, Rank = 98 },
            { Name = 'Fisherman\'s Boots', Level = 1, Rank = 97 },
            { Name = 'Hume M Boots', Level = 1, Rank = 96 },
            { Name = 'Hume F Boots', Level = 1, Rank = 95 },
            { Name = 'Elvaan M Ledelsens', Level = 1, Rank = 94 },
            { Name = 'Elvaan F Ledelsens', Level = 1, Rank = 93 },
            { Name = 'Tarutaru Clomps', Level = 1, Rank = 92 },
            { Name = 'Mithran Gaiters', Level = 1, Rank = 91 },
            { Name = 'Galkan Sandals', Level = 1, Rank = 90 },
        },
    },

    IdleMaxMP = {},

    Resting = {
        Main = {
            { Name = 'Pluto\'s Staff', Level = 1, Rank = 100 },
            { Name = 'Dark Staff', Level = 1, Rank = 99 },
        },
        Neck = {
            { Name = 'Beak Necklace', Level = 1, Rank = 100 },
        },
        Waist = {
            { Name = 'Mohbwa Sash +1', Level = 1, Rank = 100 },
            { Name = 'Mohbwa Sash', Level = 1, Rank = 99 },
        },
        Legs = {
            { Name = 'Baron\'s Slops', Level = 1, Rank = 100 },
        },
    },

    Town = {},
    Movement = {},
    Movement_TP = {},

    DT = {
        Main = {
            { Name = 'Terra\'s Staff', Level = 1, Rank = 100 },
            { Name = 'Earth Staff', Level = 1, Rank = 99 },
        },
        Sub = {
            { Name = 'displaced', Level = 1, Rank = 100 },
        },
        Range = {
            { Name = 'Arco de Velocidad', Level = 1, Rank = 100, Priority = 60 },
        },
        Ammo = {
            { Name = 'displaced', Level = 1, Rank = 100 },
        },
        Head = {
            { Name = 'Darksteel Cap +1', Level = 1, Rank = 100 },
            { Name = 'Darksteel Cap', Level = 1, Rank = 99 },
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
            { Name = 'Umbra Cape', Level = 1, Rank = 100 },
        },
        Waist = {
            { Name = 'Hierarch Belt', Level = 1, Rank = 100, Priority = 50 },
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
    DTNight = {
        Head = {
            { Name = 'Duelist\'s Chapeau +1', Level = 1, Rank = 100, Priority = 70 },
            { Name = 'Dls. Chapeau +1', Level = 1, Rank = 99, Priority = 70 },
            { Name = 'Duelist\'s Chapeau', Level = 1, Rank = 98, Priority = 70 },
            { Name = 'Dls. Chapeau', Level = 1, Rank = 97, Priority = 70 },
        },
        Legs = {
            { Name = 'Blood Cuisses', Level = 1, Rank = 100, Priority = 70 },
        },
    },
    MDT = {
        Main = {
            { Name = 'Terra\'s Staff', Level = 1, Rank = 100 },
            { Name = 'Earth Staff', Level = 1, Rank = 99 },
        },
        Sub = {
            { Name = 'displaced', Level = 1, Rank = 100 },
        },
        Range = {
            { Name = 'Arco de Velocidad', Level = 1, Rank = 100, Priority = 60 },
        },
        Ammo = {
            { Name = 'displaced', Level = 1, Rank = 100 },
        },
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
            { Name = 'Coral Scale Mail +1', Level = 1, Rank = 100 },
            { Name = 'Cor. Scale Mail +1', Level = 1, Rank = 99 },
            { Name = 'Coral Scale Mail', Level = 1, Rank = 98 },
            { Name = 'Cor. Scale Mail', Level = 1, Rank = 97 },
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
            { Name = 'Hierarch Belt', Level = 1, Rank = 100, Priority = 50 },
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
        Main = { -- 10
            { Name = 'Sapara of Trials', Level = 1, Rank = 100 },
        },
        Sub = { -- 15
            { Name = 'Nms. Shield +1', Level = 1, Rank = 100 },
            { Name = 'Nms. Shield', Level = 1, Rank = 99 },
        },
        Range = {
            { Name = 'Arco de Velocidad', Level = 1, Rank = 100, Priority = 60 },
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
            { Name = 'Arco de Velocidad', Level = 1, Rank = 100, Priority = 60 },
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
            { Name = 'Aurora Mantle +1', Level = 1, Rank = 100, Priority = 50 },
            { Name = 'Aurora Mantle', Level = 1, Rank = 99, Priority = 50 },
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
            { Name = 'Nms. Shield', Level = 1, Rank = 99, Priority = 50 },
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
        Body = { -- 5
            { Name = 'Flora Cotehardie', Level = 1, Rank = 100, Priority = 10 },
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
        Back = { -- 6
            { Name = 'Lightning Mantle', Level = 1, Rank = 100 },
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
            { Name = 'Arco de Velocidad', Level = 1, Rank = 100, Priority = 60 },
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
        Feet = { -- 21
            { Name = 'Blood Greaves', Level = 1, Rank = 100, Priority = 70 },
        },
    },
    WindRes = {
        Main = { -- 10
            { Name = 'Sapara of Trials', Level = 1, Rank = 100 },
        },
        Sub = { -- 15
            { Name = 'Nms. Shield +1', Level = 1, Rank = 100 },
            { Name = 'Nms. Shield', Level = 1, Rank = 99 },
        },
        Range = {
            { Name = 'Arco de Velocidad', Level = 1, Rank = 100, Priority = 60 },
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
            { Name = 'Coral Cuisses +1', Level = 1, Rank = 100 },
            { Name = 'Coral Cuisses', Level = 1, Rank = 99 },
        },
        Feet = { -- 21
            { Name = 'Blood Greaves', Level = 1, Rank = 100, Priority = 70 },
        },
    },
    WaterRes = {
        Main = { -- 9
            { Name = 'Merman\'s Sword', Level = 1, Rank = 100 },
        },
        Sub = { -- 15
            { Name = 'Nms. Shield +1', Level = 1, Rank = 100 },
            { Name = 'Nms. Shield', Level = 1, Rank = 99 },
        },
        Range = {
            { Name = 'Arco de Velocidad', Level = 1, Rank = 100, Priority = 60 },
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

    Precast = {
        Head = {
            { Name = 'Warlock\'s Chapeau +1', Level = 1, Rank = 100, Priority = 50 },
            { Name = 'Wlk. Chapeau +1', Level = 1, Rank = 99, Priority = 50 },
            { Name = 'Warlock\'s Chapeau', Level = 1, Rank = 98, Priority = 50 },
            { Name = 'Wlk. Chapeau', Level = 1, Rank = 97, Priority = 50 },
        },
        Ear1 = {
            { Name = 'Loquac. Earring', Level = 1, Rank = 99, Priority = 50 },
        },
        Body = {
            { Name = 'Duelist\'s Tabard +1', Level = 1, Rank = 100, Priority = 50 },
            { Name = 'Dls. Tabard +1', Level = 1, Rank = 99, Priority = 50 },
            { Name = 'Duelist\'s Tabard', Level = 1, Rank = 98, Priority = 50 },
            { Name = 'Dls. Tabard', Level = 1, Rank = 97, Priority = 50 },
        },
    },
    SIRD = { -- Override sets (Resistance / Evasion) take precedence if in use.
        Main = { -- 25
            { Name = 'Eremite\'s Wand', Level = 1, Rank = 100, Priority = 50 },
        },
        Sub = {
            { Name = 'Genbu\'s Shield', Level = 1, Rank = 100 },
        },
        Range = {
            { Name = 'displaced', Level = 1, Rank = 100 },
        },
        Ammo = {
            { Name = 'Hedgehog Bomb', Level = 1, Rank = 100, Priority = 50 },
        },
        Head = { -- 10
            { Name = 'Nashira Turban', Level = 1, Rank = 100 },
        },
        Neck = { -- 5
            { Name = 'Willpower Torque', Level = 1, Rank = 99 },
        },
        Ear1 = {
            { Name = 'Merman\'s Earring', Level = 1, Rank = 99 },
        },
        Ear2 = { -- 8
            { Name = 'Magnetic Earring', Level = 1, Rank = 99, Priority = 50 },
        },
        Body = { -- 12
            { Name = 'Warlock\'s Tabard +1', Level = 1, Rank = 100, Priority = 50 },
            { Name = 'Wlk. Tabard +1', Level = 1, Rank = 99, Priority = 50 },
            { Name = 'Warlock\'s Tabard', Level = 1, Rank = 98, Priority = 50 },
            { Name = 'Wlk. Tabard', Level = 1, Rank = 97, Priority = 50 },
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
        Waist = { -- 10
            { Name = 'Druid\'s Rope', Level = 1, Rank = 100 },
        },
        Legs = {
            { Name = 'Dst. Subligar +1', Level = 1, Rank = 100 },
            { Name = 'Dst. Subligar', Level = 1, Rank = 99 },
        },
        Feet = { -- 5
            { Name = 'Mountain Gaiters', Level = 1, Rank = 99 },
        },
    },
    SIRD_NIN = {
        Sub = {
            { Name = 'Eremite\'s Wand', Level = 1, Rank = 100, Priority = 50 },
        },
    },
    Haste = {
        Head = {
            { Name = 'Warlock\'s Chapeau +1', Level = 1, Rank = 100, Priority = 50 },
            { Name = 'Wlk. Chapeau +1', Level = 1, Rank = 99, Priority = 50 },
            { Name = 'Warlock\'s Chapeau', Level = 1, Rank = 98, Priority = 50 },
            { Name = 'Wlk. Chapeau', Level = 1, Rank = 97, Priority = 50 },
        },
        Ear1 = {
            { Name = 'Loquac. Earring', Level = 1, Rank = 99, Priority = 50 },
        },
        Body = {
            { Name = 'Duelist\'s Tabard +1', Level = 1, Rank = 100, Priority = 1 },
            { Name = 'Dls. Tabard +1', Level = 1, Rank = 99, Priority = 1 },
            { Name = 'Duelist\'s Tabard', Level = 1, Rank = 98, Priority = 1 },
            { Name = 'Dls. Tabard', Level = 1, Rank = 97, Priority = 1 },
        },
        Hands = {
            { Name = 'Dusk Gloves +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Dusk Gloves', Level = 1, Rank = 99, Priority = 60 },
        },
        Waist = {
            { Name = 'Sonic Belt +1', Level = 1, Rank = 100 },
            { Name = 'Sonic Belt', Level = 1, Rank = 99 },
        },
        Legs = {
            { Name = 'Nashira Seraweels', Level = 1, Rank = 100 },
        },
        Feet = {
            { Name = 'Dusk Ledelsens +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Dusk Ledelsens', Level = 1, Rank = 99, Priority = 60 },
        },
    },
    ConserveMP = {
        Range = {
            { Name = 'displaced', Level = 1, Rank = 100 },
        },
        Ammo = {
            { Name = 'Dream Sand', Level = 1, Rank = 100, Priority = 50 },
        },
        Ear2 = {
            { Name = 'Magnetic Earring', Level = 1, Rank = 99, Priority = 50 },
        },
        Back = {
            { Name = 'Maledictor\'s Shawl', Level = 1, Rank = 100 },
        },
    },

    Hate = { -- Switches to this set when casting Sleep, Blind, Dispel, Bind, Flash and Cures on other players if /hate is toggled on
        Main = {
            { Name = 'Terra\'s Staff', Level = 1, Rank = 100 },
            { Name = 'Earth Staff', Level = 1, Rank = 99 },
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
            { Name = 'Rival Ribbon', Level = 1, Rank = 100, Priority = 50 },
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
            { Name = 'Duelist\'s Tabard +1', Level = 1, Rank = 100, Priority = 50 },
            { Name = 'Dls. Tabard +1', Level = 1, Rank = 99, Priority = 50 },
            { Name = 'Duelist\'s Tabard', Level = 1, Rank = 98, Priority = 50 },
            { Name = 'Dls. Tabard', Level = 1, Rank = 97, Priority = 50 },
        },
        Hands = {
            { Name = 'Dusk Gloves +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Dusk Gloves', Level = 1, Rank = 99, Priority = 60 },
        },
        Ring1 = {
            { Name = 'Mermaid Ring', Level = 1, Rank = 100 },
        },
        Ring2 = {
            { Name = 'Sattva Ring', Level = 1, Rank = 99, Priority = 60 },
        },
        Back = {
            { Name = 'Toreador\'s Cape', Level = 1, Rank = 100 },
        },
        Waist = {
            { Name = 'Warwolf Belt', Level = 1, Rank = 100 },
        },
        Legs = {
            { Name = 'Nashira Seraweels', Level = 1, Rank = 100 },
        },
        Feet = {
            { Name = 'Heroic Boots +1', Level = 1, Rank = 100 },
            { Name = 'Heroic Boots', Level = 1, Rank = 99 },
        },
    },
    Cheat_C3HPDown = { -- 1194
        Main = {
            { Name = 'Terra\'s Staff', Level = 1, Rank = 100 },
            { Name = 'Earth Staff', Level = 1, Rank = 99 },
        },
        Sub = {
            { Name = 'displaced', Level = 1, Rank = 100 },
        },
        Range = {
            { Name = 'Arco de Velocidad', Level = 1, Rank = 100, Priority = 60 },
        },
        Ammo = {
            { Name = 'displaced', Level = 1, Rank = 100 },
        },
        Head = {
            { Name = 'Darksteel Cap +1', Level = 1, Rank = 100 },
            { Name = 'Darksteel Cap', Level = 1, Rank = 99 },
        },
        Neck = {
            { Name = 'Uggalepih Pendant', Level = 1, Rank = 100, Priority = 50 },
        },
        Ear1 = {
            { Name = 'Loquac. Earring', Level = 1, Rank = 99, Priority = 50 },
        },
        Ear2 = {
            { Name = 'Magnetic Earring', Level = 1, Rank = 99, Priority = 50 },
        },
        Body = {
            { Name = 'Warlock\'s Tabard +1', Level = 1, Rank = 100, Priority = 50 },
            { Name = 'Wlk. Tabard +1', Level = 1, Rank = 99, Priority = 50 },
            { Name = 'Warlock\'s Tabard', Level = 1, Rank = 98, Priority = 50 },
            { Name = 'Wlk. Tabard', Level = 1, Rank = 97, Priority = 50 },
        },
        Hands = {
            { Name = 'Dst. Mittens +1', Level = 1, Rank = 100 },
            { Name = 'Dst. Mittens', Level = 1, Rank = 99 },
        },
        Ring1 = {
            { Name = 'Shadow Ring', Level = 1, Rank = 99 },
        },
        Ring2 = {
            { Name = 'Jelly Ring', Level = 1, Rank = 99 },
        },
        Back = {
            { Name = 'Shadow Mantle', Level = 1, Rank = 99 },
        },
        Waist = {
            { Name = 'Hierarch Belt', Level = 1, Rank = 100, Priority = 50 },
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
    Cheat_C4HPDown = { -- 989
        Main = {
            { Name = 'Terra\'s Staff', Level = 1, Rank = 100 },
            { Name = 'Earth Staff', Level = 1, Rank = 99 },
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
            { Name = 'Zenith Crown +1', Level = 1, Rank = 100, Priority = 10 },
            { Name = 'Zenith Crown', Level = 1, Rank = 99, Priority = 10 },
        },
        Neck = {
            { Name = 'Star Necklace', Level = 1, Rank = 100, Priority = 10 },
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
            { Name = 'Zenith Mitts +1', Level = 1, Rank = 100, Priority = 10 },
            { Name = 'Zenith Mitts', Level = 1, Rank = 99, Priority = 10 },
        },
        Ring1 = {
            { Name = 'Shadow Ring', Level = 1, Rank = 99 },
        },
        Ring2 = {
            { Name = 'Serket Ring', Level = 1, Rank = 100, Priority = 10 },
        },
        Back = {
            { Name = 'Shadow Mantle', Level = 1, Rank = 99 },
        },
        Waist = {
            { Name = 'Penitent\'s Rope', Level = 1, Rank = 100, Priority = -10 },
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
    Cheat_HPUp = { -- 1413 (219 / 424) - Note that Cure Power does not cap on C4 when /NIN
        Main = {
            { Name = 'Apollo\'s Staff', Level = 1, Rank = 100 },
            { Name = 'Light Staff', Level = 1, Rank = 99 },
        },
        Sub = {
            { Name = 'displaced', Level = 1, Rank = 100 },
        },
        Range = {
            { Name = 'Arco de Velocidad', Level = 1, Rank = 100, Priority = 60 },
        },
        Ammo = {
            { Name = 'displaced', Level = 1, Rank = 100 },
        },
        Head = {
            { Name = 'Rival Ribbon', Level = 1, Rank = 100, Priority = 50 },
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
            { Name = 'Blood Scale Mail', Level = 1, Rank = 100, Priority = 70 },
        },
        Hands = {
            { Name = 'Feronia\'s Bangles', Level = 1, Rank = 100, Priority = 60 },
        },
        Ring1 = {
            { Name = 'Bomb Queen Ring', Level = 1, Rank = 99 },
        },
        Ring2 = {
            { Name = 'Sattva Ring', Level = 1, Rank = 99, Priority = 60 },
        },
        Back = {
            { Name = 'Toreador\'s Cape', Level = 1, Rank = 100 },
        },
        Waist = {
            { Name = 'Warwolf Belt', Level = 1, Rank = 100 },
        },
        Legs = {
            { Name = 'Dusk Trousers +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Dusk Trousers', Level = 1, Rank = 99, Priority = 60 },
        },
        Feet = {
            { Name = 'Heroic Boots +1', Level = 1, Rank = 100 },
            { Name = 'Heroic Boots', Level = 1, Rank = 99 },
        },
    },

    Cure = {
        Range = {
            { Name = 'displaced', Level = 1, Rank = 100 },
        },
        Ammo = {
            { Name = 'Dream Sand', Level = 1, Rank = 100, Priority = 50 },
        },
        Head = {
            { Name = 'Hydra Beret', Level = 1, Rank = 100 },
        },
        Neck = {
            { Name = 'Promise Badge', Level = 1, Rank = 100, Priority = 60 },
        },
        Ear1 = {
            { Name = 'Novia Earring', Level = 1, Rank = 100 },
        },
        Ear2 = {
            { Name = 'Magnetic Earring', Level = 1, Rank = 99, Priority = 50 },
        },
        Body = {
            { Name = 'Hydra Doublet', Level = 1, Rank = 100, Priority = 50 },
        },
        Hands = {
            { Name = 'Hydra Gloves', Level = 1, Rank = 100 },
        },
        Ring1 = {
            { Name = 'Serene Ring', Level = 1, Rank = 100, Priority = 10 },
        },
        Ring2 = {
            { Name = 'Communion Ring', Level = 1, Rank = 100 },
        },
        Back = {
            { Name = 'Mahatma Cape', Level = 1, Rank = 100, Priority = 50 },
        },
        Waist = {
            { Name = 'Penitent\'s Rope', Level = 1, Rank = 100, Priority = -10 },
        },
        Legs = {
            { Name = 'Hydra Brais', Level = 1, Rank = 100 },
        },
        Feet = {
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
        Body = {
            { Name = 'Duelist\'s Tabard +1', Level = 1, Rank = 100, Priority = 50 },
            { Name = 'Dls. Tabard +1', Level = 1, Rank = 99, Priority = 50 },
            { Name = 'Duelist\'s Tabard', Level = 1, Rank = 98, Priority = 50 },
            { Name = 'Dls. Tabard', Level = 1, Rank = 97, Priority = 50 },
        },
        Back = {
            { Name = 'Altruistic Cape', Level = 1, Rank = 100, Priority = 50 },
        },
        Legs = {
            { Name = 'Warlock\'s Tights +1', Level = 1, Rank = 100, Priority = 50 },
            { Name = 'Wlk. Tights +1', Level = 1, Rank = 99, Priority = 50 },
            { Name = 'Warlock\'s Tights', Level = 1, Rank = 98, Priority = 50 },
            { Name = 'Wlk. Tights', Level = 1, Rank = 97, Priority = 50 },
        },
    },

    Enhancing = {
        Range = {
            { Name = 'displaced', Level = 1, Rank = 100 },
        },
        Ammo = {
            { Name = 'Hedgehog Bomb', Level = 1, Rank = 100, Priority = 50 },
        },
        Head = {
            { Name = 'Warlock\'s Chapeau +1', Level = 1, Rank = 100, Priority = 50 },
            { Name = 'Wlk. Chapeau +1', Level = 1, Rank = 99, Priority = 50 },
            { Name = 'Warlock\'s Chapeau', Level = 1, Rank = 98, Priority = 50 },
            { Name = 'Wlk. Chapeau', Level = 1, Rank = 97, Priority = 50 },
        },
        Neck = {
            { Name = 'Enhancing Torque', Level = 1, Rank = 100 },
        },
        Ear1 = {
            { Name = 'Augment. Earring', Level = 1, Rank = 100 },
        },
        Ear2 = {
            { Name = 'Magnetic Earring', Level = 1, Rank = 99, Priority = 50 },
        },
        Body = {
            { Name = 'Glamor Jupon', Level = 1, Rank = 100 },
        },
        Hands = {
            { Name = 'Duelist\'s Gloves +1', Level = 1, Rank = 100, Priority = 50 },
            { Name = 'Dls. Gloves +1', Level = 1, Rank = 99, Priority = 50 },
            { Name = 'Duelist\'s Gloves', Level = 1, Rank = 98, Priority = 50 },
            { Name = 'Dls. Gloves', Level = 1, Rank = 97, Priority = 50 },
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
            { Name = 'Warlock\'s Tights +1', Level = 1, Rank = 100, Priority = 50 },
            { Name = 'Wlk. Tights +1', Level = 1, Rank = 99, Priority = 50 },
            { Name = 'Warlock\'s Tights', Level = 1, Rank = 98, Priority = 50 },
            { Name = 'Wlk. Tights', Level = 1, Rank = 97, Priority = 50 },
        },
        Feet = {
            { Name = 'Dusk Ledelsens +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Dusk Ledelsens', Level = 1, Rank = 99, Priority = 60 },
        },
    },
    Stoneskin = {
        Main = {
            { Name = 'Eremite\'s Wand', Level = 1, Rank = 100, Priority = 50 },
        },
        Sub = {
            { Name = 'Genbu\'s Shield', Level = 1, Rank = 100 },
        },
        Range = {
            { Name = 'displaced', Level = 1, Rank = 100 },
        },
        Ammo = {
            { Name = 'Dream Sand', Level = 1, Rank = 100, Priority = 50 },
        },
        Neck = {
            { Name = 'Stone Gorget', Level = 1, Rank = 100 },
        },
        Ear1 = {
            { Name = 'Loquac. Earring', Level = 1, Rank = 99, Priority = 50 },
        },
        Body = {
            { Name = 'Blood Scale Mail', Level = 1, Rank = 100, Priority = 70 },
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
            { Name = 'Shadow Mantle', Level = 1, Rank = 99 },
        },
    },
    Spikes = {
        Range = {
            { Name = 'displaced', Level = 1, Rank = 100 },
        },
        Ammo = {
            { Name = 'Phtm. Tathlum', Level = 1, Rank = 100, Priority = 50 },
        },
        Head = {
            { Name = 'Warlock\'s Chapeau +1', Level = 1, Rank = 100, Priority = 50 },
            { Name = 'Wlk. Chapeau +1', Level = 1, Rank = 99, Priority = 50 },
            { Name = 'Warlock\'s Chapeau', Level = 1, Rank = 98, Priority = 50 },
            { Name = 'Wlk. Chapeau', Level = 1, Rank = 97, Priority = 50 },
        },
        Neck = {
            { Name = 'Enhancing Torque', Level = 1, Rank = 100 },
        },
        Ear1 = {
            { Name = 'Novio Earring', Level = 1, Rank = 100 },
        },
        Ear2 = {
            { Name = 'Moldavite Earring', Level = 1, Rank = 100 },
        },
        Body = {
            { Name = 'Blood Scale Mail', Level = 1, Rank = 100, Priority = 70 },
        },
        Hands = {
            { Name = 'Duelist\'s Gloves +1', Level = 1, Rank = 100, Priority = 50 },
            { Name = 'Dls. Gloves +1', Level = 1, Rank = 99, Priority = 50 },
            { Name = 'Duelist\'s Gloves', Level = 1, Rank = 98, Priority = 50 },
            { Name = 'Dls. Gloves', Level = 1, Rank = 97, Priority = 50 },
        },
        Ring1 = {
            { Name = 'Snow Ring', Level = 1, Rank = 100 },
        },
        Ring2 = {
            { Name = 'Omniscient Ring', Level = 1, Rank = 100 },
        },
        Back = {
            { Name = 'Merciful Cape', Level = 1, Rank = 100, Priority = 50 },
        },
        Waist = {
            { Name = 'Penitent\'s Rope', Level = 1, Rank = 100, Priority = -10 },
        },
        Legs = {
            { Name = 'Warlock\'s Tights +1', Level = 1, Rank = 100, Priority = 50 },
            { Name = 'Wlk. Tights +1', Level = 1, Rank = 99, Priority = 50 },
            { Name = 'Warlock\'s Tights', Level = 1, Rank = 98, Priority = 50 },
            { Name = 'Wlk. Tights', Level = 1, Rank = 97, Priority = 50 },
        },
        Feet = {
            { Name = 'Duelist\'s Boots +1', Level = 1, Rank = 100, Priority = 50 },
            { Name = 'Dls. Boots +1', Level = 1, Rank = 99, Priority = 50 },
            { Name = 'Duelist\'s Boots', Level = 1, Rank = 98, Priority = 50 },
            { Name = 'Dls. Boots', Level = 1, Rank = 97, Priority = 50 },
        },
    },

    Enfeebling = {
        Head = {
            { Name = 'Duelist\'s Chapeau +1', Level = 1, Rank = 100, Priority = 70 },
            { Name = 'Dls. Chapeau +1', Level = 1, Rank = 99, Priority = 70 },
            { Name = 'Duelist\'s Chapeau', Level = 1, Rank = 98, Priority = 70 },
            { Name = 'Dls. Chapeau', Level = 1, Rank = 97, Priority = 70 },
        },
        Body = {
            { Name = 'Blood Scale Mail', Level = 1, Rank = 100, Priority = 70 },
        },
        Hands = {
            { Name = 'Nashira Gages', Level = 1, Rank = 100 },
        },
        Back = {
            { Name = 'Prism Cape', Level = 1, Rank = 100, Priority = 70 },
        },
        Waist = {
            { Name = 'Penitent\'s Rope', Level = 1, Rank = 100, Priority = -10 },
        },
        Legs = {
            { Name = 'Mahatma Slops', Level = 1, Rank = 100 },
        },
        Feet = {
            { Name = 'Nashira Crackows', Level = 1, Rank = 100 },
        },
    },
    EnfeeblingMND = {
        Range = {
            { Name = 'displaced', Level = 1, Rank = 100 },
        },
        Ammo = {
            { Name = 'Hedgehog Bomb', Level = 1, Rank = 100, Priority = 50 },
        },
        Head = {
            { Name = 'Maat\'s Cap', Level = 1, Rank = 100 },
        },
        Neck = {
            { Name = 'Promise Badge', Level = 1, Rank = 100, Priority = 60 },
        },
        Ear1 = {
            { Name = 'Cmn. Earring', Level = 1, Rank = 100 },
        },
        Ear2 = {
            { Name = 'Cmn. Earring', Level = 1, Rank = 100 },
        },
        Hands = {
            { Name = 'Devotee\'s Mitts +1', Level = 1, Rank = 100, Priority = 50 },
            { Name = 'Dvt. Mitts +1', Level = 1, Rank = 99, Priority = 50 },
            { Name = 'Devotee\'s Mitts', Level = 1, Rank = 98, Priority = 50 },
        },
        Ring1 = {
            { Name = 'Aqua Ring', Level = 1, Rank = 100 },
        },
        Ring2 = {
            { Name = 'Communion Ring', Level = 1, Rank = 100 },
        },
        Feet = {
            { Name = 'Mahatma Pigaches', Level = 1, Rank = 100, Priority = 10 },
        },
    },
    EnfeeblingINT = {
        Range = {
            { Name = 'displaced', Level = 1, Rank = 100 },
        },
        Ammo = {
            { Name = 'Phtm. Tathlum', Level = 1, Rank = 100, Priority = 50 },
        },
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
        Hands = {
            { Name = 'Mahatma Cuffs', Level = 1, Rank = 100, Priority = 10 },
        },
        Ring1 = {
            { Name = 'Snow Ring', Level = 1, Rank = 100 },
        },
        Ring2 = {
            { Name = 'Omniscient Ring', Level = 1, Rank = 100 },
        },
        Feet = {
            { Name = 'Wise Pigaches +1', Level = 1, Rank = 100 },
            { Name = 'Wise Pigaches', Level = 1, Rank = 99 },
        },
    },
    EnfeeblingACC = {
        Head = {
            { Name = 'Duelist\'s Chapeau +1', Level = 1, Rank = 100, Priority = 70 },
            { Name = 'Dls. Chapeau +1', Level = 1, Rank = 99, Priority = 70 },
            { Name = 'Duelist\'s Chapeau', Level = 1, Rank = 98, Priority = 70 },
            { Name = 'Dls. Chapeau', Level = 1, Rank = 97, Priority = 70 },
        },
        Neck = {
            { Name = 'Enfeebling Torque', Level = 1, Rank = 100 },
        },
        Ear2 = {
            { Name = 'Enfeebling Earring', Level = 1, Rank = 100 },
        },
        Body = {
            { Name = 'Warlock\'s Tabard +1', Level = 1, Rank = 100, Priority = 50 },
            { Name = 'Wlk. Tabard +1', Level = 1, Rank = 99, Priority = 50 },
            { Name = 'Warlock\'s Tabard', Level = 1, Rank = 98, Priority = 50 },
            { Name = 'Wlk. Tabard', Level = 1, Rank = 97, Priority = 50 },
        },
        Hands = {
            { Name = 'Nashira Gages', Level = 1, Rank = 100 },
        },
        Back = {
            { Name = 'Altruistic Cape', Level = 1, Rank = 100, Priority = 50 },
        },
        Legs = {
            { Name = 'Nashira Seraweels', Level = 1, Rank = 100 },
        },
    },

    Banish = {},
    Dark = {
        Range = {
            { Name = 'displaced', Level = 1, Rank = 100 },
        },
        Ammo = {
            { Name = 'Phtm. Tathlum', Level = 1, Rank = 100, Priority = 50 },
        },
        Head = {
            { Name = 'Nashira Turban', Level = 1, Rank = 100 },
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
            { Name = 'Nashira Manteel', Level = 1, Rank = 100 },
        },
        Hands = {
            { Name = 'Blood Fng. Gnt.', Level = 1, Rank = 100, Priority = 70 },
        },
        Ring1 = {
            { Name = 'Snow Ring', Level = 1, Rank = 100 },
        },
        Ring2 = {
            { Name = 'Omniscient Ring', Level = 1, Rank = 100 },
        },
        Back = {
            { Name = 'Merciful Cape', Level = 1, Rank = 100, Priority = 50 },
        },
        Waist = {
            { Name = 'Penitent\'s Rope', Level = 1, Rank = 100, Priority = -10 },
        },
        Legs = {
            { Name = 'Mahatma Slops', Level = 1, Rank = 100 },
        },
        Feet = {
            { Name = 'Nashira Crackows', Level = 1, Rank = 100 },
        },
    },

    Nuke = {
        Range = {
            { Name = 'displaced', Level = 1, Rank = 100 },
        },
        Ammo = {
            { Name = 'Phtm. Tathlum', Level = 1, Rank = 100, Priority = 50 },
        },
        Head = {
            { Name = 'Warlock\'s Chapeau +1', Level = 1, Rank = 100, Priority = 50 },
            { Name = 'Wlk. Chapeau +1', Level = 1, Rank = 99, Priority = 50 },
            { Name = 'Warlock\'s Chapeau', Level = 1, Rank = 98, Priority = 50 },
            { Name = 'Wlk. Chapeau', Level = 1, Rank = 97, Priority = 50 },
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
            { Name = 'Blood Scale Mail', Level = 1, Rank = 100, Priority = 70 },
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
        Back = {
            { Name = 'Prism Cape', Level = 1, Rank = 100, Priority = 70 },
        },
        Waist = {
            { Name = 'Penitent\'s Rope', Level = 1, Rank = 100, Priority = -10 },
        },
        Legs = {
            { Name = 'Mahatma Slops', Level = 1, Rank = 100 },
        },
        Feet = {
            { Name = 'Duelist\'s Boots +1', Level = 1, Rank = 100, Priority = 50 },
            { Name = 'Dls. Boots +1', Level = 1, Rank = 99, Priority = 50 },
            { Name = 'Duelist\'s Boots', Level = 1, Rank = 98, Priority = 50 },
            { Name = 'Dls. Boots', Level = 1, Rank = 97, Priority = 50 },
        },
    },
    NukeACC = {
        Neck = {
            { Name = 'Elemental Torque', Level = 1, Rank = 100 },
        },
        Back = {
            { Name = 'Merciful Cape', Level = 1, Rank = 100, Priority = 50 },
        },
        Legs = {
            { Name = 'Duelist\'s Tights +1', Level = 1, Rank = 100, Priority = 50 },
            { Name = 'Dls. Tights +1', Level = 1, Rank = 99, Priority = 50 },
            { Name = 'Duelist\'s Tights', Level = 1, Rank = 98, Priority = 50 },
            { Name = 'Dls. Tights', Level = 1, Rank = 97, Priority = 50 },
        },
        Feet = {
            { Name = 'Nashira Crackows', Level = 1, Rank = 100 },
        },
    },
    NukeDOT = {
        Neck = {
            { Name = 'Elemental Torque', Level = 1, Rank = 100 },
        },
        Ear1 = {
            { Name = 'Elemental Earring', Level = 1, Rank = 100 },
        },
        Ear2 = {
            { Name = 'Omn. Earring', Level = 1, Rank = 100 },
        },
        Hands = {
            { Name = 'Mahatma Cuffs', Level = 1, Rank = 100, Priority = 10 },
        },
        Back = {
            { Name = 'Merciful Cape', Level = 1, Rank = 100, Priority = 50 },
        },
        Legs = {
            { Name = 'Duelist\'s Tights +1', Level = 1, Rank = 100, Priority = 10 },
            { Name = 'Dls. Tights +1', Level = 1, Rank = 99, Priority = 10 },
            { Name = 'Duelist\'s Tights', Level = 1, Rank = 98, Priority = 10 },
            { Name = 'Dls. Tights', Level = 1, Rank = 97, Priority = 10 },
        },
        Feet = {
            { Name = 'Nashira Crackows', Level = 1, Rank = 100 },
        },
    },

    Convert = { -- Type /vert to equip this set and /lock your gear at the same time.
        Main = {
            { Name = 'Apollo\'s Staff', Level = 1, Rank = 100 },
            { Name = 'Light Staff', Level = 1, Rank = 99 },
        },
        Sub = {
            { Name = 'displaced', Level = 1, Rank = 100 },
        },
        Range = {
            { Name = 'displaced', Level = 1, Rank = 100 },
        },
        Ammo = {
            { Name = 'Hedgehog Bomb', Level = 1, Rank = 100, Priority = 50 },
        },
        Head = {
            { Name = 'Faerie Hairpin', Level = 1, Rank = 100, Priority = 30 },
        },
        Neck = {
            { Name = 'Uggalepih Pendant', Level = 1, Rank = 100, Priority = 50 },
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
            { Name = 'Zenith Mitts +1', Level = 1, Rank = 100, Priority = 10 },
            { Name = 'Zenith Mitts', Level = 1, Rank = 99, Priority = 10 },
        },
        Ring1 = {
            { Name = 'Serket Ring', Level = 1, Rank = 100, Priority = 10 },
        },
        Ring2 = {
            { Name = 'Vivian Ring', Level = 1, Rank = 100, Priority = 10 },
        },
        Back = {
            { Name = 'Mahatma Cape', Level = 1, Rank = 100, Priority = 50 },
        },
        Waist = {
            { Name = 'Hierarch Belt', Level = 1, Rank = 100, Priority = 50 },
        },
        Legs = {
            { Name = 'Blood Cuisses', Level = 1, Rank = 100, Priority = 70 },
        },
        Feet = {
            { Name = 'Blood Greaves', Level = 1, Rank = 100, Priority = 70 },
        },
    },
    ConvertOOR = { -- Out of Region Convert Set. Since this uses /lac set, the full set must be supplied.
        Main = {
            { Name = 'Apollo\'s Staff', Level = 1, Rank = 100 },
            { Name = 'Light Staff', Level = 1, Rank = 99 },
        },
        Sub = {
            { Name = 'displaced', Level = 1, Rank = 100 },
        },
        Range = {
            { Name = 'displaced', Level = 1, Rank = 100 },
        },
        Ammo = {
            { Name = 'Hedgehog Bomb', Level = 1, Rank = 100, Priority = 50 },
        },
        Head = {
            { Name = 'Faerie Hairpin', Level = 1, Rank = 100, Priority = 30 },
        },
        Neck = {
            { Name = 'Rep.Gold Medal', Level = 1, Rank = 100, Priority = 50 },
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
            { Name = 'Zenith Mitts +1', Level = 1, Rank = 100, Priority = 10 },
            { Name = 'Zenith Mitts', Level = 1, Rank = 99, Priority = 10 },
        },
        Ring1 = {
            { Name = 'Serket Ring', Level = 1, Rank = 100, Priority = 10 },
        },
        Ring2 = {
            { Name = 'Vivian Ring', Level = 1, Rank = 100, Priority = 10 },
        },
        Back = {
            { Name = 'Mahatma Cape', Level = 1, Rank = 100, Priority = 50 },
        },
        Waist = {
            { Name = 'Hierarch Belt', Level = 1, Rank = 100, Priority = 50 },
        },
        Legs = {
            { Name = 'Blood Cuisses', Level = 1, Rank = 100, Priority = 70 },
        },
        Feet = {
            { Name = 'Blood Greaves', Level = 1, Rank = 100, Priority = 70 },
        },
    },

    Stun = {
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
        Head = {
            { Name = 'Warlock\'s Chapeau +1', Level = 1, Rank = 100, Priority = 50 },
            { Name = 'Wlk. Chapeau +1', Level = 1, Rank = 99, Priority = 50 },
            { Name = 'Warlock\'s Chapeau', Level = 1, Rank = 98, Priority = 50 },
            { Name = 'Wlk. Chapeau', Level = 1, Rank = 97, Priority = 50 },
        },
        Neck = {
            { Name = 'Dark Torque', Level = 1, Rank = 100 },
        },
        Ear1 = {
            { Name = 'Loquac. Earring', Level = 1, Rank = 99, Priority = 50 },
        },
        Ear2 = {
            { Name = 'Dark Earring', Level = 1, Rank = 100 },
        },
        Body = {
            { Name = 'Duelist\'s Tabard +1', Level = 1, Rank = 100, Priority = 50 },
            { Name = 'Dls. Tabard +1', Level = 1, Rank = 99, Priority = 50 },
            { Name = 'Duelist\'s Tabard', Level = 1, Rank = 98, Priority = 50 },
            { Name = 'Dls. Tabard', Level = 1, Rank = 97, Priority = 50 },
        },
        Hands = {
            { Name = 'Dusk Gloves +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Dusk Gloves', Level = 1, Rank = 99, Priority = 60 },
        },
        Ring1 = {
            { Name = 'Snow Ring', Level = 1, Rank = 100 },
        },
        Ring2 = {
            { Name = 'Omniscient Ring', Level = 1, Rank = 100 },
        },
        Back = {
            { Name = 'Merciful Cape', Level = 1, Rank = 100, Priority = 50 },
        },
        Waist = {
            { Name = 'Sonic Belt +1', Level = 1, Rank = 100 },
            { Name = 'Sonic Belt', Level = 1, Rank = 99 },
        },
        Legs = {
            { Name = 'Nashira Seraweels', Level = 1, Rank = 100 },
        },
        Feet = {
            { Name = 'Dusk Ledelsens +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Dusk Ledelsens', Level = 1, Rank = 99, Priority = 60 },
        },
    },
    StunACC = { -- You can also type /csstun to equip this set and /lock your gear at the same time if you have a tinfoil hat. Since this uses /lac set, the full set must be supplied.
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
        Head = {
            { Name = 'Nashira Turban', Level = 1, Rank = 100 },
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
            { Name = 'Nashira Manteel', Level = 1, Rank = 100 },
        },
        Hands = {
            { Name = 'Blood Fng. Gnt.', Level = 1, Rank = 100, Priority = 70 },
        },
        Ring1 = {
            { Name = 'Snow Ring', Level = 1, Rank = 100 },
        },
        Ring2 = {
            { Name = 'Omniscient Ring', Level = 1, Rank = 100 },
        },
        Back = {
            { Name = 'Merciful Cape', Level = 1, Rank = 100, Priority = 50 },
        },
        Waist = {
            { Name = 'Penitent\'s Rope', Level = 1, Rank = 100, Priority = -10 },
        },
        Legs = {
            { Name = 'Mahatma Slops', Level = 1, Rank = 100 },
        },
        Feet = {
            { Name = 'Wise Pigaches +1', Level = 1, Rank = 100 },
            { Name = 'Wise Pigaches', Level = 1, Rank = 99 },
        },
    },

    TP = { -- 1253
        Head = {
            { Name = 'Nashira Turban', Level = 1, Rank = 100 },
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
            { Name = 'Nashira Manteel', Level = 1, Rank = 100 },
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
            { Name = 'Forager\'s Mantle', Level = 1, Rank = 99 },
        },
        Waist = {
            { Name = 'Sonic Belt +1', Level = 1, Rank = 100 },
            { Name = 'Sonic Belt', Level = 1, Rank = 99 },
        },
        Legs = {
            { Name = 'Nashira Seraweels', Level = 1, Rank = 100 },
        },
        Feet = {
            { Name = 'Dusk Ledelsens +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Dusk Ledelsens', Level = 1, Rank = 99, Priority = 60 },
        },
    },
    TP_Mjollnir_Haste = {},
    TP_HighAcc = { -- 1224
        Head = {
            { Name = 'Optical Hat', Level = 1, Rank = 99 },
        },
        Body = {
            { Name = 'Scorpion Harness +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Scp. Harness +1', Level = 1, Rank = 99, Priority = 60 },
            { Name = 'Scorpion Harness', Level = 1, Rank = 98, Priority = 60 },
            { Name = 'Scp. Harness', Level = 1, Rank = 97, Priority = 60 },
        },
        Hands = {
            { Name = 'Hydra Gloves', Level = 1, Rank = 100 },
        },
        Waist = {
            { Name = 'Life Belt', Level = 1, Rank = 99 },
        },
        Legs = {
            { Name = 'Hydra Brais', Level = 1, Rank = 100 },
        },
        Feet = {
            { Name = 'Hydra Gaiters', Level = 1, Rank = 100 },
        },
    },
    TP_NIN = {
        Ear1 = {
            { Name = 'Stealth Earring', Level = 1, Rank = 99 },
        },
    },

    Weapon_Loadout_1 = {
        Main = {
            { Name = 'Martial Knife', Level = 1, Rank = 100 },
        },
        Sub = {
            { Name = 'Octave Club', Level = 1, Rank = 100 },
        },
        Range = {
            { Name = 'Lightning Bow +1', Level = 1, Rank = 100 },
            { Name = 'Lightning Bow', Level = 1, Rank = 99 },
        },
        Ammo = {
            { Name = 'displaced', Level = 1, Rank = 100 },
        },
    },
    Weapon_Loadout_2 = {
        Main = {
            { Name = 'Blau Dolch', Level = 1, Rank = 100 },
        },
        Sub = {
            { Name = 'Octave Club', Level = 1, Rank = 100 },
        },
        Range = {
            { Name = 'Lightning Bow +1', Level = 1, Rank = 100 },
            { Name = 'Lightning Bow', Level = 1, Rank = 99 },
        },
        Ammo = {
            { Name = 'displaced', Level = 1, Rank = 100 },
        },
    },
    Weapon_Loadout_3 = {},

    WS = {
        Head = {
            { Name = 'Maat\'s Cap', Level = 1, Rank = 100 },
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
            { Name = 'Assault Jerkin', Level = 1, Rank = 100, Priority = -20 },
        },
        Hands = {
            { Name = 'Tarasque Mitts +1', Level = 1, Rank = 100 },
            { Name = 'Tarasque Mitts', Level = 1, Rank = 99 },
        },
        Ring1 = {
            { Name = 'Toreador\'s Ring', Level = 1, Rank = 99, Priority = 60 },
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
            { Name = 'Dusk Trousers +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Dusk Trousers', Level = 1, Rank = 99, Priority = 60 },
        },
        Feet = {
            { Name = 'Rutter Sabatons', Level = 1, Rank = 100 },
        },
    },
    WS_Evisceration = {
        Neck = {
            { Name = 'Love Torque', Level = 1, Rank = 100 },
        },
        Hands = {
            { Name = 'Warlock\'s Gloves +1', Level = 1, Rank = 100, Priority = 50 },
            { Name = 'Wlk. Gloves +1', Level = 1, Rank = 99, Priority = 50 },
            { Name = 'Warlock\'s Gloves', Level = 1, Rank = 98, Priority = 50 },
            { Name = 'Wlk. Gloves', Level = 1, Rank = 97, Priority = 50 },
        },
        Ring2 = {
            { Name = 'Adroit Ring', Level = 1, Rank = 100 },
        },
        Legs = {
            { Name = 'Duelist\'s Tights +1', Level = 1, Rank = 100, Priority = 50 },
            { Name = 'Dls. Tights +1', Level = 1, Rank = 99, Priority = 50 },
            { Name = 'Duelist\'s Tights', Level = 1, Rank = 98, Priority = 50 },
            { Name = 'Dls. Tights', Level = 1, Rank = 97, Priority = 50 },
        },
        Feet = {
            { Name = 'Blood Greaves', Level = 1, Rank = 100, Priority = 70 },
        },
    },
    WS_Vorpal = {
        Neck = {
            { Name = 'Fortitude Torque', Level = 1, Rank = 100 },
        },
    },
    WS_Savage = {
        Neck = {
            { Name = 'Soil Gorget', Level = 1, Rank = 100 },
        },
        Hands = {
            { Name = 'Alkyoneus\'s Brc.', Level = 1, Rank = 99, Priority = 60 },
        },
        Feet = {
            { Name = 'Ogre Ledelsens +1', Level = 1, Rank = 100, Priority = 50 },
            { Name = 'Ogre Ledelsens', Level = 1, Rank = 99, Priority = 50 },
        },
    },
    WS_HighAcc = {
        Body = {
            { Name = 'Scorpion Harness +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Scp. Harness +1', Level = 1, Rank = 99, Priority = 60 },
            { Name = 'Scorpion Harness', Level = 1, Rank = 98, Priority = 60 },
            { Name = 'Scp. Harness', Level = 1, Rank = 97, Priority = 60 },
        },
        Hands = {
            { Name = 'Hydra Gloves', Level = 1, Rank = 100 },
        },
        Ring2 = {
            { Name = 'Toreador\'s Ring', Level = 1, Rank = 99, Priority = 60 },
        },
        Waist = {
            { Name = 'Life Belt', Level = 1, Rank = 99 },
        },
        Legs = {
            { Name = 'Hydra Brais', Level = 1, Rank = 100 },
        },
        Feet = {
            { Name = 'Hydra Gaiters', Level = 1, Rank = 100 },
        },
    },
    WS_MercyStroke = {
        Neck = {
            { Name = 'Soil Gorget', Level = 1, Rank = 100 },
        },
        Ear2 = {
            { Name = 'Triumph Earring', Level = 1, Rank = 100 },
        },
        Body = {
            { Name = 'Assault Jerkin', Level = 1, Rank = 100, Priority = -20 },
        },
        Hands = {
            { Name = 'Alkyoneus\'s Brc.', Level = 1, Rank = 99, Priority = 60 },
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
        Legs = {
            { Name = 'Dusk Trousers +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Dusk Trousers', Level = 1, Rank = 99, Priority = 60 },
        },
        Feet = {
            { Name = 'Rutter Sabatons', Level = 1, Rank = 100 },
        },
    },
    WS_KnightsOfRound = {
        Neck = {
            { Name = 'Light Gorget', Level = 1, Rank = 100 },
        },
        Ear2 = {
            { Name = 'Triumph Earring', Level = 1, Rank = 100 },
        },
        Body = {
            { Name = 'Assault Jerkin', Level = 1, Rank = 100, Priority = -20 },
        },
        Hands = {
            { Name = 'Alkyoneus\'s Brc.', Level = 1, Rank = 99, Priority = 60 },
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
        Legs = {
            { Name = 'Dusk Trousers +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Dusk Trousers', Level = 1, Rank = 99, Priority = 60 },
        },
        Feet = {
            { Name = 'Ogre Ledelsens +1', Level = 1, Rank = 100, Priority = 50 },
            { Name = 'Ogre Ledelsens', Level = 1, Rank = 99, Priority = 50 },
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
            { Name = 'Blood Scale Mail', Level = 1, Rank = 100, Priority = 70 },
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
        Back = {
            { Name = 'Prism Cape', Level = 1, Rank = 100, Priority = 70 },
        },
        Waist = {
            { Name = 'Penitent\'s Rope', Level = 1, Rank = 100, Priority = -10 },
        },
        Legs = {
            { Name = 'Mahatma Slops', Level = 1, Rank = 100 },
        },
        Feet = {
            { Name = 'Duelist\'s Boots +1', Level = 1, Rank = 100, Priority = 50 },
            { Name = 'Dls. Boots +1', Level = 1, Rank = 99, Priority = 50 },
            { Name = 'Duelist\'s Boots', Level = 1, Rank = 98, Priority = 50 },
            { Name = 'Dls. Boots', Level = 1, Rank = 97, Priority = 50 },
        },
    },
    WS_EnergySteal = {
        Head = {
            { Name = 'Maat\'s Cap', Level = 1, Rank = 100 },
        },
        Neck = {
            { Name = 'Promise Badge', Level = 1, Rank = 100, Priority = 60 },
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
            { Name = 'Devotee\'s Mitts +1', Level = 1, Rank = 100, Priority = 50 },
            { Name = 'Dvt. Mitts +1', Level = 1, Rank = 99, Priority = 50 },
            { Name = 'Devotee\'s Mitts', Level = 1, Rank = 98, Priority = 50 },
        },
        Ring1 = {
            { Name = 'Aqua Ring', Level = 1, Rank = 100 },
        },
        Ring2 = {
            { Name = 'Communion Ring', Level = 1, Rank = 100 },
        },
        Back = {
            { Name = 'Prism Cape', Level = 1, Rank = 100, Priority = 70 },
        },
        Waist = {
            { Name = 'Penitent\'s Rope', Level = 1, Rank = 100, Priority = -10 },
        },
        Legs = {
            { Name = 'Mahatma Slops', Level = 1, Rank = 100 },
        },
        Feet = {
            { Name = 'Mahatma Pigaches', Level = 1, Rank = 100, Priority = 10 },
        },
    },
    WS_SpiritsWithin = {},

    FencersRingHPDown = { -- Set to force HP to or below fencersRingMaxHP -- 929
        Head = {
            { Name = 'Zenith Crown +1', Level = 1, Rank = 100, Priority = 10 },
            { Name = 'Zenith Crown', Level = 1, Rank = 99, Priority = 10 },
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
            { Name = 'Zenith Mitts +1', Level = 1, Rank = 100, Priority = 10 },
            { Name = 'Zenith Mitts', Level = 1, Rank = 99, Priority = 10 },
        },
        Ring1 = {
            { Name = 'Shadow Ring', Level = 1, Rank = 99 },
        },
        Ring2 = {
            { Name = 'Serket Ring', Level = 1, Rank = 100, Priority = 10 },
        },
        Back = {
            { Name = 'Umbra Cape', Level = 1, Rank = 100 },
        },
        Waist = {
            { Name = 'Penitent\'s Rope', Level = 1, Rank = 100, Priority = -10 },
        },
        Legs = {
            { Name = 'Dst. Subligar +1', Level = 1, Rank = 100 },
            { Name = 'Dst. Subligar', Level = 1, Rank = 99 },
        },
        Feet = {
            { Name = 'Mahatma Pigaches', Level = 1, Rank = 100, Priority = 10 },
        },
    },

    Preshot = {}, -- This set is pointless until ToAU+ when Snapshot on equipment is available
    Ranged = {},

    LockSet1 = {},
    LockSet2 = {},
    LockSet3 = {},

    VileElixir = {
        Main = {
            { Name = 'Terra\'s Staff', Level = 1, Rank = 100 },
            { Name = 'Earth Staff', Level = 1, Rank = 99 },
        },
        Sub = {
            { Name = 'displaced', Level = 1, Rank = 100 },
        },
        Range = {
            { Name = 'displaced', Level = 1, Rank = 100 },
        },
        Ammo = {
            { Name = 'Hedgehog Bomb', Level = 1, Rank = 100, Priority = 50 },
        },
        Head = {
            { Name = 'Faerie Hairpin', Level = 1, Rank = 100, Priority = 30 },
        },
        Neck = {
            { Name = 'Uggalepih Pendant', Level = 1, Rank = 100, Priority = 50 },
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
            { Name = 'Zenith Mitts +1', Level = 1, Rank = 100, Priority = 10 },
            { Name = 'Zenith Mitts', Level = 1, Rank = 99, Priority = 10 },
        },
        Ring1 = {
            { Name = 'Serket Ring', Level = 1, Rank = 100, Priority = 10 },
        },
        Ring2 = {
            { Name = 'Vivian Ring', Level = 1, Rank = 100, Priority = 10 },
        },
        Back = {
            { Name = 'Mahatma Cape', Level = 1, Rank = 100, Priority = 50 },
        },
        Waist = {
            { Name = 'Hierarch Belt', Level = 1, Rank = 100, Priority = 50 },
        },
        Legs = {
            { Name = 'Blood Cuisses', Level = 1, Rank = 100, Priority = 70 },
        },
        Feet = {
            { Name = 'Blood Greaves', Level = 1, Rank = 100, Priority = 70 },
        },
    },

    NukeExtra = {},
    StoneskinExtra = {},
    PhalanxExtra = {},
    MB = {},

    WeaponBash = {
        Main = {
            { Name = 'Terra\'s Staff', Level = 1, Rank = 100 },
            { Name = 'Earth Staff', Level = 1, Rank = 99 },
        },
    },
}

profile.SetMacroBook = function()
    AshitaCore:GetChatManager():QueueCommand(1, '/macro book 2')
    AshitaCore:GetChatManager():QueueCommand(1, '/macro set 1')
end

--[[
--------------------------------
Everything below can be ignored.
--------------------------------
]]

gcmage = gFunc.LoadFile('common\\gcmage.lua')

sets.blue_cotehardie = blue_cotehardie
sets.blue_cotehardie_plus_one = blue_cotehardie_plus_one
sets.dilation_ring = dilation_ring
sets.tp_fencers_ring = tp_fencers_ring
sets.resentment_cape_override = resentment_cape_override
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

-- Without /NIN you can't dual wield, so skip 1h weapons in Sub (Sub is normally 'displaced' for RDM; /NIN allows 1h weapons)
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

-- Rebuilds every tiered set (DT, MDT, Nuke, Enfeebling, TP, WS_*, staves/obis, ...) from the best tier you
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

local nextFencersRingCheck = 0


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
    local action = gData.GetAction()

    gFunc.EquipSet(sets.WS)
    gcmage.DoFenrirsEarring()

    if (action.Name == 'Evisceration') then
        gFunc.EquipSet(sets.WS_Evisceration)
    elseif (action.Name == 'Vorpal Blade') then
        gFunc.EquipSet(sets.WS_Vorpal)
    elseif (action.Name == 'Savage Blade') then
        gFunc.EquipSet(sets.WS_Savage)
    end

    if (gcdisplay.GetCycle('TP') == 'HighAcc') then
        gFunc.EquipSet('WS_HighAcc')
    end

    if (action.Name == 'Mercy Stroke') then
        gFunc.EquipSet(sets.WS_MercyStroke)
    elseif (action.Name == 'Knights of Round') then
        gFunc.EquipSet(sets.WS_KnightsOfRound)
    elseif (action.Name == 'Cyclone') then
        gFunc.EquipSet(sets.WS_Cyclone)
        local player = gData.GetPlayer()
        if (player.MPP < 51) then
            gFunc.EquipSet('uggalepih_pendant')
        end
    elseif (action.Name == 'Energy Steal') then
        gFunc.EquipSet(sets.WS_EnergySteal)
    elseif (action.Name == 'Spirits Within') then
        gFunc.EquipSet(sets.WS_SpiritsWithin)
    end
end

profile.OnLoad = function()
    RefreshTierSets(true)
    if (not gcinclude.horizon_safe_mode) then
        gcinclude.SetAlias(T{'fring'})
        gcdisplay.CreateToggle('F-Ring', fencersRingForced)
    end

    gcmage.Load(310)
    profile.SetMacroBook()
end

profile.OnUnload = function()
    gcmage.Unload()

    if (not gcinclude.horizon_safe_mode) then
        gcinclude.ClearAlias(T{'fring'})
    end
end

profile.HandleCommand = function(args)
    RefreshTierSets()
    if (args[1] == 'fring') then
        gcdisplay.AdvanceToggle('F-Ring')
        gcinclude.Message('Fencer\'s Ring', gcdisplay.GetToggle('F-Ring'))
    else
        gcmage.DoCommands(args, sets)
    end

    if (args[1] == 'horizonmode') then
        profile.HandleDefault()
    end
end

profile.HandleDefault = function()
    RefreshTierSets()
    -- Equip the level-sync-aware idle gear first, then let gcmage layer
    -- everything else (max MP, town, DT, etc.) on top of it.
    local myLevel = AshitaCore:GetMemoryManager():GetPlayer():GetMainJobLevel()
    local levelIdle
    if (gcdisplay.IdleSet == 'Alternate') then
        levelIdle = GetLevelIdleALT(myLevel)
    else
        levelIdle = GetLevelIdle(myLevel)
    end
    gFunc.EquipSet(levelIdle)

    -- At/above weapon_override_below_level Idle_Priority leaves Main/Sub alone, so keep the
    -- original idle staff + grip (Dark Staff / Raptor Strap +1). Weapon loadouts / TP sets applied below still win.
    if (myLevel >= weapon_override_below_level) then
        gFunc.EquipSet('idle_staff')
    end

    local player = gData.GetPlayer()
    if (not gcinclude.horizon_safe_mode) then
        if (gcdisplay.GetToggle('F-Ring') and gcdisplay.GetCycle('TP') ~= 'Off' and player.HP > fencersRingMaxHP and player.Status == 'Engaged') then
            local time = os.clock()
            if (time > nextFencersRingCheck) then
                nextFencersRingCheck = time + 2 -- only recheck again after 2 seconds to prevent spam if set up incorrectly
                gFunc.ForceEquipSet('FencersRingHPDown')
                gFunc.ForceEquipSet('TP')
            end
        end
    end

    gcmage.DoDefault(sets, ninSJMaxMP, whmSJMaxMP, blmSJMaxMP, extraThreshold, drkSJMaxMP)

    if (player.MP <= 40) then
        gFunc.EquipSet('blue_cotehardie')
    end
    if (player.MP <= 50) then
        gFunc.EquipSet('blue_cotehardie_plus_one')
    end

    gcmage.DoDefaultOverride()

    if (gcdisplay.IdleSet == 'MDT' and conquest:GetOutsideControl()) then
        gFunc.EquipSet('resentment_cape_override')
    end

    -- Equip Resting immediately (in addition to the delayed equip inside
    -- gcinclude.DoDefaultOverride) so it doesn't wait ~16 seconds to land.
    if (player.Status == 'Resting') then
        gFunc.EquipSet('Resting')
    end

    -- Re-apply last so nothing above can replace them:
    --  * Neck/Ear2 in normal idle (skipped for a slot that IdleMaxMP fills, so gcmage's max MP swap still works)
    --  * level-based Main/Sub while below weapon_override_below_level
    local final = {}
    if (player.Status == 'Idle' and (gcdisplay.IdleSet == 'Normal' or gcdisplay.IdleSet == 'Alternate')) then
        if (levelIdle.Neck and sets.IdleMaxMP.Neck == nil) then final.Neck = levelIdle.Neck end
        if (levelIdle.Ear2 and sets.IdleMaxMP.Ear2 == nil) then final.Ear2 = levelIdle.Ear2 end
    end
    for slot, item in pairs(GetLevelWeaponSet(myLevel)) do
        final[slot] = item
    end
    gFunc.EquipSet(final)

    gFunc.EquipSet(gcinclude.BuildLockableSet(gData.GetEquipment()))
end

profile.HandlePrecast = function()
    RefreshTierSets()
    gcmage.DoPrecast(sets, fastCastValue, 0)

    -- DoPrecast re-applies Weapon_Loadout_N; keep the level-based weapon below the threshold
    local myLevel = AshitaCore:GetMemoryManager():GetPlayer():GetMainJobLevel()
    gFunc.EquipSet(GetLevelWeaponSet(myLevel))
end

profile.HandleMidcast = function()
    RefreshTierSets()
    gcmage.DoMidcast(sets, ninSJMaxMP, whmSJMaxMP, blmSJMaxMP, extraThreshold, drkSJMaxMP)

    -- DoMidcast re-applies Weapon_Loadout_N; keep the level-based weapon below the threshold
    local myLevel = AshitaCore:GetMemoryManager():GetPlayer():GetMainJobLevel()
    gFunc.EquipSet(GetLevelWeaponSet(myLevel))

    local action = gData.GetAction()
    if (action.Name == 'Haste' or action.Name == 'Refresh') then
        gFunc.EquipSet('dilation_ring') -- Haste is technically MP inefficient but I prefer to just always use it anyway
    end
end

return profile
