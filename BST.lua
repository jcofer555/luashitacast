local profile = {}

local fastCastValue = 0.02 -- 0% from gear listed in Precast set
local snapShotValue = 0.00 -- 0% from gear listed in Preshot set

-- The period of time LAC will wait before equipping relevant equipment. 
-- It takes approx. 2.00 to 2.50 seconds for a Ready to be executed.
-- 1.00 seconds is provided as a default conservative value which is typically sufficient worldwide but this value can be decreased if your internet is completely and consistently shit.
-- Do not increase this value beyond ~1.60 to allow for packet delay and the 0.25 sec loop delay on HandleDefault execution.
local petActionEquipmentDelay = 1.00

-- The following is provided as a convenient saved setting over using the /sethp command. HP will fluctuate with SJ and usage of the command for this is required.
local max_hp_in_idle_with_regen_gear_equipped = 0 -- Set this to 0 if you do not wish to ever use regen gear.

-- Below this main job level, the level-based Main/Sub from Idle_Priority always wins
-- over the Weapon_Loadout sets (relevant once you uncomment weapons in them).
-- Set this to the level where you can actually equip your loadout weapons.
-- At or above this level, Idle_Priority never touches Main/Sub and the loadouts work normally.
local weapon_override_below_level = 76

--[[
TIERED SETS (read this once)
----------------------------
Every gear slot in every set below is now a LIST of entries instead of a single item:

    Head = {
        { Name = 'Monster Helm +1', Level = 75, Rank = 100 },
        { Name = 'Monster Helm',    Level = 71, Rank = 99 },
    },

  * The highest Rank that you OWN and are high enough level for wins (HQ above NQ).
  * Level is only an eligibility threshold (don't try the item below this level).
  * Priority = <n> on an entry is passed straight through to LuAshitacast.
  * Names that don't exist on the server are skipped automatically, so extra
    guesses at +1 names are harmless.
  * Slots that stay a plain 'Item Name' or { Name = ..., Priority = ... } still work
    the old way, so you can mix both styles.
  * At load, every set that contains list-style slots is rebuilt from your bags at
    most every 5 seconds (and whenever your level changes), see RefreshTierSets.

NOTE: Levels marked 50 outside Idle_Priority/WS_Priority/AF/relic are placeholders.
Set each one to the item's real equip level.
]]

-- Comment out the equipment within these sets if you do not have them or do not wish to use them
local gaudy_harness = {
    Body = {
        { Name = 'Gaudy Harness', Level = 1, Rank = 99 },
    },
}

local sets = {
    -- Intentionally empty: normal idle gear is built from Idle_Priority
    -- by BuildLevelIdle (see HandleDefault) based on your current level
    -- and what you actually own.
    Idle = {},
    IdleALT = {},
    -- Level-aware idle gear. For each slot, the first entry (top to bottom)
    -- whose Level is <= your current (level-synced) main job level AND that
    -- you actually own (inventory or wardrobes) wins.
    --   * Level is only an eligibility threshold ("don't use below this level").
    --     It never affects which entry is preferred.
    --   * List order decides the winner: entries higher in the list are tried first.
    --   * Optional Rank = <number> on an entry reorders the ranked entries
    --     among themselves (higher Rank first). Ranked entries keep the list
    --     positions that ranked entries occupy; unranked entries never move.
    --     Example: if Nomad's (Rank 100) is listed below Other (Rank 90),
    --     Nomad's is still tried first, but an unranked entry listed above
    --     both is still tried before either. Give that entry a Rank too if
    --     you want it to join the ranking.
    --   * Priority = <number> is NOT used for choosing entries. It is only
    --     passed through to LuAshitacast as the slot priority.
    -- Stack multiple entries at the same Level to give a fallback item if
    -- you don't own the first choice.
    -- If no entry qualifies or is owned, that slot is left untouched.
    -- Main/Sub are only used below weapon_override_below_level; Range is intentionally omitted.
    Idle_Priority = {
        Main = {
            { Name = 'Viking Axe', Level = 48, Rank = 100 },
            { Name = 'Barbaroi Axe', Level = 40, Rank = 98 },
            { Name = 'Warrior\'s Axe', Level = 32, Rank = 97 },
            { Name = 'Tomahawk', Level = 25, Rank = 96 },
            { Name = 'Battleaxe +1', Level = 20, Rank = 95 },
            { Name = 'Battleaxe', Level = 20, Rank = 94 },
            { Name = 'Republic Axe', Level = 15, Rank = 93 },
            { Name = 'Bastokan Axe', Level = 15, Rank = 92 },
            { Name = 'Legionnaire\'s Axe', Level = 10, Rank = 91 },
            { Name = 'Brass Axe +1', Level = 8, Rank = 90 },
            { Name = 'Brass Axe', Level = 8, Rank = 89 },
            { Name = 'Orcish Axe', Level = 5, Rank = 88 },
            { Name = 'Bronze Axe +1', Level = 1, Rank = 87 },
            { Name = 'Bronze Axe', Level = 1, Rank = 86 },
        },
        Sub = {
            { Name = 'Viking Axe', Level = 48, Rank = 100 },
            { Name = 'Barbaroi Axe', Level = 40, Rank = 98 },
            { Name = 'Warrior\'s Axe', Level = 32, Rank = 97 },
            { Name = 'Tomahawk', Level = 25, Rank = 96 },
            { Name = 'Battleaxe +1', Level = 20, Rank = 95 },
            { Name = 'Battleaxe', Level = 20, Rank = 94 },
            { Name = 'Fish Scale Shield', Level = 14, Rank = 92 },
            { Name = 'Maple Shield', Level = 8, Rank = 91 },
            { Name = 'Lauan Shield', Level = 1, Rank = 90 },
            { Name = 'displaced', Level = 1 },
        },
        Head = {
            { Name = 'Emperor Hairpin', Level = 24, Rank = 100 },
            { Name = 'Beetle Mask +1', Level = 21, Rank = 99 },
            { Name = 'Beetle Mask', Level = 21, Rank = 98 },
            { Name = 'Bone Mask +1', Level = 16, Rank = 97 },
            { Name = 'Bone Mask', Level = 16, Rank = 96 },
            { Name = 'Ryl.Ftm. Bandana', Level = 10, Rank = 95 },
        },
        Neck = {
            { Name = 'Peacock Charm', Level = 33, Rank = 100 },
            { Name = 'Peacock Amulet', Level = 33, Rank = 99 },
            { Name = 'Ryl.Grd. Collar', Level = 55, Rank = 98 },
            { Name = 'Ryl.Sqr. Collar', Level = 30, Rank = 97 },
            { Name = 'Spike Necklace', Level = 21, Rank = 95 },
            { Name = 'Justice Badge', Level = 7, Rank = 94 },
        },
        Ear1 = {
            { Name = 'Spike Earring', Level = 55, Rank = 102 },
            { Name = 'Fang Earring', Level = 55, Rank = 101 },
            { Name = 'Beetle Earring +1', Level = 21, Rank = 100 },
            { Name = 'Beetle Earring', Level = 21, Rank = 99 },
            { Name = 'Bone Earring +1', Level = 16, Rank = 98 },
            { Name = 'Bone Earring', Level = 16, Rank = 97 },
            { Name = 'Hope Earring +1', Level = 10, Rank = 96 },
            { Name = 'Hope Earring', Level = 10, Rank = 95 },
        },
        Ear2 = {
            { Name = 'Spike Earring', Level = 55, Rank = 102 },
            { Name = 'Fang Earring', Level = 55, Rank = 101 },
            { Name = 'Beetle Earring +1', Level = 21, Rank = 100 },
            { Name = 'Beetle Earring', Level = 21, Rank = 99 },
            { Name = 'Bone Earring +1', Level = 16, Rank = 98 },
            { Name = 'Bone Earring', Level = 16, Rank = 97 },
            { Name = 'Hope Earring +1', Level = 10, Rank = 96 },
            { Name = 'Hope Earring', Level = 10, Rank = 95 },
        },
        Body = {
            { Name = 'Haubergeon +1', Level = 59, Rank = 103 },
            { Name = 'Haubergeon', Level = 59, Rank = 102 },
            { Name = 'Scorpion Harness +1', Level = 57, Rank = 101 },
            { Name = 'Scorpion Harness', Level = 57, Rank = 100 },
            { Name = 'Ryl.Sqr. Chainmail', Level = 40, Rank = 99 },
            { Name = 'Mrc.Cpt. Doublet', Level = 30, Rank = 98 },
            { Name = 'Beetle Harness +1', Level = 21, Rank = 97 },
            { Name = 'Beetle Harness', Level = 21, Rank = 96 },
            { Name = 'Bone Harness +1', Level = 16, Rank = 95 },
            { Name = 'Bone Harness', Level = 16, Rank = 94 },
            { Name = 'Doublet +1', Level = 11, Rank = 93 },
            { Name = 'Doublet', Level = 11, Rank = 92 },
            { Name = 'Lgn. Harness', Level = 10, Rank = 91 },
            { Name = 'Fsh. Tunica', Level = 1, Rank = 90 },
            { Name = 'Hume Tunic', Level = 1, Rank = 89 },
            { Name = 'Hume Vest', Level = 1, Rank = 88 },
            { Name = 'Elvaan Jerkin', Level = 1, Rank = 87 },
            { Name = 'Elvaan Bodice', Level = 1, Rank = 86 },
            { Name = 'Tarutaru Kaftan', Level = 1, Rank = 85 },
            { Name = 'Mithran Separates', Level = 1, Rank = 84 },
            { Name = 'Galkan Surcoat', Level = 1, Rank = 83 },
        },
        Hands = {
            { Name = 'Battle Gloves', Level = 14, Rank = 99 },
            { Name = 'Ryl.Ftm. Gloves', Level = 10, Rank = 98 },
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
            { Name = 'Sniper\'s Ring +1', Level = 40, Rank = 98 },
            { Name = 'Sniper\'s Ring', Level = 40, Rank = 97 },
            { Name = 'Venerer Ring', Level = 34, Rank = 95 },
            { Name = 'Balance Ring +1', Level = 14, Rank = 94 },
            { Name = 'Balance Ring', Level = 14, Rank = 93 },
            { Name = 'Bastokan Ring', Level = 1, Rank = 92 },
            { Name = 'San d\'Orian Ring', Level = 1, Rank = 91 },
            { Name = 'Windurstian Ring', Level = 1, Rank = 90 },
        },
        Ring2 = {
            { Name = 'Toreador\'s Ring', Level = 57, Rank = 97 },
            { Name = 'Woodsman Ring', Level = 40, Rank = 95 },
            { Name = 'Balance Ring +1', Level = 14, Rank = 94 },
            { Name = 'Balance Ring', Level = 14, Rank = 93 },
            { Name = 'Safeguard Ring', Level = 10, Rank = 91 },
        },
        Back = {
            { Name = 'Jaguar Mantle', Level = 47, Rank = 100 },
            { Name = 'Nomad\'s Mantle', Level = 24, Rank = 99 },
            { Name = 'Traveler\'s Mantle', Level = 12, Rank = 98 },
            { Name = 'Rabbit Mantle +1', Level = 4, Rank = 97 },
            { Name = 'Rabbit Mantle', Level = 4, Rank = 96 },
        },
        Waist = {
            { Name = 'Life Belt', Level = 48, Rank = 100 },
            { Name = 'Tilt Belt', Level = 40, Rank = 99 },
            { Name = 'Brave Belt', Level = 18, Rank = 98 },
            { Name = 'Warrior\'s Belt +1', Level = 15, Rank = 97 },
            { Name = 'Warrior\'s Belt', Level = 15, Rank = 96 },
            { Name = 'Leather Belt +1', Level = 7, Rank = 95 },
            { Name = 'Leather Belt', Level = 7, Rank = 94 },
        },
        Legs = {
            { Name = 'Ryl.Kgt. Breeches', Level = 55, Rank = 100 },
            { Name = 'Ryl.Sqr. Breeches', Level = 40, Rank = 99 },
            { Name = 'Republic Subligar', Level = 25, Rank = 98 },
            { Name = 'Beetle Subligar +1', Level = 21, Rank = 97 },
            { Name = 'Beetle Subligar', Level = 21, Rank = 96 },
            { Name = 'Bone Subligar +1', Level = 16, Rank = 95 },
            { Name = 'Bone Subligar', Level = 16, Rank = 94 },
            { Name = 'Brass Subligar +1', Level = 11, Rank = 93 },
            { Name = 'Brass Subligar', Level = 11, Rank = 92 },
            { Name = 'Solid Cuisses', Level = 10, Rank = 91 },
            { Name = 'Scale Cuisses', Level = 10, Rank = 90 },
            { Name = 'Leather Trousers +1', Level = 7, Rank = 89 },
            { Name = 'Leather Trousers', Level = 7, Rank = 88 },
            { Name = 'Fisherman\'s Hose', Level = 1, Rank = 87 },
            { Name = 'Hume Slacks', Level = 1, Rank = 86 },
            { Name = 'Hume Pants', Level = 1, Rank = 85 },
            { Name = 'Elvaan M Chausses', Level = 1, Rank = 84 },
            { Name = 'Elvaan F Chausses', Level = 1, Rank = 83 },
            { Name = 'Tarutaru Braccae', Level = 1, Rank = 82 },
            { Name = 'Mithran Loincloth', Level = 1, Rank = 81 },
            { Name = 'Galkan Braguette', Level = 1, Rank = 80 },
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
    Resting = {
        Neck = {
            { Name = 'Pch. Collar', Level = 50, Rank = 99, Priority = 70 },
        },
        Ear1 = {
            { Name = 'Relaxing Earring', Level = 50, Rank = 99 },
        },
        Ear2 = {
            { Name = 'Sanative Earring', Level = 50, Rank = 99 },
        },
        Body = {
            { Name = 'Nomad\'s Tunica', Level = 50, Rank = 99 },
        },
        Hands = {
            { Name = 'Shep. Bracers', Level = 50, Rank = 99 },
        },
        Legs = {
            { Name = 'Mst. Trousers +1', Level = 50, Rank = 100 },
            { Name = 'Mst. Trousers', Level = 50, Rank = 99 },
        },
        Feet = {
            { Name = 'Nomad\'s Boots', Level = 50, Rank = 99 },
        },
    },
    Town = {},
    Movement = {},
    Movement_TP = {
        Hands = {
            { Name = 'Alkyoneus\'s Brc.', Level = 50, Rank = 99, Priority = 60 },
        },
        Feet = {
            { Name = 'Ogre Ledelsens +1', Level = 50, Rank = 100, Priority = 50 },
            { Name = 'Ogre Ledelsens', Level = 50, Rank = 99, Priority = 50 },
        },
    },

    DT = {
        Head = {
            { Name = 'Darksteel Cap +1', Level = 50, Rank = 100 },
            { Name = 'Darksteel Cap', Level = 50, Rank = 99 },
        },
        Body = {
            { Name = 'Dst. Harness +1', Level = 50, Rank = 100 },
            { Name = 'Dst. Harness', Level = 50, Rank = 99 },
        },
        Hands = {
            { Name = 'Dst. Mittens +1', Level = 50, Rank = 100 },
            { Name = 'Dst. Mittens', Level = 50, Rank = 99 },
        },
        Ring1 = {
            { Name = 'Jelly Ring', Level = 50, Rank = 99 },
        },
        Ring2 = {
            { Name = 'Sattva Ring', Level = 50, Rank = 99, Priority = 60 },
        },
        Back = {
            { Name = 'Shadow Mantle', Level = 50, Rank = 99 },
        },
        Legs = {
            { Name = 'Dst. Subligar +1', Level = 50, Rank = 100 },
            { Name = 'Dst. Subligar', Level = 50, Rank = 99 },
        },
        Feet = {
            { Name = 'Dst. Leggings +1', Level = 50, Rank = 100 },
            { Name = 'Dst. Leggings', Level = 50, Rank = 99 },
        },
    },
    MDT = {
        Head = {
            { Name = 'Coral Visor +1', Level = 50, Rank = 100 },
            { Name = 'Coral Visor', Level = 50, Rank = 99 },
        },
        Neck = {
            { Name = 'Jeweled Collar +1', Level = 50, Rank = 100 },
            { Name = 'Jeweled Collar', Level = 50, Rank = 99 },
        },
        Ear1 = {
            { Name = 'Merman\'s Earring', Level = 50, Rank = 99 },
        },
        Ear2 = {
            { Name = 'Merman\'s Earring', Level = 50, Rank = 99 },
        },
        Body = {
            { Name = 'Cor. Scale Mail +1', Level = 50, Rank = 100 },
            { Name = 'Cor. Scale Mail', Level = 50, Rank = 99 },
        },
        Hands = {
            { Name = 'Coral Fng. Gnt. +1', Level = 50, Rank = 100 },
            { Name = 'Coral Fng. Gnt.', Level = 50, Rank = 99 },
        },
        Ring1 = {
            { Name = 'Shadow Ring', Level = 50, Rank = 99 },
        },
        Ring2 = {
            { Name = 'Merman\'s Ring', Level = 50, Rank = 99 },
        },
        Legs = {
            { Name = 'Coral Cuisses +1', Level = 50, Rank = 100 },
            { Name = 'Coral Cuisses', Level = 50, Rank = 99 },
        },
        Feet = {
            { Name = 'Coral Greaves +1', Level = 50, Rank = 100 },
            { Name = 'Coral Greaves', Level = 50, Rank = 99 },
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
            { Name = 'Field Tunica', Level = 1, Rank = 99 },
        },
        Hands = {
            { Name = 'Field Gloves', Level = 1, Rank = 99 },
        },
        Legs = {
            { Name = 'Field Hose', Level = 1, Rank = 99 },
        },
        Feet = {
            { Name = 'Field Boots', Level = 1, Rank = 99 },
        },
    },

    Precast = {
        Ear1 = {
            { Name = 'Loquac. Earring', Level = 50, Rank = 99, Priority = 50 },
        },
    },
    SIRD = { -- Override sets (Resistance / Evasion) take precedence if in use.
        Head = {
            { Name = 'Darksteel Cap +1', Level = 50, Rank = 100 },
            { Name = 'Darksteel Cap', Level = 50, Rank = 99 },
        },
        Neck = { -- 5
            { Name = 'Willpower Torque', Level = 50, Rank = 99 },
        },
        Ear1 = {
            { Name = 'Merman\'s Earring', Level = 50, Rank = 99 },
        },
        Ear2 = { -- 8
            { Name = 'Magnetic Earring', Level = 50, Rank = 99, Priority = 50 },
        },
        Body = {
            { Name = 'Dst. Harness +1', Level = 50, Rank = 100 },
            { Name = 'Dst. Harness', Level = 50, Rank = 99 },
        },
        Hands = {
            { Name = 'Dst. Mittens +1', Level = 50, Rank = 100 },
            { Name = 'Dst. Mittens', Level = 50, Rank = 99 },
        },
        Ring1 = {
            { Name = 'Shadow Ring', Level = 50, Rank = 99 },
        },
        Ring2 = {
            { Name = 'Sattva Ring', Level = 50, Rank = 99, Priority = 60 },
        },
        Back = {
            { Name = 'Shadow Mantle', Level = 50, Rank = 99 },
        },
        Waist = {
            { Name = 'Powerful Rope', Level = 50, Rank = 99, Priority = 70 },
        },
        Legs = {
            { Name = 'Dst. Subligar +1', Level = 50, Rank = 100 },
            { Name = 'Dst. Subligar', Level = 50, Rank = 99 },
        },
        Feet = { -- 5
            { Name = 'Mountain Gaiters', Level = 50, Rank = 99 },
        },
    },
    Haste = {
        Head = {
            { Name = 'Panther Mask +1', Level = 50, Rank = 100 },
            { Name = 'Panther Mask', Level = 50, Rank = 99 },
        },
        Ear1 = {
            { Name = 'Loquac. Earring', Level = 50, Rank = 99, Priority = 50 },
        },
        Hands = {
            { Name = 'Dusk Gloves +1', Level = 50, Rank = 100, Priority = 60 },
            { Name = 'Dusk Gloves', Level = 50, Rank = 99, Priority = 60 },
        },
        Ring2 = {
            { Name = 'Blitz Ring', Level = 50, Rank = 99 },
        },
        Back = {
            { Name = 'Shadow Mantle', Level = 50, Rank = 99 },
        },
        Waist = {
            { Name = 'Sonic Belt +1', Level = 50, Rank = 100 },
            { Name = 'Sonic Belt', Level = 50, Rank = 99 },
        },
        Legs = {
            { Name = 'Byakko\'s Haidate', Level = 50, Rank = 99 },
        },
        Feet = {
            { Name = 'Dusk Ledelsens +1', Level = 50, Rank = 100, Priority = 60 },
            { Name = 'Dusk Ledelsens', Level = 50, Rank = 99, Priority = 60 },
        },
    },

    TP_LowAcc = {
        Head = {
            { Name = 'Panther Mask +1', Level = 50, Rank = 100 },
            { Name = 'Panther Mask', Level = 50, Rank = 99 },
        },
        Neck = {
            { Name = 'Temp. Torque', Level = 50, Rank = 99 },
        },
        Ear1 = {
            { Name = 'Brutal Earring', Level = 50, Rank = 99 },
        },
        Ear2 = {
            { Name = 'Assault Earring', Level = 50, Rank = 99 },
        },
        Body = {
            { Name = 'Armada Hauberk', Level = 50, Rank = 99 },
        },
        Hands = {
            { Name = 'Dusk Gloves +1', Level = 50, Rank = 100, Priority = 60 },
            { Name = 'Dusk Gloves', Level = 50, Rank = 99, Priority = 60 },
        },
        Ring1 = {
            { Name = 'Flame Ring', Level = 50, Rank = 99 },
        },
        Ring2 = {
            { Name = 'Blitz Ring', Level = 50, Rank = 99 },
        },
        Back = {
            { Name = 'Forager\'s Mantle', Level = 50, Rank = 99 },
        },
        Waist = {
            { Name = 'Sonic Belt +1', Level = 50, Rank = 100 },
            { Name = 'Sonic Belt', Level = 50, Rank = 99 },
        },
        Legs = {
            { Name = 'Byakko\'s Haidate', Level = 50, Rank = 99 },
        },
        Feet = {
            { Name = 'Dusk Ledelsens +1', Level = 50, Rank = 100, Priority = 60 },
            { Name = 'Dusk Ledelsens', Level = 50, Rank = 99, Priority = 60 },
        },
    },
    TP_Aftermath = {},
    TP_Mjollnir_Haste = {
        Hands = {
            { Name = 'Armada Mufflers', Level = 50, Rank = 99 },
        },
    },
    TP_HighAcc = {
        Head = {
            { Name = 'Optical Hat', Level = 50, Rank = 99 },
        },
        Neck = {
            { Name = 'Peacock Charm', Level = 33, Rank = 100 },
            { Name = 'Peacock Amulet', Level = 33, Rank = 99 },
        },
        Hands = {
            { Name = 'Armada Mufflers', Level = 50, Rank = 99 },
        },
        Ring1 = {
            { Name = 'Toreador\'s Ring', Level = 57, Rank = 99, Priority = 60 },
        },
        Ring2 = {
            { Name = 'Toreador\'s Ring', Level = 57, Rank = 99, Priority = 60 },
        },
        Back = {
            { Name = 'Settler\'s Cape', Level = 50, Rank = 99 },
        },
        Waist = {
            { Name = 'Life Belt', Level = 48, Rank = 99 },
        },
        Feet = {
            { Name = 'Armada Sollerets', Level = 50, Rank = 99 },
        },
    },
    TP_NIN = { -- Equips iff using 1h weapon in Sub
        Ear2 = {
            { Name = 'Stealth Earring', Level = 50, Rank = 99 },
        },
    },

    Weapon_Loadout_1 = {
        Main = {
            { Name = 'Martial Axe', Level = 50, Rank = 99 },
        },
        Sub = {
            { Name = 'Maneater', Level = 50, Rank = 99 },
        },
        Ammo = {
            { Name = 'Tiphia Sting', Level = 1, Rank = 99, Priority = -20 },
        },
    },
    Weapon_Loadout_2 = {
        Main = {
            { Name = 'Maneater', Level = 50, Rank = 99 },
        },
        Sub = {
            { Name = 'Temperance Axe', Level = 50, Rank = 99 },
        },
        Ammo = {
            { Name = 'Virtue Stone', Level = 1, Rank = 99 },
        },
    },
    Weapon_Loadout_3 = {
        Main = {
            { Name = 'Maneater', Level = 50, Rank = 99 },
        },
        Sub = {
            { Name = 'Tatami Shield', Level = 50, Rank = 99 },
        },
        Ammo = {
            { Name = 'Tiphia Sting', Level = 1, Rank = 99, Priority = -20 },
        },
    },

    WS = {},
    WS_Priority = {
        Head = {
            { Name = 'Mrc.Cpt. Headgear', Level = 30, Rank = 99 },
        },
        Neck = {
            { Name = 'Spike Necklace', Level = 21, Rank = 99 },
        },
        Ring1 = {
            { Name = 'Victory Ring +1', Level = 54, Rank = 101 },
            { Name = 'Victory Ring', Level = 54, Rank = 100 },
            { Name = 'Sun Ring', Level = 54, Rank = 99 },
            { Name = 'Puissance Ring +1', Level = 36, Rank = 98 },
            { Name = 'Puissance Ring', Level = 36, Rank = 97 },
            { Name = 'Courage Ring +1', Level = 14, Rank = 96 },
            { Name = 'Courage Ring', Level = 14, Rank = 95 },
        },
        Ring2 = {
            { Name = 'Victory Ring +1', Level = 54, Rank = 101 },
            { Name = 'Victory Ring', Level = 54, Rank = 100 },
            { Name = 'Sun Ring', Level = 54, Rank = 99 },
            { Name = 'Puissance Ring +1', Level = 36, Rank = 98 },
            { Name = 'Puissance Ring', Level = 36, Rank = 97 },
            { Name = 'Courage Ring +1', Level = 14, Rank = 96 },
            { Name = 'Courage Ring', Level = 14, Rank = 95 },
        },
        Waist = {
            { Name = 'Swordbelt +1', Level = 43, Rank = 100 },
            { Name = 'Swordbelt', Level = 43, Rank = 99 },
            { Name = 'Brave Belt', Level = 18, Rank = 98 },
        },
        Legs = {
            { Name = 'Ryl.Kgt. Breeches', Level = 55, Rank = 100 },
            { Name = 'Republic Subligar', Level = 25, Rank = 99 },
        },
    },

    WS_HighAcc = {
        Ring1 = {
            { Name = 'Toreador\'s Ring', Level = 57, Rank = 99, Priority = 60 },
        },
        Ring2 = {
            { Name = 'Toreador\'s Ring', Level = 57, Rank = 99, Priority = 60 },
        },
        Legs = {
            { Name = 'Byakko\'s Haidate', Level = 50, Rank = 99 },
        },
    },
    WS_Rampage = {
        Legs = {
            { Name = 'Byakko\'s Haidate', Level = 50, Rank = 99 },
        },
    },
    WS_Decimation = {
        Hands = {
            { Name = 'Alkyoneus\'s Brc.', Level = 50, Rank = 99 },
        },
        Legs = { -- BST artifact: Beast Trousers (+1 = level 74).
            { Name = 'Beast Trousers +1', Level = 74, Rank = 99, Priority = 60 },
            { Name = 'Beast Trousers', Level = 60, Rank = 97, Priority = 60 },
        },
    },

    Charm = {
        Head = { -- relic Monster Helm (+1 L75) > artifact Beast Helm (+1 L74)
            { Name = 'Monster Helm +1', Level = 75, Rank = 100, Priority = 70 },
            { Name = 'Monster Helm', Level = 71, Rank = 99, Priority = 70 },
            { Name = 'Beast Helm +1', Level = 74, Rank = 97, Priority = 70 },
            { Name = 'Beast Helm', Level = 56, Rank = 95, Priority = 70 },
        },
        Neck = {
            { Name = 'Temp. Torque', Level = 50, Rank = 99 },
        },
        Ear1 = {
            { Name = 'Melody Earring +1', Level = 50, Rank = 100 },
            { Name = 'Melody Earring', Level = 50, Rank = 99 },
        },
        Ear2 = {
            { Name = 'Melody Earring +1', Level = 50, Rank = 100 },
            { Name = 'Melody Earring', Level = 50, Rank = 99 },
        },
        Body = { -- relic Monster Jackcoat > artifact Beast Jackcoat
            { Name = 'Monster Jackcoat +1', Level = 75, Rank = 100, Priority = 60 },
            { Name = 'Monster Jackcoat', Level = 72, Rank = 99, Priority = 60 },
            { Name = 'Beast Jackcoat +1', Level = 74, Rank = 97, Priority = 60 },
            { Name = 'Beast Jackcoat', Level = 58, Rank = 95, Priority = 60 },
        },
        Hands = { -- relic Monster Gloves > artifact Beast Gloves
            { Name = 'Monster Gloves +1', Level = 75, Rank = 100, Priority = 60 },
            { Name = 'Monster Gloves', Level = 75, Rank = 99, Priority = 60 },
            { Name = 'Beast Gloves +1', Level = 74, Rank = 97, Priority = 60 },
            { Name = 'Beast Gloves', Level = 54, Rank = 95, Priority = 60 },
        },
        Ring1 = {
            { Name = 'Heavens Ring +1', Level = 50, Rank = 100 },
            { Name = 'Heavens Ring', Level = 50, Rank = 99 },
        },
        Ring2 = {
            { Name = 'Heavens Ring +1', Level = 50, Rank = 100 },
            { Name = 'Heavens Ring', Level = 50, Rank = 99 },
        },
        Waist = { -- relic Monster Belt (L70, CHR+6) first, then the Royal Knight's Belt
            { Name = 'Monster Belt', Level = 70, Rank = 101 },
            { Name = 'Ryl.Kgt. Belt +1', Level = 50, Rank = 100 },
            { Name = 'Ryl.Kgt. Belt', Level = 50, Rank = 99 },
        },
        Legs = { -- artifact Beast Trousers have Charm+6, relic Monster Trousers only Charm+2, so artifact goes first here
            { Name = 'Beast Trousers +1', Level = 74, Rank = 99, Priority = 60 },
            { Name = 'Beast Trousers', Level = 60, Rank = 97, Priority = 60 },
            { Name = 'Monster Trousers +1', Level = 75, Rank = 96, Priority = 60 },
            { Name = 'Monster Trousers', Level = 73, Rank = 95, Priority = 60 },
        },
        Feet = { -- relic Monster Gaiters > artifact Beast Gaiters
            { Name = 'Monster Gaiters +1', Level = 75, Rank = 100, Priority = 60 },
            { Name = 'Monster Gaiters', Level = 74, Rank = 99, Priority = 60 },
            { Name = 'Beast Gaiters +1', Level = 74, Rank = 97, Priority = 60 },
            { Name = 'Beast Gaiters', Level = 52, Rank = 95, Priority = 60 },
        },
    },
    Reward = {
        Head = {
            { Name = 'Brave\'s Warbonnet', Level = 50, Rank = 99, Priority = 50 },
            { Name = 'Bison Warbonnet', Level = 50, Rank = 98, Priority = 50 },
        },
        Neck = {
            { Name = 'Justice Badge', Level = 7, Rank = 100 },
        },
        Ear1 = {
            { Name = 'Cmn. Earring +1', Level = 50, Rank = 100 },
            { Name = 'Cmn. Earring', Level = 50, Rank = 99 },
        },
        Ear2 = {
            { Name = 'Cmn. Earring +1', Level = 50, Rank = 100 },
            { Name = 'Cmn. Earring', Level = 50, Rank = 99 },
        },
        Body = {
            { Name = 'Kirin\'s Osode', Level = 50, Rank = 99, Priority = 50 },
        },
        Hands = {
            { Name = 'Ogre Gloves +1', Level = 50, Rank = 100, Priority = 50 },
            { Name = 'Ogre Gloves', Level = 50, Rank = 99, Priority = 50 },
        },
        Ring1 = {
            { Name = 'Aqua Ring', Level = 50, Rank = 99 },
        },
        Ring2 = {
            { Name = 'Communion Ring +1', Level = 50, Rank = 100 },
            { Name = 'Communion Ring', Level = 50, Rank = 99 },
        },
        Back = {
            { Name = 'Ryl. Army Mantle', Level = 28, Rank = 100 },
        },
        Waist = { -- relic Monster Belt (L70, CHR+6) first, then the Royal Knight's Belt
            { Name = 'Monster Belt', Level = 70, Rank = 101 },
            { Name = 'Ryl.Kgt. Belt +1', Level = 50, Rank = 100 },
            { Name = 'Ryl.Kgt. Belt', Level = 50, Rank = 99 },
        },
        Legs = {
            { Name = 'Magic Cuisses', Level = 50, Rank = 99 },
        },
        Feet = { -- relic Monster Gaiters (Reward effect II) > artifact Beast Gaiters (Reward effect)
            { Name = 'Monster Gaiters +1', Level = 75, Rank = 100, Priority = 60 },
            { Name = 'Monster Gaiters', Level = 74, Rank = 99, Priority = 60 },
            { Name = 'Beast Gaiters +1', Level = 74, Rank = 97, Priority = 60 },
            { Name = 'Beast Gaiters', Level = 52, Rank = 95, Priority = 60 },
        },
    },
    Reward_Status_1 = { -- Paralyze, Poison, Blind
        Body = { -- Beast Jackcoat (artifact) removes Paralyze/Poison/Blind, so artifact first
            { Name = 'Beast Jackcoat +1', Level = 74, Rank = 99, Priority = 60 },
            { Name = 'Beast Jackcoat', Level = 58, Rank = 97, Priority = 60 },
            { Name = 'Monster Jackcoat +1', Level = 75, Rank = 96, Priority = 60 },
            { Name = 'Monster Jackcoat', Level = 72, Rank = 95, Priority = 60 },
        },
    },
    Reward_Status_2 = { -- Weight, Slow, Silence
        Body = { -- Monster Jackcoat (relic, Reward II) removes Weight/Slow/Silence, so relic first
            { Name = 'Monster Jackcoat +1', Level = 75, Rank = 100, Priority = 60 },
            { Name = 'Monster Jackcoat', Level = 72, Rank = 99, Priority = 60 },
            { Name = 'Beast Jackcoat +1', Level = 74, Rank = 97, Priority = 60 },
            { Name = 'Beast Jackcoat', Level = 58, Rank = 95, Priority = 60 },
        },
    },
    Ready_Physical = {
        Head = {
            { Name = 'Shep. Bonnet', Level = 50, Rank = 99, Priority = 60 },
        },
        Body = {
            { Name = 'Shep. Doublet', Level = 50, Rank = 99 },
        },
        Feet = {
            { Name = 'Shep. Boots', Level = 50, Rank = 99 },
        },
    },
    Ready_Magic = {
        Head = { -- artifact Beast Helm (+1 = level 74)
            { Name = 'Beast Helm +1', Level = 74, Rank = 99, Priority = 60 },
            { Name = 'Beast Helm', Level = 56, Rank = 97, Priority = 60 },
        },
        Body = {
            { Name = 'Shep. Doublet', Level = 50, Rank = 99 },
        },
        Feet = {
            { Name = 'Shep. Boots', Level = 50, Rank = 99 },
        },
    },
    Call_Beast = {
        Hands = { -- relic Monster Gloves (+1 = level 75)
            { Name = 'Monster Gloves +1', Level = 75, Rank = 100, Priority = 60 },
            { Name = 'Monster Gloves', Level = 75, Rank = 99, Priority = 60 },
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
        Head = {
            { Name = 'Genbu\'s Kabuto', Level = 50, Rank = 99, Priority = 60 },
        },
        Neck = {
            { Name = 'Shield Pendant', Level = 50, Rank = 99, Priority = 20 },
        },
        Ear1 = {
            { Name = 'Pigeon Earring +1', Level = 50, Rank = 100, Priority = 60 },
            { Name = 'Pigeon Earring', Level = 50, Rank = 99, Priority = 60 },
        },
        Ear2 = {
            { Name = 'Pigeon Earring +1', Level = 50, Rank = 100, Priority = 60 },
            { Name = 'Pigeon Earring', Level = 50, Rank = 99, Priority = 60 },
        },
        Body = {
            { Name = 'Ogre Jerkin +1', Level = 50, Rank = 100, Priority = 60 },
            { Name = 'Ogre Jerkin', Level = 50, Rank = 99, Priority = 60 },
        },
        Hands = {
            { Name = 'Seiryu\'s Kote', Level = 50, Rank = 99, Priority = 60 },
        },
        Ring1 = {
            { Name = 'Bomb Queen Ring', Level = 50, Rank = 99, Priority = 60 },
        },
        Ring2 = {
            { Name = 'Bloodbead Ring', Level = 50, Rank = 99, Priority = 40 },
        },
        Back = {
            { Name = 'Gigant Mantle', Level = 50, Rank = 99, Priority = 60 },
        },
        Waist = {
            { Name = 'Powerful Rope', Level = 50, Rank = 99, Priority = 60 },
        },
        Legs = {
            { Name = 'Dusk Trousers +1', Level = 50, Rank = 100, Priority = 60 },
            { Name = 'Dusk Trousers', Level = 50, Rank = 99, Priority = 60 },
        },
        Feet = {
            { Name = 'Dusk Ledelsens +1', Level = 50, Rank = 100, Priority = 60 },
            { Name = 'Dusk Ledelsens', Level = 50, Rank = 99, Priority = 60 },
        },
    },

    WeaponBash = {
        Main = { -- Terra's Staff is the HQ of Earth Staff
            { Name = 'Terra\'s Staff', Level = 51, Rank = 100 },
            { Name = 'Earth Staff', Level = 51, Rank = 99 },
        },
    },
}

profile.SetMacroBook = function()
    AshitaCore:GetChatManager():QueueCommand(1, '/macro book 17')
    AshitaCore:GetChatManager():QueueCommand(1, '/macro set 1')
end

--[[
--------------------------------
Everything below can be ignored.
--------------------------------
]]

gcmelee = gFunc.LoadFile('common\\gcmelee.lua')

sets.gaudy_harness = gaudy_harness

-- Pull every list-style (tiered) slot out of the plain sets. The plain set is left
-- empty and is refilled from your bags by RefreshTierSets. Idle_Priority and
-- WS_Priority are handled by their own builders, so they are skipped here.
local tierDefs = {}
for name, set in pairs(sets) do
    if (name ~= 'Idle_Priority' and name ~= 'WS_Priority' and type(set) == 'table') then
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

-- Builds the normal idle set from sets.Idle_Priority for the given level.
-- For each slot, the first entry (top to bottom) whose Level is <= level AND
-- that you own (inventory or wardrobes) wins. Level is only an eligibility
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

-- Item name -> resource lookups are cached because the tiered sets contain several
-- hundred names and GetItemByName is a slow search.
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

-- Without /NIN you can't dual wield, so skip 1h weapons in Sub and fall through to a shield
local function CanUseInSub(name)
    local resource = GetResource(name)
    if (resource == nil or resource.Slots ~= 3) then return true end -- not a 1h weapon
    return gData.GetPlayer().SubJob == 'NIN'
end

-- skipWeaponsAtLevel: true only for Idle_Priority (see weapon_override_below_level).
local function BuildLevelSet(priority, level, skipWeaponsAtLevel)
    local out, used = {}, {}
    for _, slot in ipairs(SlotOrder) do
        local entries = priority[slot]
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
                if (e.Level <= level) then
                    local placeholder = PlaceholderNames[string.lower(e.Name)]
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

local function BuildLevelIdle(level)
    return BuildLevelSet(sets.Idle_Priority, level, true)
end

-- Scanning bags every cycle is wasteful, so rebuild on level change or every 5 seconds
local cachedIdle, cachedLevel, cachedAt = nil, 0, 0
local function GetLevelIdle(level)
    local now = os.clock()
    if (cachedIdle == nil or level ~= cachedLevel or (now - cachedAt) >= 5) then
        cachedIdle = BuildLevelIdle(level)
        cachedLevel = level
        cachedAt = now
    end
    return cachedIdle
end

-- Rebuilds every tiered set (DT, MDT, TP_*, Charm, Reward, Ready_*, loadouts, ...) from
-- the best tier you own. Runs at most every 5 seconds or when your level changes.
-- The result is written into both the local sets table and profile.Sets so that
-- lookups by set name and direct sets.X references both see it.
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
local function GetLevelWeaponSet(level)
    local w = {}
    if (level < weapon_override_below_level) then
        local idle = GetLevelIdle(level)
        if (idle.Main) then w.Main = idle.Main end
        if (idle.Sub)  then w.Sub  = idle.Sub end
    end
    return w
end

local pets = T{'sheep','lizard','crab','tiger','rabbit','mandy','flytrap'}

local PetTable1 = {
    [1] = 'Sheep',
    [2] = 'Lizard',
    [3] = 'Crab',
    [4] = 'Tiger',
    [5] = 'Rabbit',
    [6] = 'Mandy',
    [7] = 'Flytrap'
}
local PetTable2 = {
    ['sheep'] = 1,
    ['lizard'] = 2,
    ['crab'] = 3,
    ['tiger'] = 4,
    ['rabbit'] = 5,
    ['mandy'] = 6,
    ['flytrap'] = 7
}

local PetMagicAttack = T{'Gloom Spray','Fireball','Acid Spray','Molting Plumage','Cursed Sphere','Nectarous Deluge','Charged Whisker','Nepenthic Plunge'}
local PetMagicAccuracy = T{'Toxic Spit','Acid Spray','Leaf Dagger','Venom Spray','Venom','Dark Spore','Sandblast','Dust Cloud','Stink Bomb','Slug Family','Intimidate','Gloeosuccus','Spider Web','Filamented Hold','Choke Breath','Blaster','Snow Cloud','Roar','Palsy Pollen','Spore','Brain Crush','Choke Breath','Silence Gas','Chaotic Eye','Sheep Song','Soporific','Predatory Glare','Sudden Lunge','Numbing Noise','Jettatura','Bubble Shower','Spoil','Scream','Noisome Powder','Acid Mist','Rhinowrecker','Swooping Frenzy','Venom Shower','Corrosive Ooze','Spiral Spin','Infrasonics','Hi-Freq Field','Purulent Ooze','Foul Waters','Sandpit','Infected Leech','Pestilent Plume'}

local petActionDelay = 0

profile.HandleAbility = function()
    RefreshTierSets()
    gcmelee.DoAbility()

    local player = gData.GetPlayer()
    local action = gData.GetAction()

    if (action.Name == 'Charm') then
        gFunc.EquipSet(sets.Charm)
    elseif (action.Name == 'Reward') then
        gFunc.EquipSet(sets.Reward)

        local hasStatus1 = gData.GetBuffCount('Paralyze') > 0 or gData.GetBuffCount('Poison') > 0 or gData.GetBuffCount('Blind') > 0
        if (hasStatus1) then
            gFunc.EquipSet(sets.Reward_Status_1)
        end
        local hasStatus2 = gData.GetBuffCount('Weight') > 0 or gData.GetBuffCount('Slow') > 0 or gData.GetBuffCount('Silence') > 0
        if (hasStatus2) then
            gFunc.EquipSet(sets.Reward_Status_2)
        end

        if (player.MainJobSync >= 72) then
            gFunc.Equip('Ammo', 'Pet Food Zeta')
        elseif (player.MainJobSync >= 60) then
            gFunc.Equip('Ammo', 'Pet Fd. Epsilon')
        elseif (player.MainJobSync >= 48) then
            gFunc.Equip('Ammo', 'Pet Food Delta')
        elseif (player.MainJobSync >= 36) then
            gFunc.Equip('Ammo', 'Pet Fd. Gamma')
        elseif (player.MainJobSync >= 24) then
            gFunc.Equip('Ammo', 'Pet Food Beta')
        else
            gFunc.Equip('Ammo', 'Pet Food Alpha')
        end
    elseif (action.Name == 'Call Beast') then
        gFunc.EquipSet(sets.Call_Beast)
        local pet = gcdisplay.GetCycle('Pet')
        if (pet == 'Sheep') then
            if (player.MainJobSync >= 43) then
                gFunc.Equip('Ammo', 'S. Herbal Broth')
            elseif (player.MainJobSync >= 23) then
                gFunc.Equip('Ammo', 'Herbal Broth')
            else
                print(chat.header('Ashitacast'):append(chat.message('Level too low...')))
            end
        elseif (pet == 'Lizard') then
            if (player.MainJobSync >= 53) then
                gFunc.Equip('Ammo', 'C. Carrion Broth')
            elseif (player.MainJobSync >= 33) then
                gFunc.Equip('Ammo', 'Carrion Broth')
            else
                print(chat.header('Ashitacast'):append(chat.message('Level too low...')))
            end
        elseif (pet == 'Crab') then
            if (player.MainJobSync >= 23) then
                gFunc.Equip('Ammo', 'Fish Oil Broth')
            else
                print(chat.header('Ashitacast'):append(chat.message('Level too low...')))
            end
        elseif (pet == 'Tiger') then
            if (player.MainJobSync >= 51) then
                gFunc.Equip('Ammo', 'W. Meat Broth')
            elseif (player.MainJobSync >= 28) then
                gFunc.Equip('Ammo', 'Meat Broth')
            else
                print(chat.header('Ashitacast'):append(chat.message('Level too low...')))
            end
        elseif (pet == 'Rabbit') then
            if (player.MainJobSync >= 43) then
                gFunc.Equip('Ammo', 'F. Carrot Broth')
            else
                print(chat.header('Ashitacast'):append(chat.message('Level too low...')))
            end
        elseif (pet == 'Mandy') then
            if (player.MainJobSync >= 23) then
                gFunc.Equip('Ammo', 'Alchemist Water')
            else
                print(chat.header('Ashitacast'):append(chat.message('Level too low...')))
            end
        elseif (pet == 'Flytrap') then
            if (player.MainJobSync >= 53) then
                gFunc.Equip('Ammo', 'N. Grass. Broth')
            elseif (player.MainJobSync >= 28) then
                gFunc.Equip('Ammo', 'Grasshopper Broth')
            else
                print(chat.header('Ashitacast'):append(chat.message('Level too low...')))
            end
        end
    elseif (action.Type == 'Ready') then
        petActionDelay = os.clock()
    end

    gcmelee.DoWeaponBash()
end

profile.HandleItem = function()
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
end

profile.OnLoad = function()
    RefreshTierSets(true)
    gcinclude.SetAlias(pets)
    gcinclude.SetAlias(T{'nextpet'})
    gcdisplay.CreateCycle('Pet', PetTable1)
    gcmelee.Load(310)
    profile.SetMacroBook()
end

profile.OnUnload = function()
    gcmelee.Unload()
    gcinclude.ClearAlias(pets)
    gcinclude.ClearAlias(T{'nextpet'})
end

profile.HandleCommand = function(args)
    if (pets:contains(args[1])) then
        gcdisplay.SetCycleIndex('Pet', PetTable2[args[1]])
        gcinclude.Message('Pet', gcdisplay.GetCycle('Pet'))
    elseif (args[1] == 'nextpet') then
        gcdisplay.AdvanceCycle('Pet')
        gcinclude.Message('Pet', gcdisplay.GetCycle('Pet'))
    else
        gcmelee.DoCommands(args)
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
    local levelIdle = GetLevelIdle(myLevel)
    gFunc.EquipSet(levelIdle)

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

    local isMPSJ = MPJobs:contains(player.SubJob)
    if (player.MP < 50 and isMPSJ) then
        gFunc.EquipSet('gaudy_harness')
    end

    -- DoDefaultOverride equips Weapon_Loadout_N on top of the idle set
    gcmelee.DoDefaultOverride()

    -- Equip Resting immediately (in addition to the delayed equip inside
    -- gcinclude.DoDefaultOverride) so it doesn't wait ~16 seconds to land.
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

    local petAction = gData.GetPetAction()
    if (petAction ~= nil and os.clock() - petActionDelay > petActionEquipmentDelay) then
        gFunc.EquipSet(sets.Ready_Physical)
        if (PetMagicAttack:contains(petAction.Name) or PetMagicAccuracy:contains(petAction.Name)) then
            gFunc.EquipSet(sets.Ready_Magic)
        end
    end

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