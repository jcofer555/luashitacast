-- levelsync-tiers v1 (2026-12-15)
local profile = {}

local fastCastValue = 0.02 -- 0% from gear listed in Precast set

-- The following is provided as a convenient saved setting over using the /sethp command. HP will fluctuate with SJ and usage of the command for this is required.
local max_hp_in_idle_with_regen_gear_equipped = 0 -- Set this to 0 if you do not wish to ever use regen gear.

-- Populate these correctly otherwise ammo protection will not work
local yoichinoyumi = false
local buffer_ranged_attack = 7 -- Time taken for ranged attacks in seconds. Suggested that 7 is used for guns and 6 for bows.
local buffer_ja_ws = 2

-- Delete these if you do not have them or wish to use them
local special_ammo = {
    ['gun'] = 'Carapace Bullet',
    ['bow'] = 'T.K. Arrow', 
    ['cannon'] = 'Heavy Shell',
    ['crossbow'] = 'Irn.Msk. Bolt',
}

-- Below this main job level, the level-based Main/Sub from Idle_Priority always wins
-- over the Weapon_Loadout sets (Vulcan's Staff / Apollo's Staff, both level 51).
-- Set this to the level where you can actually equip your loadout weapons.
-- At or above this level the loadouts work normally. (Loadout ranged weapons have their own,
-- higher levels - Hellfire +1 70, Culverin +1 73 - and are skipped automatically until usable.)
local weapon_override_below_level = 51

