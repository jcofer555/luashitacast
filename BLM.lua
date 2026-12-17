-- levelsync-tiers v1 (2026-12-15)
local profile = {}

local fastCastValue = 0.04 -- 4% from gear listed in Precast set
local snapShotValue = 0.00 -- 0% from gear listed in Preshot set

-- The following are provided as convenient saved settings over using the /setmp command. Not all SJs will be covered. e.g. DRG and usage of the command in these cases is required.
local ninSJMaxMP = 376 -- The Max MP you have when /nin in your idle set
local whmSJMaxMP = 406 -- The Max MP you have when /whm in your idle set
local rdmSJMaxMP = 399 -- The Max MP you have when /rdm in your idle set

local extraThreshold = 850 -- The minimum MP for which NukeExtra StoneskinExtra, and PhalanxExtra set will be used instead of regular sets (to allow additional nukes using max mp sets or specific defensive buffing above idle max mp thresholds)

-- Below this main job level, the level-based Main/Sub (wands) from Idle_Priority always wins over the
-- elemental staves. Set this to the level where you can actually equip your staves
-- (Dark Staff / Light Staff = 51; adjust to taste).
-- At or above this level, Idle_Priority never touches Main/Sub, the staves work normally
-- and the idle staff is equipped via the idle_staff set (Dark Staff + Raptor Strap +1, as before).
local weapon_override_below_level = 51

--[[
TIERED SETS (read this once)
----------------------------
Every gear slot in every set below is a LIST of entries instead of a single item:

    Head = {
        { Name = 'Seer\'s Crown +1', Level = 29, Rank = 100 },
        { Name = 'Seer\'s Crown',    Level = 29, Rank = 99 },
    },

  * The highest Rank that you OWN wins (HQ above NQ, artifact/relic families ranked per slot).
  * Level is only an eligibility threshold. In addition, the item's real equip level from the game
    is checked (and that your main job can wear it), so an item above your (level-synced) main job
    level is skipped automatically.
  * Priority = <n> on an entry is passed straight through to LuAshitacast.
  * Names that don't exist on the server are skipped automatically, so extra guesses are harmless.
  * At load every list-style slot is pulled out of its set and the set is rebuilt from your bags
    (at most every 5 seconds, and whenever your level changes) by RefreshTierSets.
  * Idle_Priority / Healing_Priority work the same way but are built by BuildLevelSet.
  * 'displaced' entries are placeholders that remove the piece in that slot.
  * Yellow / YellowHNM (HP-down sets) should list ONE exact item per slot, see the note at those sets.
]]

-- Comment out the equipment within these sets if you do not have them or do not wish to use them
local warlocks_mantle = { -- Don't add 2% to fastCastValue for this as it is SJ dependant
    Back = {
        { Name = 'Warlock\'s Mantle', Level = 1, Rank = 100 },
    },
}
local republic_circlet = {
    Head = {
        { Name = 'Republic Circlet', Level = 1, Rank = 100 },
    },
}
local opuntia_hoop = {
    Ring1 = {
        { Name = 'Opuntia Hoop', Level = 1, Rank = 100 },
    },
}
local diabolos_pole = {
    Main = {
        { Name = 'Diabolos\'s Pole', Level = 1, Rank = 100 },
    },
}
local sorcerers_ring = {
    Ring1 = { -- This is Ring1 instead of Ring2 to allow Ice Ring to work as well in gcmage.lua
        { Name = 'Sorcerer\'s Ring', Level = 1, Rank = 100 },
    },
}
local sorcerers_tonban = {
    Legs = {
        { Name = 'Src. Tonban +1', Level = 1, Rank = 100, Priority = 50 },
    },
}

-- Disabled on horizon_safe_mode
local sorcerers_earring_hp_threshold = 356 -- HP at which Sorcerer's Earring set is equipped
local sorcerers_earring = { -- 1424
    Main = {
        { Name = 'Terra\'s Staff', Level = 1, Rank = 100 },
    },
    Ammo = {
        { Name = 'Phtm. Tathlum', Level = 1, Rank = 100, Priority = 50 },
    },
    Head = {
        { Name = 'Genie Tiara', Level = 1, Rank = 100 },
    },
    Neck = {
        { Name = 'Shield Pendant', Level = 1, Rank = 100, Priority = 20 },
    },
    Ear1 = {
        { Name = 'Cassie Earring', Level = 1, Rank = 100, Priority = 20 },
    },
    Ear2 = {
        { Name = 'Sorcerer\'s Earring', Level = 1, Rank = 100 },
    },
    Body = {
        { Name = 'Src. Coat +1', Level = 1, Rank = 100, Priority = 70 },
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
        { Name = 'Silk Slacks +1', Level = 1, Rank = 100, Priority = 60 },
    },
    Feet = {
        { Name = 'Root Sabots', Level = 1, Rank = 100, Priority = 60 },
    },
}

-- The sets below are normally defined at the top of gcmage.lua. They are declared here as tiered sets instead:
-- RefreshTierSets fills the (shared) gcmage tables with the best piece that you own, so you never have to edit
-- gcmage.lua. Staves are active exactly as in gcmage (HQ staff above the NQ staff, Sub = displaced);
-- everything else is commented out as in gcmage. Uncomment the pieces that you own.
local claustrum = {
    Main = {
        { Name = 'Claustrum', Level = 1, Rank = 100 },
    },
}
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
-- For Meleeing on WHM, BRD or RDM (gcmage never applies the TP sets on BLM, listed only because gcmage owns these tables).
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

