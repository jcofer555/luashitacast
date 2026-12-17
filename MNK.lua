-- levelsync-tiers v1 (2026-12-15)
local profile = {}

local fastCastValue = 0.02 -- 2% from gear listed in Precast set
local snapShotValue = 0.00 -- 0% from gear listed in Preshot set

-- The following is provided as a convenient saved setting over using the /sethp command. HP will fluctuate with SJ and usage of the command for this is required.
local max_hp_in_idle_with_regen_gear_equipped = 0 -- Set this to 0 if you do not wish to ever use regen gear.

-- Below this main job level, the level-based Main from Idle_Priority always wins
-- over the Weapon_Loadout sets (and WeaponBash is unaffected). Set this to the level where
-- you can actually equip your loadout weapons (Destroyers / Faith Baghnakhs = 73; adjust to taste).
-- At or above this level, Idle_Priority never touches Main and the loadouts work normally.
local weapon_override_below_level = 73

--[[
TIERED SETS (read this once)
----------------------------
Every gear slot in every set below is a LIST of entries instead of a single item:

    Head = {
        { Name = 'Temple Crown +1', Level = 74, Rank = 100, Priority = 60 },
        { Name = 'Temple Crown',    Level = 56, Rank = 99, Priority = 60 },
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
local kampfer_ring = {
    Hands = {
        { Name = 'Rasetsu Tekko +1', Level = 1, Rank = 100 },
        { Name = 'Rasetsu Tekko', Level = 1, Rank = 99 },
    },
    Ring2 = {
        { Name = 'Kampfer Ring', Level = 1, Rank = 100 },
    },
    Legs = {
        { Name = 'Byakko\'s Haidate', Level = 1, Rank = 100 },
    },
}
local kampfer_earring = {
    Ear1 = {
        { Name = 'Brutal Earring', Level = 1, Rank = 99 },
    },
    Ear2 = {
        { Name = 'Kampfer Earring', Level = 1, Rank = 100 },
    },
    Hands = {
        { Name = 'Melee Gloves +1', Level = 75, Rank = 100, Priority = 60 },
        { Name = 'Mel. Gloves +1', Level = 75, Rank = 99, Priority = 60 },
        { Name = 'Melee Gloves', Level = 73, Rank = 98, Priority = 60 },
    },
    Ring2 = {
        { Name = 'Toreador\'s Ring', Level = 1, Rank = 99, Priority = 60 },
    },
    Legs = {
        { Name = 'Byakko\'s Haidate', Level = 1, Rank = 100 },
    },
}
local shadow_mantle = {
    Back = {
        { Name = 'Shadow Mantle', Level = 1, Rank = 99 },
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
    -- Main (hand-to-hand weapons, best first) is only used below weapon_override_below_level;
    -- at/above it Idle_Priority never touches Main and your Weapon_Loadout sets apply as usual.
    -- Every entry is ranked (100 = tried first); the +1 (HQ) version of an item sits directly
    -- above its NQ version.
    Idle_Priority = {
        Main = {
            { Name = 'Martial Knuckles', Level = 72, Rank = 100 },
            { Name = 'Mighty Patas', Level = 72, Rank = 99 },
            { Name = 'Wagh Baghnakhs', Level = 72, Rank = 98 },
            { Name = 'Meteor Cesti', Level = 71, Rank = 97 },
            { Name = 'Knuckles of Trials', Level = 71, Rank = 96 },
            { Name = 'Diamond Knuckles +1', Level = 71, Rank = 95 },
            { Name = 'Diamond Knuckles', Level = 71, Rank = 94 },
            { Name = 'Pahluwan Patas', Level = 71, Rank = 93 },
            { Name = 'Cobra Baghnakhs', Level = 71, Rank = 92 },
            { Name = 'Behemoth Cesti +1', Level = 70, Rank = 91 },
            { Name = 'Behemoth Cesti', Level = 70, Rank = 90 },
            { Name = 'Hades Sainti +1', Level = 70, Rank = 89 },
            { Name = 'Hades Sainti', Level = 70, Rank = 88 },
            { Name = 'Pahluwan Katars', Level = 70, Rank = 87 },
            { Name = 'Avengers', Level = 69, Rank = 86 },
            { Name = 'Dragon Claws +1', Level = 68, Rank = 85 },
            { Name = 'Dragon Claws', Level = 68, Rank = 84 },
            { Name = 'Vishnu\'s Cesti', Level = 67, Rank = 83 },
            { Name = 'Narasimha\'s Cesti', Level = 67, Rank = 82 },
            { Name = 'Tigerfangs', Level = 66, Rank = 81 },
            { Name = 'Feral Fangs', Level = 66, Rank = 80 },
            { Name = 'Darksteel Sainti +1', Level = 65, Rank = 79 },
            { Name = 'Darksteel Sainti', Level = 65, Rank = 78 },
            { Name = 'Shiva\'s Claws', Level = 65, Rank = 77 },
            { Name = 'Gold Patas +1', Level = 64, Rank = 76 },
            { Name = 'Gold Patas', Level = 64, Rank = 75 },
            { Name = 'Jamadhars +1', Level = 61, Rank = 74 },
            { Name = 'Jamadhars', Level = 61, Rank = 73 },
            { Name = 'Black Adargas +1', Level = 60, Rank = 72 },
            { Name = 'Black Adargas', Level = 60, Rank = 71 },
            { Name = 'Pagures', Level = 60, Rank = 70 },
            { Name = 'Gnole Sainti +1', Level = 59, Rank = 69 },
            { Name = 'Gnole Sainti', Level = 59, Rank = 68 },
            { Name = 'Cermet Claws +1', Level = 59, Rank = 67 },
            { Name = 'Cermet Claws', Level = 59, Rank = 66 },
            { Name = 'Darksteel Katars +1', Level = 59, Rank = 65 },
            { Name = 'Darksteel Katars', Level = 59, Rank = 64 },
            { Name = 'Spartan Cesti', Level = 58, Rank = 63 },
            { Name = 'Bone Patas +1', Level = 56, Rank = 62 },
            { Name = 'Bone Patas', Level = 56, Rank = 61 },
            { Name = 'Hydro Patas +1', Level = 56, Rank = 60 },
            { Name = 'Hydro Patas', Level = 56, Rank = 59 },
            { Name = 'Sainti +1', Level = 55, Rank = 58 },
            { Name = 'Sainti', Level = 55, Rank = 57 },
            { Name = 'Darksteel Knuckles +1', Level = 54, Rank = 56 },
            { Name = 'Darksteel Knuckles', Level = 54, Rank = 55 },
            { Name = 'Birdbanes', Level = 54, Rank = 54 },
            { Name = 'Coeurl Cesti', Level = 52, Rank = 53 },
            { Name = 'Torama Cesti', Level = 52, Rank = 52 },
            { Name = 'Darksteel Claws +1', Level = 52, Rank = 51 },
            { Name = 'Darksteel Claws', Level = 52, Rank = 50 },
            { Name = 'Cross-Counters', Level = 50, Rank = 49 },
            { Name = 'Retaliators', Level = 50, Rank = 48 },
            { Name = 'Patas +1', Level = 48, Rank = 47 },
            { Name = 'Patas', Level = 48, Rank = 46 },
            { Name = 'Adargas +1', Level = 47, Rank = 45 },
            { Name = 'Adargas', Level = 47, Rank = 44 },
            { Name = 'Exocets', Level = 46, Rank = 43 },
            { Name = 'Mythril Claws +1', Level = 41, Rank = 42 },
            { Name = 'Mythril Claws', Level = 41, Rank = 41 },
            { Name = 'Tekko Kagi', Level = 40, Rank = 40 },
            { Name = 'Himantes +1', Level = 40, Rank = 39 },
            { Name = 'Himantes', Level = 40, Rank = 38 },
            { Name = 'Tourney Patas', Level = 40, Rank = 37 },
            { Name = 'Mythril Knuckles +1', Level = 38, Rank = 36 },
            { Name = 'Mythril Knuckles', Level = 38, Rank = 35 },
            { Name = 'Katars +1', Level = 33, Rank = 34 },
            { Name = 'Katars', Level = 33, Rank = 33 },
            { Name = 'Impact Knuckles', Level = 32, Rank = 32 },
            { Name = 'Boreas Cesti', Level = 30, Rank = 31 },
            { Name = 'Claws +1', Level = 30, Rank = 30 },
            { Name = 'Claws', Level = 30, Rank = 29 },
            { Name = 'Poison Cesti +1', Level = 27, Rank = 28 },
            { Name = 'Poison Cesti', Level = 27, Rank = 27 },
            { Name = 'Baghnakhs +1', Level = 24, Rank = 26 },
            { Name = 'Baghnakhs', Level = 24, Rank = 25 },
            { Name = 'Lynx Baghnakhs', Level = 24, Rank = 24 },
            { Name = 'Sonic Knuckles', Level = 22, Rank = 23 },
            { Name = 'Metal Knuckles +1', Level = 20, Rank = 22 },
            { Name = 'Metal Knuckles', Level = 20, Rank = 21 },
            { Name = 'Platoon Cesti', Level = 20, Rank = 20 },
            { Name = 'Cougar Baghnakhs', Level = 20, Rank = 19 },
            { Name = 'Bastokan Knuckles', Level = 15, Rank = 18 },
            { Name = 'Republic Knuckles', Level = 15, Rank = 17 },
            { Name = 'San d\'Orian Cesti', Level = 15, Rank = 16 },
            { Name = 'Legionnaire\'s Knuckles', Level = 10, Rank = 15 },
            { Name = 'Brass Knuckles +1', Level = 9, Rank = 14 },
            { Name = 'Brass Knuckles', Level = 9, Rank = 13 },
            { Name = 'Bronze Knuckles +1', Level = 5, Rank = 12 },
            { Name = 'Bronze Knuckles', Level = 5, Rank = 11 },
            { Name = 'Cesti +1', Level = 1, Rank = 10 },
            { Name = 'Cesti', Level = 1, Rank = 9 },
        },
        Head = {
            { Name = 'Arhat\'s Jinpachi +1', Level = 63, Rank = 100 },
            { Name = 'Arh. Jinpachi +1', Level = 63, Rank = 99 },
            { Name = 'Arhat\'s Jinpachi', Level = 63, Rank = 98 },
            { Name = 'Temple Crown', Level = 56, Rank = 97 },
            { Name = 'Emperor Hairpin', Level = 24, Rank = 96 },
            { Name = 'Beetle Mask +1', Level = 21, Rank = 95 },
            { Name = 'Beetle Mask', Level = 21, Rank = 94 },
            { Name = 'Bone Mask +1', Level = 16, Rank = 93 },
            { Name = 'Bone Mask', Level = 16, Rank = 92 },
            { Name = 'Ryl.Ftm. Bandana', Level = 10, Rank = 91 },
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
            { Name = 'Arhat\'s Gi +1', Level = 64, Rank = 100 },
            { Name = 'Arhat\'s Gi', Level = 64, Rank = 99 },
            { Name = 'Haubergeon +1', Level = 59, Rank = 98 },
            { Name = 'Haubergeon', Level = 59, Rank = 97 },
            { Name = 'Temple Cyclas', Level = 58, Rank = 96 },
            { Name = 'Ryl.Sqr. Chainmail', Level = 40, Rank = 95 },
            { Name = 'Beetle Harness +1', Level = 21, Rank = 94 },
            { Name = 'Beetle Harness', Level = 21, Rank = 93 },
            { Name = 'Bone Harness +1', Level = 16, Rank = 92 },
            { Name = 'Bone Harness', Level = 16, Rank = 91 },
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
            { Name = 'Dst. Mittens +1', Level = 1, Rank = 100 },
            { Name = 'Dst. Mittens', Level = 1, Rank = 99 },
            { Name = 'Ryl.Sqr. Mufflers', Level = 30, Rank = 98 },
            { Name = 'Beetle Mittens +1', Level = 21, Rank = 97 },
            { Name = 'Beetle Mittens', Level = 21, Rank = 96 },
            { Name = 'Bone Mittens +1', Level = 16, Rank = 95 },
            { Name = 'Bone Mittens', Level = 16, Rank = 94 },
            { Name = 'Ryl.Ftm. Gloves', Level = 10, Rank = 93 },
            { Name = 'Fsh. Gloves', Level = 1, Rank = 92 },
            { Name = 'Hume M Gloves', Level = 1, Rank = 91 },
            { Name = 'Hume F Gloves', Level = 1, Rank = 90 },
            { Name = 'Elvaan Gloves', Level = 1, Rank = 89 },
            { Name = 'Elvaan Gauntlets', Level = 1, Rank = 88 },
            { Name = 'Tarutaru Mitts', Level = 1, Rank = 87 },
            { Name = 'Mithran Gauntlets', Level = 1, Rank = 86 },
            { Name = 'Galkan Bracers', Level = 1, Rank = 85 },
        },
        Ring1 = {
            { Name = 'Shadow Ring', Level = 1, Rank = 99 },
            { Name = 'Victory Ring +1', Level = 54, Rank = 98 },
            { Name = 'Victory Ring', Level = 54, Rank = 97 },
            { Name = 'Sun Ring', Level = 54, Rank = 96 },
            { Name = 'Verve Ring +1', Level = 36, Rank = 95 },
            { Name = 'Verve Ring', Level = 36, Rank = 94 },
            { Name = 'Sphene Ring', Level = 36, Rank = 93 },
            { Name = 'Balance Ring +1', Level = 14, Rank = 92 },
            { Name = 'Balance Ring', Level = 14, Rank = 91 },
            { Name = 'Bastokan Ring', Level = 1, Rank = 90 },
            { Name = 'San d\'Orian Ring', Level = 1, Rank = 89 },
            { Name = 'Windurstian Ring', Level = 1, Rank = 88 },
        },
        Ring2 = {
            { Name = 'Sattva Ring', Level = 1, Rank = 99, Priority = 60 },
            { Name = 'Victory Ring +1', Level = 54, Rank = 98 },
            { Name = 'Victory Ring', Level = 54, Rank = 97 },
            { Name = 'Sun Ring', Level = 54, Rank = 96 },
            { Name = 'Verve Ring +1', Level = 36, Rank = 95 },
            { Name = 'Verve Ring', Level = 36, Rank = 94 },
            { Name = 'Sphene Ring', Level = 36, Rank = 93 },
            { Name = 'Balance Ring +1', Level = 14, Rank = 92 },
            { Name = 'Balance Ring', Level = 14, Rank = 91 },
        },
        Back = {
            { Name = 'Shadow Mantle', Level = 1, Rank = 99 },
            { Name = 'Nomad\'s Mantle', Level = 24, Rank = 98 },
            { Name = 'Traveler\'s Mantle', Level = 12, Rank = 97 },
            { Name = 'Rabbit Mantle +1', Level = 4, Rank = 96 },
            { Name = 'Rabbit Mantle', Level = 4, Rank = 95 },
        },
        Waist = {
            { Name = 'Black Belt', Level = 1, Rank = 100 },
            { Name = 'Warrior\'s Belt +1', Level = 15, Rank = 99 },
            { Name = 'Warrior\'s Belt', Level = 15, Rank = 98 },
            { Name = 'Leather Belt +1', Level = 7, Rank = 97 },
            { Name = 'Leather Belt', Level = 7, Rank = 96 },
        },
        Legs = {
            { Name = 'Dst. Subligar +1', Level = 1, Rank = 100 },
            { Name = 'Dst. Subligar', Level = 1, Rank = 99 },
            { Name = 'Ryl.Sqr. Breeches', Level = 40, Rank = 98 },
            { Name = 'Republic Subligar', Level = 25, Rank = 97 },
            { Name = 'Beetle Subligar +1', Level = 21, Rank = 96 },
            { Name = 'Beetle Subligar', Level = 21, Rank = 95 },
            { Name = 'Bone Subligar +1', Level = 16, Rank = 94 },
            { Name = 'Bone Subligar', Level = 16, Rank = 93 },
            { Name = 'Brass Subligar +1', Level = 11, Rank = 92 },
            { Name = 'Brass Subligar', Level = 11, Rank = 91 },
            { Name = 'Leather Trousers +1', Level = 7, Rank = 90 },
            { Name = 'Leather Trousers', Level = 7, Rank = 89 },
            { Name = 'Fisherman\'s Hose', Level = 1, Rank = 88 },
            { Name = 'Hume Slacks', Level = 1, Rank = 87 },
            { Name = 'Hume Pants', Level = 1, Rank = 86 },
            { Name = 'Elvaan M Chausses', Level = 1, Rank = 85 },
            { Name = 'Elvaan F Chausses', Level = 1, Rank = 84 },
            { Name = 'Tarutaru Braccae', Level = 1, Rank = 83 },
            { Name = 'Mithran Loincloth', Level = 1, Rank = 82 },
            { Name = 'Galkan Braguette', Level = 1, Rank = 81 },
        },
        Feet = {
            { Name = 'Dst. Leggings +1', Level = 1, Rank = 100 },
            { Name = 'Dst. Leggings', Level = 1, Rank = 99 },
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
    -- Only list slots that differ; any slot with no qualifying entry falls back to the Idle_Priority piece.
    IdleALT_Priority = {
        Neck = {
            { Name = 'Evasion Torque', Level = 1, Rank = 100, Priority = 60 },
        },
        Ear1 = {
            { Name = 'Novia Earring', Level = 1, Rank = 100 },
        },
        Ear2 = {
            { Name = 'Triton Earring', Level = 1, Rank = 100 },
        },
        Ring1 = {
            { Name = 'Jelly Ring', Level = 1, Rank = 99 },
        },
    },
    Resting = {
        Head = {
            { Name = 'Temple Crown +1', Level = 74, Rank = 100, Priority = 60 },
            { Name = 'Tpl. Crown +1', Level = 74, Rank = 99, Priority = 60 },
            { Name = 'Temple Crown', Level = 56, Rank = 98, Priority = 60 },
        },
        Neck = {
            { Name = 'Paisley Scarf', Level = 1, Rank = 100, Priority = 60 },
        },
        Ear2 = {
            { Name = 'Sanative Earring', Level = 1, Rank = 100 },
        },
        Body = {
            { Name = 'Melee Cyclas +1', Level = 75, Rank = 100, Priority = 60 },
            { Name = 'Mel. Cyclas +1', Level = 75, Rank = 99, Priority = 60 },
            { Name = 'Melee Cyclas', Level = 74, Rank = 98, Priority = 60 },
        },
        Hands = {
            { Name = 'Nomad\'s Gloves', Level = 1, Rank = 100 },
        },
        Back = {
            { Name = 'Melee Cape', Level = 1, Rank = 100 },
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
        Feet = {
            { Name = 'Herald\'s Gaiters', Level = 1, Rank = 100, Priority = 50 },
        },
    },
    Movement_TP = {},
    DT = { -- Counter set
        Head = {
            { Name = 'Panther Mask +1', Level = 1, Rank = 100 },
            { Name = 'Panther Mask', Level = 1, Rank = 99 },
        },
        Neck = {
            { Name = 'Faith Torque', Level = 1, Rank = 100 },
        },
        Ear1 = {
            { Name = 'Avenger\'s Earring', Level = 1, Rank = 100 },
        },
        Ear2 = {
            { Name = 'Avenger\'s Earring', Level = 1, Rank = 100 },
        },
        Body = {
            { Name = 'Shura Togi +1', Level = 1, Rank = 100, Priority = -20 },
            { Name = 'Shura Togi', Level = 1, Rank = 99, Priority = -20 },
        },
        Hands = {
            { Name = 'Melee Gloves +1', Level = 75, Rank = 100, Priority = 60 },
            { Name = 'Mel. Gloves +1', Level = 75, Rank = 99, Priority = 60 },
            { Name = 'Melee Gloves', Level = 73, Rank = 98, Priority = 60 },
        },
        Ring1 = {
            { Name = 'Sattva Ring', Level = 1, Rank = 99, Priority = 60 },
        },
        Ring2 = {
            { Name = 'Toreador\'s Ring', Level = 1, Rank = 99, Priority = 60 },
        },
        Back = {
            { Name = 'Shadow Mantle', Level = 1, Rank = 99 },
        },
        Waist = {
            { Name = 'Black Belt', Level = 1, Rank = 100 },
        },
        Legs = {
            { Name = 'Temple Hose +1', Level = 74, Rank = 100, Priority = 60 },
            { Name = 'Tpl. Hose +1', Level = 74, Rank = 99, Priority = 60 },
            { Name = 'Temple Hose', Level = 60, Rank = 98, Priority = 60 },
        },
        Feet = {
            { Name = 'Fuma Sune-Ate', Level = 1, Rank = 100, Priority = 60 },
        },
    },
    MDT = {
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
        Hands = {
            { Name = 'Merman\'s Bangles', Level = 1, Rank = 100 },
        },
        Ring1 = {
            { Name = 'Shadow Ring', Level = 1, Rank = 99 },
        },
        Ring2 = {
            { Name = 'Sattva Ring', Level = 1, Rank = 99, Priority = 60 },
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
    Evasion = { -- An alternate Counter set that adds additional survivability at the cost of haste / damage
        Head = {
            { Name = 'Optical Hat', Level = 1, Rank = 99 },
        },
        Neck = {
            { Name = 'Faith Torque', Level = 1, Rank = 100 },
        },
        Ear1 = {
            { Name = 'Brutal Earring', Level = 1, Rank = 99 },
        },
        Ear2 = {
            { Name = 'Avenger\'s Earring', Level = 1, Rank = 100 },
        },
        Body = {
            { Name = 'Scorpion Harness +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Scp. Harness +1', Level = 1, Rank = 99, Priority = 60 },
            { Name = 'Scorpion Harness', Level = 1, Rank = 98, Priority = 60 },
        },
        Hands = {
            { Name = 'Melee Gloves +1', Level = 75, Rank = 100, Priority = 60 },
            { Name = 'Mel. Gloves +1', Level = 75, Rank = 99, Priority = 60 },
            { Name = 'Melee Gloves', Level = 73, Rank = 98, Priority = 60 },
        },
        Ring1 = {
            { Name = 'Sattva Ring', Level = 1, Rank = 99, Priority = 60 },
        },
        Ring2 = {
            { Name = 'Toreador\'s Ring', Level = 1, Rank = 99, Priority = 60 },
        },
        Back = {
            { Name = 'Shadow Mantle', Level = 1, Rank = 99 },
        },
        Waist = {
            { Name = 'Black Belt', Level = 1, Rank = 100 },
        },
        Legs = {
            { Name = 'Temple Hose +1', Level = 74, Rank = 100, Priority = 60 },
            { Name = 'Tpl. Hose +1', Level = 74, Rank = 99, Priority = 60 },
            { Name = 'Temple Hose', Level = 60, Rank = 98, Priority = 60 },
        },
        Feet = {
            { Name = 'Rasetsu Sune-Ate +1', Level = 1, Rank = 100 },
            { Name = 'Rst. Sune-Ate +1', Level = 1, Rank = 99 },
            { Name = 'Rasetsu Sune-Ate', Level = 1, Rank = 98 },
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
        Waist = { -- 8
            { Name = 'Silver Obi +1', Level = 1, Rank = 100 },
            { Name = 'Silver Obi', Level = 1, Rank = 99 },
        },
        Feet = { -- 5
            { Name = 'Mountain Gaiters', Level = 1, Rank = 99 },
        },
    },
    Haste = {
        Head = {
            { Name = 'Panther Mask +1', Level = 1, Rank = 100 },
            { Name = 'Panther Mask', Level = 1, Rank = 99 },
        },
        Waist = {
            { Name = 'Black Belt', Level = 1, Rank = 100 },
        },
        Legs = {
            { Name = 'Byakko\'s Haidate', Level = 1, Rank = 100 },
        },
        Feet = {
            { Name = 'Fuma Sune-Ate', Level = 1, Rank = 100, Priority = 60 },
        },
    },
    TP_LowAcc = {
        Head = {
            { Name = 'Panther Mask +1', Level = 1, Rank = 100 },
            { Name = 'Panther Mask', Level = 1, Rank = 99 },
        },
        Neck = {
            { Name = 'Faith Torque', Level = 1, Rank = 100 },
        },
        Ear1 = {
            { Name = 'Brutal Earring', Level = 1, Rank = 99 },
        },
        Ear2 = {
            { Name = 'Merman\'s Earring', Level = 1, Rank = 99 },
        },
        Body = {
            { Name = 'Kirin\'s Osode', Level = 1, Rank = 100, Priority = 50 },
        },
        Hands = {
            { Name = 'Bandomusha Kote', Level = 1, Rank = 100, Priority = 60 },
        },
        Ring1 = {
            { Name = 'Begrudging Ring', Level = 1, Rank = 100 },
        },
        Ring2 = {
            { Name = 'Toreador\'s Ring', Level = 1, Rank = 99, Priority = 60 },
        },
        Back = {
            { Name = 'Forager\'s Mantle', Level = 1, Rank = 99 },
        },
        Waist = {
            { Name = 'Black Belt', Level = 1, Rank = 100 },
        },
        Legs = {
            { Name = 'Byakko\'s Haidate', Level = 1, Rank = 100 },
        },
        Feet = {
            { Name = 'Fuma Sune-Ate', Level = 1, Rank = 100, Priority = 60 },
        },
    },
    TP_Aftermath = {},
    TP_Mjollnir_Haste = {
        Head = {
            { Name = 'Maat\'s Cap', Level = 1, Rank = 100 },
        },
    },
    TP_HighAcc = {
        Head = {
            { Name = 'Optical Hat', Level = 1, Rank = 99 },
        },
        Neck = {
            { Name = 'Peacock Amulet', Level = 1, Rank = 100 },
        },
        Body = {
            { Name = 'Shura Togi +1', Level = 1, Rank = 100, Priority = -20 },
            { Name = 'Shura Togi', Level = 1, Rank = 99, Priority = -20 },
        },
        Hands = {
            { Name = 'Noritsune Kote', Level = 1, Rank = 100 },
        },
        Ring1 = {
            { Name = 'Toreador\'s Ring', Level = 1, Rank = 99, Priority = 60 },
        },
    },
    TP_Focus = {
        Ring1 = {
            { Name = 'Flame Ring', Level = 1, Rank = 100 },
        },
        Ring2 = {
            { Name = 'Triumph Ring', Level = 1, Rank = 100 },
        },
    },
    TP_DRG = {
        Head = {
            { Name = 'Maat\'s Cap', Level = 1, Rank = 100 },
        },
        Ear2 = {
            { Name = 'Wyvern Earring', Level = 1, Rank = 100 },
        },
    },
    TP_DRG_Mjollnir_Haste = {},
    TP_THF = {
        Ear2 = {
            { Name = 'Pilferer\'s Earring', Level = 1, Rank = 100 },
        },
    },
    Weapon_Loadout_1 = {
        Main = {
            { Name = 'Destroyers', Level = 73, Rank = 100 },
        },
        Ammo = {
            { Name = 'Tiphia Sting', Level = 1, Rank = 99, Priority = -20 },
        },
    },
    Weapon_Loadout_2 = {
        Main = {
            { Name = 'Cross-Counters', Level = 50, Rank = 100 },
        },
        Ammo = {
            { Name = 'Tiphia Sting', Level = 1, Rank = 99, Priority = -20 },
        },
    },
    Weapon_Loadout_3 = {
        Main = {
            { Name = 'Faith Baghnakhs', Level = 73, Rank = 100 },
        },
        Ammo = {
            { Name = 'Virtue Stone', Level = 1, Rank = 99 },
        },
    },
    WS = {
        Head = {
            { Name = 'Maat\'s Cap', Level = 1, Rank = 100 },
        },
        Neck = {
            { Name = 'Thunder Gorget', Level = 1, Rank = 100 },
        },
        Ear1 = {
            { Name = 'Brutal Earring', Level = 1, Rank = 99 },
        },
        Ear2 = {
            { Name = 'Merman\'s Earring', Level = 1, Rank = 99 },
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
            { Name = 'Forager\'s Mantle', Level = 1, Rank = 99 },
        },
        Waist = {
            { Name = 'Black Belt', Level = 1, Rank = 100 },
        },
        Legs = {
            { Name = 'Shura Haidate +1', Level = 1, Rank = 100, Priority = -20 },
            { Name = 'Shura Haidate', Level = 1, Rank = 99, Priority = -20 },
        },
        Feet = {
            { Name = 'Shura Sune-Ate +1', Level = 1, Rank = 100, Priority = -20 },
            { Name = 'Shr. Sune-Ate +1', Level = 1, Rank = 99, Priority = -20 },
            { Name = 'Shura Sune-Ate', Level = 1, Rank = 98, Priority = -20 },
        },
    },
    WS_HighAcc = {
        Body = {
            { Name = 'Shura Togi +1', Level = 1, Rank = 100, Priority = -20 },
            { Name = 'Shura Togi', Level = 1, Rank = 99, Priority = -20 },
        },
        Hands = {
            { Name = 'Noritsune Kote', Level = 1, Rank = 100 },
        },
        Ring1 = {
            { Name = 'Toreador\'s Ring', Level = 1, Rank = 99, Priority = 60 },
        },
        Ring2 = {
            { Name = 'Toreador\'s Ring', Level = 1, Rank = 99, Priority = 60 },
        },
    },
    WS_THF = {
        Ear2 = {
            { Name = 'Pilferer\'s Earring', Level = 1, Rank = 100 },
        },
    },
    WS_AsuranFists = {
        Neck = {
            { Name = 'Faith Torque', Level = 1, Rank = 100 },
        },
        Ear1 = {
            { Name = 'Merman\'s Earring', Level = 1, Rank = 99 },
        },
    },
    WS_DragonKick = {},
    WS_HowlingFist = {},
    WS_RagingFists = {},
    WS_FinalHeaven = {},
    Jump = {
        Head = {
            { Name = 'Maat\'s Cap', Level = 1, Rank = 100 },
        },
        Neck = {
            { Name = 'Faith Torque', Level = 1, Rank = 100 },
        },
        Ear1 = {
            { Name = 'Brutal Earring', Level = 1, Rank = 99 },
        },
        Ear2 = {
            { Name = 'Robust Earring', Level = 1, Rank = 100 },
        },
        Body = {
            { Name = 'Kirin\'s Osode', Level = 1, Rank = 100, Priority = 50 },
        },
        Hands = {
            { Name = 'Bandomusha Kote', Level = 1, Rank = 100, Priority = 60 },
        },
        Ring1 = {
            { Name = 'Robust Ring', Level = 1, Rank = 100 },
        },
        Ring2 = {
            { Name = 'Sattva Ring', Level = 1, Rank = 99, Priority = 60 },
        },
        Back = {
            { Name = 'Wyvern Mantle', Level = 1, Rank = 100 },
        },
        Waist = {
            { Name = 'Warwolf Belt', Level = 1, Rank = 100 },
        },
        Legs = {
            { Name = 'Shura Haidate +1', Level = 1, Rank = 100, Priority = -20 },
            { Name = 'Shura Haidate', Level = 1, Rank = 99, Priority = -20 },
        },
        Feet = {
            { Name = 'Dune Boots', Level = 1, Rank = 100 },
        },
    },
    HighJump = {
        Ear2 = {
            { Name = 'Merman\'s Earring', Level = 1, Rank = 99 },
        },
        Body = {
            { Name = 'Shura Togi +1', Level = 1, Rank = 100, Priority = -20 },
            { Name = 'Shura Togi', Level = 1, Rank = 99, Priority = -20 },
        },
        Ring1 = {
            { Name = 'Toreador\'s Ring', Level = 1, Rank = 99, Priority = 60 },
        },
        Ring2 = {
            { Name = 'Toreador\'s Ring', Level = 1, Rank = 99, Priority = 60 },
        },
        Waist = {
            { Name = 'Black Belt', Level = 1, Rank = 100 },
        },
    },
    Chakra = {
        Ammo = {
            { Name = 'Happy Egg', Level = 1, Rank = 100, Priority = 60 },
        },
        Head = {
            { Name = 'Genbu\'s Kabuto', Level = 1, Rank = 100, Priority = 60 },
        },
        Neck = {
            { Name = 'Fortitude Torque', Level = 1, Rank = 100 },
        },
        Ear1 = {
            { Name = 'Robust Earring', Level = 1, Rank = 100 },
        },
        Ear2 = {
            { Name = 'Robust Earring', Level = 1, Rank = 100 },
        },
        Body = {
            { Name = 'Temple Cyclas +1', Level = 74, Rank = 100, Priority = 60 },
            { Name = 'Tpl. Cyclas +1', Level = 74, Rank = 99, Priority = 60 },
            { Name = 'Temple Cyclas', Level = 58, Rank = 98, Priority = 60 },
        },
        Hands = {
            { Name = 'Melee Gloves +1', Level = 75, Rank = 100, Priority = 60 },
            { Name = 'Mel. Gloves +1', Level = 75, Rank = 99, Priority = 60 },
            { Name = 'Melee Gloves', Level = 73, Rank = 98, Priority = 60 },
        },
        Ring1 = {
            { Name = 'Robust Ring', Level = 1, Rank = 100 },
        },
        Ring2 = {
            { Name = 'Sattva Ring', Level = 1, Rank = 99, Priority = 60 },
        },
        Back = {
            { Name = 'Melee Cape', Level = 1, Rank = 100 },
        },
        Waist = {
            { Name = 'Warwolf Belt', Level = 1, Rank = 100 },
        },
        Legs = {
            { Name = 'Mst. Sitabaki +1', Level = 1, Rank = 100 },
            { Name = 'Mst. Sitabaki', Level = 1, Rank = 99 },
        },
        Feet = {
            { Name = 'Power Sandals', Level = 1, Rank = 100 },
            { Name = 'Power sandals', Level = 1, Rank = 99 },
        },
    },
    ChiBlast = {
        Head = {
            { Name = 'Temple Crown +1', Level = 74, Rank = 100, Priority = 60 },
            { Name = 'Tpl. Crown +1', Level = 74, Rank = 99, Priority = 60 },
            { Name = 'Temple Crown', Level = 56, Rank = 98, Priority = 60 },
        },
        Neck = {
            { Name = 'Faith Torque', Level = 1, Rank = 100 },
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
        Back = {
            { Name = 'Melee Cape', Level = 1, Rank = 100 },
        },
        Waist = {
            { Name = 'Reverend Sash', Level = 1, Rank = 100 },
        },
        Legs = {
            { Name = 'Temple Hose +1', Level = 74, Rank = 100, Priority = 60 },
            { Name = 'Tpl. Hose +1', Level = 74, Rank = 99, Priority = 60 },
            { Name = 'Temple Hose', Level = 60, Rank = 98, Priority = 60 },
        },
        Feet = {
            { Name = 'Suzaku\'s Sune-Ate', Level = 1, Rank = 100 },
        },
    },
    Dodge = {
        Feet = {
            { Name = 'Temple Gaiters +1', Level = 74, Rank = 100, Priority = 60 },
            { Name = 'Tpl. Gaiters +1', Level = 74, Rank = 99, Priority = 60 },
            { Name = 'Temple Gaiters', Level = 52, Rank = 98, Priority = 60 },
        },
    },
    Boost = {
        Hands = {
            { Name = 'Temple Gloves +1', Level = 74, Rank = 100, Priority = 60 },
            { Name = 'Tpl. Gloves +1', Level = 74, Rank = 99, Priority = 60 },
            { Name = 'Temple Gloves', Level = 54, Rank = 98, Priority = 60 },
        },
    },
    Focus = {
        Head = {
            { Name = 'Temple Crown +1', Level = 74, Rank = 100, Priority = 60 },
            { Name = 'Tpl. Crown +1', Level = 74, Rank = 99, Priority = 60 },
            { Name = 'Temple Crown', Level = 56, Rank = 98, Priority = 60 },
        },
    },
    Counterstance = {
        Feet = {
            { Name = 'Melee Gaiters +1', Level = 75, Rank = 100, Priority = 60 },
            { Name = 'Mel. Gaiters +1', Level = 75, Rank = 99, Priority = 60 },
            { Name = 'Melee Gaiters', Level = 71, Rank = 98, Priority = 60 },
        },
    },
    HundredFists = {
        Head = {
            { Name = 'Maat\'s Cap', Level = 1, Rank = 100 },
        },
        Neck = {
            { Name = 'Faith Torque', Level = 1, Rank = 100 },
        },
        Ear1 = {
            { Name = 'Brutal Earring', Level = 1, Rank = 99 },
        },
        Ear2 = {
            { Name = 'Merman\'s Earring', Level = 1, Rank = 99 },
        },
        Body = {
            { Name = 'Shura Togi +1', Level = 1, Rank = 100, Priority = -20 },
            { Name = 'Shura Togi', Level = 1, Rank = 99, Priority = -20 },
        },
        Hands = {
            { Name = 'Bandomusha Kote', Level = 1, Rank = 100, Priority = 60 },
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
            { Name = 'Black Belt', Level = 1, Rank = 100 },
        },
        Legs = {
            { Name = 'Shura Haidate +1', Level = 1, Rank = 100, Priority = -20 },
            { Name = 'Shura Haidate', Level = 1, Rank = 99, Priority = -20 },
        },
        Feet = {
            { Name = 'Dune Boots', Level = 1, Rank = 100 },
        },
    },
    HundredFists_Focus = {
        Ring1 = {
            { Name = 'Flame Ring', Level = 1, Rank = 100 },
        },
        Ring2 = {
            { Name = 'Triumph Ring', Level = 1, Rank = 100 },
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
            { Name = 'Pigeon Earring +1', Level = 1, Rank = 100, Priority = 60 },
            { Name = 'Pigeon Earring', Level = 1, Rank = 99, Priority = 60 },
        },
        Body = {
            { Name = 'Melee Cyclas +1', Level = 75, Rank = 100, Priority = 60 },
            { Name = 'Mel. Cyclas +1', Level = 75, Rank = 99, Priority = 60 },
            { Name = 'Melee Cyclas', Level = 74, Rank = 98, Priority = 60 },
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
            { Name = 'Temple Hose +1', Level = 74, Rank = 100, Priority = 60 },
            { Name = 'Tpl. Hose +1', Level = 74, Rank = 99, Priority = 60 },
            { Name = 'Temple Hose', Level = 60, Rank = 98, Priority = 60 },
        },
        Feet = {
            { Name = 'Melee Gaiters +1', Level = 75, Rank = 100, Priority = 60 },
            { Name = 'Mel. Gaiters +1', Level = 75, Rank = 99, Priority = 60 },
            { Name = 'Melee Gaiters', Level = 71, Rank = 98, Priority = 60 },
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
    -- AshitaCore:GetChatManager():QueueCommand(1, '/macro book 1')
    -- AshitaCore:GetChatManager():QueueCommand(1, '/macro set 1')
end

--[[
--------------------------------
Everything below can be ignored.
--------------------------------
]]

gcmelee = gFunc.LoadFile('common\\gcmelee.lua')

sets.kampfer_ring = kampfer_ring
sets.kampfer_earring = kampfer_earring
sets.shadow_mantle = shadow_mantle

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

-- Without /NIN you can't dual wield, so skip 1h weapons in Sub (MNK normally has no 1h weapon in Sub)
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

profile.HandleAbility = function()
    RefreshTierSets()
    gcmelee.DoAbility()

    local action = gData.GetAction()
    if (action.Name == 'Chi Blast') then
        gFunc.EquipSet(sets.ChiBlast)
    elseif (action.Name == 'Chakra') then
        gFunc.EquipSet(sets.Chakra)
        local environment = gData.GetEnvironment()
        if (environment.DayElement == 'Dark') then
            gFunc.EquipSet('shadow_mantle')
        end
    elseif (action.Name == 'Dodge') then
        gFunc.EquipSet(sets.Dodge)
    elseif (action.Name == 'Boost') then
        gFunc.EquipSet(sets.Boost)
    elseif (action.Name == 'Focus') then
        gFunc.EquipSet(sets.Focus)
    elseif (action.Name == 'Counterstance') then
        gFunc.EquipSet(sets.Counterstance)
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
    gcmelee.DoWS()

    local player = gData.GetPlayer()
    if (player.SubJob == 'THF') then
        gFunc.EquipSet(sets.WS_THF)
    end

    gcmelee.DoFenrirsEarring()

    local action = gData.GetAction()
    if (action.Name == 'Asuran Fists') then
        gFunc.EquipSet(sets.WS_AsuranFists)
    elseif (action.Name == 'Dragon Kick') then
        gFunc.EquipSet(sets.WS_DragonKick)
    elseif (action.Name == 'Howling Fist') then
        gFunc.EquipSet(sets.WS_HowlingFist)
    elseif (action.Name == 'Raging Fists') then
        gFunc.EquipSet(sets.WS_RagingFists)
    elseif (action.Name == 'Final Heaven') then
        gFunc.EquipSet(sets.WS_FinalHeaven)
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
    local focus = gData.GetBuffCount('Focus')
    local hundredFists = gData.GetBuffCount('Hundred Fists')

    if (focus == 1 and gcdisplay.IdleSet == 'LowAcc') then
        gFunc.EquipSet(sets.TP_Focus)
    end

    if (player.Status == 'Engaged') then
        if (player.SubJob == 'DRG') then
            gFunc.EquipSet(sets.TP_DRG)
            local mjollnirHaste = gData.GetBuffCount(580) > 0 -- Horizon Mjollnir Haste Buff
            if mjollnirHaste then
                gFunc.EquipSet(sets.TP_DRG_Mjollnir_Haste)
            end
        elseif (player.SubJob == 'THF') then
            gFunc.EquipSet(sets.TP_THF)
        end
    end

    if (hundredFists == 1) then
        gFunc.EquipSet(sets.HundredFists)
        if (focus == 1 and gcdisplay.IdleSet == 'LowAcc') then
            gFunc.EquipSet(sets.HundredFists_Focus)
        end
    end

    gcmelee.DoDefaultOverride()

    if (gcdisplay.IdleSet == 'DT') then
        if (player.HPP <= 75 and player.TP <= 1000) then
            gFunc.EquipSet('kampfer_ring')
        end
        if (player.HPP <= 25 and player.TP <= 1000) then
            gFunc.EquipSet('kampfer_earring')
        end
    end

    -- Re-apply last so nothing above can replace them:
    --  * Neck/Ear2 in normal idle
    --  * level-based Main while below weapon_override_below_level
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

    -- DoMidcast re-applies Weapon_Loadout_N; keep the level-based weapon below the threshold.
    local myLevel = AshitaCore:GetMemoryManager():GetPlayer():GetMainJobLevel()
    gFunc.EquipSet(GetLevelWeaponSet(myLevel))
end

return profile
