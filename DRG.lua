-- levelsync-tiers v1 (2026-12-15)
local profile = {}

local fastCastValue = 0.07 -- 0% from gear listed in Precast set
local snapShotValue = 0.00 -- 0% from gear listed in Preshot set

-- The period of time LAC will wait before equipping relevant equipment. 
-- It takes approx. 3.25 to 3.50 seconds for a Breath to be executed.
-- 2.50 seconds is provided as a default conservative value which is typically sufficient worldwide but this value can be decreased if your internet is completely and consistently shit.
-- Do not increase this value beyond ~2.90 to allow for packet delay and the 0.25 sec loop delay on HandleDefault execution.
local petActionEquipmentDelay = 2.50

-- The following is provided as a convenient saved setting over using the /sethp command. HP will fluctuate with SJ and usage of the command for this is required.
local max_hp_in_idle_with_regen_gear_equipped = 0 -- Set this to 0 if you do not wish to ever use regen gear.

-- Define these if you wish to automatically equip PDT sets when /WHM or /RDM
local heal_hp_threshold_whm = 0
local heal_hp_threshold_rdm = 0

-- Below this main job level, the level-based Main from Idle_Priority always wins
-- over the Weapon_Loadout sets. Set this to the level where you can actually
-- equip your loadout weapon (Orichalcum Lance = 75).
-- At or above this level, Idle_Priority never touches Main/Sub and the loadouts work normally.
local weapon_override_below_level = 75