local idle_staff = { -- Idle staff (original Idle Main/Sub for level 51+). Equipped only at/above weapon_override_below_level; the elemental staves still override it while casting.
    Main = {
        { Name = 'Pluto\'s Staff', Level = 51, Rank = 100 },
        { Name = 'Dark Staff', Level = 51, Rank = 99 },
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
    -- Main/Sub (wands) are only used below weapon_override_below_level; at/above it the
    -- idle staff comes from the idle_staff set (see HandleDefault).
    -- Every entry is ranked (100 = tried first); the +1 (HQ) version of an item sits directly
    -- above its NQ version. The IdleALT (Alternate idle) set was empty, so there is no IdleALT_Priority.
    Idle_Priority = {
        -- Dark Staff / Raptor Strap (Level 51+) are handled by the idle_staff set at/above weapon_override_below_level.
        Main = {
            { Name = 'Solid Wand', Level = 32, Rank = 100 },
            { Name = 'Yew Wand +1', Level = 18, Rank = 99 },
            { Name = 'Yew Wand', Level = 18, Rank = 98 },
            { Name = 'Willow Wand +1', Level = 9, Rank = 97 },
            { Name = 'Willow Wand', Level = 9, Rank = 96 },
            { Name = 'Maple Wand', Level = 1, Rank = 95 },
        },
        Sub = {
            { Name = 'Raptor Strap +1', Level = 55, Rank = 100 },
            { Name = 'Raptor Strap', Level = 55, Rank = 99 },
            { Name = 'displaced', Level = 51, Rank = 98 },
        },
        Head = {
            { Name = 'Seer\'s Crown +1', Level = 29, Rank = 100 },
            { Name = 'Seer\'s Crown', Level = 29, Rank = 99 },
            { Name = 'Silver Hairpin', Level = 20, Rank = 98 },
            { Name = 'Brass Hairpin +1', Level = 10, Rank = 97 },
            { Name = 'Brass Hairpin', Level = 10, Rank = 96 },
            { Name = 'Bone Hairpin +1', Level = 5, Rank = 95 },
            { Name = 'Bone Hairpin', Level = 5, Rank = 94 },
        },
        Neck = {
            { Name = 'Promise Badge', Level = 48, Rank = 100 },
            { Name = 'Holy Phial', Level = 26, Rank = 99 },
            { Name = 'Justice Badge', Level = 7, Rank = 98 },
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
            { Name = 'Seer\'s Tunic +1', Level = 29, Rank = 100 },
            { Name = 'Seer\'s Tunic', Level = 29, Rank = 99 },
            { Name = 'Baron\'s Saio', Level = 20, Rank = 98 },
            { Name = 'Linen Robe', Level = 12, Rank = 97 },
            { Name = 'Fsh. Tunica', Level = 1, Rank = 96 },
            { Name = 'Hume Tunic', Level = 1, Rank = 95 },
            { Name = 'Hume Vest', Level = 1, Rank = 94 },
            { Name = 'Elvaan Jerkin', Level = 1, Rank = 93 },
            { Name = 'Elvaan Bodice', Level = 1, Rank = 92 },
            { Name = 'Tarutaru Kaftan', Level = 1, Rank = 91 },
            { Name = 'Mithran Separates', Level = 1, Rank = 90 },
            { Name = 'Galkan Surcoat', Level = 1, Rank = 89 },
        },
        Hands = {
            { Name = 'Devotee\'s Mitts', Level = 27, Rank = 100 },
            { Name = 'Baron\'s Cuffs', Level = 20, Rank = 99 },
            { Name = 'Mitts', Level = 8, Rank = 98 },
            { Name = 'Fsh. Gloves', Level = 1, Rank = 97 },
            { Name = 'Hume M Gloves', Level = 1, Rank = 96 },
            { Name = 'Hume F Gloves', Level = 1, Rank = 95 },
            { Name = 'Elvaan Gloves', Level = 1, Rank = 94 },
            { Name = 'Elvaan Gauntlets', Level = 1, Rank = 93 },
            { Name = 'Tarutaru Mitts', Level = 1, Rank = 92 },
            { Name = 'Mithran Gauntlets', Level = 1, Rank = 91 },
            { Name = 'Galkan Bracers', Level = 1, Rank = 90 },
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
            { Name = 'Seer\'s Slacks +1', Level = 29, Rank = 100 },
            { Name = 'Seer\'s Slacks', Level = 29, Rank = 99 },
            { Name = 'Baron\'s Slops', Level = 20, Rank = 98 },
            { Name = 'Linen Slops', Level = 12, Rank = 97 },
            { Name = 'Slacks', Level = 8, Rank = 96 },
            { Name = 'Fisherman\'s Hose', Level = 1, Rank = 95 },
            { Name = 'Hume Slacks', Level = 1, Rank = 94 },
            { Name = 'Hume Pants', Level = 1, Rank = 93 },
            { Name = 'Elvaan M Chausses', Level = 1, Rank = 92 },
            { Name = 'Elvaan F Chausses', Level = 1, Rank = 91 },
            { Name = 'Tarutaru Braccae', Level = 1, Rank = 90 },
            { Name = 'Mithran Loincloth', Level = 1, Rank = 89 },
            { Name = 'Galkan Braguette', Level = 1, Rank = 88 },
        },
        Feet = {
            { Name = 'Seer\'s Pumps +1', Level = 29, Rank = 100 },
            { Name = 'Seer\'s Pumps', Level = 29, Rank = 99 },
            { Name = 'Mage\'s Sandals', Level = 20, Rank = 98 },
            { Name = 'Holly Clogs', Level = 12, Rank = 97 },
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
    -- /healing mode. Same rules as Idle_Priority (list order decides, Rank orders the ranked entries,
    -- the item's real equip level is checked). It is layered on top of the normal level idle, so any slot you leave
    -- out keeps whatever the idle put there. Unlike Idle_Priority, Main/Sub are NOT skipped at/above
    -- weapon_override_below_level: /healing always wields its own Main/Sub (Light Staff, then wands ...).
    -- Replace the examples below with your own gear.
    -- This is also used to build the Cure set (see RefreshCureSet below).
    Healing_Priority = {
        Main = {
            { Name = 'Apollo\'s Staff', Level = 51, Rank = 100 },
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
            { Name = 'displaced', Level = 51, Rank = 98 },
        },
        Head = {
            { Name = 'Electrum Hairpin', Level = 40, Rank = 100 },
            { Name = 'Seer\'s Crown +1', Level = 29, Rank = 99 },
            { Name = 'Seer\'s Crown', Level = 29, Rank = 98 },
            { Name = 'Silver Hairpin', Level = 20, Rank = 97 },
            { Name = 'Brass Hairpin +1', Level = 10, Rank = 96 },
            { Name = 'Brass Hairpin', Level = 10, Rank = 95 },
            { Name = 'Bone Hairpin +1', Level = 5, Rank = 94 },
            { Name = 'Bone Hairpin', Level = 5, Rank = 93 },
        },
        Neck = {
            { Name = 'Promise Badge', Level = 48, Rank = 100 },
            { Name = 'Holy Phial', Level = 26, Rank = 99 },
            { Name = 'Justice Badge', Level = 7, Rank = 98 },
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
            { Name = 'Ryl.Sqr. Robe +1', Level = 43, Rank = 100 },
            { Name = 'Ryl.Sqr. Robe', Level = 43, Rank = 99 },
            { Name = 'Seer\'s Tunic +1', Level = 29, Rank = 98 },
            { Name = 'Seer\'s Tunic', Level = 29, Rank = 97 },
            { Name = 'Baron\'s Saio', Level = 20, Rank = 96 },
            { Name = 'Linen Robe', Level = 12, Rank = 95 },
            { Name = 'Fsh. Tunica', Level = 1, Rank = 94 },
            { Name = 'Hume Tunic', Level = 1, Rank = 93 },
            { Name = 'Hume Vest', Level = 1, Rank = 92 },
            { Name = 'Elvaan Jerkin', Level = 1, Rank = 91 },
            { Name = 'Elvaan Bodice', Level = 1, Rank = 90 },
            { Name = 'Tarutaru Kaftan', Level = 1, Rank = 89 },
            { Name = 'Mithran Separates', Level = 1, Rank = 88 },
            { Name = 'Galkan Surcoat', Level = 1, Rank = 87 },
        },
        Hands = {
            { Name = 'Devotee\'s Mitts', Level = 27, Rank = 100 },
            { Name = 'Baron\'s Cuffs', Level = 20, Rank = 99 },
            { Name = 'Mitts', Level = 8, Rank = 98 },
            { Name = 'Fsh. Gloves', Level = 1, Rank = 97 },
            { Name = 'Hume M Gloves', Level = 1, Rank = 96 },
            { Name = 'Hume F Gloves', Level = 1, Rank = 95 },
            { Name = 'Elvaan Gloves', Level = 1, Rank = 94 },
            { Name = 'Elvaan Gauntlets', Level = 1, Rank = 93 },
            { Name = 'Tarutaru Mitts', Level = 1, Rank = 92 },
            { Name = 'Mithran Gauntlets', Level = 1, Rank = 91 },
            { Name = 'Galkan Bracers', Level = 1, Rank = 90 },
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
            { Name = 'Seer\'s Slacks +1', Level = 29, Rank = 100 },
            { Name = 'Seer\'s Slacks', Level = 29, Rank = 99 },
            { Name = 'Baron\'s Slops', Level = 20, Rank = 98 },
            { Name = 'Linen Slops', Level = 12, Rank = 97 },
            { Name = 'Slacks', Level = 8, Rank = 96 },
            { Name = 'Fisherman\'s Hose', Level = 1, Rank = 95 },
            { Name = 'Hume Slacks', Level = 1, Rank = 94 },
            { Name = 'Hume Pants', Level = 1, Rank = 93 },
            { Name = 'Elvaan M Chausses', Level = 1, Rank = 92 },
            { Name = 'Elvaan F Chausses', Level = 1, Rank = 91 },
            { Name = 'Tarutaru Braccae', Level = 1, Rank = 90 },
            { Name = 'Mithran Loincloth', Level = 1, Rank = 89 },
            { Name = 'Galkan Braguette', Level = 1, Rank = 88 },
        },
        Feet = {
            { Name = 'Seer\'s Pumps +1', Level = 29, Rank = 100 },
            { Name = 'Seer\'s Pumps', Level = 29, Rank = 99 },
            { Name = 'Mage\'s Sandals', Level = 20, Rank = 98 },
            { Name = 'Holly Clogs', Level = 12, Rank = 97 },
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
    -- Filled in automatically every HandleDefault while /healing is active
    -- (level idle + Healing_Priority). Used by gcmage for the interim set.
    Healing = {},
    IdleMaxMP = {},
    Resting = {
        Main = {
            { Name = 'Pluto\'s Staff', Level = 51, Rank = 100 },
            { Name = 'Dark Staff', Level = 51, Rank = 99 },
        },
        Neck = {
            { Name = 'Beak Necklace', Level = 50, Rank = 100 },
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

    DT = {
        Main = {
            { Name = 'Terra\'s Staff', Level = 1, Rank = 100 },
        },
        Head = {
            { Name = 'Genie Tiara', Level = 1, Rank = 100 },
        },
        Body = {
            { Name = 'Src. Coat +1', Level = 1, Rank = 100, Priority = 70 },
        },
        Ring1 = {
            { Name = 'Jelly Ring', Level = 1, Rank = 100 },
        },
        Ring2 = {
            { Name = 'Sattva Ring', Level = 1, Rank = 100, Priority = 60 },
        },
        Back = {
            { Name = 'Umbra Cape', Level = 1, Rank = 100 },
        },
        Waist = {
            { Name = 'Sorcerer\'s Belt', Level = 1, Rank = 100, Priority = 60 },
        },
        Legs = {
            { Name = 'Genie Lappas', Level = 1, Rank = 100 },
        },
    },
    MDT = {
        Main = {
            { Name = 'Terra\'s Staff', Level = 1, Rank = 100 },
        },
        Head = {
            { Name = 'Dream Ribbon', Level = 1, Rank = 100 },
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
            { Name = 'Dalmatica', Level = 1, Rank = 100, Priority = 10 },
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
            { Name = 'Hexerei Cape', Level = 1, Rank = 100, Priority = 50 },
        },
        Waist = {
            { Name = 'Sorcerer\'s Belt', Level = 1, Rank = 100, Priority = 60 },
        },
        Feet = {
            { Name = 'Root Sabots', Level = 1, Rank = 100, Priority = 60 },
        },
    },
    FireRes = {
        Main = { -- 20
            { Name = 'Neptune\'s Staff', Level = 1, Rank = 100 },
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
        Body = {
            { Name = 'Dalmatica', Level = 1, Rank = 100, Priority = 10 },
        },
        Hands = {
            { Name = 'Merman\'s Bangles', Level = 1, Rank = 100 },
        },
        Ring1 = { -- 10
            { Name = 'Triumph Ring', Level = 1, Rank = 100 },
        },
        Ring2 = { -- 10
            { Name = 'Malflame Ring', Level = 1, Rank = 100 },
        },
        Back = {
            { Name = 'Hexerei Cape', Level = 1, Rank = 100, Priority = 50 },
        },
        Waist = { -- 20
            { Name = 'Water Belt', Level = 1, Rank = 100 },
        },
        Legs = {
            { Name = 'Silk Slacks +1', Level = 1, Rank = 100, Priority = 60 },
        },
        Feet = { -- 7
            { Name = 'Power Sandals', Level = 1, Rank = 100 },
        },
    },
    IceRes = {
        Main = { -- 20
            { Name = 'Vulcan\'s Staff', Level = 1, Rank = 100 },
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
        Body = {
            { Name = 'Dalmatica', Level = 1, Rank = 100, Priority = 10 },
        },
        Hands = {
            { Name = 'Merman\'s Bangles', Level = 1, Rank = 100 },
        },
        Ring1 = { -- 10
            { Name = 'Omniscient Ring', Level = 1, Rank = 100 },
        },
        Ring2 = { -- 10
            { Name = 'Malfrost Ring', Level = 1, Rank = 100 },
        },
        Back = { -- 8
            { Name = 'Aurora Mantle +1', Level = 1, Rank = 100, Priority = 50 },
        },
        Waist = { -- 20
            { Name = 'Fire Belt', Level = 1, Rank = 100 },
        },
        Legs = {
            { Name = 'Silk Slacks +1', Level = 1, Rank = 100, Priority = 60 },
        },
        Feet = { -- 10
            { Name = 'T.M. Pigaches +2', Level = 1, Rank = 100 },
        },
    },
    LightningRes = {
        Main = { -- 20
            { Name = 'Terra\'s Staff', Level = 1, Rank = 100 },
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
        Body = { -- 5
            { Name = 'Flora Cotehardie', Level = 1, Rank = 100, Priority = 10 },
        },
        Hands = {
            { Name = 'Merman\'s Bangles', Level = 1, Rank = 100 },
        },
        Ring1 = { -- 10
            { Name = 'Adroit Ring', Level = 1, Rank = 100 },
        },
        Ring2 = { -- 10
            { Name = 'Malflash Ring', Level = 1, Rank = 100 },
        },
        Back = {
            { Name = 'Hexerei Cape', Level = 1, Rank = 100, Priority = 50 },
        },
        Waist = { -- 20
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
        Main = { -- 20
            { Name = 'Auster\'s Staff', Level = 1, Rank = 100 },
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
        Body = { -- 12
            { Name = 'Gaia Doublet +1', Level = 1, Rank = 100 },
        },
        Hands = {
            { Name = 'Merman\'s Bangles', Level = 1, Rank = 100 },
        },
        Ring1 = { -- 10
            { Name = 'Robust Ring', Level = 1, Rank = 100 },
        },
        Ring2 = { -- 10
            { Name = 'Maldust Ring', Level = 1, Rank = 100 },
        },
        Back = { -- 7
            { Name = 'Blue Cape +1', Level = 1, Rank = 100, Priority = 30 },
        },
        Waist = { -- 20
            { Name = 'Wind Belt', Level = 1, Rank = 100 },
        },
        Legs = {
            { Name = 'Silk Slacks +1', Level = 1, Rank = 100, Priority = 60 },
        },
        Feet = { -- 4
            { Name = 'Cmb.Cst. Shoes', Level = 1, Rank = 100 },
        },
    },
    WindRes = {
        Main = { -- 20
            { Name = 'Aquilo\'s Staff', Level = 1, Rank = 100 },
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
        Body = {
            { Name = 'Dalmatica', Level = 1, Rank = 100, Priority = 10 },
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
            { Name = 'Aurora Mantle +1', Level = 1, Rank = 100, Priority = 50 },
        },
        Waist = { -- 20
            { Name = 'Ice Belt', Level = 1, Rank = 100 },
        },
        Legs = {
            { Name = 'Silk Slacks +1', Level = 1, Rank = 100, Priority = 60 },
        },
        Feet = { -- 4
            { Name = 'Air Solea +1', Level = 1, Rank = 100 },
        },
    },
    WaterRes = {
        Main = { -- 20
            { Name = 'Jupiter\'s Staff', Level = 1, Rank = 100 },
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
        Body = {
            { Name = 'Dalmatica', Level = 1, Rank = 100, Priority = 10 },
        },
        Hands = { -- 7
            { Name = 'Silk Cuffs +1', Level = 1, Rank = 100 },
        },
        Ring1 = { -- 10
            { Name = 'Communion Ring', Level = 1, Rank = 100 },
        },
        Ring2 = { -- 10
            { Name = 'Malflood Ring', Level = 1, Rank = 100 },
        },
        Back = { -- 7
            { Name = 'Blue Cape +1', Level = 1, Rank = 100, Priority = 30 },
        },
        Waist = { -- 20
            { Name = 'Lightning Belt', Level = 1, Rank = 100 },
        },
        Legs = { -- 7
            { Name = 'Frog Trousers', Level = 1, Rank = 100 },
        },
        Feet = {
            { Name = 'Root Sabots', Level = 1, Rank = 100, Priority = 60 },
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
        Ear1 = {
            { Name = 'Loquac. Earring', Level = 1, Rank = 100, Priority = 50 },
        },
        Feet = {
            { Name = 'Rostrum Pumps', Level = 1, Rank = 100, Priority = 10 },
        },
    },
    SIRD = { -- Override sets (Resistance / Evasion) take precedence if in use.
        Main = { -- 25
            { Name = 'Eremite\'s Wand +1', Level = 1, Rank = 100, Priority = 50 },
        },
        Sub = {
            { Name = 'Genbu\'s Shield', Level = 1, Rank = 100 },
        },
        Head = { -- 10
            { Name = 'Nashira Turban', Level = 1, Rank = 100 },
        },
        Neck = { -- 5
            { Name = 'Willpower Torque', Level = 1, Rank = 100 },
        },
        Ear2 = { -- 8
            { Name = 'Magnetic Earring', Level = 1, Rank = 100, Priority = 50 },
        },
        Back = {
            { Name = 'Shadow Mantle', Level = 1, Rank = 100 },
        },
        Waist = { -- 10
            { Name = 'Druid\'s Rope', Level = 1, Rank = 100 },
        },
        Feet = { -- 20
            { Name = 'Wizard\'s Sabots', Level = 1, Rank = 100, Priority = 50 },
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
            { Name = 'Nashira Gages', Level = 1, Rank = 100 },
        },
        Back = {
            { Name = 'Shadow Mantle', Level = 1, Rank = 100 },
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
    ConserveMP = {
        Ammo = {
            { Name = 'Dream Sand', Level = 1, Rank = 100, Priority = 50 },
        },
        Ear2 = {
            { Name = 'Magnetic Earring', Level = 1, Rank = 100, Priority = 50 },
        },
    },

    -- Rebuilt automatically from level idle + Healing_Priority by
    -- RefreshCureSet() below, but only right before a Healing Magic
    -- midcast (see HandleMidcast). Anything you uncomment here is layered
    -- on top of that and wins per slot (Cure only).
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
            { Name = 'Magnetic Earring', Level = 1, Rank = 100, Priority = 50 },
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
        Body = {
            { Name = 'Nashira Manteel', Level = 1, Rank = 100 },
        },
        Back = {
            { Name = 'Altruistic Cape', Level = 1, Rank = 100, Priority = 50 },
        },
        Legs = {
            { Name = 'Druid\'s Slops', Level = 1, Rank = 100 },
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
            { Name = 'Nashira Gages', Level = 1, Rank = 100 },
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
            { Name = 'Nashira Seraweels', Level = 1, Rank = 100 },
        },
        Feet = {
            { Name = 'Genie Huaraches', Level = 1, Rank = 100 },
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
            { Name = 'Cmn. Earring', Level = 1, Rank = 100 },
        },
        Body = {
            { Name = 'Mahatma Hpl.', Level = 1, Rank = 100 },
        },
        Hands = {
            { Name = 'Devotee\'s Mitts', Level = 27, Rank = 100, Priority = 50 },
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
            { Name = 'Mahatma Slops', Level = 1, Rank = 100 },
        },
        Feet = {
            { Name = 'Mahatma Pigaches', Level = 1, Rank = 100, Priority = 10 },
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

    Enfeebling = {
        Head = {
            { Name = 'Genie Tiara', Level = 1, Rank = 100 },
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
            { Name = 'Wzd. Coat +1', Level = 1, Rank = 100, Priority = 50 },
        },
        Hands = {
            { Name = 'Nashira Gages', Level = 1, Rank = 100 },
        },
        Ring1 = {
            { Name = 'Shadow Ring', Level = 1, Rank = 100 },
        },
        Ring2 = {
            { Name = 'Vivian Ring', Level = 1, Rank = 100, Priority = 10 },
        },
        Back = {
            { Name = 'Altruistic Cape', Level = 1, Rank = 100, Priority = 50 },
        },
        Waist = {
            { Name = 'Swift Belt', Level = 1, Rank = 100 },
        },
        Legs = {
            { Name = 'Genie Lappas', Level = 1, Rank = 100 },
        },
        Feet = {
            { Name = 'Nashira Crackows', Level = 1, Rank = 100 },
        },
    },
    EnfeeblingMND = {
        Ammo = {
            { Name = 'Hedgehog Bomb', Level = 1, Rank = 100, Priority = 50 },
        },
        Ear2 = {
            { Name = 'Cmn. Earring', Level = 1, Rank = 100 },
        },
        Hands = {
            { Name = 'Devotee\'s Mitts', Level = 27, Rank = 100, Priority = 50 },
        },
        Ring1 = {
            { Name = 'Aqua Ring', Level = 1, Rank = 100 },
        },
        Ring2 = {
            { Name = 'Communion Ring', Level = 1, Rank = 100 },
        },
        Waist = {
            { Name = 'Penitent\'s Rope', Level = 1, Rank = 100, Priority = -10 },
        },
        Feet = {
            { Name = 'Mahatma Pigaches', Level = 1, Rank = 100, Priority = 10 },
        },
    },
    EnfeeblingINT = {
        Ammo = {
            { Name = 'Phtm. Tathlum', Level = 1, Rank = 100, Priority = 50 },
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
        Waist = {
            { Name = 'Sorcerer\'s Belt', Level = 1, Rank = 100, Priority = 60 },
        },
        Feet = {
            { Name = 'Src. Sabots +1', Level = 1, Rank = 100, Priority = 50 },
        },
    },
    EnfeeblingACC = {},

    Banish = {},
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
            { Name = 'Src. Gloves +1', Level = 1, Rank = 100, Priority = 50 },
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
            { Name = 'Sorcerer\'s Belt', Level = 1, Rank = 100, Priority = 60 },
        },
        Legs = {
            { Name = 'Wzd. Tonban +1', Level = 1, Rank = 100, Priority = 50 },
        },
        Feet = {
            { Name = 'Genie Huaraches', Level = 1, Rank = 100 },
        },
    },
    Stun = {
        Ear2 = {
            { Name = 'Loquac. Earring', Level = 1, Rank = 100, Priority = 50 },
        },
        Hands = {
            { Name = 'Nashira Gages', Level = 1, Rank = 100 },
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

    -- NOTE: Yellow / YellowHNM are HP-down sets. If you fill them in, list exactly ONE entry per slot (the exact piece whose HP
    -- you calculated); an HQ / fallback twin in the list would change your HP and break the HP-down threshold.
    -- BLM-advanced.lua (blm_advanced in gcmage.lua) builds its own plain-string sets and is intentionally not tiered.
    Yellow = { -- This will override Precast if /lag is turned on or the spell casting time is too short. e.g. Tier 1: "Stone"
    },
    YellowHNM = {
    },

    Nuke = {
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
            { Name = 'Novio Earring', Level = 1, Rank = 100 },
        },
        Ear2 = {
            { Name = 'Moldavite Earring', Level = 1, Rank = 100 },
        },
        Body = {
            { Name = 'Genie Weskit', Level = 1, Rank = 100 },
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
        Back = {
            { Name = 'Prism Cape', Level = 1, Rank = 100, Priority = 70 },
        },
        Waist = {
            { Name = 'Sorcerer\'s Belt', Level = 1, Rank = 100, Priority = 60 },
        },
        Legs = {
            { Name = 'Mahatma Slops', Level = 1, Rank = 100 },
        },
        Feet = {
            { Name = 'Src. Sabots +1', Level = 1, Rank = 100, Priority = 50 },
        },
    },
    NukeHNM = {
        Head = {
            { Name = 'Wzd. Petasos +1', Level = 1, Rank = 100, Priority = 50 },
        },
        Ear2 = {
            { Name = 'Novia Earring', Level = 1, Rank = 100 },
        },
        Body = {
            { Name = 'Mahatma Hpl.', Level = 1, Rank = 100 },
        },
        Hands = {
            { Name = 'Wzd. Gloves +1', Level = 1, Rank = 100, Priority = 50 },
        },
        Back = {
            { Name = 'Mahatma Cape', Level = 1, Rank = 100, Priority = 50 },
        },
        Waist = {
            { Name = 'Penitent\'s Rope', Level = 1, Rank = 100, Priority = -10 },
        },
    },
    NukeACC = {
        Head = {
            { Name = 'Src. Petasos +1', Level = 1, Rank = 100, Priority = 50 },
        },
        Neck = {
            { Name = 'Elemental Torque', Level = 1, Rank = 100 },
        },
        Hands = {
            { Name = 'Wzd. Gloves +1', Level = 1, Rank = 100, Priority = 50 },
        },
        Back = {
            { Name = 'Merciful Cape', Level = 1, Rank = 100, Priority = 50 },
        },
        Feet = {
            { Name = 'Nashira Crackows', Level = 1, Rank = 100 },
        },
    },
    NukeDOT = {
        Main = {
            { Name = 'Kirin\'s Pole', Level = 1, Rank = 100 },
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
        Body = {
            { Name = 'Mahatma Hpl.', Level = 1, Rank = 100 },
        },
        Hands = {
            { Name = 'Wzd. Gloves +1', Level = 1, Rank = 100, Priority = 50 },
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
            { Name = 'Sorcerer\'s Belt', Level = 1, Rank = 100, Priority = 60 },
        },
        Legs = {
            { Name = 'Mahatma Slops', Level = 1, Rank = 100 },
        },
        Feet = {
            { Name = 'Src. Sabots +1', Level = 1, Rank = 100, Priority = 50 },
        },
    },
    NukeExtra = {
        Head = {
            { Name = 'Zenith Crown +1', Level = 1, Rank = 100, Priority = 100 },
        },
        Ring1 = {
            { Name = 'Serket Ring', Level = 1, Rank = 100, Priority = 10 },
        },
        Ring2 = {
            { Name = 'Vivian Ring', Level = 1, Rank = 100, Priority = 10 },
        },
        Back = {
            { Name = 'Merciful Cape', Level = 1, Rank = 100, Priority = 50 },
        },
    },
    MB = {
        Ammo = {
            { Name = 'Dream Sand', Level = 1, Rank = 100, Priority = 50 },
        },
        Hands = {
            { Name = 'Src. Gloves +1', Level = 1, Rank = 100, Priority = 50 },
        },
        Back = {
            { Name = 'Maledictor\'s Shawl', Level = 1, Rank = 100 },
        },
    },
    MBHNM = {
        Hands = {
            { Name = 'Wzd. Gloves +1', Level = 1, Rank = 100, Priority = 50 },
        },
        Back = {
            { Name = 'Mahatma Cape', Level = 1, Rank = 100, Priority = 50 },
        },
    },

    Preshot = {}, -- This set is pointless until ToAU+ when Snapshot on equipment is available
    Ranged = {
        Ammo = {
            { Name = 'Pebble', Level = 1, Rank = 100 },
        },
    },

    LockSet1 = {},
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
            { Name = 'Hydra Doublet', Level = 1, Rank = 100, Priority = 50 },
        },
        Hands = {
            { Name = 'Zenith Mitts +1', Level = 1, Rank = 100, Priority = 10 },
        },
        Ring1 = {
            { Name = 'Serket Ring', Level = 1, Rank = 100, Priority = 10 },
        },
        Ring2 = {
            { Name = 'Bomb Queen Ring', Level = 1, Rank = 100, Priority = 60 },
        },
        Back = {
            { Name = 'Summoner\'s Cape', Level = 1, Rank = 100, Priority = 50 },
        },
        Waist = {
            { Name = 'Hierarch Belt', Level = 1, Rank = 100, Priority = 50 },
        },
        Legs = {
            { Name = 'Evk. Spats +1', Level = 1, Rank = 100, Priority = 50 },
        },
        Feet = {
            { Name = 'Evk. Pigaches +1', Level = 1, Rank = 100, Priority = 50 },
        },
    },

    WeaponBash = {
        Main = {
            { Name = 'Terra\'s Staff', Level = 1, Rank = 100 },
        },
    },
}

profile.SetMacroBook = function()
    AshitaCore:GetChatManager():QueueCommand(1, '/macro book 3')
    AshitaCore:GetChatManager():QueueCommand(1, '/macro set 1')
end

--[[
--------------------------------
Everything below can be ignored.
--------------------------------
]]

gcmage = gFunc.LoadFile('common\\gcmage.lua')

sets.warlocks_mantle = warlocks_mantle
sets.republic_circlet = republic_circlet
sets.opuntia_hoop = opuntia_hoop
sets.diabolos_pole = diabolos_pole
sets.sorcerers_ring = sorcerers_ring
sets.sorcerers_tonban = sorcerers_tonban
sets.sorcerers_earring = sorcerers_earring
sets.claustrum = claustrum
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
sets.idle_staff = idle_staff

-- Pull every list-style (tiered) slot out of the plain sets. The plain set is left empty and is
-- refilled from your bags by RefreshTierSets. Idle_Priority / Healing_Priority are handled by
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

-- sets.Cure is replaced by RefreshCureSet (level idle + Healing_Priority + your own Cure gear). The tiered
-- slots of YOUR Cure set (anything you uncomment in sets.Cure) are therefore kept in a separate set that
-- RefreshTierSets keeps filled, so a rebuilt sets.Cure never clobbers or loses them.
local cureManual = {}
sets.CureManual = cureManual
if (tierDefs.Cure ~= nil) then
    tierDefs.CureManual = tierDefs.Cure
    tierDefs.Cure = nil
end

profile.Sets = gcmage.AppendSets(sets)

-- Builds a set from a priority table (sets.Idle_Priority / sets.Healing_Priority / a tiered set)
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
-- (Healing_Priority is built without the skip: /healing always wields its own Main/Sub.)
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

-- Without /NIN you can't dual wield, so skip 1h weapons in Sub (Sub is normally a grip or 'displaced' for BLM)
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

-- Healing_Priority (/healing and the Cure set), cached the same way. Main/Sub are not skipped.
local cachedHealing, cachedHealingLevel, cachedHealingAt = nil, 0, 0
local function GetLevelHealing(level)
    local now = os.clock()
    if (cachedHealing == nil or level ~= cachedHealingLevel or (now - cachedHealingAt) >= 5) then
        cachedHealing = BuildLevelSet(sets.Healing_Priority, level, false)
        cachedHealingLevel = level
        cachedHealingAt = now
    end
    return cachedHealing
end

-- Rebuilds every tiered set (DT, MDT, helper sets, ...) from the best tier you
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
-- Weapon_Loadout sets / elemental staves so low-level weapons are never overwritten by them.
-- With /healing active the Healing_Priority Main/Sub (layered over the idle ones, as in
-- HandleDefault) is the level weapon. Sub is only included when a Main was found, so a
-- 'displaced' Sub never strips your offhand while Main is left untouched.
local function GetLevelWeaponSet(level)
    local w = {}
    if (level < weapon_override_below_level) then
        local base = GetLevelIdle(level)
        if (gcdisplay ~= nil and gcdisplay.IdleSet == 'Healing') then
            base = gFunc.Combine(base, GetLevelHealing(level))
        end
        if (base.Main) then
            w.Main = base.Main
            if (base.Sub) then w.Sub = base.Sub end
        end
    end
    return w
end

-- Re-applies the level-based Main/Sub after gcmage / the weapon loadouts have equipped their weapons
-- (below weapon_override_below_level only; does nothing otherwise).
local function ReapplyLevelWeapon(level)
    local w = GetLevelWeaponSet(level)
    if (w.Main == nil) then
        return
    end
    gFunc.EquipSet(w)
end

-- Cure uses the same level-aware gear as /healing (level idle +
-- Healing_Priority). Anything you uncomment in sets.Cure above is
-- layered on top (via cureManual) and wins per slot.
-- Only called from HandleMidcast for Healing Magic, so Healing_Priority
-- is not evaluated until you actually cast a healing spell.
local function RefreshCureSet()
    local lvl = AshitaCore:GetMemoryManager():GetPlayer():GetMainJobLevel()
    local idle = GetLevelIdle(lvl)
    local healing = GetLevelHealing(lvl)
    sets.Cure = gFunc.Combine(gFunc.Combine(idle, healing), cureManual)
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
    RefreshTierSets()
    gcmage.DoCommands(args, sets)

    if (args[1] == 'horizonmode') then
        profile.HandleDefault()
    end
end

profile.HandleDefault = function()
    RefreshTierSets()
    -- Equip level-appropriate idle gear first; everything after this
    -- (DoDefault, IdleMaxMP, DT/MDT/resist sets, etc.) layers on top of it.
    -- Note: RefreshCureSet() is intentionally NOT called here. It is only
    -- needed right before a Healing Magic cast (see HandleMidcast).
    local myLevel = AshitaCore:GetMemoryManager():GetPlayer():GetMainJobLevel()
    local levelIdle = GetLevelIdle(myLevel)
    gFunc.EquipSet(levelIdle)

    -- At/above weapon_override_below_level Idle_Priority leaves Main/Sub alone, so keep the
    -- original idle staff (Dark Staff + Raptor Strap +1). The elemental staves applied while casting still win.
    if (myLevel >= weapon_override_below_level) then
        gFunc.EquipSet('idle_staff')
    end

    gcmage.DoDefault(sets, ninSJMaxMP, whmSJMaxMP, nil, rdmSJMaxMP, nil)

    -- /healing: level-synced idle with Healing_Priority layered on top.
    -- The combined result is stored in sets.Healing so gcmage can also use
    -- it as the interim set after a cast.
    if (gcdisplay.IdleSet == 'Healing') then
        local levelHealing = GetLevelHealing(myLevel)
        sets.Healing = gFunc.Combine(levelIdle, levelHealing)
        gFunc.EquipSet(sets.Healing)
    end

    local spikes = gData.GetBuffCount('Blaze Spikes') + gData.GetBuffCount('Shock Spikes') + gData.GetBuffCount('Ice Spikes')
    local isPhysical = gcdisplay.IdleSet == 'Normal' or gcdisplay.IdleSet == 'Alternate' or gcdisplay.IdleSet == 'DT'
    if (spikes > 0 and isPhysical) then
        gFunc.EquipSet('opuntia_hoop')
    end

    local player = gData.GetPlayer()
    local sorcerersEarringOn = false
    if (not gcinclude.horizon_safe_mode) then
        if (player.HP <= sorcerers_earring_hp_threshold) then
            gFunc.EquipSet('sorcerers_earring')
            sorcerersEarringOn = true
        end
    end

    gcmage.DoDefaultOverride()

    -- Equip Resting immediately (in addition to the delayed equip inside
    -- gcinclude.DoDefaultOverride) so it doesn't wait ~16 seconds to land.
    if (player.Status == 'Resting') then
        gFunc.EquipSet('Resting')
    end

    -- Re-apply last so nothing above can replace them:
    --  * Neck/Ear2 in normal idle, except for slots that IdleMaxMP / Town / Movement / republic_gold_medal /
    --    sorcerers_earring deliberately use (so gcmage's MaxMP idle keeps working)
    --  * level-based Main/Sub while below weapon_override_below_level
    local function slotClaimed(slot)
        if (sets.IdleMaxMP[slot] ~= nil or sets.Town[slot] ~= nil) then return true end
        if (player.IsMoving == true and sets.Movement[slot] ~= nil) then return true end
        if (slot == 'Neck' and sets.republic_gold_medal ~= nil and sets.republic_gold_medal.Neck ~= nil) then return true end
        if (sorcerersEarringOn and sets.sorcerers_earring[slot] ~= nil) then return true end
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
        gcmage.DoPrecast(sets, fastCastValue + 0.02, 0)
        gFunc.EquipSet('warlocks_mantle')
    else
        gcmage.DoPrecast(sets, fastCastValue, 0)
    end

    -- DoPrecast re-applies the weapon loadout; keep the level-based weapon below the threshold.
    ReapplyLevelWeapon(AshitaCore:GetMemoryManager():GetPlayer():GetMainJobLevel())
end

local ElementalDebuffs = T{ 'Burn','Rasp','Drown','Choke','Frost','Shock' }

-- Republic Circlet for potency nukes inside your nation's region (unchanged from the original HandleMidcast).
local function ApplyRepublicCirclet(player, action)
    if (republic_circlet.Head) then
        if (action.Skill == 'Elemental Magic' and gcdisplay.GetCycle('Mode') == 'Potency') then
            if (gcdisplay.GetToggle('Extra') and player.MP >= extraThreshold) then
                return
            end
            if (not ElementalDebuffs:contains(action.Name)) then
                if (conquest:GetInsideControl() and gcdisplay.GetToggle('HNM') == false and gcdisplay.GetCycle('Mode') ~= 'Accuracy') then
                    print(chat.header('LAC - BLM'):append(chat.message('In Region - Using Republic Circlet')))
                    gFunc.EquipSet('republic_circlet')
                end
            end
        end
    end
end

profile.HandleMidcast = function()
    RefreshTierSets()
    local player = gData.GetPlayer()
    local action = gData.GetAction()

    -- gcmage only reads sets.Cure inside EquipHealing, which runs for
    -- Healing Magic (Cure, Curaga, Cursna, -na spells, etc.). Skip the
    -- rebuild for everything else so Healing_Priority isn't scanned on
    -- unrelated casts.
    if (action ~= nil and action.Skill == 'Healing Magic') then
        RefreshCureSet()
    end

    gcmage.DoMidcast(sets, ninSJMaxMP, whmSJMaxMP, extraThreshold, rdmSJMaxMP, nil)

    ApplyRepublicCirclet(player, action)

    -- DoMidcast / EquipWeaponLoadout re-apply the weapon loadout; keep the level-based weapon below the threshold.
    ReapplyLevelWeapon(AshitaCore:GetMemoryManager():GetPlayer():GetMainJobLevel())
end

return profile
