-- levelsync-tiers v1 (2026-12-15)
local profile = {}

local fastCastValue = 0.04 -- 4% from gear listed in Precast set not including carbuncles cuffs or evokers boots
local snapShotValue = 0.00 -- 0% from gear listed in Preshot set

-- The period of time LAC will wait before equipping relevant equipment. 
-- It takes approx. 3.25 to 3.50 seconds for a BP to be executed.
-- 2.50 seconds is provided as a default conservative value which is typically sufficient worldwide but this value can be decreased if your internet is completely and consistently shit.
-- Do not increase this value beyond ~2.90 to allow for packet delay and the 0.25 sec loop delay on HandleDefault execution.
local petActionEquipmentDelay = 2.50

-- The following are provided as convenient saved settings over using the /setmp command. Not all SJs will be covered. e.g. DRG and usage of the command in these cases is required.
local whmSJMaxMP = nil -- The Max MP you have when /whm in your idle set

-- Disabled on horizon_safe_mode
local conjurersRingForced = false -- Default /cring value
local conjurersRingMaxHP = 737

-- Below this main job level, the level-based Main/Sub (staves) from Idle_Priority always wins over the
-- Weapon_Loadout sets and the elemental staves. Set this to the level where you can actually
-- equip your staves / loadout weapons (Light Staff = 51; adjust to taste).
-- At or above this level, Idle_Priority never touches Main/Sub, the loadouts / staves work normally
-- and the idle staff is equipped via the idle_staff set (Light Staff + Raptor Strap +1, as before).
local weapon_override_below_level = 51

