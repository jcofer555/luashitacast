-- levelsync-tiers v1 (2026-12-15)
local profile = {}

local fastCastValue = 0.04 -- 0% from gear listed in Precast set. Note: Do NOT include cure clogs / ruckes rung here.
local cureCastMeritValue = 0.20 -- The Cure Cast Time Merits you have on your character (up to 0.2 in era).

local snapShotValue = 0.00 -- 0% from gear listed in Preshot set

-- The following are provided as convenient saved settings over using the /setmp command. Not all SJs will be covered. e.g. DRG and usage of the command in these cases is required.
local ninSJMaxMP = 760
local rdmSJMaxMP = 808
local blmSJMaxMP = 832
local drkSJMaxMP = 761

local extraThreshold = 999

-- Below this main job level, the level-based Main/Sub (wands + shields) from Idle_Priority always wins
-- over the Weapon_Loadout sets and the elemental staves. Set this to the level where you can actually
-- equip your staves / loadout weapons (Light Staff = 51; adjust to taste).
-- At or above this level, Idle_Priority never touches Main/Sub, the loadouts / staves work normally
-- and the idle staff is equipped via the idle_staff set (Light Staff, as before).
local weapon_override_below_level = 51

--[[
TIERED SETS (read this once)
----------------------------
Every gear slot in every set below is a LIST of entries instead of a single item:

    Head = {
        { Name = 'Healer\'s Cap +1', Level = 74, Rank = 100 },
        { Name = 'Healer\'s Cap',    Level = 54, Rank = 99 },
    },

  * The highest Rank that you OWN wins (HQ above NQ, artifact/relic families ranked per slot).
  * Level is only an eligibility threshold. In addition, the item's real equip level from the game
    is checked (and that your main job can wear it), so an item above your (level-synced) main job
    level is skipped automatically.
  * Priority = <n> on an entry is passed straight through to LuAshitacast.
  * Names that don't exist on the server are skipped automatically, so extra guesses are harmless.
  * At load every list-style slot is pulled out of its set and the set is rebuilt from your bags
    (at most every 5 seconds, and whenever your level changes) by RefreshTierSets.
  * Idle_Priority works the same way but is built by BuildLevelSet.
  * 'displaced' entries are placeholders that remove the piece in that slot.
]]

-- Comment out the equipment within these sets if you do not have them or do not wish to use them
local warlocks_mantle = {
    Back = {
        { Name = 'Warlock\'s Mantle', Level = 1, Rank = 100 },
    },
}
local virology_ring = {
    Ring2 = {
        { Name = 'Virology Ring', Level = 1, Rank = 100 },
    },
}
local republic_circlet = {
    Head = {
        { Name = 'Republic Circlet', Level = 1, Rank = 100 },
    },
}
local cure_clogs = {
    Feet = {
        { Name = 'Cure Clogs', Level = 1, Rank = 100 },
    },
}
local ruckes_rung = {
    Main = {
        { Name = 'Rucke\'s Rung', Level = 1, Rank = 100 },
    },
}
local medicine_ring = {
    Ring1 = {
        { Name = 'Medicine Ring', Level = 1, Rank = 100 },
    },
}
local mjollnir = {
    Main = {
        { Name = 'Mjollnir', Level = 1, Rank = 100 },
    },
}
local asklepios = {
    Sub = {
        { Name = 'Asklepios', Level = 1, Rank = 100 },
    },
}

local medicine_earring_hp_threshold = 378
local medicine_earring = {
    Main = {
        { Name = 'Terra\'s Staff', Level = 1, Rank = 100 },
    },
    Ammo = {
        { Name = 'Phtm. Tathlum', Level = 1, Rank = 100, Priority = 50 },
    },
    Head = {
        { Name = 'Dream Ribbon', Level = 1, Rank = 100 },
    },
    Neck = {
        { Name = 'Shield Pendant', Level = 1, Rank = 100, Priority = 20 },
    },
    Ear1 = {
        { Name = 'Cassie Earring', Level = 1, Rank = 100, Priority = 20 },
    },
    Ear2 = {
        { Name = 'Pigeon Earring +1', Level = 1, Rank = 100, Priority = 60 },
    },
    Body = {
        { Name = 'Justaucorps +1', Level = 1, Rank = 100, Priority = 60 },
    },
    Hands = {
        { Name = 'Feronia\'s Bangles', Level = 1, Rank = 100, Priority = 60 },
    },
    Ring1 = {
        { Name = 'Bomb Queen Ring', Level = 1, Rank = 100, Priority = 60 },
    },
    Ring2 = {
        { Name = 'Bloodbead Ring', Level = 1, Rank = 100, Priority = 40 },
    },
    Back = {
        { Name = 'Gigant Mantle', Level = 1, Rank = 100, Priority = 60 },
    },
    Waist = {
        { Name = 'Powerful Rope', Level = 1, Rank = 100, Priority = 70 },
    },
    Legs = {
        { Name = 'Bls. Trousers +1', Level = 1, Rank = 100, Priority = 50 },
    },
    Feet = {
        { Name = 'Root Sabots', Level = 1, Rank = 100, Priority = 60 },
    },
}