--[[
TIERED SETS (read this once)
----------------------------
Every gear slot in every set below is a LIST of entries instead of a single item:

    Head = {
        { Name = 'Hecatomb Cap +1', Level = 1, Rank = 100, Priority = 60 },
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
  * Idle_Priority / WS_Priority work the same way but are built by BuildLevelSet.
  * 'displaced' entries are placeholders that remove the piece in that slot.
]]

-- Comment out the equipment within these sets if you do not have them or do not wish to use them
local ethereal_earring = {
    Ear2 = {
        { Name = 'Ethereal Earring', Level = 1, Rank = 100 },
    },
}
local warlocks_mantle = { -- Don't add 2% to fastCastValue for this as it is SJ dependant
    Back = {
        { Name = 'Warlock\'s Mantle', Level = 1, Rank = 100 },
    },
}

local sets = {
    -- Intentionally empty: normal idle gear is built from Idle_Priority
    -- by BuildLevelSet (see HandleDefault) based on your current level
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
    -- fallbacks (racial starter gear, Bronze Spear) sit at the bottom of the lists.
    -- Main is only used below weapon_override_below_level; Range is intentionally omitted.
    -- Every entry is ranked (100 = tried first); the +1 (HQ) version of an item sits directly
    -- above its NQ version.
    Idle_Priority = {
        Main = {
            { Name = 'Cermet Lance +1', Level = 66, Rank = 100 },
            { Name = 'Cermet Lance', Level = 66, Rank = 99 },
            { Name = 'Darksteel Lance +1', Level = 58, Rank = 98 },
            { Name = 'Darksteel Lance', Level = 58, Rank = 97 },
            { Name = 'Holy Lance +1', Level = 53, Rank = 96 },
            { Name = 'Holy Lance', Level = 53, Rank = 95 },
            { Name = 'Mythril Lance +1', Level = 48, Rank = 94 },
            { Name = 'Mythril Lance', Level = 48, Rank = 93 },
            { Name = 'Obelisk Lance +1', Level = 38, Rank = 92 },
            { Name = 'Obelisk Lance', Level = 38, Rank = 91 },
            { Name = 'Halberd +1', Level = 36, Rank = 90 },
            { Name = 'Halberd', Level = 36, Rank = 89 },
            { Name = 'Lance +1', Level = 34, Rank = 88 },
            { Name = 'Lance', Level = 34, Rank = 87 },
            { Name = 'Ryl.Sqr. Halberd', Level = 30, Rank = 86 },
            { Name = 'Military Spear', Level = 28, Rank = 85 },
            { Name = 'Spear +1', Level = 24, Rank = 84 },
            { Name = 'Spear', Level = 1, Rank = 83 },
            { Name = 'Brass Spear +1', Level = 1, Rank = 82 },
            { Name = 'Brass Spear', Level = 1, Rank = 81 },
            { Name = 'Bronze Spear +1', Level = 1, Rank = 80 },
            { Name = 'Bronze Spear', Level = 1, Rank = 79 },
            { Name = 'Harpoon', Level = 1, Rank = 78 },
        },
        Sub = {
            { Name = 'displaced', Level = 1, Rank = 100 },
        },
        Head = {
            { Name = 'Emperor Hairpin', Level = 24, Rank = 100 },
            { Name = 'Beetle Mask +1', Level = 21, Rank = 99 },
            { Name = 'Beetle Mask', Level = 21, Rank = 98 },
            { Name = 'Bone Mask +1', Level = 16, Rank = 97 },
            { Name = 'Bone Mask', Level = 16, Rank = 96 },
            { Name = 'Ryl.Ftm. Bandana', Level = 10, Rank = 95 },
			{ Name = 'Dream Hat +1', Level = 1, Rank = 94 },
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
            { Name = 'Mrc.Cpt. Doublet', Level = 30, Rank = 97 },
            { Name = 'Beetle Harness +1', Level = 21, Rank = 96 },
            { Name = 'Beetle Harness', Level = 21, Rank = 95 },
            { Name = 'Bone Harness +1', Level = 16, Rank = 94 },
            { Name = 'Bone Harness', Level = 16, Rank = 93 },
            { Name = 'Doublet +1', Level = 11, Rank = 92 },
            { Name = 'Doublet', Level = 11, Rank = 91 },
            { Name = 'Lgn. Harness', Level = 10, Rank = 90 },
			{ Name = 'Dream Robe +1', Level = 1, Rank = 89 },
            { Name = 'Fsh. Tunica', Level = 1 },
            { Name = 'Hume Tunic', Level = 1, Rank = 88 },
            { Name = 'Hume Vest', Level = 1, Rank = 87 },
            { Name = 'Elvaan Jerkin', Level = 1, Rank = 86 },
            { Name = 'Elvaan Bodice', Level = 1, Rank = 85 },
            { Name = 'Tarutaru Kaftan', Level = 1, Rank = 84 },
            { Name = 'Mithran Separates', Level = 1, Rank = 83 },
            { Name = 'Galkan Surcoat', Level = 1, Rank = 82 },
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
            { Name = 'Sniper\'s Ring +1', Level = 40, Rank = 100 },
            { Name = 'Sniper\'s Ring', Level = 40, Rank = 99 },
            { Name = 'Venerer Ring', Level = 34, Rank = 97 },
            { Name = 'Balance Ring +1', Level = 14, Rank = 96 },
            { Name = 'Balance Ring', Level = 14, Rank = 95 },
            { Name = 'Bastokan Ring', Level = 1, Rank = 94 },
            { Name = 'San d\'Orian Ring', Level = 1, Rank = 93 },
            { Name = 'Windurstian Ring', Level = 1, Rank = 92 },
        },
        Ring2 = {
            { Name = 'Toreador\'s Ring', Level = 57, Rank = 99 },
            { Name = 'Woodsman Ring', Level = 40, Rank = 97 },
            { Name = 'Balance Ring +1', Level = 14, Rank = 96 },
            { Name = 'Balance Ring', Level = 14, Rank = 95 },
            { Name = 'Safeguard Ring', Level = 10, Rank = 93 },
            { Name = 'Bastokan Ring', Level = 1, Rank = 92 },
            { Name = 'San d\'Orian Ring', Level = 1, Rank = 91 },
            { Name = 'Windurstian Ring', Level = 1, Rank = 90 },
        },
        Back = {
            { Name = 'Nomad\'s Mantle', Level = 24, Rank = 100 },
            { Name = 'Traveler\'s Mantle', Level = 12, Rank = 99 },
            { Name = 'Rabbit Mantle +1', Level = 4, Rank = 98 },
            { Name = 'Rabbit Mantle', Level = 4, Rank = 97 },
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
            { Name = 'Pch. Collar', Level = 1, Rank = 99, Priority = 70 },
        },
        Ear1 = {
            { Name = 'Sanative Earring', Level = 1, Rank = 99 },
        },
        Ear2 = {
            { Name = 'Relaxing Earring', Level = 1, Rank = 99 },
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
            { Name = 'Wyrm Greaves +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Wym. Greaves +1', Level = 1, Rank = 99, Priority = 60 },
            { Name = 'Wyrm Greaves', Level = 1, Rank = 98, Priority = 60 },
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
            { Name = 'Homam Manopolas', Level = 1, Rank = 100, Priority = 70 },
        },
        Feet = {
            { Name = 'Homam Gambieras', Level = 1, Rank = 100, Priority = 70 },
        },
    },
    DT = {
        Head = {
            { Name = 'Darksteel Cap +1', Level = 1, Rank = 100 },
            { Name = 'Darksteel Cap', Level = 1, Rank = 99 },
        },
        Body = {
            { Name = 'Dst. Harness +1', Level = 1, Rank = 100 },
            { Name = 'Dst. Harness', Level = 1, Rank = 99 },
        },
        Hands = {
            { Name = 'Dst. Mittens +1', Level = 1, Rank = 100 },
            { Name = 'Dst. Mittens', Level = 1, Rank = 99 },
        },
        Ring2 = {
            { Name = 'Jelly Ring', Level = 1, Rank = 100 },
        },
        Back = {
            { Name = 'Shadow Mantle', Level = 1, Rank = 100 },
        },
        Legs = {
            { Name = 'Gavial Cuisses +1', Level = 1, Rank = 100 },
            { Name = 'Gavial Cuisses', Level = 1, Rank = 99 },
        },
        Feet = {
            { Name = 'Gavial Greaves +1', Level = 1, Rank = 100 },
            { Name = 'Gavial Greaves', Level = 1, Rank = 99 },
        },
    },
    MDT = {
        Head = {
            { Name = 'Gavial Mask +1', Level = 1, Rank = 100 },
            { Name = 'Gavial Mask', Level = 1, Rank = 99 },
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
            { Name = 'Cor. Scale Mail +1', Level = 1, Rank = 100 },
            { Name = 'Cor. Scale Mail', Level = 1, Rank = 99 },
        },
        Hands = {
            { Name = 'Gavial Fng.Gnt. +1', Level = 1, Rank = 100 },
            { Name = 'Gavial Fng.Gnt.', Level = 1, Rank = 99 },
        },
        Ring1 = {
            { Name = 'Shadow Ring', Level = 1, Rank = 100 },
        },
        Ring2 = {
            { Name = 'Merman\'s Ring', Level = 1, Rank = 100 },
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
            { Name = 'Loquac. Earring', Level = 1, Rank = 100, Priority = 50 },
        },
        Legs = {
            { Name = 'Homam Cosciales', Level = 1, Rank = 100, Priority = 70 },
        },
    },
    SIRD = { -- Override sets (Resistance / Evasion) take precedence if in use.
        Neck = { -- 5
            { Name = 'Willpower Torque', Level = 1, Rank = 100 },
        },
        Back = {
            { Name = 'Shadow Mantle', Level = 1, Rank = 100 },
        },
        Feet = { -- 5
            { Name = 'Mountain Gaiters', Level = 1, Rank = 100 },
        },
    },
    Haste = {
        Head = {
            { Name = 'Ace\'s Helm', Level = 1, Rank = 100 },
        },
        Ear1 = {
            { Name = 'Loquac. Earring', Level = 1, Rank = 100, Priority = 50 },
        },
        Hands = {
            { Name = 'Dusk Gloves +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Dusk Gloves', Level = 1, Rank = 99, Priority = 60 },
        },
        Ring1 = {
            { Name = 'Blitz Ring', Level = 1, Rank = 100 },
        },
        Back = {
            { Name = 'Shadow Mantle', Level = 1, Rank = 100 },
        },
        Waist = {
            { Name = 'Sonic Belt', Level = 1, Rank = 100 },
        },
        Legs = {
            { Name = 'Homam Cosciales', Level = 1, Rank = 100, Priority = 70 },
        },
        Feet = {
            { Name = 'Homam Gambieras', Level = 1, Rank = 100, Priority = 70 },
        },
    },
    TP_LowAcc = {
        Head = {
            { Name = 'Ace\'s Helm', Level = 1, Rank = 100 },
        },
        Neck = {
            { Name = 'Love Torque', Level = 1, Rank = 100 },
        },
        Ear1 = {
            { Name = 'Brutal Earring', Level = 1, Rank = 100 },
        },
        Ear2 = {
            { Name = 'Assault Earring', Level = 1, Rank = 100 },
        },
        Body = {
            { Name = 'Wyrm Mail +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Wym. Mail +1', Level = 1, Rank = 99, Priority = 60 },
            { Name = 'Wyrm Mail', Level = 1, Rank = 98, Priority = 60 },
        },
        Hands = {
            { Name = 'Dusk Gloves +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Dusk Gloves', Level = 1, Rank = 99, Priority = 60 },
        },
        Ring1 = {
            { Name = 'Rajas Ring', Level = 1, Rank = 100 },
        },
        Ring2 = {
            { Name = 'Blitz Ring', Level = 1, Rank = 100 },
        },
        Back = {
            { Name = 'Forager\'s Mantle', Level = 1, Rank = 100 },
        },
        Waist = {
            { Name = 'Sonic Belt', Level = 1, Rank = 100 },
        },
        Legs = {
            { Name = 'Homam Cosciales', Level = 1, Rank = 100, Priority = 70 },
        },
        Feet = {
            { Name = 'Dusk Ledelsens +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Dusk Ledelsens', Level = 1, Rank = 99, Priority = 60 },
        },
    },
    TP_Aftermath = {},
    TP_Mjollnir_Haste = {
        Body = {
            { Name = 'Assault Jerkin', Level = 1, Rank = 100, Priority = -20 },
        },
        Ring2 = {
            { Name = 'Triumph Ring', Level = 1, Rank = 100 },
        },
    },
    TP_2H_Haste = {
        Head = {
            { Name = 'Maat\'s Cap', Level = 1, Rank = 100 },
        },
        Body = {
            { Name = 'Assault Jerkin', Level = 1, Rank = 100, Priority = -20 },
        },
        Ring2 = {
            { Name = 'Triumph Ring', Level = 1, Rank = 100 },
        },
        Legs = {
            { Name = 'Dusk Trousers +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Dusk Trousers', Level = 1, Rank = 99, Priority = 60 },
        },
    },
    TP_2H_Mjollnir_Haste = {
        Head = {
            { Name = 'Maat\'s Cap', Level = 1, Rank = 100 },
        },
        Body = {
            { Name = 'Assault Jerkin', Level = 1, Rank = 100, Priority = -20 },
        },
        Hands = {
            { Name = 'Tarasque Mitts +1', Level = 1, Rank = 100 },
        },
        Ring2 = {
            { Name = 'Triumph Ring', Level = 1, Rank = 100 },
        },
        Legs = {
            { Name = 'Dusk Trousers +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Dusk Trousers', Level = 1, Rank = 99, Priority = 60 },
        },
    },
    TP_HighAcc = {
        Body = {
            { Name = 'Homam Corazza', Level = 1, Rank = 100, Priority = 70 },
        },
        Ring2 = {
            { Name = 'Toreador\'s Ring', Level = 1, Rank = 99, Priority = 60 },
        },
        Feet = {
            { Name = 'Homam Gambieras', Level = 1, Rank = 100, Priority = 70 },
        },
    },
    TP_THF = {
        Ear2 = {
            { Name = 'Pilferer\'s Earring', Level = 1, Rank = 100 },
        },
    },
    Weapon_Loadout_1 = {
        Main = {
            { Name = 'Triton\'s Lance', Level = 75, Rank = 100 },
            { Name = 'Orichalcum Lance', Level = 75, Rank = 99 },
        },
        Ammo = {
            { Name = 'Tiphia Sting', Level = 1, Rank = 99, Priority = -20 },
        },
    },
    Weapon_Loadout_2 = {},
    Weapon_Loadout_3 = {},
    WS = {},
    WS_Priority = {
        Head = {
            { Name = 'Hecatomb Cap +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Hecatomb Cap', Level = 1, Rank = 99, Priority = 60 },
            { Name = 'Mrc.Cpt. Headgear', Level = 30, Rank = 98 },
        },
        Neck = {
            { Name = 'Love Torque', Level = 1, Rank = 100 },
            { Name = 'Spike Necklace', Level = 21, Rank = 98 },
        },
        Ear1 = {
            { Name = 'Brutal Earring', Level = 1, Rank = 100 },
        },
        Ear2 = {
            { Name = 'Assault Earring', Level = 1, Rank = 100 },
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
            { Name = 'Rajas Ring', Level = 1, Rank = 100 },
            { Name = 'Victory Ring +1', Level = 54, Rank = 99 },
            { Name = 'Victory Ring', Level = 54, Rank = 98 },
            { Name = 'Puissance Ring +1', Level = 36, Rank = 97 },
            { Name = 'Puissance Ring', Level = 36, Rank = 96 },
            { Name = 'Courage Ring +1', Level = 14, Rank = 95 },
            { Name = 'Courage Ring', Level = 14, Rank = 94 },
        },
        Ring2 = {
            { Name = 'Triumph Ring', Level = 1, Rank = 100 },
            { Name = 'Victory Ring +1', Level = 54, Rank = 99 },
            { Name = 'Victory Ring', Level = 54, Rank = 98 },
            { Name = 'Puissance Ring +1', Level = 36, Rank = 97 },
            { Name = 'Puissance Ring', Level = 36, Rank = 96 },
            { Name = 'Courage Ring +1', Level = 14, Rank = 95 },
            { Name = 'Courage Ring', Level = 14, Rank = 94 },
        },
        Back = {
            { Name = 'Forager\'s Mantle', Level = 1, Rank = 100 },
        },
        Waist = {
            { Name = 'Warwolf Belt', Level = 1, Rank = 100 },
            { Name = 'Swordbelt +1', Level = 43, Rank = 99 },
            { Name = 'Swordbelt', Level = 43, Rank = 98 },
            { Name = 'Brave Belt', Level = 18, Rank = 97 },
        },
        Legs = {
            { Name = 'Hecatomb Subligar +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Hct. Subligar +1', Level = 1, Rank = 99, Priority = 60 },
            { Name = 'Hecatomb Subligar', Level = 1, Rank = 98, Priority = 60 },
            { Name = 'Ryl.Kgt. Breeches', Level = 55, Rank = 97 },
            { Name = 'Republic Subligar', Level = 25, Rank = 96 },
        },
        Feet = {
            { Name = 'Hecatomb Leggings +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Hct. Leggings +1', Level = 1, Rank = 99, Priority = 60 },
            { Name = 'Hecatomb Leggings', Level = 1, Rank = 98, Priority = 60 },
        },
    },
    WS_HighAcc = {
        Ring2 = {
            { Name = 'Toreador\'s Ring', Level = 1, Rank = 99, Priority = 60 },
        },
    },
    WS_THF = {
        Ear2 = {
            { Name = 'Pilferer\'s Earring', Level = 1, Rank = 100 },
        },
    },
    WS_PentaThrust = {},
    WS_WheelingThrust = {
        Hands = {
            { Name = 'Alkyoneus\'s Brc.', Level = 1, Rank = 98, Priority = 60 },
        },
    },
    WS_ImpulseDrive = {
        Hands = {
            { Name = 'Alkyoneus\'s Brc.', Level = 1, Rank = 98, Priority = 60 },
        },
    },
    WS_Skewer = {
        Hands = {
            { Name = 'Alkyoneus\'s Brc.', Level = 1, Rank = 98, Priority = 60 },
        },
    },
    WS_Geirskogul = {},
    MaxHP = {
        Head = {
            { Name = 'Drachen Armet +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Drn. Armet +1', Level = 1, Rank = 99, Priority = 60 },
            { Name = 'Drachen Armet', Level = 1, Rank = 98, Priority = 60 },
        },
        Neck = {
            { Name = 'Ajase Beads', Level = 1, Rank = 100, Priority = 60 },
        },
        Ear1 = {
            { Name = 'Cassie Earring', Level = 1, Rank = 100, Priority = 20 },
        },
        Ear2 = {
            { Name = 'Pigeon Earring +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Pigeon Earring', Level = 1, Rank = 99, Priority = 60 },
        },
        Body = {
            { Name = 'Blood Scale Mail', Level = 1, Rank = 100, Priority = 70 },
        },
        Hands = {
            { Name = 'Alkyoneus\'s Brc.', Level = 1, Rank = 98, Priority = 60 },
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
            { Name = 'Dusk Trousers +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Dusk Trousers', Level = 1, Rank = 99, Priority = 60 },
        },
        Feet = {
            { Name = 'Homam Gambieras', Level = 1, Rank = 100, Priority = 70 },
        },
    },
    HealingBreath_SteadyWing_SpiritLink = {
        Head = {
            { Name = 'Wyrm Armet +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Wyrm Armet', Level = 1, Rank = 99, Priority = 60 },
        },
        Body = {
            { Name = 'Wyrm Mail +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Wym. Mail +1', Level = 1, Rank = 99, Priority = 60 },
            { Name = 'Wyrm Mail', Level = 1, Rank = 98, Priority = 60 },
        },
        Hands = {
            { Name = 'Ostreger Mitts', Level = 1, Rank = 100 },
        },
        Legs = {
            { Name = 'Drachen Brais +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Drn. Brais +1', Level = 1, Rank = 99, Priority = 60 },
            { Name = 'Drachen Brais', Level = 1, Rank = 98, Priority = 60 },
        },
        Feet = {
            { Name = 'Homam Gambieras', Level = 1, Rank = 100, Priority = 70 },
        },
    },
    Stoneskin = {
        Head = {
            { Name = 'Drachen Armet +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Drn. Armet +1', Level = 1, Rank = 99, Priority = 60 },
            { Name = 'Drachen Armet', Level = 1, Rank = 98, Priority = 60 },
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
            { Name = 'Blood Scale Mail', Level = 1, Rank = 100, Priority = 70 },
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
            { Name = 'Magic Cuisses', Level = 1, Rank = 100 },
        },
        Feet = {
            { Name = 'Mannequin Pumps', Level = 1, Rank = 100, Priority = 50 },
        },
    },
    Jump = {
        Head = {
            { Name = 'Maat\'s Cap', Level = 1, Rank = 100 },
        },
        Neck = {
            { Name = 'Love Torque', Level = 1, Rank = 100 },
        },
        Ear1 = {
            { Name = 'Brutal Earring', Level = 1, Rank = 100 },
        },
        Ear2 = {
            { Name = 'Assault Earring', Level = 1, Rank = 100 },
        },
        Body = {
            { Name = 'Conte Corazza', Level = 1, Rank = 100 },
        },
        Hands = {
            { Name = 'Alkyoneus\'s Brc.', Level = 1, Rank = 98, Priority = 60 },
        },
        Ring1 = {
            { Name = 'Rajas Ring', Level = 1, Rank = 100 },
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
            { Name = 'Conte Cosciales', Level = 1, Rank = 100 },
        },
        Feet = {
            { Name = 'Drachen Greaves +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Drn. Greaves +1', Level = 1, Rank = 99, Priority = 60 },
            { Name = 'Drachen Greaves', Level = 1, Rank = 98, Priority = 60 },
        },
    },
    Jump_Accuracy = {
        Hands = {
            { Name = 'Hecatomb Mittens +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Hct. Mittens +1', Level = 1, Rank = 99, Priority = 60 },
            { Name = 'Hecatomb Mittens', Level = 1, Rank = 98, Priority = 60 },
        },
        Ring2 = {
            { Name = 'Toreador\'s Ring', Level = 1, Rank = 99, Priority = 60 },
        },
    },
    HighJump = {
        Head = {
            { Name = 'Hecatomb Cap +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Hecatomb Cap', Level = 1, Rank = 99, Priority = 60 },
        },
        Neck = {
            { Name = 'Love Torque', Level = 1, Rank = 100 },
        },
        Ear1 = {
            { Name = 'Brutal Earring', Level = 1, Rank = 100 },
        },
        Ear2 = {
            { Name = 'Assault Earring', Level = 1, Rank = 100 },
        },
        Body = {
            { Name = 'Conte Corazza', Level = 1, Rank = 100 },
        },
        Hands = {
            { Name = 'Alkyoneus\'s Brc.', Level = 1, Rank = 98, Priority = 60 },
        },
        Ring1 = {
            { Name = 'Rajas Ring', Level = 1, Rank = 100 },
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
            { Name = 'Wyrm Brais +1', Level = 1, Rank = 100 },
            { Name = 'Wym. Brais +1', Level = 1, Rank = 99 },
            { Name = 'Wyrm Brais', Level = 1, Rank = 98 },
        },
        Feet = {
            { Name = 'Hecatomb Leggings +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Hct. Leggings +1', Level = 1, Rank = 99, Priority = 60 },
            { Name = 'Hecatomb Leggings', Level = 1, Rank = 98, Priority = 60 },
        },
    },
    HighJump_Accuracy = {
        Hands = {
            { Name = 'Hecatomb Mittens +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Hct. Mittens +1', Level = 1, Rank = 99, Priority = 60 },
            { Name = 'Hecatomb Mittens', Level = 1, Rank = 98, Priority = 60 },
        },
        Ring2 = {
            { Name = 'Toreador\'s Ring', Level = 1, Rank = 99, Priority = 60 },
        },
    },
    AncientCircle = {
        Legs = {
            { Name = 'Drachen Brais +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Drn. Brais +1', Level = 1, Rank = 99, Priority = 60 },
            { Name = 'Drachen Brais', Level = 1, Rank = 98, Priority = 60 },
        },
    },
    CallWyvern = {
        Body = {
            { Name = 'Wyrm Mail +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Wym. Mail +1', Level = 1, Rank = 99, Priority = 60 },
            { Name = 'Wyrm Mail', Level = 1, Rank = 98, Priority = 60 },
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
            { Name = 'Wyvern Helm +1', Level = 1, Rank = 100, Priority = 60 },
        },
        Neck = {
            { Name = 'Ajase Beads', Level = 1, Rank = 100, Priority = 60 },
        },
        Ear1 = {
            { Name = 'Cassie Earring', Level = 1, Rank = 100, Priority = 20 },
        },
        Ear2 = {
            { Name = 'Pigeon Earring +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Pigeon Earring', Level = 1, Rank = 99, Priority = 60 },
        },
        Body = {
            { Name = 'Blood Scale Mail', Level = 1, Rank = 100, Priority = 70 },
        },
        Hands = {
            { Name = 'Alkyoneus\'s Brc.', Level = 1, Rank = 98, Priority = 60 },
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
            { Name = 'Dusk Trousers +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Dusk Trousers', Level = 1, Rank = 99, Priority = 60 },
        },
        Feet = {
            { Name = 'Homam Gambieras', Level = 1, Rank = 100, Priority = 70 },
        },
    },
    WeaponBash = {
        Main = {
            { Name = 'Triton\'s Lance', Level = 75, Rank = 100 },
            { Name = 'Orichalcum Lance', Level = 75, Rank = 99 },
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

sets.ethereal_earring = ethereal_earring
sets.warlocks_mantle = warlocks_mantle

-- Pull every list-style (tiered) slot out of the plain sets. The plain set is left empty and is
-- refilled from your bags by RefreshTierSets. Idle_Priority / WS_Priority are handled by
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

-- Without /NIN you can't dual wield, so skip 1h weapons in Sub (Sub is normally 'displaced' for DRG)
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

local petActionDelay = 0

profile.HandleAbility = function()
    RefreshTierSets()
    gcmelee.DoAbility()

    local action = gData.GetAction()
    if (action.Name == 'Steady Wing') then
        gFunc.EquipSet(sets.HealingBreath_SteadyWing_SpiritLink)
    elseif (action.Name == 'Ancient Circle') then
        gFunc.EquipSet(sets.AncientCircle)
    elseif (action.Name == 'Jump') then
        gFunc.EquipSet(sets.Jump)
        if (gcmelee.GetAccuracyMode() == 'HighAcc') then
            gFunc.EquipSet(sets.Jump_Accuracy)
        end
    elseif (action.Name == 'High Jump') then
        gFunc.EquipSet(sets.HighJump)
        if (gcmelee.GetAccuracyMode() == 'HighAcc') then
            gFunc.EquipSet(sets.HighJump_Accuracy)
        end
    elseif (action.Name == 'Call Wyvern') then
        gFunc.EquipSet(sets.CallWyvern)
    elseif (action.Name == 'Spirit Link') then
        gFunc.EquipSet(sets.HealingBreath_SteadyWing_SpiritLink)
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
    if (action.Name == 'Penta Thrust') then
        gFunc.EquipSet(sets.WS_PentaThrust)
    elseif (action.Name == 'Wheeling Thrust') then
        gFunc.EquipSet(sets.WS_WheelingThrust)
    elseif (action.Name == 'Impulse Drive') then
        gFunc.EquipSet(sets.WS_ImpulseDrive)
    elseif (action.Name == 'Skewer') then
        gFunc.EquipSet(sets.WS_Skewer)
    elseif (action.Name == 'Geirskogul') then
        gFunc.EquipSet(sets.WS_Geirskogul)
    end
end

profile.OnLoad = function()
    RefreshTierSets(true)
    gcmelee.Load(310)
    profile.SetMacroBook()
end

profile.OnUnload = function()
    gcmelee.Unload()
end

profile.HandleCommand = function(args)
    gcmelee.DoCommands(args)

    if (args[1] == 'horizonmode') then
        profile.HandleDefault()
    end
end

profile.HandleDefault = function()
    RefreshTierSets()
    -- Equip level-appropriate idle gear first; everything after this
    -- (DoDefault, DT/MDT/resist sets, etc.) layers on top of it.
    local myLevel = AshitaCore:GetMemoryManager():GetPlayer():GetMainJobLevel()
    local levelIdle = GetLevelIdle(myLevel)
    gFunc.EquipSet(levelIdle)

    gcmelee.DoDefault(max_hp_in_idle_with_regen_gear_equipped)

    local player = gData.GetPlayer()
    local isWHM = player.SubJob == 'WHM'
    local isRDM = player.SubJob == 'RDM'
    local isMage = isWHM or isRDM
    local weakened = gData.GetBuffCount('Weakness')

    if (player.Status == 'Engaged') then
        if (player.SubJob == 'THF') then
            gFunc.EquipSet(sets.TP_THF)
        end
    end

    if (isWHM and player.HP <= heal_hp_threshold_whm and weakened < 1) then
        gFunc.EquipSet(sets.DT)
    elseif (isRDM and player.HP <= heal_hp_threshold_rdm and weakened < 1) then
        gFunc.EquipSet(sets.DT)
    end

    if (isMage) then
        gFunc.EquipSet('ethereal_earring')
    end

    -- DoDefaultOverride equips Weapon_Loadout_N on top of the idle set
    gcmelee.DoDefaultOverride()

    -- Equip Resting immediately (in addition to the delayed equip inside
    -- gcinclude.DoDefaultOverride) so it doesn't wait ~16 seconds to land.
    if (player.Status == 'Resting') then
        gFunc.EquipSet('Resting')
    end

    -- Re-apply last so nothing above can replace them:
    --  * Neck/Ear2 in normal idle (Ear2 is left alone for mage subs so the
    --    Ethereal Earring stays on)
    --  * level-based Main/Sub while below weapon_override_below_level
    local final = {}
    if (player.Status == 'Idle' and (gcdisplay.IdleSet == 'Normal' or gcdisplay.IdleSet == 'Alternate')) then
        if (levelIdle.Neck) then final.Neck = levelIdle.Neck end
        if (levelIdle.Ear2 and not isMage) then final.Ear2 = levelIdle.Ear2 end
    end
    for slot, item in pairs(GetLevelWeaponSet(myLevel)) do
        final[slot] = item
    end
    gFunc.EquipSet(final)

    local petAction = gData.GetPetAction()
    if (petAction ~= nil and os.clock() - petActionDelay > petActionEquipmentDelay) then
        if (isMage) then
            gFunc.EquipSet(sets.HealingBreath_SteadyWing_SpiritLink)
        end
        return
    end

    gFunc.EquipSet(gcinclude.BuildLockableSet(gData.GetEquipment()))
end

profile.HandlePrecast = function()
    RefreshTierSets()
    local player = gData.GetPlayer()
    if (player.SubJob == 'RDM' and warlocks_mantle.Back) then
        gcmelee.DoPrecast(fastCastValue + 0.02)
        gFunc.EquipSet('warlocks_mantle')
    else
        gcmelee.DoPrecast(fastCastValue)
    end
end

profile.HandleMidcast = function()
    RefreshTierSets()
    gcmelee.DoMidcast(sets)

    local player = gData.GetPlayer()
    local action = gData.GetAction()
    if (player.SubJob == 'WHM' or player.SubJob == 'RDM') then
        if (action.Name == 'Stoneskin') then
            gFunc.EquipSet(sets.Stoneskin)
        else
            gFunc.EquipSet(sets.MaxHP)
            petActionDelay = os.clock()
        end
    end

    -- DoMidcast re-applies Weapon_Loadout_N; keep the level-based weapon below the threshold
    local myLevel = AshitaCore:GetMemoryManager():GetPlayer():GetMainJobLevel()
    gFunc.EquipSet(GetLevelWeaponSet(myLevel))
end

return profile
