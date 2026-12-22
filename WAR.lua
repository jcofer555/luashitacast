-- levelsync-tiers v1 (2026-12-15)
local profile = {}

local fastCastValue = 0.00 -- 0% from gear listed in Precast set
local snapShotValue = 0.00 -- 0% from gear listed in Preshot set

-- The following is provided as a convenient saved setting over using the /sethp command. HP will fluctuate with SJ and usage of the command for this is required.
local max_hp_in_idle_with_regen_gear_equipped = 0 -- Set this to 0 if you do not wish to ever use regen gear.

-- Below this main job level, the level-based Main/Sub from Idle_Priority always wins
-- over the Weapon_Loadout sets (Martial Bhuj, Byakko's Axe, Martial Axe/Maneater).
-- Set this to the level where you can actually equip your loadout weapons.
-- At or above this level the loadouts work normally.
local weapon_override_below_level = 51

--[[
TIERED SETS (read this once)
----------------------------
Every gear slot in every set below is a LIST of entries instead of a single item:

    Head = {
        { Name = 'Hecatomb Cap +1', Level = 1, Priority = 60 },
        { Name = 'Hecatomb Cap',    Level = 1, Priority = 60 },
    },

  * Lists are best first: the first entry you OWN and can use wins (HQ above NQ).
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
local unicorn_leggings = {
    Feet = {
        { Name = 'Ucn. Leggings +1', Level = 1, Priority = 60 },
        { Name = 'Ucn. Leggings', Level = 1, Priority = 60 },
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
    -- Main/Sub are used below weapon_override_below_level; Range is intentionally omitted.
    -- Lists are best first: the +1 (HQ) version of an item sits directly
    -- above its NQ version. Sub keeps the original order (Warrior's Axe, displaced, Battleaxe, displaced).
    Idle_Priority = {
        Main = {
            { Name = 'Warrior\'s Axe', Level = 32 },
            { Name = 'Centurion\'s Axe', Level = 30 },
            { Name = 'Neckchopper', Level = 20 },
            { Name = 'Republic Axe', Level = 15 },
            { Name = 'Bastokan Axe', Level = 15 },
            { Name = 'Legionnaire\'s Axe', Level = 10 },
            { Name = 'Hellfire Axe', Level = 8 },
            { Name = 'Orcish Axe', Level = 5 },
            { Name = 'Bronze Axe +1', Level = 1 },
            { Name = 'Bronze Axe', Level = 1 },
        },
        Sub = {
            { Name = 'Warrior\'s Axe', Level = 32 },
            { Name = 'displaced', Level = 30 },
            { Name = 'Battleaxe', Level = 20 },
            { Name = 'displaced', Level = 1 },
        },
        Head = {
            { Name = 'Irn.Msk. Armet +1', Level = 43 },
            { Name = 'Irn.Msk. Armet', Level = 43 },
            { Name = 'Kampfschaller', Level = 29 },
            { Name = 'Eisenschaller', Level = 29 },
            { Name = 'Beetle Mask +1', Level = 21 },
            { Name = 'Beetle Mask', Level = 21 },
            { Name = 'Bone Mask +1', Level = 16 },
            { Name = 'Bone Mask', Level = 16 },
            { Name = 'Ryl.Ftm. Bandana', Level = 10 },
        },
        Neck = {
            { Name = 'Ryl.Grd. Collar', Level = 55 },
            { Name = 'Ryl.Sqr. Collar', Level = 30 },
            { Name = 'Spike Necklace', Level = 21 },
        },
        Ear1 = {
            { Name = 'Beetle Earring +1', Level = 21 },
            { Name = 'Beetle Earring', Level = 21 },
            { Name = 'Bone Earring +1', Level = 16 },
            { Name = 'Bone Earring', Level = 16 },
            { Name = 'Hope Earring +1', Level = 10 },
            { Name = 'Hope Earring', Level = 10 },
        },
        Ear2 = {
            { Name = 'Beetle Earring +1', Level = 21 },
            { Name = 'Beetle Earring', Level = 21 },
            { Name = 'Bone Earring +1', Level = 16 },
            { Name = 'Bone Earring', Level = 16 },
            { Name = 'Hope Earring +1', Level = 10 },
            { Name = 'Hope Earring', Level = 10 },
        },
        Body = {
            { Name = 'Ryl.Sqr. Chainmail', Level = 40 },
            { Name = 'Kampfbrust', Level = 29 },
            { Name = 'Eisenbrust', Level = 29 },
            { Name = 'Beetle Harness +1', Level = 21 },
            { Name = 'Beetle Harness', Level = 21 },
            { Name = 'Bone Harness +1', Level = 16 },
            { Name = 'Bone Harness', Level = 16 },
            { Name = 'Lgn. Harness', Level = 10 },
        },
        Hands = {
            { Name = 'Gauntlets +1', Level = 40 },
            { Name = 'Gauntlets', Level = 40 },
            { Name = 'Ryl.Sqr. Mufflers', Level = 30 },
            { Name = 'Kampfhentzes', Level = 29 },
            { Name = 'Eisenhentzes', Level = 29 },
            { Name = 'Beetle Mittens +1', Level = 21 },
            { Name = 'Beetle Mittens', Level = 21 },
            { Name = 'Bone Mittens +1', Level = 16 },
            { Name = 'Bone Mittens', Level = 16 },
            { Name = 'Ryl.Ftm. Gloves', Level = 10 },
        },
        Ring1 = {
            { Name = 'Victory Ring +1', Level = 54 },
            { Name = 'Victory Ring', Level = 54 },
            { Name = 'Sun Ring', Level = 54 },
            { Name = 'Verve Ring +1', Level = 36 },
            { Name = 'Verve Ring', Level = 36 },
            { Name = 'Sphene Ring', Level = 36 },
            { Name = 'Balance Ring +1', Level = 14 },
            { Name = 'Balance Ring', Level = 14 },
        },
        Ring2 = {
            { Name = 'Victory Ring +1', Level = 54 },
            { Name = 'Victory Ring', Level = 54 },
            { Name = 'Sun Ring', Level = 54 },
            { Name = 'Verve Ring +1', Level = 36 },
            { Name = 'Verve Ring', Level = 36 },
            { Name = 'Sphene Ring', Level = 36 },
            { Name = 'Balance Ring +1', Level = 14 },
            { Name = 'Balance Ring', Level = 14 },
            { Name = 'Safeguard Ring', Level = 10 },
        },
        Back = {
            { Name = 'Mercen. Mantle', Level = 30 },
            { Name = 'Traveler\'s Mantle', Level = 12 },
        },
        Waist = {
            { Name = 'Warrior\'s Belt +1', Level = 15 },
            { Name = 'Warrior\'s Belt', Level = 15 },
        },
        Legs = {
            { Name = 'Ryl.Sqr. Breeches', Level = 40 },
            { Name = 'Kampfdiechlings', Level = 29 },
            { Name = 'Eisendiechlings', Level = 29 },
            { Name = 'Beetle Subligar +1', Level = 21 },
            { Name = 'Beetle Subligar', Level = 21 },
            { Name = 'Bone Subligar +1', Level = 16 },
            { Name = 'Bone Subligar', Level = 16 },
            { Name = 'Brass Subligar +1', Level = 11 },
            { Name = 'Brass Subligar', Level = 11 },
            { Name = 'Solid Cuisses', Level = 10 },
            { Name = 'Scale Cuisses', Level = 10 },
        },
    },
    -- Same rules as Idle_Priority, layered on top of it when the Alternate idle set is selected.
    -- Only list slots that differ; none are defined, so Alternate uses the Idle_Priority pieces.
    IdleALT_Priority = {},
    IdleDT = {}, -- Disabled on horizon_safe_mode
    IdleALTDT = {}, -- Disabled on horizon_safe_mode
    Resting = {
        Neck = {
            { Name = 'Pch. Collar', Level = 1, Priority = 70 },
        },
        Ear1 = {
            { Name = 'Sanative Earring', Level = 1 },
        },
        Body = {
            { Name = 'Nomad\'s Tunica', Level = 1 },
        },
        Hands = {
            { Name = 'Nomad\'s Gloves', Level = 1 },
        },
        Legs = {
            { Name = 'Nomad\'s Hose', Level = 1 },
        },
        Feet = {
            { Name = 'Nomad\'s Boots', Level = 1 },
        },
    },
    Town = {},
    Movement = {},
    Movement_TP = {
        Hands = {
            { Name = 'Armada Mufflers', Level = 1 },
        },
        Feet = {
            { Name = 'Armada Sollerets', Level = 1 },
        },
    },
    DT = {
        Head = {
            { Name = 'Darksteel Cap +1', Level = 1 },
            { Name = 'Darksteel Cap', Level = 1 },
        },
        Body = {
            { Name = 'Dst. Harness +1', Level = 1 },
            { Name = 'Dst. Harness', Level = 1 },
        },
        Hands = {
            { Name = 'Heavy Gauntlets', Level = 1 },
        },
        Ring2 = {
            { Name = 'Jelly Ring', Level = 1 },
        },
        Back = {
            { Name = 'Shadow Mantle', Level = 1 },
        },
        Legs = {
            { Name = 'Dst. Subligar +1', Level = 1 },
            { Name = 'Dst. Subligar', Level = 1 },
        },
        Feet = {
            { Name = 'Dst. Leggings +1', Level = 1 },
            { Name = 'Dst. Leggings', Level = 1 },
        },
    },
    MDT = {
        Head = {
            { Name = 'Coral Visor +1', Level = 1 },
            { Name = 'Coral Visor', Level = 1 },
        },
        Neck = {
            { Name = 'Jeweled Collar +1', Level = 1 },
            { Name = 'Jeweled Collar', Level = 1 },
        },
        Ear1 = {
            { Name = 'Merman\'s Earring', Level = 1 },
        },
        Ear2 = {
            { Name = 'Merman\'s Earring', Level = 1 },
        },
        Body = {
            { Name = 'Cor. Scale Mail +1', Level = 1 },
            { Name = 'Cor. Scale Mail', Level = 1 },
        },
        Hands = {
            { Name = 'Coral Fng. Gnt. +1', Level = 1 },
            { Name = 'Coral Fng. Gnt.', Level = 1 },
        },
        Ring1 = {
            { Name = 'Shadow Ring', Level = 1 },
        },
        Ring2 = {
            { Name = 'Merman\'s Ring', Level = 1 },
        },
        Legs = {
            { Name = 'Coral Cuisses +1', Level = 1 },
            { Name = 'Coral Cuisses', Level = 1 },
        },
        Feet = {
            { Name = 'Coral Greaves +1', Level = 1 },
            { Name = 'Coral Greaves', Level = 1 },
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
            { Name = 'Field Tunica', Level = 1 },
        },
        Hands = {
            { Name = 'Field Gloves', Level = 1 },
        },
        Legs = {
            { Name = 'Field Hose', Level = 1 },
        },
        Feet = {
            { Name = 'Field Boots', Level = 1 },
        },
    },
    Precast = {
        Ear2 = {
            { Name = 'Loquac. Earring', Level = 1, Priority = 50 },
        },
    },
    SIRD = { -- Override sets (Resistance / Evasion) take precedence if in use.
        Head = {
            { Name = 'Darksteel Cap +1', Level = 1 },
            { Name = 'Darksteel Cap', Level = 1 },
        },
        Neck = { -- 5
            { Name = 'Willpower Torque', Level = 1 },
        },
        Ear1 = {
            { Name = 'Merman\'s Earring', Level = 1 },
        },
        Ear2 = { -- 8
            { Name = 'Magnetic Earring', Level = 1, Priority = 50 },
        },
        Body = {
            { Name = 'Dst. Harness +1', Level = 1 },
            { Name = 'Dst. Harness', Level = 1 },
        },
        Hands = {
            { Name = 'Heavy Gauntlets', Level = 1 },
        },
        Ring1 = {
            { Name = 'Shadow Ring', Level = 1 },
        },
        Ring2 = {
            { Name = 'Merman\'s Ring', Level = 1 },
        },
        Back = {
            { Name = 'Shadow Mantle', Level = 1 },
        },
        Waist = {
            { Name = 'Powerful Rope', Level = 1, Priority = 70 },
        },
        Legs = {
            { Name = 'Dst. Subligar +1', Level = 1 },
            { Name = 'Dst. Subligar', Level = 1 },
        },
        Feet = { -- 5
            { Name = 'Mountain Gaiters', Level = 1 },
        },
    },
    Haste = {
        Head = {
            { Name = 'Panther Mask +1', Level = 1 },
            { Name = 'Panther Mask', Level = 1 },
        },
        Ear1 = {
            { Name = 'Loquac. Earring', Level = 1, Priority = 50 },
        },
        Hands = {
            { Name = 'Dusk Gloves +1', Level = 1, Priority = 60 },
            { Name = 'Dusk Gloves', Level = 1, Priority = 60 },
        },
        Ring2 = {
            { Name = 'Blitz Ring', Level = 1 },
        },
        Back = {
            { Name = 'Shadow Mantle', Level = 1 },
        },
        Waist = {
            { Name = 'Sonic Belt +1', Level = 1 },
            { Name = 'Sonic Belt', Level = 1 },
        },
        Legs = {
            { Name = 'Byakko\'s Haidate', Level = 1 },
        },
        Feet = {
            { Name = 'Dusk Ledelsens +1', Level = 1, Priority = 60 },
            { Name = 'Dusk Ledelsens', Level = 1, Priority = 60 },
        },
    },
    TP_LowAcc = {
        Head = {
            { Name = 'Panther Mask +1', Level = 1 },
            { Name = 'Panther Mask', Level = 1 },
        },
        Neck = {
            { Name = 'Fortitude Torque', Level = 1 },
        },
        Ear1 = {
            { Name = 'Brutal Earring', Level = 1 },
        },
        Ear2 = {
            { Name = 'Assault Earring', Level = 1 },
        },
        Body = {
            { Name = 'Armada Hauberk', Level = 1 },
        },
        Hands = {
            { Name = 'Dusk Gloves +1', Level = 1, Priority = 60 },
            { Name = 'Dusk Gloves', Level = 1, Priority = 60 },
        },
        Ring1 = {
            { Name = 'Rajas Ring', Level = 1 },
        },
        Ring2 = {
            { Name = 'Blitz Ring', Level = 1 },
        },
        Back = {
            { Name = 'Forager\'s Mantle', Level = 1 },
        },
        Waist = {
            { Name = 'Sonic Belt +1', Level = 1 },
            { Name = 'Sonic Belt', Level = 1 },
        },
        Legs = {
            { Name = 'Byakko\'s Haidate', Level = 1 },
        },
        Feet = {
            { Name = 'Dusk Ledelsens +1', Level = 1, Priority = 60 },
            { Name = 'Dusk Ledelsens', Level = 1, Priority = 60 },
        },
    },
    TP_Aftermath = {},
    TP_Mjollnir_Haste = {
        Hands = {
            { Name = 'Armada Mufflers', Level = 1 },
        },
    },
    TP_HighAcc = {
        Head = {
            { Name = 'Optical Hat', Level = 1 },
        },
        Neck = {
            { Name = 'Peacock Amulet', Level = 1 },
        },
        Hands = {
            { Name = 'Armada Mufflers', Level = 1 },
        },
        Ring2 = {
            { Name = 'Toreador\'s Ring', Level = 1, Priority = 60 },
        },
        Back = {
            { Name = 'Settler\'s Cape', Level = 1 },
        },
        Waist = {
            { Name = 'Life Belt', Level = 1 },
        },
        Feet = {
            { Name = 'Armada Sollerets', Level = 1 },
        },
    },
    TP_Aggressor = {
        Head = {
            { Name = 'Panther Mask +1', Level = 1 },
            { Name = 'Panther Mask', Level = 1 },
        },
        Neck = {
            { Name = 'Fortitude Torque', Level = 1 },
        },
        Ring2 = {
            { Name = 'Blitz Ring', Level = 1 },
        },
        Back = {
            { Name = 'Forager\'s Mantle', Level = 1 },
        },
        Waist = {
            { Name = 'Sonic Belt +1', Level = 1 },
            { Name = 'Sonic Belt', Level = 1 },
        },
    },
    TP_NIN = { -- Equips iff using 1h weapon in Sub
        Ear2 = {
            { Name = 'Stealth Earring', Level = 1 },
        },
    },
    TP_SAM = { -- Equips iff not using Raging Rush
        Ear2 = {
            { Name = 'Attila\'s Earring', Level = 1 },
        },
    },
    TP_DRG = {
        Head = {
            { Name = 'Maat\'s Cap', Level = 1 },
        },
        Ear2 = {
            { Name = 'Wyvern Earring', Level = 1 },
        },
    },
    TP_DRG_Mjollnir_Haste = {},
    TP_THF = {
        Ear2 = {
            { Name = 'Pilferer\'s Earring', Level = 1 },
        },
    },
    Weapon_Loadout_1 = {
        Main = {
            { Name = 'Martial Bhuj', Level = 1 },
        },
        Ammo = {
            { Name = 'Bomb Core', Level = 1 },
        },
    },
    Weapon_Loadout_2 = {
        Main = {
            { Name = 'Byakko\'s Axe', Level = 1 },
        },
        Ammo = {
            { Name = 'Bomb Core', Level = 1 },
        },
    },
    Weapon_Loadout_3 = {
        Main = {
            { Name = 'Martial Axe', Level = 1 },
        },
        Sub = {
            { Name = 'Maneater', Level = 1 },
        },
        Ammo = {
            { Name = 'Bomb Core', Level = 1 },
        },
        Neck = {
            { Name = 'Temp. Torque', Level = 1 },
        },
    },
    WS_THF = {
        Ear2 = {
            { Name = 'Pilferer\'s Earring', Level = 1 },
        },
    },
    WS = {},
    WS_Priority = {
        Head = {
            { Name = 'Hecatomb Cap +1', Level = 1, Priority = 60 },
            { Name = 'Hecatomb Cap', Level = 1, Priority = 60 },
        },
        Neck = {
            { Name = 'Fortitude Torque', Level = 1 },
        },
        Ear1 = {
            { Name = 'Brutal Earring', Level = 1 },
        },
        Ear2 = {
            { Name = 'Triumph Earring', Level = 1 },
        },
        Body = {
            { Name = 'Kirin\'s Osode', Level = 1, Priority = 50 },
        },
        Hands = {
            { Name = 'Alkyoneus\'s Brc.', Level = 1, Priority = 60 },
        },
        Ring1 = {
            { Name = 'Rajas Ring', Level = 1 },
        },
        Ring2 = {
            { Name = 'Triumph Ring', Level = 1 },
        },
        Back = {
            { Name = 'Forager\'s Mantle', Level = 1 },
        },
        Waist = {
            { Name = 'Warwolf Belt', Level = 1 },
        },
        Legs = {
            { Name = 'War. Cuisses +1', Level = 1 },
            { Name = 'War. Cuisses', Level = 1 },
        },
        Feet = {
            { Name = 'Hecatomb Leggings +1', Level = 1, Priority = 60 },
            { Name = 'Hct. Leggings +1', Level = 1, Priority = 60 },
            { Name = 'Hecatomb Leggings', Level = 1, Priority = 60 },
        },
    },
    WS_HighAcc = {},
    WS_RagingRush = {
        Neck = {
            { Name = 'Snow Gorget', Level = 1 },
        },
        Ear2 = {
            { Name = 'Assault Earring', Level = 1 },
        },
        Body = {
            { Name = 'Armada Hauberk', Level = 1 },
        },
        Hands = {
            { Name = 'Hecatomb Mittens +1', Level = 1, Priority = 60 },
            { Name = 'Hct. Mittens +1', Level = 1, Priority = 60 },
            { Name = 'Hecatomb Mittens', Level = 1, Priority = 60 },
        },
        Legs = {
            { Name = 'Byakko\'s Haidate', Level = 1 },
        },
    },
    WS_SteelCyclone = {
        Neck = {
            { Name = 'Snow Gorget', Level = 1 },
        },
    },
    WS_ShieldBreak = {
        Neck = {
            { Name = 'Snow Gorget', Level = 1 },
        },
    },
    WS_ArmorBreak = {
        Neck = {
            { Name = 'Thunder Gorget', Level = 1 },
        },
    },
    WS_FullBreak = {
        Neck = {
            { Name = 'Snow Gorget', Level = 1 },
        },
    },
    WS_MetatronTorment = {
        Neck = {
            { Name = 'Thunder Gorget', Level = 1 },
        },
    },
    WS_Rampage = {
        Neck = {
            { Name = 'Temp. Torque', Level = 1 },
        },
        Ear2 = {
            { Name = 'Assault Earring', Level = 1 },
        },
        Body = {
            { Name = 'Armada Hauberk', Level = 1 },
        },
        Hands = {
            { Name = 'Hecatomb Mittens +1', Level = 1, Priority = 60 },
            { Name = 'Hct. Mittens +1', Level = 1, Priority = 60 },
            { Name = 'Hecatomb Mittens', Level = 1, Priority = 60 },
        },
        Legs = {
            { Name = 'Byakko\'s Haidate', Level = 1 },
        },
    },
    WS_Decimation = {
        Neck = {
            { Name = 'Temp. Torque', Level = 1 },
        },
        Ear2 = {
            { Name = 'Assault Earring', Level = 1 },
        },
        Body = {
            { Name = 'Armada Hauberk', Level = 1 },
        },
        Waist = {
            { Name = 'Warrior\'s Stone', Level = 1 },
        },
    },
    WS_2H = {
        Hands = {
            { Name = 'Alkyoneus\'s Brc.', Level = 1, Priority = 60 },
        },
        Legs = {
            { Name = 'War. Cuisses +1', Level = 1 },
            { Name = 'War. Cuisses', Level = 1 },
        },
    },
    WS_2H_RagingRush = {
        Waist = {
            { Name = 'Warrior\'s Stone', Level = 1 },
        },
    },
    WS_2H_Rampage = {
        Waist = {
            { Name = 'Warrior\'s Stone', Level = 1 },
        },
    },
    Warcry = {
        Head = {
            { Name = 'Warrior\'s Mask +1', Level = 1 },
            { Name = 'Warrior\'s Mask', Level = 1 },
            { Name = 'Warrior\'s Mask ', Level = 1 },
        },
    },
    Provoke = {},
    Jump = {
        Head = {
            { Name = 'Maat\'s Cap', Level = 1 },
        },
        Neck = {
            { Name = 'Fortitude Torque', Level = 1 },
        },
        Ear1 = {
            { Name = 'Brutal Earring', Level = 1 },
        },
        Ear2 = {
            { Name = 'Robust Earring', Level = 1 },
        },
        Body = {
            { Name = 'Kirin\'s Osode', Level = 1, Priority = 50 },
        },
        Hands = {
            { Name = 'Hecatomb Mittens +1', Level = 1, Priority = 60 },
            { Name = 'Hct. Mittens +1', Level = 1, Priority = 60 },
            { Name = 'Hecatomb Mittens', Level = 1, Priority = 60 },
        },
        Ring1 = {
            { Name = 'Rajas Ring', Level = 1 },
        },
        Ring2 = {
            { Name = 'Robust Ring', Level = 1 },
        },
        Back = {
            { Name = 'Wyvern Mantle', Level = 1 },
        },
        Waist = {
            { Name = 'Warwolf Belt', Level = 1 },
        },
        Legs = {
            { Name = 'War. Cuisses +1', Level = 1 },
            { Name = 'War. Cuisses', Level = 1 },
        },
        Feet = {
            { Name = 'Hecatomb Leggings +1', Level = 1, Priority = 60 },
            { Name = 'Hct. Leggings +1', Level = 1, Priority = 60 },
            { Name = 'Hecatomb Leggings', Level = 1, Priority = 60 },
        },
    },
    HighJump = {
        Ear2 = {
            { Name = 'Merman\'s Earring', Level = 1 },
        },
        Body = {
            { Name = 'Haubergeon +1', Level = 1 },
            { Name = 'Haubergeon', Level = 1 },
        },
        Ring2 = {
            { Name = 'Toreador\'s Ring', Level = 1, Priority = 60 },
        },
    },
    Preshot = {}, -- This set is pointless until ToAU+ when Snapshot on equipment is available
    Ranged = {
        Ammo = {
            { Name = 'Dart', Level = 1 },
        },
    },
    LockSet1 = {},
    LockSet2 = {},
    LockSet3 = {},
    VileElixir = {
        Head = {
            { Name = 'Genbu\'s Kabuto', Level = 1, Priority = 60 },
        },
        Neck = {
            { Name = 'Shield Pendant', Level = 1, Priority = 20 },
        },
        Ear1 = {
            { Name = 'Pigeon Earring +1', Level = 1, Priority = 60 },
            { Name = 'Pigeon Earring', Level = 1, Priority = 60 },
        },
        Ear2 = {
            { Name = 'Pigeon Earring +1', Level = 1, Priority = 60 },
            { Name = 'Pigeon Earring', Level = 1, Priority = 60 },
        },
        Body = {
            { Name = 'Kaiser Cuirass', Level = 1, Priority = 60 },
        },
        Hands = {
            { Name = 'Seiryu\'s Kote', Level = 1, Priority = 60 },
        },
        Ring1 = {
            { Name = 'Bomb Queen Ring', Level = 1, Priority = 60 },
        },
        Ring2 = {
            { Name = 'Bloodbead Ring', Level = 1, Priority = 40 },
        },
        Back = {
            { Name = 'Gigant Mantle', Level = 1, Priority = 60 },
        },
        Waist = {
            { Name = 'Powerful Rope', Level = 1, Priority = 60 },
        },
        Legs = {
            { Name = 'Kaiser Diechlings', Level = 1, Priority = 60 },
        },
        Feet = {
            { Name = 'Ucn. Leggings +1', Level = 1, Priority = 60 },
            { Name = 'Ucn. Leggings', Level = 1, Priority = 60 },
        },
    },
    WeaponBash = {
        Main = {
            { Name = 'Byakko\'s Axe', Level = 1 },
        },
    },
}

profile.SetMacroBook = function()
    AshitaCore:GetChatManager():QueueCommand(1, '/macro book 11')
    AshitaCore:GetChatManager():QueueCommand(1, '/macro set 1')
end

--[[
--------------------------------
Everything below can be ignored.
--------------------------------
]]

gcmelee = gFunc.LoadFile('common\\gcmelee.lua')

sets.unicorn_leggings = unicorn_leggings

-- Lv1-9 idle gear shared by every job (see common\starting.lua)
gFunc.LoadFile('common\\starting.lua').Attach(sets)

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

-- Without /NIN you can't dual wield, so skip 1h weapons in Sub (Sub is normally 'displaced' for WAR)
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

local usedRagingRush = false

profile.HandleAbility = function()
    RefreshTierSets()
    gcmelee.DoAbility()

    local action = gData.GetAction()
    if (action.Name == 'Warcry') then
        gFunc.EquipSet(sets.Warcry)
    elseif (action.Name == 'Provoke') then
        gFunc.EquipSet(sets.Provoke)
    elseif (action.Name == 'Jump') then
        gFunc.EquipSet(sets.Jump)
    elseif (action.Name == 'High Jump') then
        gFunc.EquipSet(sets.Jump)
        gFunc.EquipSet(sets.HighJump)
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

    usedRagingRush = false

    local player = gData.GetPlayer()
    if (player.SubJob == 'THF') then
        gFunc.EquipSet(sets.WS_THF)
    end

    gcmelee.DoFenrirsEarring()

    local action = gData.GetAction()
    if (action.Name == 'Raging Rush') then
        gFunc.EquipSet(sets.WS_RagingRush)
        usedRagingRush = true
    elseif (action.Name == 'Steel Cyclone') then
        gFunc.EquipSet(sets.WS_SteelCyclone)
    elseif (action.Name == 'Shield Break') then
        gFunc.EquipSet(sets.WS_ShieldBreak)
    elseif (action.Name == 'Armor Break') then
        gFunc.EquipSet(sets.WS_ArmorBreak)
    elseif (action.Name == 'Full Break') then
        gFunc.EquipSet(sets.WS_FullBreak)
    elseif (action.Name == 'Metatron Torment') then
        gFunc.EquipSet(sets.WS_MetatronTorment)
    elseif (action.Name == 'Rampage') then
        gFunc.EquipSet(sets.WS_Rampage)
    elseif (action.Name == 'Decimation') then
        gFunc.EquipSet(sets.WS_Decimation)
    end

    local mightyStrikes = gData.GetBuffCount('Mighty Strikes')
    if (mightyStrikes > 0) then
        gFunc.EquipSet(sets.WS_2H)
        if (action.Name == 'Raging Rush') then
            gFunc.EquipSet(sets.WS_2H_RagingRush)
        elseif (action.Name == 'Rampage') then
            gFunc.EquipSet(sets.WS_2H_Rampage)
        end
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
    local levelIdle
    if (gcdisplay.IdleSet == 'Alternate') then
        levelIdle = GetLevelIdleALT(myLevel)
    else
        levelIdle = GetLevelIdle(myLevel)
    end
    gFunc.EquipSet(levelIdle)

    gcmelee.DoDefault(max_hp_in_idle_with_regen_gear_equipped)

    local player = gData.GetPlayer()
    if (player.Status == 'Engaged') then
        local aggressor = gData.GetBuffCount('Aggressor')
        if (aggressor == 1 and gcdisplay.IdleSet == 'LowAcc') then
            gFunc.EquipSet(sets.TP_Aggressor)
        end

        if (player.SubJob == 'SAM' and not usedRagingRush) then
            gFunc.EquipSet(sets.TP_SAM)
        elseif (player.SubJob == 'NIN') then
            local sub = gData.GetEquipment().Sub
            if (sub ~= nil) then
                if (sub.Resource.Slots == 3) then -- if this is a 1h weapon
                    gFunc.EquipSet(sets.TP_NIN)
                end
            end
        elseif (player.SubJob == 'DRG') then
            gFunc.EquipSet(sets.TP_DRG)
            local mjollnirHaste = gData.GetBuffCount(580) > 0 -- Horizon Mjollnir Haste Buff
            if mjollnirHaste then
                gFunc.EquipSet(sets.TP_DRG_Mjollnir_Haste)
            end
        elseif (player.SubJob == 'THF') then
            gFunc.EquipSet(sets.TP_THF)
        end

        if (player.HPP > 75) then
            gFunc.EquipSet(sets.unicorn_leggings)
        end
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

    gFunc.EquipSet(gcinclude.BuildLockableSet(gData.GetEquipment()))
end

profile.HandlePrecast = function()
    RefreshTierSets()
    gcmelee.DoPrecast(fastCastValue)
end

profile.HandleMidcast = function()
    RefreshTierSets()
    gcmelee.DoMidcast(sets)

    local player = gData.GetPlayer()
    if (player.HPP > 75) then
        gFunc.EquipSet(sets.unicorn_leggings)
    end

    -- DoMidcast re-applies Weapon_Loadout_N; keep the level-based weapon below the threshold
    local myLevel = AshitaCore:GetMemoryManager():GetPlayer():GetMainJobLevel()
    gFunc.EquipSet(GetLevelWeaponSet(myLevel))
end

return profile