--[[
TIERED SETS (read this once)
----------------------------
Every gear slot in every set below is a LIST of entries instead of a single item:

    Head = {
        { Name = 'Hunter\'s Beret +1', Level = 74, Rank = 100, Priority = 60 },
        { Name = 'Htr. Beret +1',       Level = 74, Rank = 99, Priority = 60 },
        { Name = 'Hunter\'s Beret',     Level = 54, Rank = 98, Priority = 60 },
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
local rng_fenrirs_earring = { -- Used always if active
    Ear2 = {
        { Name = 'Fenrir\'s Earring', Level = 1, Rank = 100 },
    },
}
local rng_fire_ring = { -- Used if active and Ranged is in Attack mode
    Ring2 = {
        { Name = 'Fire Ring', Level = 1, Rank = 100 },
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
    -- The first entry of each slot is your original idle piece (Level = 1: the item's real equip level decides);
    -- the rest is a lower-level fallback ladder. Fallback weapon/armor names are best guesses; unknown names are skipped.
    -- Main/Sub are used below weapon_override_below_level; Range is intentionally omitted.
    -- Every entry is ranked (100 = tried first); the +1 (HQ) version of an item sits directly
    -- above its NQ version. Ranger can use axes (B-), daggers (B-), swords (D), clubs (E): Main uses axes/daggers.
    Idle_Priority = {
        Main = {
            { Name = 'Tomahawk', Level = 25, Rank = 100 },
            { Name = 'Battleaxe +1', Level = 20, Rank = 99 },
            { Name = 'Battleaxe', Level = 20, Rank = 98 },
            { Name = 'Republic Axe', Level = 15, Rank = 97 },
            { Name = 'Bastokan Axe', Level = 15, Rank = 96 },
            { Name = 'Legionnaire\'s Axe', Level = 10, Rank = 95 },
            { Name = 'Brass Axe +1', Level = 8, Rank = 94 },
            { Name = 'Brass Axe', Level = 8, Rank = 93 },
            { Name = 'Orcish Axe', Level = 5, Rank = 92 },
            { Name = 'Bronze Axe +1', Level = 1, Rank = 91 },
            { Name = 'Bronze Axe', Level = 1, Rank = 90 },
            { Name = 'Bronze Dagger', Level = 1, Rank = 89 },
        },
        Sub = {
            { Name = 'Fish Scale Shield', Level = 14, Rank = 99 },
            { Name = 'Maple Shield', Level = 8, Rank = 98 },
            { Name = 'Lauan Shield', Level = 1, Rank = 97 },
            { Name = 'displaced', Level = 1, Rank = 96 },
        },
        Head = {
            { Name = 'Dream Ribbon', Level = 1, Rank = 100 },
            { Name = 'Beetle Mask +1', Level = 21, Rank = 99 },
            { Name = 'Beetle Mask', Level = 21, Rank = 98 },
            { Name = 'Bone Mask +1', Level = 16, Rank = 97 },
            { Name = 'Bone Mask', Level = 16, Rank = 96 },
            { Name = 'Ryl.Ftm. Bandana', Level = 10, Rank = 95 },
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
            { Name = 'Coral Scale Mail +1', Level = 1, Rank = 100 },
            { Name = 'Coral Scale Mail', Level = 1, Rank = 99 },
            { Name = 'Ryl.Sqr. Chainmail', Level = 40, Rank = 98 },
            { Name = 'Beetle Harness +1', Level = 21, Rank = 97 },
            { Name = 'Beetle Harness', Level = 21, Rank = 96 },
            { Name = 'Bone Harness +1', Level = 16, Rank = 95 },
            { Name = 'Bone Harness', Level = 16, Rank = 94 },
            { Name = 'Lgn. Harness', Level = 10, Rank = 93 },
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
            { Name = 'Ryl.Sqr. Mufflers', Level = 30, Rank = 99 },
            { Name = 'Beetle Mittens +1', Level = 21, Rank = 98 },
            { Name = 'Beetle Mittens', Level = 21, Rank = 97 },
            { Name = 'Bone Mittens +1', Level = 16, Rank = 96 },
            { Name = 'Bone Mittens', Level = 16, Rank = 95 },
            { Name = 'Battle Gloves', Level = 14, Rank = 93 },
            { Name = 'Ryl.Ftm. Gloves', Level = 10, Rank = 92 },
            { Name = 'Fsh. Gloves', Level = 1, Rank = 91 },
            { Name = 'Hume M Gloves', Level = 1, Rank = 90 },
            { Name = 'Hume F Gloves', Level = 1, Rank = 89 },
            { Name = 'Elvaan Gloves', Level = 1, Rank = 88 },
            { Name = 'Elvaan Gauntlets', Level = 1, Rank = 87 },
            { Name = 'Tarutaru Mitts', Level = 1, Rank = 86 },
            { Name = 'Mithran Gauntlets', Level = 1, Rank = 85 },
            { Name = 'Galkan Bracers', Level = 1, Rank = 84 },
        },
        Ring1 = {
            { Name = 'Shadow Ring', Level = 1, Rank = 99 },
            { Name = 'Victory Ring +1', Level = 54, Rank = 98 },
            { Name = 'Victory Ring', Level = 54, Rank = 97 },
            { Name = 'Sun Ring', Level = 54, Rank = 96 },
            { Name = 'Balance Ring +1', Level = 14, Rank = 95 },
            { Name = 'Balance Ring', Level = 14, Rank = 94 },
            { Name = 'Bastokan Ring', Level = 1, Rank = 93 },
            { Name = 'San d\'Orian Ring', Level = 1, Rank = 92 },
            { Name = 'Windurstian Ring', Level = 1, Rank = 91 },
        },
        Ring2 = {
            { Name = 'Sattva Ring', Level = 1, Rank = 99, Priority = 60 },
            { Name = 'Victory Ring +1', Level = 54, Rank = 98 },
            { Name = 'Victory Ring', Level = 54, Rank = 97 },
            { Name = 'Sun Ring', Level = 54, Rank = 96 },
            { Name = 'Balance Ring +1', Level = 14, Rank = 95 },
            { Name = 'Balance Ring', Level = 14, Rank = 94 },
            { Name = 'Safeguard Ring', Level = 10, Rank = 93 },
        },
        Back = {
            { Name = 'Shadow Mantle', Level = 1, Rank = 99 },
            { Name = 'Nomad\'s Mantle', Level = 24, Rank = 98 },
            { Name = 'Traveler\'s Mantle', Level = 12, Rank = 97 },
            { Name = 'Rabbit Mantle +1', Level = 4, Rank = 96 },
            { Name = 'Rabbit Mantle', Level = 4, Rank = 95 },
        },
        Waist = {
            { Name = 'Scout\'s belt', Level = 1, Rank = 100 },
            { Name = 'Life Belt', Level = 48, Rank = 99 },
            { Name = 'Tilt Belt', Level = 40, Rank = 98 },
            { Name = 'Brave Belt', Level = 18, Rank = 97 },
            { Name = 'Warrior\'s Belt +1', Level = 15, Rank = 96 },
            { Name = 'Warrior\'s Belt', Level = 15, Rank = 95 },
            { Name = 'Leather Belt +1', Level = 7, Rank = 94 },
            { Name = 'Leather Belt', Level = 7, Rank = 93 },
        },
        Legs = {
            { Name = 'Blood Cuisses', Level = 1, Rank = 100, Priority = 70 },
            { Name = 'Ryl.Kgt. Breeches', Level = 55, Rank = 99 },
            { Name = 'Ryl.Sqr. Breeches', Level = 40, Rank = 98 },
            { Name = 'Republic Subligar', Level = 25, Rank = 97 },
            { Name = 'Beetle Subligar +1', Level = 21, Rank = 96 },
            { Name = 'Beetle Subligar', Level = 21, Rank = 95 },
            { Name = 'Bone Subligar +1', Level = 16, Rank = 94 },
            { Name = 'Bone Subligar', Level = 16, Rank = 93 },
            { Name = 'Brass Subligar +1', Level = 11, Rank = 92 },
            { Name = 'Brass Subligar', Level = 11, Rank = 91 },
            { Name = 'Solid Cuisses', Level = 10, Rank = 90 },
            { Name = 'Scale Cuisses', Level = 10, Rank = 89 },
            { Name = 'Leather Trousers +1', Level = 7, Rank = 88 },
            { Name = 'Leather Trousers', Level = 7, Rank = 87 },
            { Name = 'Fisherman\'s Hose', Level = 1, Rank = 86 },
            { Name = 'Hume Slacks', Level = 1, Rank = 85 },
            { Name = 'Hume Pants', Level = 1, Rank = 84 },
            { Name = 'Elvaan M Chausses', Level = 1, Rank = 83 },
            { Name = 'Elvaan F Chausses', Level = 1, Rank = 82 },
            { Name = 'Tarutaru Braccae', Level = 1, Rank = 81 },
            { Name = 'Mithran Loincloth', Level = 1, Rank = 80 },
            { Name = 'Galkan Braguette', Level = 1, Rank = 79 },
        },
        Feet = {
            { Name = 'Coral Greaves +1', Level = 1, Rank = 100 },
            { Name = 'Coral Greaves', Level = 1, Rank = 99 },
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
    -- Only list slots that differ; none are defined, so Alternate uses the Idle_Priority pieces.
    IdleALT_Priority = {},
    Resting = {
        Neck = {
            { Name = 'Paisley Scarf', Level = 1, Rank = 100, Priority = 60 },
        },
        Ear1 = {
            { Name = 'Sanative Earring', Level = 1, Rank = 100 },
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
    Movement_TP = {},
    DT = {
        Ring1 = {
            { Name = 'Jelly Ring', Level = 1, Rank = 99 },
        },
        Ring2 = {
            { Name = 'Sattva Ring', Level = 1, Rank = 99, Priority = 60 },
        },
        Back = {
            { Name = 'Shadow Mantle', Level = 1, Rank = 99 },
        },
    },
    MDT = {
        Head = {
            { Name = 'Coral Visor +1', Level = 1, Rank = 100 },
            { Name = 'Coral Visor', Level = 1, Rank = 99 },
        },
        Ear1 = {
            { Name = 'Merman\'s Earring', Level = 1, Rank = 99 },
        },
        Ear2 = {
            { Name = 'Merman\'s Earring', Level = 1, Rank = 99 },
        },
        Body = {
            { Name = 'Coral Scale Mail +1', Level = 1, Rank = 100 },
            { Name = 'Coral Scale Mail', Level = 1, Rank = 99 },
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
            { Name = 'Gramary Cape', Level = 1, Rank = 100 },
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
    FireRes = {},
    IceRes = {},
    LightningRes = {},
    LightningRes_NoBarthunder = {},
    LightningRes_WithBarthunderCarol = {},
    EarthRes = {},
    WindRes = {},
    WaterRes = {},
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
            { Name = 'Loquac. Earring', Level = 1, Rank = 99, Priority = 50 },
        },
    },
    SIRD = { -- Override sets (Resistance / Evasion) take precedence if in use.
        Neck = { -- 5
            { Name = 'Willpower Torque', Level = 1, Rank = 99 },
        },
        Ear2 = { -- 8
            { Name = 'Magnetic Earring', Level = 1, Rank = 99, Priority = 50 },
        },
        Back = {
            { Name = 'Shadow Mantle', Level = 1, Rank = 99 },
        },
        Waist = { -- 10
            { Name = 'Druid\'s Rope', Level = 1, Rank = 100 },
        },
        Feet = { -- 5
            { Name = 'Mountain Gaiters', Level = 1, Rank = 99 },
        },
    },
    Haste = {
        Hands = {
            { Name = 'Dusk Gloves +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Dusk Gloves', Level = 1, Rank = 99, Priority = 60 },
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
    TP_LowAcc = {},
    TP_Aftermath = {}, -- This can likely be ignored since special_ammo will already be automatically equipped
    TP_Mjollnir_Haste = {},
    TP_HighAcc = {},
    Weapon_Loadout_1 = {
        Main = {
            { Name = 'Vulcan\'s Staff', Level = 1, Rank = 100 },
        },
        Sub = {
            { Name = 'displaced', Level = 1, Rank = 100 },
        },
        Range = {
            { Name = 'Hellfire +1', Level = 1, Rank = 100 },
            { Name = 'Hellfire', Level = 1, Rank = 99 },
        },
        Ammo = {
            { Name = 'Silver Bullet', Level = 1, Rank = 100 },
        },
    },
    Weapon_Loadout_2 = {
        Main = {
            { Name = 'Vulcan\'s Staff', Level = 1, Rank = 100 },
        },
        Sub = {
            { Name = 'displaced', Level = 1, Rank = 100 },
        },
        Range = {
            { Name = 'Culverin +1', Level = 1, Rank = 100 },
            { Name = 'Culverin', Level = 1, Rank = 99 },
        },
        Ammo = {
            { Name = 'Cannon Shell', Level = 1, Rank = 100 },
        },
    },
    Weapon_Loadout_3 = {
        Main = {
            { Name = 'Apollo\'s Staff', Level = 1, Rank = 100 },
        },
        Sub = {
            { Name = 'displaced', Level = 1, Rank = 100 },
        },
        Range = {
            { Name = 'Machine Crossbow', Level = 1, Rank = 100 },
        },
        Ammo = {
            { Name = 'Holy Bolt', Level = 1, Rank = 100 },
        },
        Head = {
            { Name = 'Maat\'s Cap', Level = 1, Rank = 100 },
        },
        Neck = {
            { Name = 'Faith Torque', Level = 1, Rank = 100 },
        },
        Ear1 = {
            { Name = 'Novia Earring', Level = 1, Rank = 100 },
        },
        Ear2 = {
            { Name = 'Cmn. Earring', Level = 1, Rank = 100 },
        },
        Body = {
            { Name = 'Kirin\'s Osode', Level = 1, Rank = 100, Priority = 50 },
        },
        Hands = {
            { Name = 'Blood Fng. Gnt.', Level = 1, Rank = 100, Priority = 70 },
        },
        Ring1 = {
            { Name = 'Aqua Ring', Level = 1, Rank = 100 },
        },
        Ring2 = {
            { Name = 'Communion Ring', Level = 1, Rank = 100 },
        },
        Back = {
            { Name = 'Jaeger Mantle', Level = 1, Rank = 100 },
        },
        Waist = {
            { Name = 'Scout\'s Belt', Level = 1, Rank = 100 },
        },
        Legs = {
            { Name = 'Hunter\'s Braccae +1', Level = 74, Rank = 100, Priority = 60 },
            { Name = 'Htr. Braccae +1', Level = 74, Rank = 99, Priority = 60 },
            { Name = 'Hunter\'s Braccae', Level = 56, Rank = 98, Priority = 60 },
            { Name = 'Htr. Braccae', Level = 56, Rank = 97, Priority = 60 },
        },
        Feet = {
            { Name = 'Suzaku\'s Sune-Ate', Level = 1, Rank = 100 },
        },
    },
    WS = {}, -- Technically could be used as the base set for Ranged WS but is probably best used for Melee WS instead e.g. Decimation.
    WS_HighAcc = {}, -- Note that this will only be used for Melee WS when HighAcc tp mode is being used.
    Preshot = {
        Head = {
            { Name = 'Hunter\'s Beret +1', Level = 74, Rank = 100, Priority = 60 },
            { Name = 'Htr. Beret +1', Level = 74, Rank = 99, Priority = 60 },
            { Name = 'Hunter\'s Beret', Level = 54, Rank = 98, Priority = 60 },
            { Name = 'Htr. Beret', Level = 54, Rank = 97, Priority = 60 },
        },
        Body = {
            { Name = 'Scout\'s Jerkin +1', Level = 75, Rank = 100, Priority = 60 },
            { Name = 'Sct. Jerkin +1', Level = 75, Rank = 99, Priority = 60 },
            { Name = 'Scout\'s Jerkin', Level = 75, Rank = 98, Priority = 60 },
            { Name = 'Sct. Jerkin', Level = 75, Rank = 97, Priority = 60 },
        },
    },
    Ranged_ATK = {
        Head = {
            { Name = 'Maat\'s Cap', Level = 1, Rank = 100 },
        },
        Neck = {
            { Name = 'Hope Torque', Level = 1, Rank = 100 },
        },
        Ear1 = {
            { Name = 'Triumph Earring', Level = 1, Rank = 100 },
        },
        Ear2 = {
            { Name = 'Triumph Earring', Level = 1, Rank = 100 },
        },
        Body = {
            { Name = 'Kirin\'s Osode', Level = 1, Rank = 100, Priority = 50 },
        },
        Hands = {
            { Name = 'Blood Fng. Gnt.', Level = 1, Rank = 100, Priority = 70 },
        },
        Ring1 = {
            { Name = 'Rajas Ring', Level = 1, Rank = 100 },
        },
        Ring2 = {
            { Name = 'Triumph Ring', Level = 1, Rank = 100 },
        },
        Back = {
            { Name = 'Amemet Mantle +1', Level = 1, Rank = 100 },
            { Name = 'Amemet Mantle', Level = 1, Rank = 99 },
        },
        Waist = {
            { Name = 'Scout\'s Belt', Level = 1, Rank = 100 },
        },
        Legs = {
            { Name = 'Scout\'s Braccae +1', Level = 75, Rank = 100, Priority = 60 },
            { Name = 'Sct. Braccae +1', Level = 75, Rank = 99, Priority = 60 },
            { Name = 'Scout\'s Braccae', Level = 72, Rank = 98, Priority = 60 },
            { Name = 'Sct. Braccae', Level = 72, Rank = 97, Priority = 60 },
        },
        Feet = {
            { Name = 'Scout\'s Socks +1', Level = 75, Rank = 100, Priority = 60 },
            { Name = 'Sct. Socks +1', Level = 75, Rank = 99, Priority = 60 },
            { Name = 'Scout\'s Socks', Level = 74, Rank = 98, Priority = 60 },
            { Name = 'Sct. Socks', Level = 74, Rank = 97, Priority = 60 },
        },
    },
    Ranged_ACC = {
        Head = {
            { Name = 'Optical Hat', Level = 1, Rank = 99 },
        },
        Ear1 = {
            { Name = 'Drone Earring', Level = 1, Rank = 100 },
        },
        Body = {
            { Name = 'Hunter\'s Jerkin +1', Level = 74, Rank = 100, Priority = 60 },
            { Name = 'Htr. Jerkin +1', Level = 74, Rank = 99, Priority = 60 },
            { Name = 'Hunter\'s Jerkin', Level = 58, Rank = 98, Priority = 60 },
            { Name = 'Htr. Jerkin', Level = 58, Rank = 97, Priority = 60 },
        },
        Hands = {
            { Name = 'Seiryu\'s Kote', Level = 1, Rank = 100, Priority = 60 },
        },
        Ring2 = {
            { Name = 'Behemoth Ring +1', Level = 1, Rank = 100 },
            { Name = 'Behemoth Ring', Level = 1, Rank = 99 },
        },
        Back = {
            { Name = 'Jaeger Mantle', Level = 1, Rank = 100 },
        },
        Feet = {
            { Name = 'Hunter\'s Socks +1', Level = 74, Rank = 100, Priority = 60 },
            { Name = 'Htr. Socks +1', Level = 74, Rank = 99, Priority = 60 },
            { Name = 'Hunter\'s Socks', Level = 60, Rank = 98, Priority = 60 },
            { Name = 'Htr. Socks', Level = 60, Rank = 97, Priority = 60 },
        },
    },
    Ranged_HNM = {
        Head = {
            { Name = 'Scout\'s Beret +1', Level = 75, Rank = 100, Priority = 60 },
            { Name = 'Sct. Beret +1', Level = 75, Rank = 99, Priority = 60 },
            { Name = 'Scout\'s Beret', Level = 73, Rank = 98, Priority = 60 },
            { Name = 'Sct. Beret', Level = 73, Rank = 97, Priority = 60 },
        },
        Ear1 = {
            { Name = 'Novia Earring', Level = 1, Rank = 100 },
        },
        Body = {
            { Name = 'Scout\'s Jerkin +1', Level = 75, Rank = 100, Priority = 60 },
            { Name = 'Sct. Jerkin +1', Level = 75, Rank = 99, Priority = 60 },
            { Name = 'Scout\'s Jerkin', Level = 75, Rank = 98, Priority = 60 },
            { Name = 'Sct. Jerkin', Level = 75, Rank = 97, Priority = 60 },
        },
        Legs = {
            { Name = 'Scout\'s Braccae +1', Level = 75, Rank = 100, Priority = 60 },
            { Name = 'Sct. Braccae +1', Level = 75, Rank = 99, Priority = 60 },
            { Name = 'Scout\'s Braccae', Level = 72, Rank = 98, Priority = 60 },
            { Name = 'Sct. Braccae', Level = 72, Rank = 97, Priority = 60 },
        },
        Feet = {
            { Name = 'Scout\'s Socks +1', Level = 75, Rank = 100, Priority = 60 },
            { Name = 'Sct. Socks +1', Level = 75, Rank = 99, Priority = 60 },
            { Name = 'Scout\'s Socks', Level = 74, Rank = 98, Priority = 60 },
            { Name = 'Sct. Socks', Level = 74, Rank = 97, Priority = 60 },
        },
    },
    WS_Ranged_ATK = {
        Head = {
            { Name = 'Maat\'s Cap', Level = 1, Rank = 100 },
        },
        Neck = {
            { Name = 'Hope Torque', Level = 1, Rank = 100 },
        },
        Ear1 = {
            { Name = 'Triumph Earring', Level = 1, Rank = 100 },
        },
        Ear2 = {
            { Name = 'Triumph Earring', Level = 1, Rank = 100 },
        },
        Body = {
            { Name = 'Kirin\'s Osode', Level = 1, Rank = 100, Priority = 50 },
        },
        Hands = {
            { Name = 'Blood Fng. Gnt.', Level = 1, Rank = 100, Priority = 70 },
        },
        Ring1 = {
            { Name = 'Rajas Ring', Level = 1, Rank = 100 },
        },
        Ring2 = {
            { Name = 'Triumph Ring', Level = 1, Rank = 100 },
        },
        Back = {
            { Name = 'Amemet Mantle +1', Level = 1, Rank = 100 },
            { Name = 'Amemet Mantle', Level = 1, Rank = 99 },
        },
        Waist = {
            { Name = 'Scout\'s Belt', Level = 1, Rank = 100 },
        },
        Legs = {
            { Name = 'Hunter\'s Braccae +1', Level = 74, Rank = 100, Priority = 60 },
            { Name = 'Htr. Braccae +1', Level = 74, Rank = 99, Priority = 60 },
            { Name = 'Hunter\'s Braccae', Level = 56, Rank = 98, Priority = 60 },
            { Name = 'Htr. Braccae', Level = 56, Rank = 97, Priority = 60 },
        },
        Feet = {
            { Name = 'Scout\'s Socks +1', Level = 75, Rank = 100, Priority = 60 },
            { Name = 'Sct. Socks +1', Level = 75, Rank = 99, Priority = 60 },
            { Name = 'Scout\'s Socks', Level = 74, Rank = 98, Priority = 60 },
            { Name = 'Sct. Socks', Level = 74, Rank = 97, Priority = 60 },
        },
    },
    WS_Ranged_ACC = {
        Head = {
            { Name = 'Optical Hat', Level = 1, Rank = 99 },
        },
        Neck = {
            { Name = 'Breeze Gorget', Level = 1, Rank = 100 },
        },
        Ear1 = {
            { Name = 'Drone Earring', Level = 1, Rank = 100 },
        },
        Body = {
            { Name = 'Hunter\'s Jerkin +1', Level = 74, Rank = 100, Priority = 60 },
            { Name = 'Htr. Jerkin +1', Level = 74, Rank = 99, Priority = 60 },
            { Name = 'Hunter\'s Jerkin', Level = 58, Rank = 98, Priority = 60 },
            { Name = 'Htr. Jerkin', Level = 58, Rank = 97, Priority = 60 },
        },
        Hands = {
            { Name = 'Seiryu\'s Kote', Level = 1, Rank = 100, Priority = 60 },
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
        Legs = {
            { Name = 'Scout\'s Braccae +1', Level = 75, Rank = 100, Priority = 60 },
            { Name = 'Sct. Braccae +1', Level = 75, Rank = 99, Priority = 60 },
            { Name = 'Scout\'s Braccae', Level = 72, Rank = 98, Priority = 60 },
            { Name = 'Sct. Braccae', Level = 72, Rank = 97, Priority = 60 },
        },
        Feet = {
            { Name = 'Hunter\'s Socks +1', Level = 74, Rank = 100, Priority = 60 },
            { Name = 'Htr. Socks +1', Level = 74, Rank = 99, Priority = 60 },
            { Name = 'Hunter\'s Socks', Level = 60, Rank = 98, Priority = 60 },
            { Name = 'Htr. Socks', Level = 60, Rank = 97, Priority = 60 },
        },
    },
    WS_Ranged_HNM = {
        Head = {
            { Name = 'Scout\'s Beret +1', Level = 75, Rank = 100, Priority = 60 },
            { Name = 'Sct. Beret +1', Level = 75, Rank = 99, Priority = 60 },
            { Name = 'Scout\'s Beret', Level = 73, Rank = 98, Priority = 60 },
            { Name = 'Sct. Beret', Level = 73, Rank = 97, Priority = 60 },
        },
        Ear1 = {
            { Name = 'Novia Earring', Level = 1, Rank = 100 },
        },
        Body = {
            { Name = 'Scout\'s Jerkin +1', Level = 75, Rank = 100, Priority = 60 },
            { Name = 'Sct. Jerkin +1', Level = 75, Rank = 99, Priority = 60 },
            { Name = 'Scout\'s Jerkin', Level = 75, Rank = 98, Priority = 60 },
            { Name = 'Sct. Jerkin', Level = 75, Rank = 97, Priority = 60 },
        },
        Legs = {
            { Name = 'Scout\'s Braccae +1', Level = 75, Rank = 100, Priority = 60 },
            { Name = 'Sct. Braccae +1', Level = 75, Rank = 99, Priority = 60 },
            { Name = 'Scout\'s Braccae', Level = 72, Rank = 98, Priority = 60 },
            { Name = 'Sct. Braccae', Level = 72, Rank = 97, Priority = 60 },
        },
        Feet = {
            { Name = 'Scout\'s Socks +1', Level = 75, Rank = 100, Priority = 60 },
            { Name = 'Sct. Socks +1', Level = 75, Rank = 99, Priority = 60 },
            { Name = 'Scout\'s Socks', Level = 74, Rank = 98, Priority = 60 },
            { Name = 'Sct. Socks', Level = 74, Rank = 97, Priority = 60 },
        },
    },
    WS_HeavyShot = {
        Neck = {
            { Name = 'Light Gorget', Level = 1, Rank = 100 },
        },
    },
    WS_Detonator = {
        Neck = {
            { Name = 'Light Gorget', Level = 1, Rank = 100 },
        },
    },
    WS_SlugShot = {
        Hands = {
            { Name = 'Seiryu\'s Kote', Level = 1, Rank = 100, Priority = 60 },
        },
        Ring2 = {
            { Name = 'Behemoth Ring +1', Level = 1, Rank = 100 },
            { Name = 'Behemoth Ring', Level = 1, Rank = 99 },
        },
        Back = {
            { Name = 'Jaeger Mantle', Level = 1, Rank = 100 },
        },
        Legs = {
            { Name = 'Scout\'s Braccae +1', Level = 75, Rank = 100, Priority = 60 },
            { Name = 'Sct. Braccae +1', Level = 75, Rank = 99, Priority = 60 },
            { Name = 'Scout\'s Braccae', Level = 72, Rank = 98, Priority = 60 },
            { Name = 'Sct. Braccae', Level = 72, Rank = 97, Priority = 60 },
        },
    },
    WS_Coronach = {
        Head = {
            { Name = 'Maat\'s Cap', Level = 1, Rank = 100 },
        },
        Neck = {
            { Name = 'Breeze Gorget', Level = 1, Rank = 100 },
        },
        Ear1 = {
            { Name = 'Triumph Earring', Level = 1, Rank = 100 },
        },
        Body = {
            { Name = 'Kirin\'s Osode', Level = 1, Rank = 100, Priority = 50 },
        },
        Hands = {
            { Name = 'Blood Fng. Gnt.', Level = 1, Rank = 100, Priority = 70 },
        },
        Ring1 = {
            { Name = 'Rajas Ring', Level = 1, Rank = 100 },
        },
        Ring2 = {
            { Name = 'Triumph Ring', Level = 1, Rank = 100 },
        },
        Back = {
            { Name = 'Amemet Mantle +1', Level = 1, Rank = 100 },
            { Name = 'Amemet Mantle', Level = 1, Rank = 99 },
        },
        Waist = {
            { Name = 'Scout\'s Belt', Level = 1, Rank = 100 },
        },
        Legs = {
            { Name = 'Hunter\'s Braccae +1', Level = 74, Rank = 100, Priority = 60 },
            { Name = 'Htr. Braccae +1', Level = 74, Rank = 99, Priority = 60 },
            { Name = 'Hunter\'s Braccae', Level = 56, Rank = 98, Priority = 60 },
            { Name = 'Htr. Braccae', Level = 56, Rank = 97, Priority = 60 },
        },
        Feet = {
            { Name = 'Scout\'s Socks +1', Level = 75, Rank = 100, Priority = 60 },
            { Name = 'Sct. Socks +1', Level = 75, Rank = 99, Priority = 60 },
            { Name = 'Scout\'s Socks', Level = 74, Rank = 98, Priority = 60 },
            { Name = 'Sct. Socks', Level = 74, Rank = 97, Priority = 60 },
        },
    },
    WS_ArchingArrow = {
        Neck = {
            { Name = 'Light Gorget', Level = 1, Rank = 100 },
        },
    },
    WS_EmpyrealArrow = {
        Neck = {
            { Name = 'Light Gorget', Level = 1, Rank = 100 },
        },
    },
    WS_Sidewinder = {
        Hands = {
            { Name = 'Seiryu\'s Kote', Level = 1, Rank = 100, Priority = 60 },
        },
        Ring2 = {
            { Name = 'Behemoth Ring +1', Level = 1, Rank = 100 },
            { Name = 'Behemoth Ring', Level = 1, Rank = 99 },
        },
        Back = {
            { Name = 'Jaeger Mantle', Level = 1, Rank = 100 },
        },
        Legs = {
            { Name = 'Scout\'s Braccae +1', Level = 75, Rank = 100, Priority = 60 },
            { Name = 'Sct. Braccae +1', Level = 75, Rank = 99, Priority = 60 },
            { Name = 'Scout\'s Braccae', Level = 72, Rank = 98, Priority = 60 },
            { Name = 'Sct. Braccae', Level = 72, Rank = 97, Priority = 60 },
        },
    },
    WS_NamasArrow = {
        Head = {
            { Name = 'Maat\'s Cap', Level = 1, Rank = 100 },
        },
        Neck = {
            { Name = 'Breeze Gorget', Level = 1, Rank = 100 },
        },
        Ear1 = {
            { Name = 'Triumph Earring', Level = 1, Rank = 100 },
        },
        Body = {
            { Name = 'Kirin\'s Osode', Level = 1, Rank = 100, Priority = 50 },
        },
        Hands = {
            { Name = 'Blood Fng. Gnt.', Level = 1, Rank = 100, Priority = 70 },
        },
        Ring1 = {
            { Name = 'Rajas Ring', Level = 1, Rank = 100 },
        },
        Ring2 = {
            { Name = 'Triumph Ring', Level = 1, Rank = 100 },
        },
        Back = {
            { Name = 'Amemet Mantle +1', Level = 1, Rank = 100 },
            { Name = 'Amemet Mantle', Level = 1, Rank = 99 },
        },
        Waist = {
            { Name = 'Scout\'s Belt', Level = 1, Rank = 100 },
        },
        Legs = {
            { Name = 'Hunter\'s Braccae +1', Level = 74, Rank = 100, Priority = 60 },
            { Name = 'Htr. Braccae +1', Level = 74, Rank = 99, Priority = 60 },
            { Name = 'Hunter\'s Braccae', Level = 56, Rank = 98, Priority = 60 },
            { Name = 'Htr. Braccae', Level = 56, Rank = 97, Priority = 60 },
        },
        Feet = {
            { Name = 'Scout\'s Socks +1', Level = 75, Rank = 100, Priority = 60 },
            { Name = 'Sct. Socks +1', Level = 75, Rank = 99, Priority = 60 },
            { Name = 'Scout\'s Socks', Level = 74, Rank = 98, Priority = 60 },
            { Name = 'Sct. Socks', Level = 74, Rank = 97, Priority = 60 },
        },
        -- Ammo = special_ammo['bow'] is added below the sets table (as a ranked entry) so it still follows the special_ammo setting.
    },
    WS_SJ_SAM = {}, -- If Brutal or similar is required for Store TP on WS
    EagleEyeShot = {
        Head = {
            { Name = 'Maat\'s Cap', Level = 1, Rank = 100 },
        },
        Neck = {
            { Name = 'Justice Torque', Level = 1, Rank = 100 },
        },
        Ear1 = {
            { Name = 'Triumph Earring', Level = 1, Rank = 100 },
        },
        Ear2 = {
            { Name = 'Triumph Earring', Level = 1, Rank = 100 },
        },
        Body = {
            { Name = 'Kirin\'s Osode', Level = 1, Rank = 100, Priority = 50 },
        },
        Hands = {
            { Name = 'Blood Fng. Gnt.', Level = 1, Rank = 100, Priority = 70 },
        },
        Ring1 = {
            { Name = 'Rajas Ring', Level = 1, Rank = 100 },
        },
        Ring2 = {
            { Name = 'Triumph Ring', Level = 1, Rank = 100 },
        },
        Back = {
            { Name = 'Amemet Mantle +1', Level = 1, Rank = 100 },
            { Name = 'Amemet Mantle', Level = 1, Rank = 99 },
        },
        Waist = {
            { Name = 'Scout\'s Belt', Level = 1, Rank = 100 },
        },
        Legs = {
            { Name = 'Garrison Hose', Level = 1, Rank = 100 },
        },
        Feet = {
            { Name = 'Scout\'s Socks +1', Level = 75, Rank = 100, Priority = 60 },
            { Name = 'Sct. Socks +1', Level = 75, Rank = 99, Priority = 60 },
            { Name = 'Scout\'s Socks', Level = 74, Rank = 98, Priority = 60 },
            { Name = 'Sct. Socks', Level = 74, Rank = 97, Priority = 60 },
        },
    },
    Barrage = {
        Hands = {
            { Name = 'Hunter\'s Bracers +1', Level = 74, Rank = 100, Priority = 60 },
            { Name = 'Htr. Bracers +1', Level = 74, Rank = 99, Priority = 60 },
            { Name = 'Hunter\'s Bracers', Level = 52, Rank = 98, Priority = 60 },
            { Name = 'Htr. Bracers', Level = 52, Rank = 97, Priority = 60 },
        },
        Ring2 = {
            { Name = 'Sharpshooter\'s Ring', Level = 1, Rank = 100 },
        },
    },
    Scavenge = {
        Feet = {
            { Name = 'Hunter\'s Socks +1', Level = 74, Rank = 100, Priority = 60 },
            { Name = 'Htr. Socks +1', Level = 74, Rank = 99, Priority = 60 },
            { Name = 'Hunter\'s Socks', Level = 60, Rank = 98, Priority = 60 },
            { Name = 'Htr. Socks', Level = 60, Rank = 97, Priority = 60 },
        },
    },
    Shadowbind = {
        Hands = {
            { Name = 'Hunter\'s Bracers +1', Level = 74, Rank = 100, Priority = 60 },
            { Name = 'Htr. Bracers +1', Level = 74, Rank = 99, Priority = 60 },
            { Name = 'Hunter\'s Bracers', Level = 52, Rank = 98, Priority = 60 },
            { Name = 'Htr. Bracers', Level = 52, Rank = 97, Priority = 60 },
        },
    },
    Camouflage = {
        Body = {
            { Name = 'Hunter\'s Jerkin +1', Level = 74, Rank = 100, Priority = 60 },
            { Name = 'Htr. Jerkin +1', Level = 74, Rank = 99, Priority = 60 },
            { Name = 'Hunter\'s Jerkin', Level = 58, Rank = 98, Priority = 60 },
            { Name = 'Htr. Jerkin', Level = 58, Rank = 97, Priority = 60 },
        },
    },
    Sharpshot = {
        Legs = {
            { Name = 'Hunter\'s Braccae +1', Level = 74, Rank = 100, Priority = 60 },
            { Name = 'Htr. Braccae +1', Level = 74, Rank = 99, Priority = 60 },
            { Name = 'Hunter\'s Braccae', Level = 56, Rank = 98, Priority = 60 },
            { Name = 'Htr. Braccae', Level = 56, Rank = 97, Priority = 60 },
        },
    },
    LockSet1 = {},
    LockSet2 = {},
    LockSet3 = {},
    VileElixir = {
        Head = {
            { Name = 'Genbu\'s Kabuto', Level = 1, Rank = 100, Priority = 60 },
        },
        Neck = {
            { Name = 'Shield Pendant', Level = 1, Rank = 99, Priority = 20 },
        },
        Ear1 = {
            { Name = 'Pigeon Earring +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Pigeon Earring', Level = 1, Rank = 99, Priority = 60 },
        },
        Ear2 = {
            { Name = 'Cassie Earring', Level = 1, Rank = 100, Priority = 20 },
        },
        Body = {
            { Name = 'Blood Scale Mail', Level = 1, Rank = 100, Priority = 70 },
        },
        Hands = {
            { Name = 'Seiryu\'s Kote', Level = 1, Rank = 100, Priority = 60 },
        },
        Ring1 = {
            { Name = 'Bomb Queen Ring', Level = 1, Rank = 99, Priority = 60 },
        },
        Ring2 = {
            { Name = 'Bloodbead Ring', Level = 1, Rank = 100, Priority = 40 },
        },
        Back = {
            { Name = 'Gigant Mantle', Level = 1, Rank = 99, Priority = 60 },
        },
        Waist = {
            { Name = 'Powerful Rope', Level = 1, Rank = 99, Priority = 60 },
        },
        Legs = {
            { Name = 'Dusk Trousers +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Dusk Trousers', Level = 1, Rank = 99, Priority = 60 },
        },
        Feet = {
            { Name = 'Root Sabots', Level = 1, Rank = 100, Priority = 60 },
        },
    },
    WeaponBash = {
        Main = {
            { Name = 'Terra\'s Staff', Level = 1, Rank = 100 },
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
rangedtypes = gFunc.LoadFile('common\\rangedtypes.lua');

sets.rng_fenrirs_earring = rng_fenrirs_earring
sets.rng_fire_ring = rng_fire_ring

-- WS_NamasArrow Ammo follows the special_ammo['bow'] setting (nothing is added if you deleted it)
if (special_ammo['bow'] ~= nil and special_ammo['bow'] ~= '') then
    sets.WS_NamasArrow.Ammo = {
        { Name = special_ammo['bow'], Level = 1, Rank = 100 },
    }
end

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

-- Without /NIN you can't dual wield, so skip 1h weapons in Sub (Sub is normally 'displaced' for RNG)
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

local DistanceWS = T{'Flaming Arrow','Piercing Arrow','Dulling Arrow','Sidewinder','Blast Arrow','Arching Arrow','Empyreal Arrow','Refulgent Arrow','Apex Arrow','Namas Arrow','Jishnu\'s Randiance','Hot Shot','Split Shot','Sniper Shot','Slug Shot','Blast Shot','Heavy Shot','Detonator','Numbing Shot','Last Stand','Coronach','Wildfire','Trueflight','Leaden Salute','Myrkr','Dagan','Moonlight','Starlight'};

local UTC_PTR = 0

local get_utcstamp = function()
    local ptr = UTC_PTR
    if (ptr == 0) then
        UTC_PTR = ashita.memory.find('FFXiMain.dll', 0, '8B0D????????8B410C8B49108D04808D04808D04808D04C1C3', 2, 0);
        if (UTC_PTR == 0) then
            return 0x7FFFFFFF;
        end
        ptr = UTC_PTR
    end

    -- double dereference the pointer to get the correct address
    ptr = ashita.memory.read_uint32(ptr);
    ptr = ashita.memory.read_uint32(ptr);
    -- the utcstamp is at offset 0x0C
    return ashita.memory.read_uint32(ptr + 0x0C);
end

local buff_duration = function(raw_duration)
    if (raw_duration == nil) then
        return -1;
    end
    if (raw_duration == 0x7FFFFFFF) then -- INFINITE_DURATION
        return -1;
    end

    local vana_base_stamp = 0x3C307D70;
    --get the time since vanadiel epoch
    local offset = get_utcstamp() - vana_base_stamp;
    --multiply it by 60 to create like terms
    local comparand = offset * 60;
    --get actual time remaining
    local real_duration = raw_duration - comparand;
    --handle the triennial spillover..
    while (real_duration < -2147483648) do
        real_duration = real_duration + 0xFFFFFFFF;
    end

    if real_duration < 1 then
        return 0;
    else
        --convert to seconds..
        return math.ceil(real_duration / 60);
    end
end

local resolve_special_ammo_name = function()
    local equip = gData.GetEquipment()

    local rtype = nil
    if (equip.Range ~= nil) then
        rtype = rangedtypes[equip.Range.Item.Id]
    end

    if (rtype ~= nil) then
        local ammo_name = special_ammo[rtype]
        if (ammo_name ~= nil and ammo_name ~= '') then
            return ammo_name
        end
    end

    return nil
end

local should_use_special_ammo = function(buffer)
    local unlimitedShot = gData.GetBuffCount('Unlimited Shot') > 0
    local yoichiActive = yoichinoyumi and gData.GetBuffCount('Aftermath') > 0

    if (unlimitedShot or yoichiActive) then -- Check duration left on buffs against buffer
        local buffs = T {};
        local playMgr = AshitaCore:GetMemoryManager():GetPlayer();
        local ids = playMgr:GetStatusIcons();
        local durations = playMgr:GetStatusTimers();
        for i = 1, 32 do
            if ids[i] and ids[i] ~= 255 then
                local name = AshitaCore:GetResourceManager():GetString('buffs.names', ids[i]);
                buffs[name] = durations[i];
            end
        end

        if (unlimitedShot) then
            if (buff_duration(buffs['Unlimited Shot']) >= buffer) then
                return true
            end
        end
        if (yoichiActive) then
            if (buff_duration(buffs['Aftermath']) >= buffer) then
                return true
            end
        end
    end

    return false
end

local equip_special_ammo = function(ammo_name)
    if (ammo_name ~= nil) then
        gFunc.Equip('Ammo', ammo_name)
    end
end

local cancel_if_special_ammo_equipped = function(ammo_name)
    if (ammo_name ~= nil) then
        local equipment = gData.GetEquipment()
        if (equipment.Ammo ~= nil and equipment.Ammo.Name == ammo_name) then
            print(chat.header('RNG'):append(chat.message('Action Canceled: Special Ammo Protection')))
            gFunc.CancelAction()
        end
    end
end

profile.HandleAbility = function()
    RefreshTierSets()
    gcmelee.DoAbility()

    local action = gData.GetAction()
    if (action.Name == 'Scavenge') then
        gFunc.EquipSet(sets.Scavenge)
    elseif (action.Name == 'Shadowbind') then
        gFunc.EquipSet(sets.Shadowbind)

        local ammo_name = resolve_special_ammo_name()
        cancel_if_special_ammo_equipped(ammo_name)
    elseif (action.Name == 'Camouflage') then
        gFunc.EquipSet(sets.Camouflage)
    elseif (action.Name == 'Sharpshot') then
        gFunc.EquipSet(sets.Sharpshot)
    elseif (action.Name == 'Eagle Eye Shot') then
        gFunc.EquipSet(sets.EagleEyeShot)

        local ammo_name = resolve_special_ammo_name()
        if (should_use_special_ammo(buffer_ja_ws)) then
            equip_special_ammo(ammo_name)
        else
            cancel_if_special_ammo_equipped(ammo_name)
        end
    end

    gcmelee.DoWeaponBash()
end

profile.HandleItem = function()
    RefreshTierSets()
    gcinclude.DoItem()
end

profile.HandlePreshot = function()
    RefreshTierSets()
    gFunc.EquipSet(sets.Preshot)

    local ammo_name = resolve_special_ammo_name()
    if (should_use_special_ammo(buffer_ranged_attack)) then
        equip_special_ammo(ammo_name)
    else
        cancel_if_special_ammo_equipped(ammo_name)
    end
end

profile.HandleMidshot = function()
    RefreshTierSets()
    local environment = gData.GetEnvironment()

    gFunc.EquipSet(sets.Ranged_ATK)
    if (environment.DayElement == 'Fire') then
        gFunc.EquipSet(sets.rng_fire_ring)
    end
    if (environment.Time < 6 or environment.Time >= 18) then
        gFunc.EquipSet(sets.rng_fenrirs_earring)
    end

    if (gcdisplay.GetCycle('Ranged') == 'Accuracy') then
        gFunc.EquipSet(sets.Ranged_ACC)
    end
    if (gcdisplay.GetToggle('HNM')) then
        gFunc.EquipSet(sets.Ranged_HNM)
    end

    gFunc.EquipSet('Weapon_Loadout_' .. gcdisplay.GetCycle('Weapon Loadout'))

    local barrage = gData.GetBuffCount('Barrage')
    if (barrage == 1) then
        gFunc.EquipSet(sets.Barrage)
    end

    if (should_use_special_ammo(buffer_ranged_attack - 1)) then
        local ammo_name = resolve_special_ammo_name()
        equip_special_ammo(ammo_name)
    end
end

profile.HandleWeaponskill = function()
    RefreshTierSets()
    gcmelee.DoWS()

    local player = gData.GetPlayer()
    local action = gData.GetAction()
    local environment = gData.GetEnvironment()

    if (DistanceWS:contains(action.Name)) then
        gFunc.EquipSet(sets.WS_Ranged_ATK)
        if (gcdisplay.GetCycle('Ranged') == 'Attack' and action.Name ~= 'Slug Shot' and action.Name ~= 'Sidewinder') then
            if (environment.DayElement == 'Fire') then
                gFunc.EquipSet(sets.rng_fire_ring)
            end
        end
        if (environment.Time < 6 or environment.Time >= 18) then
            gFunc.EquipSet(sets.rng_fenrirs_earring)
        end

        if (gcdisplay.GetCycle('Ranged') == 'Accuracy') then
            gFunc.EquipSet(sets.WS_Ranged_ACC)
        end
        if (gcdisplay.GetToggle('HNM')) then
            gFunc.EquipSet(sets.WS_Ranged_HNM)
        end
    end

    if (action.Name == 'Namas Arrow') then
        gFunc.EquipSet(sets.WS_NamasArrow)
    else
        if (action.Name == 'Heavy Shot') then
            gFunc.EquipSet(sets.WS_HeavyShot)
        elseif (action.Name == 'Detonator') then
            gFunc.EquipSet(sets.WS_Detonator)
        elseif (action.Name == 'Slug Shot') then
            gFunc.EquipSet(sets.WS_SlugShot)
        elseif (action.Name == 'Coronach') then
            gFunc.EquipSet(sets.WS_Coronach)
        elseif (action.Name == 'Arching Arrow') then
            gFunc.EquipSet(sets.WS_ArchingArrow)
        elseif (action.Name == 'Empyreal Arrow') then
            gFunc.EquipSet(sets.WS_EmpyrealArrow)
        elseif (action.Name == 'Sidewinder') then
            gFunc.EquipSet(sets.WS_Sidewinder)
        end

        local ammo_name = resolve_special_ammo_name()
        if (should_use_special_ammo(buffer_ja_ws)) then
            equip_special_ammo(ammo_name)
        else
            cancel_if_special_ammo_equipped(ammo_name)
        end
    end

    if (player.SubJob == 'SAM') then
        gFunc.EquipSet(sets.WS_SJ_SAM)
    end
end

profile.OnLoad = function()
    RefreshTierSets(true)
    gcinclude.SetAlias(T{'ranged'})
    gcdisplay.CreateCycle('Ranged', {[1] = 'Attack', [2] = 'Accuracy',})
    gcinclude.SetAlias(T{'hnm'})
    gcdisplay.CreateToggle('HNM', false)
    gcmelee.Load(310)
    profile.SetMacroBook()
end

profile.OnUnload = function()
    gcmelee.Unload()
    gcinclude.ClearAlias(T{'ranged'})
    gcinclude.ClearAlias(T{'hnm'})
end

profile.HandleCommand = function(args)
    if (args[1] == 'ranged') then
        gcdisplay.AdvanceCycle('Ranged')
        gcinclude.Message('Ranged', gcdisplay.GetCycle('Ranged'))
    elseif (args[1] == 'hnm') then
        gcdisplay.AdvanceToggle('HNM')
        gcinclude.Message('HNM', gcdisplay.GetToggle('HNM'))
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

    gcmelee.DoDefault(max_hp_in_idle_with_regen_gear_equipped)

    -- DoDefaultOverride equips Weapon_Loadout_N on top of the idle set
    gcmelee.DoDefaultOverride()

    -- Equip Resting immediately (in addition to the delayed equip inside
    -- gcinclude.DoDefaultOverride) so it doesn't wait ~16 seconds to land.
    local player = gData.GetPlayer()
    if (player.Status == 'Resting') then
        gFunc.EquipSet('Resting')
    end

    -- Re-apply last so nothing above can replace them:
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
    gcmelee.DoPrecast(fastCastValue)
end

profile.HandleMidcast = function()
    RefreshTierSets()
    gcmelee.DoMidcast(sets)

    -- DoMidcast re-applies Weapon_Loadout_N; keep the level-based weapon below the threshold
    local myLevel = AshitaCore:GetMemoryManager():GetPlayer():GetMainJobLevel()
    gFunc.EquipSet(GetLevelWeaponSet(myLevel))
end

return profile