--[[
TIERED SETS (read this once)
----------------------------
Every gear slot in every set below is a LIST of entries instead of a single item:

    Head = {
        { Name = 'Evoker\'s Horn +1', Level = 60, Rank = 100 },
        { Name = 'Evoker\'s Horn',    Level = 60, Rank = 99 },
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
]]

-- Comment out the equipment within these sets if you do not have them or do not wish to use them
local warlocks_mantle = { -- Don't add 2% to fastCastValue for this as it is SJ dependant
    Back = {
        { Name = 'Warlock\'s Mantle', Level = 1, Rank = 100 },
    },
}
local carbuncle_mitts = {
    Hands = {
        { Name = 'Carbuncle Mitts', Level = 20, Rank = 100, Priority = 50 },
    },
}
local yinyang_robe = {
    Body = {
        { Name = 'Yinyang Robe', Level = 1, Rank = 100, Priority = 50 },
    },
}
local summoners_doublet = {
    Body = {
        { Name = 'Smn. Doublet +1', Level = 1, Rank = 100, Priority = 50 },
    },
}
local summoners_horn = {
    Head = {
        { Name = 'Summoner\'s Horn', Level = 1, Rank = 100, Priority = 50 },
    },
}
local conjurers_ring = {
    Ring1 = {
        { Name = 'Conjurer\'s Ring', Level = 1, Rank = 100 },
    },
}
local bahamuts_staff = {
    Main = {
        { Name = 'Bahamut\'s Staff', Level = 1, Rank = 100, Priority = 50 },
    },
}

-- Disabled on horizon_safe_mode
local conjurers_earring_hp_threshold = 334 -- HP at which Conjurer's Earring set is equipped
local conjurers_earring = { -- 1339
    Main = {
        { Name = 'Terra\'s Staff', Level = 51, Rank = 100 },
        { Name = 'Earth Staff', Level = 51, Rank = 99 },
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
        { Name = 'Conjurer\'s Earring', Level = 1, Rank = 100 },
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
        { Name = 'Sattva Ring', Level = 1, Rank = 100, Priority = 60 },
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
-- For Meleeing (gcmage.DoDefault applies the TP sets on SMN too). Fenrir's Earring will be prioritised over Diabolos's Earring if using the same slot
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

local idle_staff = { -- Idle staff (original Idle Main/Sub for level 51+). Equipped only at/above weapon_override_below_level; Weapon_Loadout_N and the elemental staves still override it.
    Main = {
        { Name = 'Apollo\'s Staff', Level = 51, Rank = 100 },
        { Name = 'Light Staff', Level = 51, Rank = 99 },
        { Name = 'Kukulcan\'s Staff', Level = 40, Rank = 98 },
        { Name = 'Oak Staff +1', Level = 39, Rank = 97 },
        { Name = 'Oak Staff', Level = 39, Rank = 96 },
        { Name = 'Lgn. Staff', Level = 10, Rank = 95 },
        { Name = 'Ash Staff', Level = 1, Rank = 94 },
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
    -- Main/Sub (staves) are only used below weapon_override_below_level; at/above it the
    -- idle staff comes from the idle_staff set (see HandleDefault).
    -- Every entry is ranked (100 = tried first); the +1 (HQ) version of an item sits directly
    -- above its NQ version. The IdleALT (Alternate idle) set was empty, so there is no IdleALT_Priority.
    Idle_Priority = {
        -- Light Staff / Raptor Strap (Level 51+) are handled by the idle_staff set at/above weapon_override_below_level.
        Main = {
            { Name = 'Kukulcan\'s Staff', Level = 40, Rank = 100 },
            { Name = 'Oak Staff +1', Level = 39, Rank = 99 },
            { Name = 'Oak Staff', Level = 39, Rank = 98 },
            { Name = 'Lgn. Staff', Level = 10, Rank = 97 },
            { Name = 'Ash Staff', Level = 1, Rank = 96 },
        },
        Sub = {
            { Name = 'Raptor Strap +1', Level = 55, Rank = 100 },
            { Name = 'Raptor Strap', Level = 55, Rank = 99 },
            { Name = 'displaced', Level = 1, Rank = 98 },
        },
        Head = {
            { Name = 'Evoker\'s Horn +1', Level = 60, Rank = 100 },
            { Name = 'Evk. Horn +1', Level = 60, Rank = 99 },
            { Name = 'Evoker\'s Horn', Level = 60, Rank = 98 },
            { Name = 'Penance Hat', Level = 50, Rank = 97 },
            { Name = 'Austere Hat', Level = 50, Rank = 96 },
            { Name = 'Seer\'s Crown +1', Level = 29, Rank = 95 },
            { Name = 'Seer\'s Crown', Level = 29, Rank = 94 },
            { Name = 'Silver Hairpin', Level = 20, Rank = 93 },
            { Name = 'Brass Hairpin +1', Level = 10, Rank = 92 },
            { Name = 'Brass Hairpin', Level = 10, Rank = 91 },
            { Name = 'Bone Hairpin +1', Level = 5, Rank = 90 },
            { Name = 'Bone Hairpin', Level = 5, Rank = 89 },
        },
        Neck = {
            { Name = 'Beak Necklace', Level = 50, Rank = 100 },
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
            { Name = 'Evoker\'s Doublet +1', Level = 58, Rank = 100 },
            { Name = 'Evk. Doublet +1', Level = 58, Rank = 99 },
            { Name = 'Evoker\'s Doublet', Level = 58, Rank = 98 },
            { Name = 'Penance Robe', Level = 50, Rank = 97 },
            { Name = 'Austere Robe', Level = 50, Rank = 96 },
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
            { Name = 'Evoker\'s Bracers +1', Level = 54, Rank = 100 },
            { Name = 'Evk. Bracers +1', Level = 54, Rank = 99 },
            { Name = 'Evoker\'s Bracers', Level = 54, Rank = 98 },
            { Name = 'Devotee\'s Mitts', Level = 27, Rank = 97 },
            { Name = 'Carbuncle Mitts', Level = 20, Rank = 96 },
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
            { Name = 'Astral Ring', Level = 10, Rank = 100 },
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
            { Name = 'Evoker\'s Spats +1', Level = 52, Rank = 100 },
            { Name = 'Evk. Spats +1', Level = 52, Rank = 99 },
            { Name = 'Evoker\'s Spats', Level = 52, Rank = 98 },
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
            { Name = 'Evoker\'s Pigaches +1', Level = 56, Rank = 100 },
            { Name = 'Evk. Pigaches +1', Level = 56, Rank = 99 },
            { Name = 'Evoker\'s Pigaches', Level = 56, Rank = 98 },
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
    -- /healing mode. Same rules as Idle_Priority (list order decides, Rank orders the ranked entries,
    -- the item's real equip level is checked). It is layered on top of the normal level idle, so any slot you leave
    -- out keeps whatever the idle put there. Unlike Idle_Priority, Main/Sub are NOT skipped at/above
    -- weapon_override_below_level: /healing always wields its own Main/Sub (Light Staff, then wands ...).
    -- Gear below is copied from the BLM profile - adjust it for SMN if needed.
    -- This is also used to build the Cure set (see RefreshCureSet below).
    Healing_Priority = {
        Main = {
            { Name = 'Apollo\'s Staff', Level = 51, Rank = 100 },
            { Name = 'Light Staff', Level = 51, Rank = 99 },
            { Name = 'Kukulcan\'s Staff', Level = 40, Rank = 98 },
            { Name = 'Solid Wand', Level = 32, Rank = 97 },
            { Name = 'Yew Wand +1', Level = 18, Rank = 96 },
            { Name = 'Yew Wand', Level = 18, Rank = 95 },
            { Name = 'Willow Wand +1', Level = 9, Rank = 94 },
            { Name = 'Willow Wand', Level = 9, Rank = 93 },
            { Name = 'Maple Wand', Level = 1, Rank = 92 },
        },
        Sub = {
            { Name = 'Raptor Strap +1', Level = 55, Rank = 100 },
            { Name = 'Raptor Strap', Level = 55, Rank = 99 },
            { Name = 'displaced', Level = 1, Rank = 98 },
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
            { Name = 'Evoker\'s Spats +1', Level = 52, Rank = 100 },
            { Name = 'Evk. Spats +1', Level = 52, Rank = 99 },
            { Name = 'Evoker\'s Spats', Level = 52, Rank = 98 },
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

    Perpetuation = {
        Ammo = {
            { Name = 'Hedgehog Bomb', Level = 1, Rank = 100, Priority = 50 },
        },
        Head = {
            { Name = 'Summoner\'s Horn', Level = 1, Rank = 100, Priority = 50 },
        },
        Neck = {
            { Name = 'Jeweled Collar +1', Level = 1, Rank = 100 },
        },
        Ear1 = {
            { Name = 'Loquac. Earring', Level = 1, Rank = 100, Priority = 50 },
        },
        Ear2 = {
            { Name = 'Magnetic Earring', Level = 1, Rank = 100, Priority = 50 },
        },
        Body = {
            { Name = 'Penance Robe', Level = 1, Rank = 100 },
        },
        Hands = {
            { Name = 'Nashira Gages', Level = 1, Rank = 100 },
        },
        Ring1 = {
            { Name = 'Shadow Ring', Level = 1, Rank = 100 },
        },
        Ring2 = {
            { Name = 'Evoker\'s Ring', Level = 1, Rank = 100, Priority = 50 },
        },
        Back = {
            { Name = 'Shadow Mantle', Level = 1, Rank = 100 },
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
    Perpetuation_Spirits = { -- For maximizing summoning skill with spirits out if you wish. Note that this set is entirely pointless on Horizon due to spirit stats and cooldown being checked only at BP.
    },

    DT = {
        Main = {
            { Name = 'Terra\'s Staff', Level = 51, Rank = 100 },
            { Name = 'Earth Staff', Level = 51, Rank = 99 },
        },
        Head = {
            { Name = 'Dream Ribbon', Level = 1, Rank = 100 },
        },
        Neck = {
            { Name = 'Jeweled Collar +1', Level = 1, Rank = 100 },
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
    },
    MDT = {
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
            { Name = 'Powerful Rope', Level = 1, Rank = 100, Priority = 70 },
        },
        Legs = {
            { Name = 'Silk Slacks +1', Level = 1, Rank = 100, Priority = 60 },
        },
        Feet = {
            { Name = 'Root Sabots', Level = 1, Rank = 100, Priority = 60 },
        },
    },
    FireRes = {
        Main = { -- 20
            { Name = 'Neptune\'s Staff', Level = 51, Rank = 100 },
            { Name = 'Water Staff', Level = 51, Rank = 99 },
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
            { Name = 'Vulcan\'s Staff', Level = 51, Rank = 100 },
            { Name = 'Fire Staff', Level = 51, Rank = 99 },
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
            { Name = 'Jupiter\'s Staff', Level = 51, Rank = 100 },
            { Name = 'Thunder Staff', Level = 51, Rank = 99 },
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
            { Name = 'Terra\'s Staff', Level = 51, Rank = 100 },
            { Name = 'Earth Staff', Level = 51, Rank = 99 },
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
            { Name = 'Auster\'s Staff', Level = 51, Rank = 100 },
            { Name = 'Wind Staff', Level = 51, Rank = 99 },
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
            { Name = 'Neptune\'s Staff', Level = 51, Rank = 100 },
            { Name = 'Water Staff', Level = 51, Rank = 99 },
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
        Ring2 = {
            { Name = 'Bomb Queen Ring', Level = 1, Rank = 100, Priority = 60 },
        },
        Feet = {
            { Name = 'Rostrum Pumps', Level = 1, Rank = 100, Priority = 10 },
        },
    },
    Precast_Summoning = {
        Hands = {
            { Name = 'Carbuncle\'s Cuffs', Level = 1, Rank = 100 },
        },
        Feet = {
            { Name = 'Evoker\'s Boots', Level = 1, Rank = 100, Priority = 50 },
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
        Feet = { -- 5
            { Name = 'Mountain Gaiters', Level = 1, Rank = 100 },
        },
    },
    SIRD_NIN = {
        Sub = {
            { Name = 'Eremite\'s Wand', Level = 1, Rank = 100, Priority = 50 },
        },
    },
    Haste = {
        Ear1 = {
            { Name = 'Loquac. Earring', Level = 1, Rank = 100, Priority = 50 },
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
        Ammo = {
            { Name = 'Dream Sand', Level = 1, Rank = 100, Priority = 50 },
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
        Hands = {
            { Name = 'Nashira Gages', Level = 1, Rank = 100 },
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
    },
    Stoneskin = {
        Main = {
            { Name = 'Kirin\'s Pole', Level = 1, Rank = 100 },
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
            { Name = 'Devotee\'s Mitts', Level = 27, Rank = 100, Priority = 50 },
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

    Enfeebling = {},

    EnfeeblingMND = {
        Neck = {
            { Name = 'Ajari Necklace', Level = 58, Rank = 100 },
        },
    },

    EnfeeblingINT = {},
    EnfeeblingACC = {},

    Banish = {},
    Dark = {},
    Stun = {},

    Nuke = {},
    NukeACC = {},
    NukeDOT = {},

    BP_Delay = {
        Ammo = {
            { Name = 'Hedgehog Bomb', Level = 1, Rank = 100, Priority = 50 },
        },
        Head = {
            { Name = 'Penance Hat', Level = 50, Rank = 100, Priority = 50 },
            { Name = 'Austere Hat', Level = 50, Rank = 99, Priority = 50 },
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
            { Name = 'Penance Robe', Level = 50, Rank = 100, Priority = 50 },
            { Name = 'Austere Robe', Level = 50, Rank = 99, Priority = 50 },
        },
        Hands = {
            { Name = 'Smn. Bracers +1', Level = 1, Rank = 100, Priority = 50 },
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
            { Name = 'Summoner\'s Spats', Level = 1, Rank = 100, Priority = 50 },
        },
        Feet = {
            { Name = 'Summoner\'s Pgch.', Level = 1, Rank = 100, Priority = 50 },
        },
    },

    BP = {
        Ammo = {
            { Name = 'Hedgehog Bomb', Level = 1, Rank = 100, Priority = 50 },
        },
        Head = {
            { Name = 'Evk. Horn +1', Level = 1, Rank = 100, Priority = 50 },
        },
        Neck = {
            { Name = 'Smn. Torque', Level = 1, Rank = 100 },
        },
        Ear1 = {
            { Name = 'Smn. Earring', Level = 1, Rank = 100 },
        },
        Ear2 = {
            { Name = 'Magnetic Earring', Level = 1, Rank = 100, Priority = 50 },
        },
        Body = {
            { Name = 'Shep. Doublet', Level = 1, Rank = 100 },
        },
        Hands = {
            { Name = 'Smn. Bracers +1', Level = 1, Rank = 100, Priority = 50 },
        },
        Ring1 = {
            { Name = 'Shadow Ring', Level = 1, Rank = 100 },
        },
        Ring2 = {
            { Name = 'Evoker\'s Ring', Level = 1, Rank = 100, Priority = 50 },
        },
        Back = {
            { Name = 'Astute Cape', Level = 1, Rank = 100, Priority = 50 },
        },
        Waist = {
            { Name = 'Hierarch Belt', Level = 1, Rank = 100, Priority = 50 },
        },
        Legs = {
            { Name = 'Penance Slops', Level = 1, Rank = 100 },
        },
        Feet = {
            { Name = 'Nashira Crackows', Level = 1, Rank = 100 },
        },
    },
    BP_Spirit = {
        Legs = {
            { Name = 'Summoner\'s Spats', Level = 1, Rank = 100, Priority = 50 },
        },
    },
    BP_Magical = {
        Head = {
            { Name = 'Buffalo Helm', Level = 1, Rank = 100 },
        },
    },
    BP_Magical_Potency = {
        Feet = { -- Increases damage at the cost of accuracy
            { Name = 'Shep. Boots', Level = 1, Rank = 100 },
        },
    },
    BP_Physical = {
        Legs = {
            { Name = 'Evk. Spats +1', Level = 1, Rank = 100, Priority = 50 },
        },
        Feet = { -- Increases damage at the cost of accuracy
            { Name = 'Summoner\'s Pgch.', Level = 1, Rank = 100 },
        },
    },
    BP_Physical_Crit = {
        Body = {
            { Name = 'Smn. Doublet +1', Level = 1, Rank = 100, Priority = 50 },
        },
    },
    BP_Hybrid = {
        Feet = { -- Increases damage at the cost of accuracy
            { Name = 'Shep. Boots', Level = 1, Rank = 100 },
        },
    },
    BP_Healing = { -- This set is pointless unless your server penalizes healing BPs by attributing amount healed enmity to you.
    },

    TP = {},
    TP_Mjollnir_Haste = {},
    TP_HighAcc = {},

    Weapon_Loadout_1 = {},
    Weapon_Loadout_2 = {},
    Weapon_Loadout_3 = {},

    WS = {},
    WS_HighAcc = {},

    ConjurersRingHPDown = { -- Set to force HP below conjurersRingMaxHP. Note that /WHM provides regen so this is preferably at least 10 or more below. -- 730
        Main = {
            { Name = 'Terra\'s Staff', Level = 51, Rank = 100 },
            { Name = 'Earth Staff', Level = 51, Rank = 99 },
        },
        Ammo = {
            { Name = 'Hedgehog Bomb', Level = 1, Rank = 100, Priority = 50 },
        },
        Head = {
            { Name = 'Zenith Crown +1', Level = 1, Rank = 100, Priority = 10 },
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
            { Name = 'Yinyang Robe', Level = 1, Rank = 100, Priority = 50 },
        },
        Hands = {
            { Name = 'Zenith Mitts +1', Level = 1, Rank = 100, Priority = 10 },
        },
        Ring1 = {
            { Name = 'Serket Ring', Level = 1, Rank = 100, Priority = 10 },
        },
        Ring2 = {
            { Name = 'Shadow Ring', Level = 1, Rank = 100 },
        },
        Back = {
            { Name = 'Shadow Mantle', Level = 1, Rank = 100 },
        },
        Waist = {
            { Name = 'Hierarch Belt', Level = 1, Rank = 100, Priority = 50 },
        },
        Legs = {
            { Name = 'Evk. Spats +1', Level = 1, Rank = 100, Priority = 50 },
        },
        Feet = {
            { Name = 'Rostrum Pumps', Level = 1, Rank = 100, Priority = 10 },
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
            { Name = 'Terra\'s Staff', Level = 51, Rank = 100 },
            { Name = 'Earth Staff', Level = 51, Rank = 99 },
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
            { Name = 'Terra\'s Staff', Level = 51, Rank = 100 },
            { Name = 'Earth Staff', Level = 51, Rank = 99 },
        },
    },
}

profile.SetMacroBook = function()
    AshitaCore:GetChatManager():QueueCommand(1, '/macro book 4')
    AshitaCore:GetChatManager():QueueCommand(1, '/macro set 1')
end

--[[
--------------------------------
Everything below can be ignored.
--------------------------------
]]

gcmage = gFunc.LoadFile('common\\gcmage.lua')

sets.warlocks_mantle = warlocks_mantle
sets.carbuncle_mitts = carbuncle_mitts
sets.yinyang_robe = yinyang_robe
sets.summoners_doublet = summoners_doublet
sets.summoners_horn = summoners_horn
sets.conjurers_ring = conjurers_ring
sets.bahamuts_staff = bahamuts_staff
sets.conjurers_earring = conjurers_earring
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

-- Without /NIN you can't dual wield, so skip 1h weapons in Sub (Sub is normally a grip or 'displaced' for SMN)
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

-- Includes Chaotic Strike and Shock Strike in SmnSkill to maximize stun chance
local SmnSkill = T{'Shining Ruby','Glittering Ruby','Crimson Howl','Inferno Howl','Frost Armor','Crystal Blessing','Aerial Armor','Hastega II','Fleet Wind','Hastega','Earthen Ward','Earthen Armor','Rolling Thunder','Lightning Armor','Soothing Current','Ecliptic Growl','Heavenward Howl','Ecliptic Howl','Noctoshield','Dream Shroud','Altana\'s Favor','Reraise','Reraise II','Reraise III','Raise','Raise II','Raise III','Wind\'s Blessing','Spring Water','Shock Strike','Chaotic Strike'}
local SmnHealing = T{'Healing Ruby','Healing Ruby II','Whispering Wind'}
local SmnMagical = T{'Searing Light','Meteorite','Holy Mist','Inferno','Fire II','Fire IV','Meteor Strike','Conflag Strike','Diamond Dust','Blizzard II','Blizzard IV','Heavenly Strike','Aerial Blast','Aero II','Aero IV','Wind Blade','Earthen Fury','Stone II','Stone IV','Geocrush','Judgement Bolt','Thunder II','Thunder IV','Thunderstorm','Thunderspark','Tidal Wave','Water II','Water IV','Grand Fall','Howling Moon','Lunar Bay','Ruinous Omen','Somnolence','Nether Blast','Night Terror','Level ? Holy'}
local SmnEnfeebling = T{'Diamond Storm','Sleepga','Shock Squall','Slowga','Tidal Roar','Pavor Nocturnus','Ultimate Terror','Nightmare','Mewing Lullaby','Eerie Eye'}
local SmnHybrid = T{'Flaming Crush','Burning Strike'}
local SmnCrit = T{'Predator Claws','Claw'}

local nextConjurersRingCheck = 0

local petActionDelay = 0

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

-- Rebuilds every tiered set (DT, MDT, BP_*, helper sets, ...) from the best tier you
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

    local action = gData.GetAction()
    if (string.match(action.Type, 'Blood')) then
        gFunc.EquipSet('BP_Delay')
        petActionDelay = os.clock()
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
    gcmage.DoFenrirsEarring()
end

profile.OnLoad = function()
    RefreshTierSets(true)
    if (not gcinclude.horizon_safe_mode) then
        gcinclude.SetAlias(T{'cring'})
        gcdisplay.CreateToggle('C-Ring', conjurersRingForced)
    end

    gcmage.Load(310)
    profile.SetMacroBook()
end

profile.OnUnload = function()
    gcmage.Unload()

    if (not gcinclude.horizon_safe_mode) then
        gcinclude.ClearAlias(T{'cring'})
    end
end

profile.HandleCommand = function(args)
    RefreshTierSets()
    if (args[1] == 'cring') then
        gcdisplay.AdvanceToggle('C-Ring')
        gcinclude.Message('Conjurer\'s Ring', gcdisplay.GetToggle('C-Ring'))
    else
        gcmage.DoCommands(args, sets)
    end

    if (args[1] == 'horizonmode') then
        profile.HandleDefault()
    end
end

profile.HandleDefault = function()
    RefreshTierSets()
    local myLevel = AshitaCore:GetMemoryManager():GetPlayer():GetMainJobLevel()

    local player = gData.GetPlayer()
    local petAction = gData.GetPetAction()

    local isSpirit = false
    if (gData.GetPet() ~= nil) then
        isSpirit = string.match(gData.GetPet().Name, 'Spirit')
    end

    if (petAction ~= nil and os.clock() - petActionDelay > petActionEquipmentDelay) then
        gFunc.EquipSet('BP')

        if (SmnSkill:contains(petAction.Name)) then
            -- Do Nothing
        elseif (isSpirit) then
            gFunc.EquipSet(sets.BP_Spirit)
        elseif (SmnMagical:contains(petAction.Name)) then
            gFunc.EquipSet(sets.BP_Magical)
            gFunc.EquipSet(sets.BP_Magical_Potency)
        elseif (SmnHybrid:contains(petAction.Name)) then
            gFunc.EquipSet(sets.BP_Physical)
            gFunc.EquipSet(sets.BP_Hybrid)
        elseif (SmnHealing:contains(petAction.Name)) then
            gFunc.EquipSet(sets.BP_Healing)
        elseif (SmnEnfeebling:contains(petAction.Name)) then
            gFunc.EquipSet(sets.BP_Magical)
        else
            gFunc.EquipSet(sets.BP_Physical)
            if (SmnCrit:contains(petAction.Name)) then
                gFunc.EquipSet(sets.BP_Physical_Crit)
            end
        end
    else
        if (not gcinclude.horizon_safe_mode) then
            if (gcdisplay.GetToggle('C-Ring') and player.HP >= conjurersRingMaxHP and gData.GetPet()) then
                local time = os.clock()
                if (time > nextConjurersRingCheck) then
                    nextConjurersRingCheck = time + 3 -- only recheck again after 3 seconds to prevent spam
                    gFunc.ForceEquipSet('ConjurersRingHPDown')
                    gFunc.ForceEquipSet('Perpetuation')
                end
            end
        end

        -- Equip level-appropriate idle gear first; everything after this
        -- (DoDefault, resist sets, etc.) layers on top of it.
        -- Note: RefreshCureSet() is intentionally NOT called here. It is
        -- only needed right before a Healing Magic cast (see HandleMidcast).
        local levelIdle = GetLevelIdle(myLevel)
        gFunc.EquipSet(levelIdle)

        -- At/above weapon_override_below_level Idle_Priority leaves Main/Sub alone, so keep the
        -- original idle staff (Light Staff + Raptor Strap +1). Weapon loadouts / the avatar's
        -- elemental staff applied below still win.
        if (myLevel >= weapon_override_below_level) then
            gFunc.EquipSet('idle_staff')
        end

        gcmage.DoDefault(sets, nil, nil, nil, nil, nil)

        -- /healing: level-synced idle with Healing_Priority layered on top.
        -- The combined result is stored in sets.Healing so gcmage can also
        -- use it as the interim set after a cast. Note this is applied after
        -- DoDefault, so it will override Perpetuation gear if an avatar is out.
        if (gcdisplay.IdleSet == 'Healing') then
            local levelHealing = GetLevelHealing(myLevel)
            sets.Healing = gFunc.Combine(levelIdle, levelHealing)
            gFunc.EquipSet(sets.Healing)
        end

        local conjurersEarringOn = false
        if (not gcinclude.horizon_safe_mode) then
            if (player.HP <= conjurers_earring_hp_threshold) then
                gFunc.EquipSet('conjurers_earring')
                conjurersEarringOn = true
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
        --    conjurers_earring / the avatar's Perpetuation gear deliberately use (so gcmage's MaxMP idle and the
        --    avatar upkeep gear keep working)
        --  * level-based Main/Sub while below weapon_override_below_level
        local function slotClaimed(slot)
            if (sets.IdleMaxMP[slot] ~= nil or sets.Town[slot] ~= nil) then return true end
            if (player.IsMoving == true and sets.Movement[slot] ~= nil) then return true end
            if (slot == 'Neck' and sets.republic_gold_medal ~= nil and sets.republic_gold_medal.Neck ~= nil) then return true end
            if (conjurersEarringOn and sets.conjurers_earring[slot] ~= nil) then return true end
            if (gData.GetPet() ~= nil) then
                if (sets.Perpetuation[slot] ~= nil) then return true end
                if (isSpirit and sets.Perpetuation_Spirits[slot] ~= nil) then return true end
            end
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
    end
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

    local action = gData.GetAction()
    if (action.Skill == 'Summoning') then
        gFunc.EquipSet('Precast_Summoning')
    end

    -- DoPrecast re-applies Weapon_Loadout_N; keep the level-based weapon below the threshold.
    ReapplyLevelWeapon(AshitaCore:GetMemoryManager():GetPlayer():GetMainJobLevel())
end

profile.HandleMidcast = function()
    RefreshTierSets()
    -- gcmage only reads sets.Cure inside EquipHealing, which runs for
    -- Healing Magic (Cure, Curaga, Cursna, -na spells, etc.). Skip the
    -- rebuild for everything else so Healing_Priority isn't scanned on unrelated casts.
    local action = gData.GetAction()
    if (action ~= nil and action.Skill == 'Healing Magic') then
        RefreshCureSet()
    end
    gcmage.DoMidcast(sets, nil, whmSJMaxMP, nil, nil, nil)

    -- DoMidcast / EquipWeaponLoadout re-apply Weapon_Loadout_N; keep the level-based weapon below the threshold.
    ReapplyLevelWeapon(AshitaCore:GetMemoryManager():GetPlayer():GetMainJobLevel())
end

return profile