-- The sets below are normally defined at the top of gcmage.lua. They are declared here as tiered sets instead:
-- RefreshTierSets fills the (shared) gcmage tables with the best piece that you own, so you never have to edit
-- gcmage.lua. Staves are active exactly as in gcmage (HQ staff above the NQ staff, Sub = displaced);
-- everything else is commented out as in gcmage. Uncomment the pieces that you own.
local fire_staff = {
    Main = {
        { Name = 'Vulcan\'s Staff', Level = 1, Rank = 100 },
        { Name = 'Fire Staff', Level = 1, Rank = 99 },
    },
    Sub = {
        { Name = 'displaced', Level = 1, Rank = 100 },
    },
}
local earth_staff = {
    Main = {
        { Name = 'Terra\'s Staff', Level = 1, Rank = 100 },
        { Name = 'Earth Staff', Level = 1, Rank = 99 },
    },
    Sub = {
        { Name = 'displaced', Level = 1, Rank = 100 },
    },
}
local water_staff = {
    Main = {
        { Name = 'Neptune\'s Staff', Level = 1, Rank = 100 },
        { Name = 'Water Staff', Level = 1, Rank = 99 },
    },
    Sub = {
        { Name = 'displaced', Level = 1, Rank = 100 },
    },
}
local wind_staff = {
    Main = {
        { Name = 'Auster\'s Staff', Level = 1, Rank = 100 },
        { Name = 'Wind Staff', Level = 1, Rank = 99 },
    },
    Sub = {
        { Name = 'displaced', Level = 1, Rank = 100 },
    },
}
local ice_staff = {
    Main = {
        { Name = 'Aquilo\'s Staff', Level = 1, Rank = 100 },
        { Name = 'Ice Staff', Level = 1, Rank = 99 },
    },
    Sub = {
        { Name = 'displaced', Level = 1, Rank = 100 },
    },
}
local thunder_staff = {
    Main = {
        { Name = 'Jupiter\'s Staff', Level = 1, Rank = 100 },
        { Name = 'Thunder Staff', Level = 1, Rank = 99 },
    },
    Sub = {
        { Name = 'displaced', Level = 1, Rank = 100 },
    },
}
local light_staff = {
    Main = {
        { Name = 'Apollo\'s Staff', Level = 1, Rank = 100 },
        { Name = 'Light Staff', Level = 1, Rank = 99 },
    },
    Sub = {
        { Name = 'displaced', Level = 1, Rank = 100 },
    },
}
local dark_staff = {
    Main = {
        { Name = 'Pluto\'s Staff', Level = 1, Rank = 100 },
        { Name = 'Dark Staff', Level = 1, Rank = 99 },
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
local uggalepih_pendant = {
    Neck = {
        { Name = 'Uggalepih Pendant', Level = 1, Rank = 100 },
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
-- For Meleeing on WHM. Fenrir's Earring will be prioritised over Diabolos's Earring if using the same slot
local tp_fenrirs_earring = {
    Ear2 = {
        { Name = 'Fenrir\'s Earring', Level = 1, Rank = 100 },
    },
}
local tp_diabolos_earring = {
    Ear2 = {
        { Name = 'Diabolos\'s Earring', Level = 1, Rank = 100 },
    },
}
local idle_staff = { -- Idle staff (original Idle Main/Sub for level 51+). Equipped only at/above weapon_override_below_level; Weapon_Loadout_N still overrides it.
    Main = {
        { Name = 'Apollo\'s Staff', Level = 1, Rank = 100 },
        { Name = 'Light Staff', Level = 51, Rank = 99 },
        { Name = 'Solid Wand', Level = 32, Rank = 98 },
        { Name = 'Yew Wand +1', Level = 18, Rank = 97 },
        { Name = 'Yew Wand', Level = 18, Rank = 96 },
        { Name = 'Willow Wand +1', Level = 9, Rank = 95 },
        { Name = 'Willow Wand', Level = 9, Rank = 94 },
        { Name = 'Maple Wand', Level = 1, Rank = 93 },
    },
    Sub = {
        { Name = 'Raptor Strap +1', Level = 55, Rank = 100 },
        { Name = 'Raptor Strap', Level = 55, Rank = 99 },
        { Name = 'displaced', Level = 1, Rank = 98 },
    },
}

local sets = {
    -- Intentionally empty: normal idle gear is built from Idle_Priority by BuildLevelSet (see
    -- HandleDefault) based on your current level and what you actually own.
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
    -- Main/Sub (wands + shields) are only used below weapon_override_below_level; at/above it the
    -- idle staff comes from the idle_staff set (see HandleDefault).
    -- Every entry is ranked (100 = tried first); the +1 (HQ) version of an item sits directly
    -- above its NQ version. The IdleALT (Alternate idle) set was empty, so there is no IdleALT_Priority.
    -- IDLE SETS LEFT UNCHANGED
    Idle_Priority = {
        -- Light Staff / Raptor Strap (Level 51+) are handled by the idle_staff set at/above weapon_override_below_level.
        Main = {
            { Name = 'Solid Wand', Level = 32, Rank = 100 },
            { Name = 'Yew Wand +1', Level = 18, Rank = 99 },
            { Name = 'Yew Wand', Level = 18, Rank = 98 },
            { Name = 'Willow Wand +1', Level = 9, Rank = 97 },
            { Name = 'Willow Wand', Level = 9, Rank = 96 },
            { Name = 'Maple Wand', Level = 1, Rank = 95 },
        },
        Sub = {
            { Name = 'Oak Shield +1', Level = 36, Rank = 100 },
            { Name = 'Oak Shield', Level = 36, Rank = 99 },
            { Name = 'Fish Scale Shield', Level = 14, Rank = 98 },
            { Name = 'Maple Shield', Level = 8, Rank = 97 },
            { Name = 'Lauan Shield', Level = 1, Rank = 96 },
        },
        Head = {
            { Name = 'Healer\'s Cap +1', Level = 74, Rank = 100 },
            { Name = 'Healer\'s Cap', Level = 54, Rank = 99 },
            { Name = 'Electrum Hairpin', Level = 40, Rank = 98 },
            { Name = 'Seer\'s Crown +1', Level = 29, Rank = 97 },
            { Name = 'Seer\'s Crown', Level = 29, Rank = 96 },
            { Name = 'Silver Hairpin', Level = 20, Rank = 95 },
            { Name = 'Brass Hairpin +1', Level = 10, Rank = 94 },
            { Name = 'Brass Hairpin', Level = 10, Rank = 93 },
            { Name = 'Bone Hairpin +1', Level = 5, Rank = 92 },
            { Name = 'Bone Hairpin', Level = 5, Rank = 91 },
        },
        Neck = {
            { Name = 'Ajari Necklace', Level = 58, Rank = 100 },
            { Name = 'Promise Badge', Level = 48, Rank = 99 },
            { Name = 'Holy Phial', Level = 26, Rank = 98 },
            { Name = 'Justice Badge', Level = 7, Rank = 97 },
        },
        Ear1 = {
            { Name = 'Aura Earring +1', Level = 31, Rank = 100 },
            { Name = 'Black Earring', Level = 31, Rank = 99 },
            { Name = 'Energy Earring +1', Level = 10, Rank = 98 },
            { Name = 'Onyx Earring', Level = 10, Rank = 97 },
        },
        Ear2 = {
            { Name = 'Aura Earring +1', Level = 31, Rank = 100 },
            { Name = 'Black Earring', Level = 31, Rank = 99 },
            { Name = 'Energy Earring +1', Level = 10, Rank = 98 },
            { Name = 'Onyx Earring', Level = 10, Rank = 97 },
        },
        Body = {
            { Name = 'Healer\'s Bliaut +1', Level = 74, Rank = 100 },
            { Name = 'Hlr. Bliaut +1', Level = 74, Rank = 99 },
            { Name = 'Healer\'s Bliaut', Level = 58, Rank = 98 },
            { Name = 'Ryl.Sqr. Robe +1', Level = 43, Rank = 97 },
            { Name = 'Ryl.Sqr. Robe', Level = 43, Rank = 96 },
            { Name = 'Seer\'s Tunic +1', Level = 29, Rank = 95 },
            { Name = 'Seer\'s Tunic', Level = 29, Rank = 94 },
            { Name = 'Baron\'s Saio', Level = 20, Rank = 93 },
            { Name = 'Linen Robe', Level = 12, Rank = 92 },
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
            { Name = 'Healer\'s Mitts +1', Level = 74, Rank = 100 },
            { Name = 'Hlr. Mitts +1', Level = 74, Rank = 99 },
            { Name = 'Healer\'s Mitts', Level = 60, Rank = 98 },
            { Name = 'Devotee\'s Mitts', Level = 27, Rank = 97 },
            { Name = 'Baron\'s Cuffs', Level = 20, Rank = 96 },
            { Name = 'Mitts', Level = 8, Rank = 95 },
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
            { Name = 'Ether Ring', Level = 40, Rank = 100 },
            { Name = 'Astral Ring', Level = 10, Rank = 99 },
            { Name = 'Bastokan Ring', Level = 1, Rank = 98 },
            { Name = 'San d\'Orian Ring', Level = 1, Rank = 97 },
            { Name = 'Windurstian Ring', Level = 1, Rank = 96 },
        },
        Ring2 = {
            { Name = 'Solace Ring +1', Level = 36, Rank = 100 },
            { Name = 'Solace Ring', Level = 36, Rank = 99 },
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
            { Name = 'Healer\'s Pantaln. +1', Level = 74, Rank = 100 },
            { Name = 'Hlr. Pantaln. +1', Level = 74, Rank = 99 },
            { Name = 'Healer\'s Pantaln.', Level = 56, Rank = 98 },
            { Name = 'Seer\'s Slacks +1', Level = 29, Rank = 97 },
            { Name = 'Seer\'s Slacks', Level = 29, Rank = 96 },
            { Name = 'Baron\'s Slops', Level = 20, Rank = 95 },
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
            { Name = 'Healer\'s Duckbills +1', Level = 74, Rank = 100 },
            { Name = 'Hlr. Duckbills +1', Level = 74, Rank = 99 },
            { Name = 'Healer\'s Duckbills', Level = 52, Rank = 98 },
            { Name = 'Seer\'s Pumps +1', Level = 29, Rank = 97 },
            { Name = 'Seer\'s Pumps', Level = 29, Rank = 96 },
            { Name = 'Mage\'s Sandals', Level = 20, Rank = 95 },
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

    IdleMaxMP = {},

    Resting = {
        Main = {
            { Name = 'Pluto\'s Staff', Level = 1, Rank = 100 },
            { Name = 'Dark Staff', Level = 1, Rank = 99 },
        },
        Neck = {
            { Name = 'Beak Necklace', Level = 1, Rank = 100 },
        },
        Body = {
            { Name = 'Seer\'s Tunic +1', Level = 29, Rank = 100 },
            { Name = 'Seer\'s Tunic', Level = 29, Rank = 99 },
        },
        Waist = {
            { Name = 'Mohbwa Sash +1', Level = 20, Rank = 100 },
            { Name = 'Mohbwa Sash', Level = 20, Rank = 99 },
        },
        Legs = {
            { Name = 'Baron\'s Slops', Level = 20, Rank = 100 },
        },
    },

    Town = {},
    Movement = {},
    Movement_TP = {},

    DT = {},
    MDT = {},
    FireRes = {},

    IceRes = {},

    LightningRes = {
        Main = {
            { Name = 'Terra\'s Staff', Level = 1, Rank = 100 },
        },
        Head = {
            { Name = 'Black Ribbon', Level = 1, Rank = 100 },
        },
        Neck = {
            { Name = 'Jeweled Collar +1', Level = 1, Rank = 100 },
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
            { Name = 'Merman\'s Bangles', Level = 1, Rank = 100 },
        },
        Ring1 = {
            { Name = 'Adroit Ring', Level = 1, Rank = 100 },
        },
        Ring2 = {
            { Name = 'Malflash Ring', Level = 1, Rank = 100 },
        },
        Back = {
            { Name = 'Hexerei Cape', Level = 1, Rank = 100, Priority = 50 },
        },
        Waist = {
            { Name = 'Earth Belt', Level = 1, Rank = 100 },
        },
        Legs = {
            { Name = 'Silk Slacks +1', Level = 1, Rank = 100, Priority = 60 },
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

    LightningRes_WithBarthunderCarol = {},

    EarthRes = {
        Main = {
            { Name = 'Auster\'s Staff', Level = 1, Rank = 100 },
        },
        Head = {
            { Name = 'Black Ribbon', Level = 1, Rank = 100 },
        },
        Neck = {
            { Name = 'Jeweled Collar +1', Level = 1, Rank = 100 },
        },
        Ear1 = {
            { Name = 'Robust Earring', Level = 1, Rank = 100 },
        },
        Ear2 = {
            { Name = 'Robust Earring', Level = 1, Rank = 100 },
        },
        Body = {
            { Name = 'Gaia Doublet +1', Level = 1, Rank = 100 },
        },
        Hands = {
            { Name = 'Merman\'s Bangles', Level = 1, Rank = 100 },
        },
        Ring1 = {
            { Name = 'Robust Ring', Level = 1, Rank = 100 },
        },
        Ring2 = {
            { Name = 'Maldust Ring', Level = 1, Rank = 100 },
        },
        Back = {
            { Name = 'Blue Cape +1', Level = 1, Rank = 100, Priority = 30 },
        },
        Waist = {
            { Name = 'Wind Belt', Level = 1, Rank = 100 },
        },
        Legs = {
            { Name = 'Silk Slacks +1', Level = 1, Rank = 100, Priority = 60 },
        },
        Feet = {
            { Name = 'Cmb.Cst. Shoes', Level = 1, Rank = 100 },
        },
    },

    WindRes = {
        Main = {
            { Name = 'Aquilo\'s Staff', Level = 1, Rank = 100 },
        },
        Head = {
            { Name = 'Black Ribbon', Level = 1, Rank = 100 },
        },
        Neck = {
            { Name = 'Jeweled Collar +1', Level = 1, Rank = 100 },
        },
        Ear1 = {
            { Name = 'Omn. Earring', Level = 1, Rank = 100 },
        },
        Ear2 = {
            { Name = 'Omn. Earring', Level = 1, Rank = 100 },
        },
        Body = {
            { Name = 'Dalmatica', Level = 1, Rank = 100, Priority = 10 },
        },
        Hands = {
            { Name = 'Mage\'s Cuffs', Level = 1, Rank = 100 },
        },
        Ring1 = {
            { Name = 'Nimble Ring', Level = 1, Rank = 100 },
        },
        Ring2 = {
            { Name = 'Malgust Ring', Level = 1, Rank = 100 },
        },
        Back = {
            { Name = 'Aurora Mantle +1', Level = 1, Rank = 100, Priority = 50 },
        },
        Waist = {
            { Name = 'Ice Belt', Level = 1, Rank = 100 },
        },
        Legs = {
            { Name = 'Silk Slacks +1', Level = 1, Rank = 100, Priority = 60 },
        },
        Feet = {
            { Name = 'Air Solea +1', Level = 1, Rank = 100 },
        },
    },

    WaterRes = {
        Main = {
            { Name = 'Jupiter\'s Staff', Level = 1, Rank = 100 },
        },
        Head = {
            { Name = 'Black Ribbon', Level = 1, Rank = 100 },
        },
        Neck = {
            { Name = 'Jeweled Collar +1', Level = 1, Rank = 100 },
        },
        Ear1 = {
            { Name = 'Cmn. Earring', Level = 1, Rank = 100 },
        },
        Ear2 = {
            { Name = 'Cmn. Earring', Level = 1, Rank = 100 },
        },
        Body = {
            { Name = 'Dalmatica', Level = 1, Rank = 100, Priority = 10 },
        },
        Hands = {
            { Name = 'Silk Cuffs +1', Level = 1, Rank = 100 },
        },
        Ring1 = {
            { Name = 'Communion Ring', Level = 1, Rank = 100 },
        },
        Ring2 = {
            { Name = 'Malflood Ring', Level = 1, Rank = 100 },
        },
        Back = {
            { Name = 'Blue Cape +1', Level = 1, Rank = 100, Priority = 30 },
        },
        Waist = {
            { Name = 'Lightning Belt', Level = 1, Rank = 100 },
        },
        Legs = {
            { Name = 'Frog Trousers', Level = 1, Rank = 100 },
        },
        Feet = {
            { Name = 'Root Sabots', Level = 1, Rank = 100, Priority = 60 },
        },
    },

    Evasion = {},

    Override = {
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
        Ring2 = {
            { Name = 'Bomb Queen Ring', Level = 1, Rank = 100, Priority = 60 },
        },
        Feet = {
            { Name = 'Rostrum Pumps', Level = 1, Rank = 100, Priority = 10 },
        },
    },

    SIRD = {
        Main = {
            { Name = 'Eremite\'s Wand +1', Level = 1, Rank = 100, Priority = 50 },
        },
        Sub = {
            { Name = 'Genbu\'s Shield', Level = 1, Rank = 100 },
        },
        Head = {
            { Name = 'Nashira Turban', Level = 1, Rank = 100 },
        },
        Neck = {
            { Name = 'Willpower Torque', Level = 1, Rank = 100 },
        },
        Ear2 = {
            { Name = 'Magnetic Earring', Level = 1, Rank = 100, Priority = 50 },
        },
        Back = {
            { Name = 'Shadow Mantle', Level = 1, Rank = 100 },
        },
        Waist = {
            { Name = 'Druid\'s Rope', Level = 1, Rank = 100 },
        },
        Feet = {
            { Name = 'Hlr. Duckbills +1', Level = 1, Rank = 100, Priority = 50 },
        },
    },

    SIRD_NIN = {
        Sub = {
            { Name = 'Eremite\'s Wand +1', Level = 1, Rank = 100, Priority = 50 },
        },
    },

    Haste = {
        Head = {
            { Name = 'Nashira Turban', Level = 1, Rank = 100 },
        },
        Ear1 = {
            { Name = 'Loquac. Earring', Level = 1, Rank = 100, Priority = 50 },
        },
        Body = {
            { Name = 'Nashira Manteel', Level = 1, Rank = 100 },
        },
        Hands = {
            { Name = 'Blessed Mitts +1', Level = 1, Rank = 100, Priority = 50 },
        },
        Back = {
            { Name = 'Shadow Mantle', Level = 1, Rank = 100 },
        },
        Waist = {
            { Name = 'Swift Belt', Level = 1, Rank = 100 },
        },
        Legs = {
            { Name = 'Bls. Trousers +1', Level = 1, Rank = 100, Priority = 50 },
        },
        Feet = {
            { Name = 'Blessed Pumps +1', Level = 1, Rank = 100, Priority = 50 },
        },
    },

    ConserveMP = {
        Ammo = {
            { Name = 'Dream Sand', Level = 1, Rank = 100, Priority = 50 },
        },
        Ear2 = {
            { Name = 'Magnetic Earring', Level = 1, Rank = 100, Priority = 50 },
        },
        Back = {
            { Name = 'Maledictor\'s Shawl', Level = 1, Rank = 100 },
        },
    },

    Hate = {
        Ammo = {
            { Name = 'Fortune Egg', Level = 1, Rank = 100, Priority = 50 },
        },
        Head = {
            { Name = 'Rival Ribbon', Level = 1, Rank = 100 },
        },
        Neck = {
            { Name = 'Harmonia\'s Torque', Level = 1, Rank = 100 },
        },
        Ear1 = {
            { Name = 'Eris\' Earring +1', Level = 1, Rank = 100 },
        },
        Ear2 = {
            { Name = 'Eris\' Earring +1', Level = 1, Rank = 100 },
        },
        Body = {
            { Name = 'Nashira Manteel', Level = 1, Rank = 100 },
        },
        Hands = {
            { Name = 'Nashira Gages', Level = 1, Rank = 100 },
        },
        Ring1 = {
            { Name = 'Sattva Ring', Level = 1, Rank = 100, Priority = 60 },
        },
        Ring2 = {
            { Name = 'Mermaid Ring', Level = 1, Rank = 100 },
        },
        Back = {
            { Name = 'Toreador\'s Cape', Level = 1, Rank = 100 },
        },
        Waist = {
            { Name = 'Swift Belt', Level = 1, Rank = 100 },
        },
        Legs = {
            { Name = 'Nashira Seraweels', Level = 1, Rank = 100 },
        },
        Feet = {
            { Name = 'Nashira Crackows', Level = 1, Rank = 100 },
        },
    },

    Hate_Flash = {
        Head = {
            { Name = 'Nashira Turban', Level = 1, Rank = 100 },
        },
        Ear1 = {
            { Name = 'Loquac. Earring', Level = 1, Rank = 100, Priority = 50 },
        },
    },

    Cheat_C3HPDown = {
        Head = {
            { Name = 'Nashira Turban', Level = 1, Rank = 100 },
        },
        Neck = {
            { Name = 'Willpower Torque', Level = 1, Rank = 100 },
        },
        Ear1 = {
            { Name = 'Loquac. Earring', Level = 1, Rank = 100, Priority = 50 },
        },
        Ear2 = {
            { Name = 'Magnetic Earring', Level = 1, Rank = 100, Priority = 50 },
        },
        Body = {
            { Name = 'Clr. Bliaut +1', Level = 1, Rank = 100, Priority = 50 },
        },
        Hands = {
            { Name = 'Merman\'s Bangles', Level = 1, Rank = 100 },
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
        Waist = {
            { Name = 'Druid\'s Rope', Level = 1, Rank = 100 },
        },
        Legs = {
            { Name = 'Bls. Trousers +1', Level = 1, Rank = 100, Priority = 50 },
        },
        Feet = {
            { Name = 'Hlr. Duckbills +1', Level = 1, Rank = 100, Priority = 50 },
        },
    },

    Cheat_C4HPDown = {
        Head = {
            { Name = 'Nashira Turban', Level = 1, Rank = 100 },
        },
        Neck = {
            { Name = 'Willpower Torque', Level = 1, Rank = 100 },
        },
        Ear1 = {
            { Name = 'Loquac. Earring', Level = 1, Rank = 100, Priority = 50 },
        },
        Ear2 = {
            { Name = 'Magnetic Earring', Level = 1, Rank = 100, Priority = 50 },
        },
        Body = {
            { Name = 'Dalmatica', Level = 1, Rank = 100, Priority = 10 },
        },
        Hands = {
            { Name = 'Zenith Mitts +1', Level = 1, Rank = 100, Priority = 10 },
        },
        Ring1 = {
            { Name = 'Serket Ring', Level = 1, Rank = 100, Priority = 10 },
        },
        Ring2 = {
            { Name = 'Vivian Ring', Level = 1, Rank = 100, Priority = 10 },
        },
        Back = {
            { Name = 'Shadow Mantle', Level = 1, Rank = 100 },
        },
        Waist = {
            { Name = 'Druid\'s Rope', Level = 1, Rank = 100 },
        },
        Feet = {
            { Name = 'Hlr. Duckbills +1', Level = 1, Rank = 100, Priority = 50 },
        },
    },

    Cheat_HPUp = {
        Ammo = {
            { Name = 'Happy Egg', Level = 1, Rank = 100, Priority = 60 },
        },
        Head = {
            { Name = 'Rival Ribbon', Level = 1, Rank = 100 },
        },
        Neck = {
            { Name = 'Harmonia\'s Torque', Level = 1, Rank = 100 },
        },
        Ear1 = {
            { Name = 'Eris\' Earring +1', Level = 1, Rank = 100 },
        },
        Ear2 = {
            { Name = 'Eris\' Earring +1', Level = 1, Rank = 100 },
        },
        Body = {
            { Name = 'Aristocrat\'s Coat', Level = 1, Rank = 100, Priority = 50 },
        },
        Hands = {
            { Name = 'Feronia\'s Bangles', Level = 1, Rank = 100, Priority = 60 },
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
            { Name = 'Nashira Seraweels', Level = 1, Rank = 100 },
        },
        Feet = {
            { Name = 'Root Sabots', Level = 1, Rank = 100, Priority = 60 },
        },
    },

    Yellow = {
        Ammo = {
            { Name = 'Tiphia Sting', Level = 1, Rank = 100, Priority = -20 },
        },
        Head = {
            { Name = 'Nashira Turban', Level = 1, Rank = 100 },
        },
        Neck = {
            { Name = 'Willpower Torque', Level = 1, Rank = 100 },
        },
        Ear1 = {
            { Name = 'Loquac. Earring', Level = 1, Rank = 100, Priority = 50 },
        },
        Ear2 = {
            { Name = 'Magnetic Earring', Level = 1, Rank = 100, Priority = 50 },
        },
        Body = {
            { Name = 'Dalmatica', Level = 1, Rank = 100, Priority = 10 },
        },
        Hands = {
            { Name = 'Zenith Mitts +1', Level = 1, Rank = 100, Priority = 10 },
        },
        Ring1 = {
            { Name = 'Serket Ring', Level = 1, Rank = 100, Priority = 10 },
        },
        Ring2 = {
            { Name = 'Vivian Ring', Level = 1, Rank = 100, Priority = 10 },
        },
        Back = {
            { Name = 'Shadow Mantle', Level = 1, Rank = 100 },
        },
        Waist = {
            { Name = 'Druid\'s Rope', Level = 1, Rank = 100 },
        },
        Feet = {
            { Name = 'Hlr. Duckbills +1', Level = 1, Rank = 100, Priority = 50 },
        },
    },

    Cure = {
        Ammo = {
            { Name = 'Dream Sand', Level = 1, Rank = 100, Priority = 50 },
        },
        Head = {
            { Name = 'Hydra Beret', Level = 1, Rank = 100 },
        },
        Neck = {
            { Name = 'Benign Necklace', Level = 1, Rank = 100 },
        },
        Ear1 = {
            { Name = 'Novia Earring', Level = 1, Rank = 100 },
        },
        Ear2 = {
            { Name = 'Magnetic Earring', Level = 1, Rank = 100 },
        },
        Body = {
            { Name = 'Aristocrat\'s Coat', Level = 1, Rank = 100, Priority = 50 },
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
            { Name = 'Penitent\'s Rope', Level = 1, Rank = 100, Priority = -10 },
        },
        Legs = {
            { Name = 'Bls. Trousers +1', Level = 1, Rank = 100, Priority = 50 },
        },
        Feet = {
            { Name = 'Blessed Pumps +1', Level = 1, Rank = 100, Priority = 50 },
        },
    },

    Cure5 = {
        Ammo = {
            { Name = 'Hedgehog Bomb', Level = 1, Rank = 100, Priority = 50 },
        },
        Neck = {
            { Name = 'Ajari Necklace', Level = 58, Rank = 100 },
        },
        Ear2 = {
            { Name = 'Cmn. Earring', Level = 1, Rank = 100 },
        },
        Hands = {
            { Name = 'Hlr. Mitts +1', Level = 1, Rank = 100, Priority = 50 },
        },
        Ring1 = {
            { Name = 'Aqua Ring', Level = 1, Rank = 100 },
        },
        Ring2 = {
            { Name = 'Communion Ring', Level = 1, Rank = 100 },
        },
    },

    Benediction = {
        Ammo = {
            { Name = 'Hedgehog Bomb', Level = 1, Rank = 100, Priority = 50 },
        },
        Head = {
            { Name = 'Hydra Beret', Level = 1, Rank = 100 },
        },
        Neck = {
            { Name = 'Shield Pendant', Level = 1, Rank = 100, Priority = 20 },
        },
        Ear1 = {
            { Name = 'Novia Earring', Level = 1, Rank = 100 },
        },
        Ear2 = {
            { Name = 'Cassie Earring', Level = 1, Rank = 100, Priority = 20 },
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
            { Name = 'Serene Ring', Level = 1, Rank = 100, Priority = 10 },
        },
        Back = {
            { Name = 'Mahatma Cape', Level = 1, Rank = 100, Priority = 50 },
        },
        Waist = {
            { Name = 'Hierarch Belt', Level = 1, Rank = 100, Priority = 50 },
        },
        Legs = {
            { Name = 'Bls. Trousers +1', Level = 1, Rank = 100, Priority = 50 },
        },
        Feet = {
            { Name = 'Blessed Pumps +1', Level = 1, Rank = 100, Priority = 50 },
        },
    },

    Regen = {
        Main = {
            { Name = 'Rucke\'s Rung', Level = 1, Rank = 100 },
        },
        Body = {
            { Name = 'Clr. Bliaut +1', Level = 1, Rank = 100, Priority = 50 },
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
            { Name = 'Nashira Manteel', Level = 1, Rank = 100 },
        },
        Hands = {
            { Name = 'Hlr. Mitts +1', Level = 1, Rank = 100, Priority = 50 },
        },
        Back = {
            { Name = 'Altruistic Cape', Level = 1, Rank = 100, Priority = 50 },
        },
        Legs = {
            { Name = 'Clr. Pantaln. +1', Level = 1, Rank = 100, Priority = 50 },
        },
    },

    Enhancing = {
        Main = {
            { Name = 'Eremite\'s Wand +1', Level = 1, Rank = 100, Priority = 50 },
        },
        Sub = {
            { Name = 'Genbu\'s Shield', Level = 1, Rank = 100 },
        },
        Ammo = {
            { Name = 'Dream Sand', Level = 1, Rank = 100, Priority = 50 },
        },
        Head = {
            { Name = 'Nashira Turban', Level = 1, Rank = 100 },
        },
        Neck = {
            { Name = 'Enhancing Torque', Level = 1, Rank = 100 },
        },
        Ear1 = {
            { Name = 'Augment. Earring', Level = 1, Rank = 100 },
        },
        Ear2 = {
            { Name = 'Magnetic Earring', Level = 1, Rank = 100, Priority = 50 },
        },
        Body = {
            { Name = 'Nashira Manteel', Level = 1, Rank = 100 },
        },
        Hands = {
            { Name = 'Blessed Mitts +1', Level = 1, Rank = 100, Priority = 50 },
        },
        Ring1 = {
            { Name = 'Shadow Ring', Level = 1, Rank = 100 },
        },
        Ring2 = {
            { Name = 'Sattva Ring', Level = 1, Rank = 100, Priority = 60 },
        },
        Back = {
            { Name = 'Merciful Cape', Level = 1, Rank = 100, Priority = 50 },
        },
        Waist = {
            { Name = 'Swift Belt', Level = 1, Rank = 100 },
        },
        Legs = {
            { Name = 'Bls. Trousers +1', Level = 1, Rank = 100, Priority = 50 },
        },
        Feet = {
            { Name = 'Clr. Duckbills +1', Level = 1, Rank = 100, Priority = 50 },
        },
    },

    Stoneskin = {
        Head = {
            { Name = 'Nashira Turban', Level = 1, Rank = 100 },
        },
        Neck = {
            { Name = 'Stone Gorget', Level = 1, Rank = 100 },
        },
        Ear1 = {
            { Name = 'Loquac. Earring', Level = 1, Rank = 100, Priority = 50 },
        },
        Ear2 = {
            { Name = 'Magnetic Earring', Level = 1, Rank = 100, Priority = 50 },
        },
        Body = {
            { Name = 'Mahatma Hpl.', Level = 1, Rank = 100 },
        },
        Hands = {
            { Name = 'Blessed Mitts +1', Level = 1, Rank = 100, Priority = 50 },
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
            { Name = 'Druid\'s Rope', Level = 1, Rank = 100 },
        },
        Legs = {
            { Name = 'Bls. Trousers +1', Level = 1, Rank = 100, Priority = 50 },
        },
        Feet = {
            { Name = 'Hlr. Duckbills +1', Level = 1, Rank = 100, Priority = 50 },
        },
    },

    Spikes = {
        Main = {
            { Name = 'Kirin\'s Pole', Level = 1, Rank = 100 },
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

    Barspell = {
        Body = {
            { Name = 'Blessed Bliaut', Level = 1, Rank = 100, Priority = 50 },
        },
        Legs = {
            { Name = 'Clr. Pantaln. +1', Level = 1, Rank = 100, Priority = 50 },
        },
    },

    Enfeebling = {
        Head = {
            { Name = 'Nashira Turban', Level = 1, Rank = 100 },
        },
        Neck = {
            { Name = 'Enfeebling Torque', Level = 1, Rank = 100 },
        },
        Ear1 = {
            { Name = 'Enfeebling Earring', Level = 1, Rank = 100 },
        },
        Ear2 = {
            { Name = 'Magnetic Earring', Level = 1, Rank = 100, Priority = 50 },
        },
        Body = {
            { Name = 'Hlr. Bliaut +1', Level = 1, Rank = 100, Priority = 50 },
        },
        Hands = {
            { Name = 'Clr. Mitts +1', Level = 1, Rank = 100, Priority = 70 },
        },
        Ring1 = {
            { Name = 'Shadow Ring', Level = 1, Rank = 100 },
        },
        Ring2 = {
            { Name = 'Serene Ring', Level = 1, Rank = 100, Priority = 10 },
        },
        Back = {
            { Name = 'Altruistic Cape', Level = 1, Rank = 100, Priority = 50 },
        },
        Waist = {
            { Name = 'Swift Belt', Level = 1, Rank = 100 },
        },
        Legs = {
            { Name = 'Nashira Seraweels', Level = 1, Rank = 100 },
        },
        Feet = {
            { Name = 'Nashira Crackows', Level = 1, Rank = 100 },
        },
    },

    EnfeeblingMND = {
        Ammo = {
            { Name = 'Holy Ampulla', Level = 1, Rank = 100, Priority = 50 },
        },
        Ear2 = {
            { Name = 'Cmn. Earring', Level = 1, Rank = 100 },
        },
        Ring1 = {
            { Name = 'Aqua Ring', Level = 1, Rank = 100 },
        },
        Ring2 = {
            { Name = 'Communion Ring', Level = 1, Rank = 100 },
        },
        Waist = {
            { Name = 'Cleric\'s Belt', Level = 1, Rank = 100, Priority = 50 },
        },
        Legs = {
            { Name = 'Mahatma Slops', Level = 1, Rank = 100 },
        },
        Feet = {
            { Name = 'Clr. Duckbills +1', Level = 1, Rank = 100, Priority = 50 },
        },
    },

    EnfeeblingINT = {
        Ammo = {
            { Name = 'Phtm. Tathlum', Level = 1, Rank = 100, Priority = 50 },
        },
        Ear2 = {
            { Name = 'Omn. Earring', Level = 1, Rank = 100 },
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
            { Name = 'Hlr. Duckbills +1', Level = 1, Rank = 100, Priority = 50 },
        },
    },

    EnfeeblingACC = {},

    Support_Flash = {
        Ammo = {
            { Name = 'Hedgehog Bomb', Level = 1, Rank = 100, Priority = 50 },
        },
        Head = {
            { Name = 'Nashira Turban', Level = 1, Rank = 100 },
        },
        Neck = {
            { Name = 'Benign Necklace', Level = 1, Rank = 100 },
        },
        Ear1 = {
            { Name = 'Loquac. Earring', Level = 1, Rank = 100, Priority = 50 },
        },
        Ear2 = {
            { Name = 'Novia Earring', Level = 1, Rank = 100 },
        },
        Body = {
            { Name = 'Nashira Manteel', Level = 1, Rank = 100 },
        },
        Hands = {
            { Name = 'Blessed Mitts +1', Level = 1, Rank = 100, Priority = 50 },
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
            { Name = 'Swift Belt', Level = 1, Rank = 100 },
        },
        Legs = {
            { Name = 'Bls. Trousers +1', Level = 1, Rank = 100, Priority = 50 },
        },
        Feet = {
            { Name = 'Blessed Pumps +1', Level = 1, Rank = 100, Priority = 50 },
        },
    },

    Banish = {
        Ammo = {
            { Name = 'Holy Ampulla', Level = 1, Rank = 100, Priority = 50 },
        },
        Head = {
            { Name = 'Maat\'s Cap', Level = 1, Rank = 100 },
        },
        Neck = {
            { Name = 'Ajari Necklace', Level = 58, Rank = 100 },
        },
        Ear1 = {
            { Name = 'Moldavite Earring', Level = 1, Rank = 100 },
        },
        Ear2 = {
            { Name = 'Novio Earring', Level = 1, Rank = 100 },
        },
        Body = {
            { Name = 'Mahatma Hpl.', Level = 1, Rank = 100 },
        },
        Hands = {
            { Name = 'Zenith Mitts +1', Level = 1, Rank = 100, Priority = 10 },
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
            { Name = 'Cleric\'s Belt', Level = 1, Rank = 100, Priority = 50 },
        },
        Legs = {
            { Name = 'Mahatma Slops', Level = 1, Rank = 100 },
        },
        Feet = {
            { Name = 'Clr. Duckbills +1', Level = 1, Rank = 100, Priority = 50 },
        },
    },

    Dark = {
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
            { Name = 'Nashira Gages', Level = 1, Rank = 100 },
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
            { Name = 'Hlr. Duckbills +1', Level = 1, Rank = 100, Priority = 50 },
        },
    },

    Stun = {
        Hands = {
            { Name = 'Blessed Mitts +1', Level = 1, Rank = 100, Priority = 50 },
        },
        Waist = {
            { Name = 'Swift Belt', Level = 1, Rank = 100 },
        },
        Legs = {
            { Name = 'Bls. Trousers +1', Level = 1, Rank = 100, Priority = 50 },
        },
        Feet = {
            { Name = 'Blessed Pumps +1', Level = 1, Rank = 100, Priority = 50 },
        },
    },

    Nuke = {},
    NukeACC = {},
    NukeDOT = {},

    TP = {
        Head = {
            { Name = 'Nashira Turban', Level = 1, Rank = 100 },
        },
        Neck = {
            { Name = 'Prudence Torque', Level = 1, Rank = 100 },
        },
        Ear1 = {
            { Name = 'Brutal Earring', Level = 1, Rank = 100 },
        },
        Ear2 = {
            { Name = 'Merman\'s Earring', Level = 1, Rank = 100 },
        },
        Body = {
            { Name = 'Nashira Manteel', Level = 1, Rank = 100 },
        },
        Hands = {
            { Name = 'Blessed Mitts +1', Level = 1, Rank = 100, Priority = 50 },
        },
        Ring1 = {
            { Name = 'Toreador\'s Ring', Level = 1, Rank = 100, Priority = 60 },
        },
        Ring2 = {
            { Name = 'Toreador\'s Ring', Level = 1, Rank = 100, Priority = 60 },
        },
        Back = {
            { Name = 'Bellicose Mantle', Level = 1, Rank = 100, Priority = -20 },
        },
        Waist = {
            { Name = 'Swift Belt', Level = 1, Rank = 100 },
        },
        Legs = {
            { Name = 'Bls. Trousers +1', Level = 1, Rank = 100, Priority = 50 },
        },
        Feet = {
            { Name = 'Blessed Pumps +1', Level = 1, Rank = 100, Priority = 50 },
        },
    },

    TP_Mjollnir_Haste = {
        Head = {
            { Name = 'Optical Hat', Level = 1, Rank = 100 },
        },
    },

    TP_HighAcc = {
        Head = {
            { Name = 'Optical Hat', Level = 1, Rank = 100 },
        },
        Body = {
            { Name = 'Hydra Doublet', Level = 1, Rank = 100, Priority = 50 },
        },
        Hands = {
            { Name = 'Hydra Gloves', Level = 1, Rank = 100 },
        },
        Waist = {
            { Name = 'Life Belt', Level = 1, Rank = 100 },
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
            { Name = 'Stealth Earring', Level = 1, Rank = 100 },
        },
    },

    Weapon_Loadout_1 = {
        Main = {
            { Name = 'Purgatory Mace', Level = 1, Rank = 100 },
        },
        Sub = {
            { Name = 'Octave Club', Level = 1, Rank = 100 },
        },
        Ammo = {
            { Name = 'Tiphia Sting', Level = 1, Rank = 100, Priority = -20 },
        },
    },

    Weapon_Loadout_2 = {
        Main = {
            { Name = 'Purgatory Mace', Level = 1, Rank = 100 },
        },
        Sub = {
            { Name = 'Viking Shield', Level = 1, Rank = 100 },
        },
        Ammo = {
            { Name = 'Tiphia Sting', Level = 1, Rank = 100, Priority = -20 },
        },
    },

    Weapon_Loadout_3 = {},

    WS = {
        Head = {
            { Name = 'Maat\'s Cap', Level = 1, Rank = 100 },
        },
        Neck = {
            { Name = 'Prudence Torque', Level = 1, Rank = 100 },
        },
        Ear1 = {
            { Name = 'Brutal Earring', Level = 1, Rank = 100 },
        },
        Ear2 = {
            { Name = 'Merman\'s Earring', Level = 1, Rank = 100 },
        },
        Body = {
            { Name = 'Flora Cotehardie', Level = 1, Rank = 100, Priority = 10 },
        },
        Hands = {
            { Name = 'Hlr. Mitts +1', Level = 1, Rank = 100, Priority = 50 },
        },
        Ring1 = {
            { Name = 'Triumph Ring', Level = 1, Rank = 100 },
        },
        Ring2 = {
            { Name = 'Triumph Ring', Level = 1, Rank = 100 },
        },
        Back = {
            { Name = 'Ryl. Army Mantle', Level = 1, Rank = 100 },
        },
        Waist = {
            { Name = 'Life Belt', Level = 1, Rank = 100 },
        },
        Legs = {
            { Name = 'Bls. Trousers +1', Level = 1, Rank = 100, Priority = 50 },
        },
        Feet = {
            { Name = 'Clr. Duckbills +1', Level = 1, Rank = 100, Priority = 50 },
        },
    },

    WS_HighAcc = {
        Head = {
            { Name = 'Optical Hat', Level = 1, Rank = 100 },
        },
        Body = {
            { Name = 'Hydra Doublet', Level = 1, Rank = 100, Priority = 50 },
        },
        Ring2 = {
            { Name = 'Toreador\'s Ring', Level = 1, Rank = 100, Priority = 60 },
        },
        Legs = {
            { Name = 'Hydra Brais', Level = 1, Rank = 100 },
        },
    },

    WS_Randgrith = {
        Neck = {
            { Name = 'Breeze Gorget', Level = 1, Rank = 100 },
        },
        Ear2 = {
            { Name = 'Triumph Earring', Level = 1, Rank = 100 },
        },
        Ring2 = {
            { Name = 'Triumph Ring', Level = 1, Rank = 100 },
        },
    },

    Preshot = {},

    Ranged = {
        Ammo = {
            { Name = 'Pebble', Level = 1, Rank = 100 },
        },
    },

    LockSet1 = {
        Main = {
            { Name = 'Rsv.Cpt. Mace', Level = 1, Rank = 100, Priority = 60 },
        },
        Sub = {
            { Name = 'Ptr.Prt. Shield', Level = 1, Rank = 100, Priority = 20 },
        },
        Ammo = {
            { Name = 'Happy Egg', Level = 1, Rank = 100, Priority = 60 },
        },
        Head = {
            { Name = 'Hydra Beret', Level = 1, Rank = 100 },
        },
        Neck = {
            { Name = 'Shield Pendant', Level = 1, Rank = 100, Priority = 20 },
        },
        Ear1 = {
            { Name = 'Cassie Earring', Level = 1, Rank = 100, Priority = 20 },
        },
        Ear2 = {
            { Name = 'Pigeon Earring +1', Level = 1, Rank = 100, Priority = 60 },
        },
        Body = {
            { Name = 'Justaucorps +1', Level = 1, Rank = 100, Priority = 60 },
        },
        Hands = {
            { Name = 'Feronia\'s Bangles', Level = 1, Rank = 100, Priority = 60 },
        },
        Ring1 = {
            { Name = 'Bomb Queen Ring', Level = 1, Rank = 100, Priority = 60 },
        },
        Ring2 = {
            { Name = 'Bloodbead Ring', Level = 1, Rank = 100, Priority = 40 },
        },
        Back = {
            { Name = 'Gigant Mantle', Level = 1, Rank = 100, Priority = 60 },
        },
        Waist = {
            { Name = 'Powerful Rope', Level = 1, Rank = 100, Priority = 70 },
        },
        Legs = {
            { Name = 'Bls. Trousers +1', Level = 1, Rank = 100, Priority = 50 },
        },
        Feet = {
            { Name = 'Root Sabots', Level = 1, Rank = 100, Priority = 60 },
        },
    },

    LockSet2 = {},
    LockSet3 = {},

    VileElixir = {
        Main = {
            { Name = 'Terra\'s Staff', Level = 1, Rank = 100 },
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
            { Name = 'Loquac. Earring', Level = 1, Rank = 100, Priority = 50 },
        },
        Ear2 = {
            { Name = 'Magnetic Earring', Level = 1, Rank = 100, Priority = 50 },
        },
        Body = {
            { Name = 'Clr. Bliaut +1', Level = 1, Rank = 100, Priority = 50 },
        },
        Hands = {
            { Name = 'Clr. Mitts +1', Level = 1, Rank = 100, Priority = 50 },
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
            { Name = 'Bls. Trousers +1', Level = 1, Rank = 100, Priority = 50 },
        },
        Feet = {
            { Name = 'Blessed Pumps +1', Level = 1, Rank = 100, Priority = 50 },
        },
    },

    BanishExtra = {},
    StoneskinExtra = {},
    PhalanxExtra = {},
    MB = {},

    WeaponBash = {
        Main = {
            { Name = 'Terra\'s Staff', Level = 1, Rank = 100 },
        },
    },
}

profile.SetMacroBook = function()
    AshitaCore:GetChatManager():QueueCommand(1, '/macro book 1')
    AshitaCore:GetChatManager():QueueCommand(1, '/macro set 1')
end

gcmage = gFunc.LoadFile('common\\gcmage.lua')

sets.warlocks_mantle = warlocks_mantle
sets.virology_ring = virology_ring
sets.republic_circlet = republic_circlet
sets.cure_clogs = cure_clogs
sets.ruckes_rung = ruckes_rung
sets.medicine_ring = medicine_ring
sets.mjollnir = mjollnir
sets.asklepios = asklepios
sets.medicine_earring = medicine_earring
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
sets.wizards_mantle = wizards_mantle
sets.republic_gold_medal = republic_gold_medal
sets.diabolos_earring = diabolos_earring
sets.diabolos_ring = diabolos_ring
sets.ice_ring = ice_ring
sets.water_ring = water_ring
sets.overlords_ring = overlords_ring
sets.tp_fenrirs_earring = tp_fenrirs_earring
sets.tp_diabolos_earring = tp_diabolos_earring
sets.idle_staff = idle_staff

-- Pull every list-style (tiered) slot out of the plain sets. The plain set is left empty and is
-- refilled from your bags by RefreshTierSets. Idle_Priority is handled by
-- BuildLevelSet directly, so it is skipped here.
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

-- Without /NIN you can't dual wield, so skip 1h weapons in Sub (Sub is normally a shield or 'displaced' for WHM)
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
local cachedIdle, cachedLevel, cachedAt = nil, 0, 0
local function RefreshLevelCache(level)
    local now = os.clock()
    if (cachedIdle == nil or level ~= cachedLevel or (now - cachedAt) >= 5) then
        cachedIdle = BuildLevelSet(sets.Idle_Priority, level, true)
        cachedLevel = level
        cachedAt = now
    end
end

local function GetLevelIdle(level)
    RefreshLevelCache(level)
    return cachedIdle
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

-- Re-applies the level-based Main/Sub after gcmage / the weapon loadouts have equipped their weapons
-- (below weapon_override_below_level only; returns without doing anything otherwise).
-- A Cure weapon that you configured on purpose (Rucke's Rung / Mjollnir / Asklepios) only exists in the
-- resolved sets when you own it and can already wear it, so it keeps priority while you cast Cure / Curaga.
local function ReapplyLevelWeapon(level)
    local w = GetLevelWeaponSet(level)
    if (w.Main == nil) then
        return
    end
    local action = gData.GetAction()
    if (action ~= nil and action.Name ~= nil and (string.match(action.Name, 'Cure') or string.match(action.Name, 'Curaga'))) then
        if (sets.ruckes_rung.Main ~= nil or sets.mjollnir.Main ~= nil or sets.asklepios.Sub ~= nil) then
            return
        end
    end
    gFunc.EquipSet(w)
end



profile.HandleAbility = function()
    RefreshTierSets()
    gcmage.DoAbility()

    local action = gData.GetAction()
    if (action.Name == 'Benediction') then
        gFunc.EquipSet(sets.Benediction)
    end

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

    local action = gData.GetAction()
    if (action.Name == 'Randgrith') then
        gFunc.EquipSet(sets.WS_Randgrith)
    end

    gcmage.DoFenrirsEarring()
end

profile.OnLoad = function()
    RefreshTierSets(true)
    gcmage.Load(310)
    profile.SetMacroBook()
end

profile.OnUnload = function()
    gcmage.Unload()
end

profile.HandleCommand = function(args)
    gcmage.DoCommands(args, sets)

    if (args[1] == 'horizonmode') then
        profile.HandleDefault()
    end
end

profile.HandleDefault = function()
    RefreshTierSets()
    -- Equip level-appropriate idle gear first; everything after this
    -- (gcmage.DoDefault with its IdleMaxMP handling, TP / resist sets, etc.) layers on top of it.
    local myLevel = AshitaCore:GetMemoryManager():GetPlayer():GetMainJobLevel()
    local levelIdle = GetLevelIdle(myLevel)
    gFunc.EquipSet(levelIdle)

    -- At/above weapon_override_below_level Idle_Priority leaves Main/Sub alone, so keep the
    -- original idle staff (Light Staff). Weapon loadouts / TP sets applied below still win.
    if (myLevel >= weapon_override_below_level) then
        gFunc.EquipSet('idle_staff')
    end

    gcmage.DoDefault(sets, ninSJMaxMP, extraThreshold, blmSJMaxMP, rdmSJMaxMP, drkSJMaxMP)

    local player = gData.GetPlayer()
    local medicineOn = false
    if (not gcinclude.horizon_safe_mode) then
        if (player.HP <= medicine_earring_hp_threshold) then
            gFunc.EquipSet('medicine_earring')
            medicineOn = true
        end
    end

    gcmage.DoDefaultOverride()

    -- Equip Resting immediately (in addition to the delayed equip inside
    -- gcinclude.DoDefaultOverride) so it doesn't wait ~16 seconds to land.
    if (player.Status == 'Resting') then
        gFunc.EquipSet('Resting')
    end

    -- Re-apply last so nothing above can replace them:
    --  * Neck/Ear2 in normal idle, except for slots that IdleMaxMP / Town / republic_gold_medal / medicine_earring
    --    deliberately use (so gcmage's MaxMP idle keeps working)
    --  * level-based Main/Sub while below weapon_override_below_level
    local function slotClaimed(slot)
        if (sets.IdleMaxMP[slot] ~= nil or sets.Town[slot] ~= nil) then return true end
        if (slot == 'Neck' and sets.republic_gold_medal ~= nil and sets.republic_gold_medal.Neck ~= nil) then return true end
        if (medicineOn and sets.medicine_earring[slot] ~= nil) then return true end
        return false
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
    if (player.SubJob == 'RDM' and warlocks_mantle.Back) then
        gcmage.DoPrecast(sets, fastCastValue + 0.02, cureCastMeritValue)
        gFunc.EquipSet('warlocks_mantle')
    else
        gcmage.DoPrecast(sets, fastCastValue, cureCastMeritValue)
    end

    -- DoPrecast re-applies Weapon_Loadout_N; keep the level-based weapon below the threshold.
    ReapplyLevelWeapon(AshitaCore:GetMemoryManager():GetPlayer():GetMainJobLevel())
end

profile.HandleMidcast = function()
    RefreshTierSets()
    gcmage.DoMidcast(sets, ninSJMaxMP, extraThreshold, blmSJMaxMP, rdmSJMaxMP, drkSJMaxMP)

    local action = gData.GetAction()
    if (action.Skill == 'Enhancing Magic') then
        if (string.match(action.Name, 'Regen')) then
            gFunc.EquipSet('Regen')
        elseif (string.match(action.Name, 'Bar')) then
            gFunc.EquipSet('Barspell')
        end
    elseif (string.match(action.Name, 'Banish')
        or string.match(action.Name, 'Holy')
        or (string.match(action.Name, 'Cure') and gData.GetActionTarget().Type == 'Monster')
    ) then
        if (republic_circlet.Head) then
            if (conquest:GetInsideControl()) then
                print(chat.header('LAC - WHM'):append(chat.message('In Region - Using Republic Circlet')))
                gFunc.EquipSet('republic_circlet')
            end
        end
    end

    gcmage.EquipWeaponLoadout()

    -- DoMidcast / EquipWeaponLoadout re-apply Weapon_Loadout_N; keep the level-based weapon below the threshold.
    ReapplyLevelWeapon(AshitaCore:GetMemoryManager():GetPlayer():GetMainJobLevel())
end

return profile
