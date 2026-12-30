# Changelog

## v1.0.0

- First official release

## v1.0.1

- BST - Fix dependency errors

## v1.1.0

- THF - Add Bloody Bolt Handling
- THF - Add TH on /ra
- THF - Fix an issue with TAWS / SATAWS potentially not equipping AF+1 hands
- DRG - Add Warlock Mantle
- RDM - Allow RDM +MS while engaged
- BLM - Fix /mode m.acc equipment priorities
- gcmage - Add republic_gold_medal
- gcmelee - Add fenrirs_earring
- shorterhand - Add tonko handling (/i me will use tonko)
- Breaking Change - Removed custom keybinds (users should do this in scripts or per lua themselves)
- Breaking Change - Variable sorcerors_tonban in gcmage.lua changed to string to allow +1
- Breaking Change - Add ConserveMP set to all Mage jobs.

## v1.1.1

- BLM - Fix shorterhand not registering RDM spells

## v1.1.2

- THF - Add TP_NIN and Fix timing edge cases for SATA

## v1.1.3

- BST - Add TP_NIN
- WHM - Add TP Lock identical to RDM
- BRD - Add TP Lock identical to RDM

## v1.1.4

- PLD - Use Haste set over Hate when Sentinel is active

## v1.1.5

- RNG - Added additional protection for using up special ammo for Unlimited shot
- BLM - Fixed Republic Circlet logic
- BLM - Add Opuntia Hoop logic
- Breaking Change - PLD - Change cover to use a set

## v1.1.6

- Defaulting to not using shorterhand as shorthand config can do 99% of the same thing

### v1.2.0

- Stripped Shorterhand entirely in favour of using shorthand and aliases out of box

### v1.2.1

- Removed unused files and FallbackSub set which has been deprecated for quite a while but never removed from the job luas

### v1.2.2

- Breaking Change - PLD - Add missing valor_surcoat variable - How has no one told me this is missing until now...
- PLD - Add Cure set

### v1.2.3

- PLD - Prevent Chivalry from swapping gear at all to ensure TP is not lost on usage
- RDM/BLM - Fix Master Caster Bracelet usage on stat insensitive debuffs

### v1.2.4

- RNG - Fix syntax errors on print lines

### v1.2.5

- Fix some collisions in shorthand causing commands such as /item to not work
- Fix /lag command which was never actually tested until now

### v1.2.6

- Breaking Change - PLD - Added Rampart set and removed superfluous booleans for Cover and Rampart
- SMN - Added Carbuncles Cuffs and Evokers Boots vars for Precast
- MNK - Added Hundred Fists set
- Fix /dps toggling
- Add /mode for dps jobs

### v1.2.7

- RNG - Add preshot set for RNG
- All DD - Fixed Fenrir's Earring for Idle Handling

### v1.2.8
- All DD - Fixed Fenrir's Earring - Added WS Handling
- WHM - Add Cure V set for WHM
- Add all races custom purgonurgo warp tunic

### v1.2.9
- BLM - Add explicit Stun set

### v1.2.10
- SMN - Add additional sets for Magical, Hybrid and Physical BPs

### v1.2.11
- All Jobs - Delay equipping resting gear for 16 seconds to maximize regen / refresh type effects
- DRK - Fix bugs

### v1.2.12
- BLM - Automatically disable Yellow set when weakened
- THF - Add set for Hide

### v1.3.0
- Add horizonmode. To be perfectly Horizon legal using the Horizon Mode setting in LuAshitacast, you can use this alias to manually trigger HandleDefault logic instead.

### v1.3.2
- Add Engaged check to TP_NIN for BST and THF
- BRD - Change Sing_Default to actually be used as the base set for all songs
- BRD - Use Sing_Buff set on Ballads, Mazurka and Paeon as a base set
- BRD - Add explicit Large and Small Ballad sets
- BRD - Add explicit Large and Small Horde Lullaby sets
- BRD - Add /srecast toggle

### v1.3.3
- WHM - Add Medicine Ring

### v1.3.4
- WAR - Implements the job

### v1.3.5
- Fix the conquest packet being sent on Horizon that causes it to constantly poll until you zone or check status menu

### v1.3.6
- Fix Stun set behaviour

### v1.3.7
- Adds an additional set and toggle for BLM for HNMs

### v1.3.8
- Fix fenrirs earring logic

### v1.3.9
- Add StunACC set for RDM

### v1.3.10
- Fix bug on mage melee attempting to use fenrirs earring

### v1.3.11
- BRD - Split BRD Mazurka and Paeon sets
- PLD - Add Cure 3 HP Up Set

### v1.3.12
- BST - Add Call Beast set
- BRD - Update song spellcasting time
- BLM - Fix Aspir and Diabolos Ring logic

### v1.3.13
- Update HP thresholds on max mp sets
- PLD - Add Arco de Velocidad logic
- BLM - Remove flooring on Yellow set logic (i.e. makes it slightly more accurate)
- Alter Melee Job SIRD priority order to prioritize MDT and Elemental Resist sets
- BST / MNK - Fix Muscle Belt logic
- WAR - Add SAM set for Attila's Earring
- NIN - Tidy up Tables
- MNK - Add regen gear

### v1.3.14
- WAR - Adds Aggressor logic
- BRD - Fixes the bug with BRD always using singing gear on all spells

### v1.3.15
- PLD - Add warlock cape handling if /rdm
- NIN - Add elemental obis, basic ranged set, some additional night time evasion item handling
- NIN - Added Dark Magic for NIN. Changes NIN to always swap to staves if possible
- BLM - Added YellowHNM set for BLM

### v1.3.16
- BRD - Fix fight disabling Range slot
- Mages - Use obis when in accuracy mode when appropriate
- NIN - Use obis for spells

### v1.3.17
- BLM - Remove elemental resist sets equipping opuntia ring
- DRG - Use DT set when below Healing Breath HP threshold when /mage and fix pdt/mdt/resist set priority
- DRK - Fix 2H Zerg set logic
- MNK - Fix default gear priority logic
- PLD - Fix Parade and Hercules Ring logic

### v1.3.18
- Mages - Add Fenrir's Earring to WHM, BRD and RDM
- BRD - Fix broken file that was broken in 1.3.17 due to merge
- MNK - Fix spam flickering between equips when using regen gear with +hp idle gear

### v1.3.19
- DRG - Fix weakened check on DRG DT

### v1.3.20
- RDM - Add Evisceration WS set
- Mages - Allow max mp sets to be used when in /fight mode if not engaged
- Mages - Remove max mp buffer values (better accuracy on swapping to max mp gear)
- Mages - Add Rep.Gold Medal to resting max mp logic
- THF - Make TH only override while engaged. Make TH equip on ability use

### v1.3.21
- Melee - Allow switching to Kite set when moving and engaged
- All Jobs - Allow switching to Kite set when moving and engaged with Evasion set
- DRK - Fix missing obi tables for spellcasting
- RDM - Add HQ Blue Cotehardie behaviour
- Removes background from UI Display, Switches Font and Colour to better match HXUI
- RDM - Add a DRK SJ MP constant for convenience

### v1.3.22
- BRD - Add a set for HP Down that equips before Precast for songs
- DRK - Add tanking logic
- WHM - Fix order on precast to fix cure clogs
- THF - Add TH set to magic

### v1.3.23
- DRK - Fix Dark Magic Obi usage
- Mages - Fix Dark and Light Obi usage
- NIN - Re-Add tp lock to NIN (will still lock range and ammo slots)
- NIN - Add DT set behaviour to idle sets
- Renamed dark_and_abyssal_earrings variable
- Add Group 2 Merit Spells

### v1.3.24
- Add Handling for Nil player.MainJob() on initial load
- Mages - Add ConserveMP set usage to MaxMP sets when below 95% MP

### v1.3.25
- Fix Faulty Logic for IdleDT set for NIN that was causing spam on DD jobs
- PLD - Add Shadow Mantle for Rampart

### v1.3.26
- PLD/RDM - Switch Cure Cheats to ForceEquipSet for marginally better performance
- RNG - Fix Unlimited Shot logic

### v1.3.27
- NIN - Fixes idle set usage
- WHM - Prevents usage of Master Caster Brc. as WHM have relic hands

### v1.3.28
- PLD - Adds a delay to cure cheating to minimize the cure window. This comes at the expense of 1 second of SIRD gear.
- BLM - Fixes weakness check when nuking with yellow set and disables sorc ring automatically if weakened
- WHM - Adds Barspell set for Cleric's Pantaloons etc.

### v1.3.29
- DRG - Adds a non-mage breath set
- Melee - Adds cast delay handling for Hasso and Seigan
- DRK - Adds fenrir's stone

### v1.3.30
- BLM - Implements /extra command toggle, NukeExtra and StoneskinExtra sets to be able to nuke with a max mp-ish set.

### v1.3.31
- WHM - Add Virology Ring

### v1.4.0
- WHM - Implements a Yellow toggle for Medicine Ring
- WHM - Implements Mjollnir / Asklepios
- WHM/RDM/BRD - Implements TP LowAcc and HighAcc sets
- All Jobs - Implements a Mjollnir Haste Buff set
- RNG - Changes Ranged_ATK set to EagleEyeShot and actually implements Ranged_ATK as a toggle to change midshot equipment
- NIN - Adds Nuke Accuracy modes
- PLD - Add Divine Magic set
- All Melee - Adds WS_HighAcc set
- DRG - Implements accuracy modes for jumps

### v1.4.1
- WHM - Fixed Virology Ring typo

### v1.4.2
- BRD - Updated Preludes to 4000 because Horizon can't get their client DATs right still...
- SMN - Remove pointless toggles from SMN

### v1.4.3
- PLD - Make Enfeebling and Enhancing spells not equip enmity set

### v1.4.4
- THF - Implements auto TH tracking

### v1.4.5
- Melee - Fixed broken Precast

### v1.4.6
- NIN - Add Warlock Mantle
- NIN - Use Shinobi Ring on casts by default (primarily for Utsusemi)
- SMN - Fix Light Spirit using carbuncle gear
- SMN - Implements TP modes for SMN
- SMN - Implements an optional Perpetuation set for Penance Robe

### v1.4.7
- BRD - Allow Ranged swaps for melee (Horizon+)
- NIN - Add Koga Tekko +1 to utsusemi / default casting gear
- SMN - Keep Carbuncle's Cuffs / Evoker's Boots equipped on midcast due to Horizon wonkiness with spirits
- MNK - Fix Kampfer Ring / Earring usage from being overridden by DT set

### v1.4.8
- PLD - Fix Enhancing Magic set usage
- NIN - Add Enhancing / Cure set
- THF - Add nil check for /ra when not using bows / xbow

### v1.4.9
- WHM - Use Cure5 set for Curaga IV
- THF - Fix behaviour of automatic TH tagging
- Mages - Blink on Ability use with displayhead

### v1.4.10
- DRK - Fix Tanking Sets
- PLD - Remove /lock calls out of Shield Bash
- Increases interim set buffer times to 0.4s from 0.25s for higher consistency in lagged zones
- BRD - Remove Minstrel's Earring

### v1.4.11
- Fixed Mandragora Suit

### v1.4.12
- DRK / NIN / PLD - Fixed ordering on tanking sets vs /dps mode
- PLD - Fixed /lag cure cheat timing
- THF - Changed AutoTH toggles to have capitalization

### v1.4.13
- SMN - Only use carbuncle's mitts on spirits if both era+ items are owned

### v1.4.14
- RDM/WHM/SMN/BRD - Updates how TP commands and mechanics works. See README or notes.

### v1.4.15
- Fixes broken /lock and /locktp logic in v1.4.14

### v1.4.16
- Adds obi usage to divine magic and fixes weather vs day checking for healing magic

### v1.5.0
- Renames or moves some of the core common files: gcdisplayrag.lua, gcincluderag.lua, actionpacket.lua, changelog.
- Shortens timers between forceEquips for Cure Cheats on RDM, PLD, and Yellow set equip on BLM.

### v1.5.1
- BLM - Add MBHNM set for nuking with a choice of magic burst gear vs -enmity on HNMs.
- NIN - Add Flash for /PLD.
- PLD - Force PLD to always just use Hate > Haste > Hate_Flash sets on Flash.

### v1.5.2
- THF - Add Mst.Cst. Bracelets for Evasion set.
- RDM/WHM/SMN/BRD - Re-Add idling in Idle / IdleALT sets if not engaged but in TP modes.

### v1.5.3
- RDM/WHM/SMN/BRD - Allow weapons to be equipped correctly for tp modes.

### v1.5.4
- THF - Fix Mst.Cst. Mitts usage on THF
- Melee - Fix broken Movement set usage

### v1.5.5
- Melee - Add Aftermath set
- Melee - Adjust TP set hierarchy to follow top down equipment evaluation

### v1.5.6
- BST - Add /pet command to cycle through pets
- THF - Add /ammo command to cycle through bolt types and /bolt commands to go immediately to a specific bolt

### v1.5.7
- THF - Prefixes bolt commands with 'a' as /sleep is used by ashita.

### v1.5.8
- BLM - Implements StoneskinExtra and PhalanxExtra logic that was meant to already have been added in v1.3.30.

### v1.5.9
- BRD - Default SleepRecast toggle on BRD to true.
- BRD - Split out Requiem and Finale sets.
- BRD - Add explicit Etude and Minne sets.

### v1.5.10
- Mages - Only use Diabolos' Pole on BLM
- BRD - Rename Sing_SleepRecast to Sing_Recast
- BRD - Force usage of Haste and Sing_Recast sets on stat insensitive songs Ballad and Hymnus

### v1.5.11
- THF - Implements idealized WS for THF explicitly alongside gear examples

### v1.5.12
- BST - Change /pet command to /nextpet

### v1.5.13
- Conquest - Adds missing Boyahda Tree entry to region map

### v1.5.14
- BLM/SMN - Adds Claustrum to gcmage
- All Jobs - Adds a var to gcinclude-rag to /displayhead on every job ability use

### v1.5.15
- WHM - Use Banish set when casting Cures on Mobs or Holy
- WHM - Adds Republic Circlet

### v1.5.16
- RDM - Fix Evisceration set name typo
- THF - Adds a WS_SA set
- Updates / clarifies some set comments

### v1.5.17
- BLM - Add Magic Accuracy Mode and HNM checks to Republic Circlet usage
- All Mages - Add Uggalepih Pendant usage for Banish / Holy / Cure Nukes
- All Mages - Adds a Banish set for use with Banish or Cure Nukes
- All Mages - Adds Warlock's Mantle to everything
- BRD - Fixes equip ordering of BRD Precast vs Precast_Songs set

### v2.0.0
- MNK - Remove SJ_THF set usage from WS usage
- DRK - Fix Obi usage
- Melee - Adds Weapon Loadout functionality /weapon or /wl
- NIN - Adds a toggle to prevent staff usage on spellcast /staff
- Overhauls every single conditional item across all files to allow for easier Level Sync and Packer validate support

### v2.0.1
- Mages - Defaults SJ Idle Max MP values to /NIN for all other undefined jobs

### v2.0.2
- Mages - (Except for BLM) Implements Weapon Loadouts /weapon or /wl
- All Jobs - Removes /locktp as this should no longer be required for any use case
- WHM - Adds Hate toggle. C5 does not use Hate set

### v2.0.3
- DRK - Add TP_Aftermath_Mjollnir_Haste set to support scenarios where both haste buffs are active

### v2.0.4
- RNG - Add better support for Yoichi
- RNG - Add better special ammo protection
- WHM - Fix broken Cure Clogs / Ruckes Rungs from 2.0.0

### v2.0.5
- Melee - removes the None weapon loadout in favour of just always using these as if they are unpopulated, it works the same way anyway.

### v2.0.6
- SMN - Fixes broken bahamut's staff errors
- SMN - Implements automatic Conjurer's Ring usage
- RDM - Implements automatic Fencer's Ring usage
- All Jobs - Implements a horizon_safe_mode setting to disable potentially contentious automation

### v2.0.7
- BLM - Implements far more optimal Yellow set usage by removing the SIRD vulnerability if HP is already below threshold and more accurately selecting exact HP decrement amounts
- WHM - Fixes /lag TP set and Yellow set interaction

### v2.0.8
- Melee - Adds regen gear support to all melee jobs
- All Jobs - Adds a i_can_read_and_follow_instructions_test boolean setting to gcmage.lua, gcmelee.lua, and gcinclude-rag.lua. Set these to true to disable message spam

### v2.0.9
- THF - Add HP Down set for steal

### v2.0.10
- Mages - Use Enhancing set for sneak / invisible

### v2.0.11
- BLM - Implements BLM sorceror's earring logic
- All Jobs - Implements Movement_TP set to better differentiate movement sets when idle vs engaged
- Mages - Implements /tptoggle command to allow single button toggling between last TP set and Off

### v2.0.12
- RNG - Implements fenrirs earring
- RNG - Implements fire ring
- RNG - Implements WS modifier sets for different accuracy levels on WS
- RNG - Implements Sam SubJob set on WS for Store TP

### v2.0.13
- Mages - Adds a variable (use_staves_for_elemental_debuffs) to allow staves or claustrum to be used for elemental debuffs (DoTs)
- BRD - Prevents ConserveMP set from ever being used for Songs
- WHM - Adds a Benediction set for max -enmity on usage
- WHM - Adds a variable (cureCastMeritValue) for merits
- SMN - Uses both Evokers Boots and Carbuncles Cuffs for spirits since Horizon's "rebase" should fix this
- SMN - Only use BP_Delay on Blood Pact type job abilities

### v2.0.14
- Melee - Still uses the DT set for default interim casts of spells but strips any weapons etc. to prevent TP loss. Utsusemi casts etc. still use SIRD.
- Rebase client takes significantly longer to make job info available to luashitacast resulting in some toggles not being available on initial character log in. This update retries fetching job information until it succeeds to fix this.

### v2.0.15
- Melee - Fixes issues with muscle_belt, presidential hairpin, and dream ribbon implementation

### v2.0.16
- WHM - Fixes Yellow set behaviour (medicine ring) from throwing errors.

### v2.0.17
- SMN - Adds a BP_Healing set if -enmity desired for Healing Ruby etc.
- WHM - Adds config options to enable correct usage of medicine ring when in max mp set.
- BST, THF, WAR, Mages - Fixes TP_NIN set behaviour so that TP_NIN is only equipped if the offhand (Sub) is a 1h weapon.
                       - In the case of WAR, removes DW entirely to automate this behaviour and renames the SAM set to TP_SAM for consistency.

### v2.0.18
- WHM - Fixes virology ring usage when at max Idle mp similar to medicine ring.
- Mages  / BST (Gaudy Harness) - Optimizes override sets e.g. FireRes etc. to take priority over similar to Melee jobs
- BRD - Implements Gaudy Harness
- NIN - Implements Bat Earrings (gated via horizon_safe_mode)

### v2.0.19
- THF - Fixes Auto-TH for abilities and ranged attacks after Horizon -> LSB rebase

### v2.0.20
- THF - Adds a None ranged attack set for use where no xbow ranged attacks are expected to be used. e.g. Bomb Core

### v2.1.0
- All Jobs - Implements ranged attacks. A preshot set is provided as well but has no utility without access to Snapshot equipment ToAU+

### v2.1.1
- Mages - Fixes an issue with using staves in TP mode and losing TP when above max mp vals
- SMN - Fix Conjurer's Ring to not truncate HP when pet is not summoned
- RDM - Implements /fring toggle for RDM Fencer's Ring. The previous fencersRingForced boolean value is used as the default starting value
- SMN - Implements /cring toggle for SMN Conjurer's Ring. The previous conjurersRingForced boolean value is used as the default starting value
- All Jobs - Implements a Vile Elixir set.

### v2.1.2
- Mages - Removes checks on Elemental Obis for negative days / weather as these don't exist on LSB
- BLM - Adds a check for Claustrum and Double Weather + Day for Sorcerer's Tonban
- NIN - Adds Shinobi Ring functionality similar to Fencer's / Conjurer's Ring

### v2.1.3
- Reverts v2.0.10 where the Enhancing set is used for sneak / invisible
- Updates Documentation, particularly to include notes on correct set composition
- Allows argument passing to /tp on mages to allow switching between tp modes while not dumping TP

### v2.1.4
- Fixed mage /ra implementation to ignore ranged slots while still using interim equip sets

### v2.1.5
- NIN - Adds a /bat toggle for bat earrings if using horizon_safe_mode
- SMN - Improves BP set granularity for some Horizon-specific gear and Garuda
- THF - Rearranges bolt cycle so that default is "None"
- Melee - Fixes Ranged attacks so that override sets on interim will not disrupt ranged attacks

### v2.1.6
- NIN - Adds Ninja Kyahan purely for movement
- NIN - Adds Blue Cotehardie for /RDM /WHM /DRK /PLD

### v2.1.7
- NIN - Adds Koga Kyahan for WS

### v2.1.8
- PLD / NIN / DRK - Tinkers with priority of IdleDT / IdleAltDT sets so that these will equip with highest priority. DRK will only equip it if the /hate toggle is enabled
- Fixes Poison etc. to use max enfeebling skill

### v2.1.9
- Mages - Uses staves for Elemental DOTs always unless BLM regardless of use_staves_for_elemental_debuffs
- NIN - Adds Resentment Cape
- NIN / THF - Adds Wind Ring

### v2.1.10
- SMN - Adds a set specifically for spirit perpetuation to allow skill maximisation while idle with spirits active
- Adds a few items to lockable / sticky equipment list (Primarily HELM/Fishing) as well as logic to prevent unusable items that are on cooldown from sticking
- Removes /warpme command to force people to actually do it correctly via /exec script and stop providing a bad example on how to accomplish this
- MNK - Adds Shadow Mantle for Chakra
- WHM/SMN - Adds Medicine / Conjurer's Earring set logic

### v2.1.11
- WHM - Fix Ruckes Rung swapping due to Regen set on TP modes on WHM
- All Mages - Causes Hate toggle to not equip correct staves for Hate spells in lieu of just equipping whatever is defined in the Hate set

### v2.1.12
- All Mages - Removes the fairly redundant / duplicated Casting set to just use SIRD for both purposes.
- All Mages - Adds a SIRD_NIN set for dual Hermit's / Eremite's Wand usage while /NIN
- BST - Adds Reward_Status sets for KO vs AF/Relic optimization
- Adds a setting to default stylist to allowing blinks on self

### v2.1.13
- Adds an additional override side for the purposes of any special sets such as a MNK Counter set, a DRK Zerg set, Virtue Stone sets, HELM/Fishing/Crafting sets, as it will simply override your default idle / TP gear.
- Note that any unused resistance set or evasion set can be used similarly and this functions identically.

### v2.2.0
- THF - Adds Cyclone and additional SA/TA WS handling
- Mages - Equips SIRD set on Aquaveil casts instead of Haste / ConserveMP
- SAM - Adds missing WS sets. Adds 2H WS set handling.
- Mages - Fix DTNight to compose over DT
- Melee - Fix interim sets to respect weapon loadouts
- NIN - Add Cure 3 cheat sets
- THF - Adds exclusion to Fight for auto-TH when /BST
- NIN / PLD - Adds Stoneskin set
- SAM - Adds a rudimentary Namas Arrow ammo prevention implementation if Yoichi is used with Amano
- SAM - Rename Meditate and Warding Circle functionality
- SAM - Add Jump sets
- NIN - Tweaks some default base sets to use Hate. e.g. Cure
- NIN - Add Drain and Aspir set
- WAR - Adds WS sets
- WAR - Adds rudimentary tracking for Raging Rush + Atilla's Earring when /SAM with Rajas
- WAR - Adds Unicorn Legging handling
- Conquest - Adds Temenos and Apollyon to beastman zones so OOR equipment works
- Mages - Adds a stun set to every mage
- BLM - Causes an early exit on NukeExtra for reliability. i.e. does not use Sorc Ring etc.
- Adds support for debuff and opo-opo necklace gated by a boolean to prevent usage on servers that do not allow them
- THF - Adds a set for Bully for god knows what reason. Potentially claiming with +enmity items.
- NIN - Use conditional evasion gear on idle
- MNK - Refactor equipment into JAs for clarity
- NIN - Allow TP_Aftermath to re-apply to work with how weapon loadouts are intended to be used
- MNK - Add a focus set modifier for hundred fists used if in LowAcc mode
- WAR - Add Jump for /DRG
- All Jobs - Moves resentment cape to gcinclude-rag.lua
- All Mages - Removes redundant Divine sets
- WHM - Adds Hate_Flash and Support_Flash as separate sets
- PLD - Renames Hate_Flash to Flash as set naming does not indicate actual hierarchy
- Melee - Add weapon loadout equip to midcast (primarily for PLD and capricorn staff)
- Adds argument passing to /weapon and /wl commands
- SMN - Fixes spirit usage for Horizon where the only thing that affects CD is BP usage

### v3.0.0
- Add /gcdisplay command to allow toggling of the visibility of the UI component
- SMN - Shifts Horizon specific summoning magic cast time equipment into Precast_Summoning for clarity
- Melee - Fixes tanking mode interim sets to ignore weapon loadouts
- DRK - Adds relevant Haste sets for tanking
- DRK - Adds relevant WS sets
- All Jobs - Adds a fallback to set mid delay to 0 if ranged attack sets are unpopulated and prints an error message.
- DRK - Fix priorities on enmity generation for tanking
- DRG - Rename sets for consistency and to indicate inheritance
- DRG - Add 2hr TP sets
- RNG - Fixes fenrir's earring usage.
- RNG - Re-organizes ranged accuracy / attack priorities to match the power / potency -> accuracy modifier paradigm used by all other jobs in these profiles.
- RNG - Adds a HNM toggle
- DRK / RNG - Adds Jump and High Jump sets
- DRK / DRG - Adds DRG or THF SJ TP sets
- Mages - Removes DTNight set except for RDM as this has no functional use.
- Moves the UI element base variables to the top of the gcdisplay file for idiots that are unable to just locate it 10 lines down.
- Melee - Adds /sethp and related commands to allow control over regen HP values without reloading profiles
- DRG - Remove redundant breath set and rename BreathBonus to HealingBreath_SteadyWing_SpiritLink
- DRG - Remove pointless super jump set

## v3.0.1
- BRD - Adds haste and recast gear to finale
- All Jobs - Weapon Loadout cycling via /wl or /weapon with no argument was broken in 3.0.0 and probably 2.2.0. This fixes it and also makes it a visible UI element. The UI element is hidden when TP mode is Off for mages
- RNG - Add ammo protection to Shadowbind

## v3.0.2
- RNG - Fix Weapon Loadouts to be equipped on ranged attacks

## v3.0.3
- SMN / DRG / BST - Implements a rudimentary delay for pet actions to allow for more defensive or offensive gearing while BPs / Breaths / Readies are executing
- SMN / BLM - Fixes claustrum to be used for hMP when resting for IdleMaxMP set

## v3.0.4
- Mages - Use sneak and invis gear on all casts regardless of target due to private servers failing to implement these correctly
- PLD - Adds a Haste_Double_March set
- DRK - Add Diabolos' Ring and Mst.Cst. Bracelets
- NIN - Add Diabolos' Ring
- Mages - Adjust Diabolos' Ring usage on Aspir upwards to 60% from 50%
- NIN - Split Drain and Aspir sets to allow aspir to be used purely for hate
- RDM / THF - Add Uggalepih Pendant for Cyclone
- All Jobs - Adds a LightningRes_NoBarthunder set that is equipped when barthunder is not active for usage of items such as Dream Ribbon or Arete del Sol

## v3.0.5
- All Jobs - Adds a LightningRes_WithBarthunderCarol set that is equipped if barthunder and carol are active for usage of items such as Dream Ribbon or Arete del Sol
- Melee - Adds Mjollnir Haste sets for TP_DRG sets or DRK Aftermath
- Melee - Adds WS_THF sets

## v3.1.0
- DRK - Renames the use_chaos_burgeonet_for_tp_during_souleater variable to use_souleater_set_for_tp
- RNG - Changes special_ammo to a table to allow multiple different weapon types to be supported within a single lua
- RDM / WHM - Implements a gated /extra and /mb command
- Fixes debuff or cancel functionality targeting for sneak

## v3.1.1
- BRD - Adds nightingale and troubadour checks for song casting speed
- Fixes conquest to return correct values for non-CoP areas and not use outside of control conquest items
- Suppresses attempts to equip weapon loadouts on initial game load until cycles are populated

## v3.1.2
- PLD - Adds a Flash_Double_March set for haste optimization
- Adds a placeholder BLU / COR / PUP file so that job changes to these jobs and back to other jobs will work without issues.

## v3.1.3
- All Mages - Adds Diabolos Ring for Bio under 85% MP
- All Jobs - Adds a Weapon Bash set for usage when /DRK
- Implements a rudimentary helper function on gcinclude for assault zone lookup. Storm Crackows are implemented as an example usage
- Adds a check for signet/sanction/sigil for conquest items

## v3.2.0 (levelsync-tiers v1)
- All Jobs - Every item slot in every set is now a ranked list ({ Name, Level, Rank, Priority }) in the NIN / BST format. Best tier first (HQ3 > HQ2 > HQ1 > NQ); the first entry that you own, are high enough level for and can wear on this job wins.
- All Jobs - Level sync: Idle_Priority (and IdleALT_Priority) level ladders, weapon_override_below_level, GetLevelIdle / GetLevelWeaponSet, RefreshTierSets at the top of every Handle* function and on load.
- All Jobs - Each converted file starts with the marker line `-- levelsync-tiers v1 (2026-12-15)`. BLU / COR / PUP are still placeholders and only get the engine.
- BLM-advanced - Intentionally unchanged: it calculates exact HP-down Yellow sets, so it keeps plain item names.
- gcmage - DoPreshot: Range / Ammo may now resolve to { Name, Priority } tables (tiered sets); the item name is unwrapped. Removed two stray `gFunc.SetMidDelay(shotDelay)` calls (shotDelay was never defined) in the error branches.
- gcmage - DoPrecast: BuildYellowSet returns (expectedHP, set); the BLM-advanced Yellow set was being assigned the HP number, which errored with Chainspell or /lag when blm_advanced = true.
- gcmage / gcinclude - DTNight: the night check was `Time < 6 and Time >= 18`, which is never true. It is now `Time < 6 or Time >= 18`. In gcinclude it is limited to RDM, the only job with a DTNight set.
- gcmelee - DoPreshot: same Range / Ammo table unwrap as gcmage.

## v3.2.1 (uncomment pass + Tonban fix)
- All Jobs - Every gear entry that was commented out in the sets (BLM, WHM, PLD, SMN, BRD, RDM, DRK, RNG, THF) is now active. Because every slot is a ranked list that only equips what you own and can wear, an item you do not own is simply skipped. The three BRD harp / Cyt. Anglica alternatives were merged into the Range list below the Ryl.Spr. Horn instead of being a second `Range` key.
- gcmage / gcmelee - The commented helper sets (obis, staves' extras, rings, earrings, bracelets, mantle, medal, Fenrir's Earring, Muscle Belt +1, Garden Bangles, President. Hairpin, Dream Ribbon) are active. gcmage's own `claustrum` stays commented on purpose: it is a plain table and the staff logic treats "has Main" as "owned". BLM.lua and SMN.lua define a ranked claustrum that is only filled when owned.
- gcmage - Fix: EquipElemental compared the weather to an undefined `element`, so the Sorcerer's Tonban exception for Claustrum + double-weather never worked. It now uses `action.Element`.
- gcmage - Claustrum / Dark Staff checks (idle, resting, SMN/BLM staff choice, Tonban exception) now go through HasSetItem(), which looks at the job's own ownership-aware set first.
- gcmage - AppendSets no longer overwrites a set that the job file already registered (`sets.x = sets.x or x`), so the job's ranked staves / obis / rings win over gcmage's plain fallbacks.

## v3.2.2

- Wiki verification pass (horizonffxi.wiki): removed 75 item names that do not exist on HorizonXI (mostly invented "+1" versions, plus Lyricist's Gonnelle); 589 list entries removed across BRD, BST, DRG, DRK, MNK, NIN, PLD, RDM, RNG, SAM, THF, WAR. BST Back slot dropped (it held only the invented Lyricist's Gonnelle).
- Added wiki HQ/alternate versions above their NQ items with Ranks renumbered (e.g. Sun Ring -> Victory Ring / Victory Ring +1, Sphene Ring -> Verve Ring / Verve Ring +1, Eisen* -> Kampf*, Adaman -> Gem, elemental staves -> Vulcan's/Terra's/Neptune's/Auster's/Aquilo's/Jupiter's/Apollo's/Pluto's Staff, Onyx/Black Earring -> Energy/Aura Earring +1).
- In-game short names (Hlr., Wlk., Dst., Scp. ...) were left as they are.


## v3.2.3

- gcinclude - Style lock survives fast job changes. The game refuses /lockstyle if it was used a few seconds earlier ("You must wait longer before repeating that action."). The auto lock now waits at least `lockstyle_cooldown` (10s) after the last one it sent, even across a job change, and if the game still refuses it tries again every `lockstyle_retry` (3s), up to `lockstyle_max_tries` (6) times.
- BST - Sun Ring / Victory Ring / Victory Ring +1 removed from the Idle Ring1/Ring2 lists (WS set only).

## v3.2.4

- gcinclude - `/displayhead on` is sent 2 seconds after every job profile loads (`displayhead_on_load`, `displayhead_delay`).
- gcinclude - Weapon lock for all jobs (on by default, `weapon_lock_default`). Swapping Main, Sub or Range resets TP to 0, so while it is on no set changes those slots once you have any TP, and spells, abilities, items and weapon skills never change them while engaged. With 0 TP and not engaged, weapons change as before. Toggle with `/weaponlock` or `/weaponlock on|off`; the choice survives job changes. Fixes PLD cures swapping the weapon and draining TP.

## v3.2.5

- New `common/holiday.lua`, loaded by gcinclude so it works on every job. Holiday idle gear: `/christmas` (Starlight Celebration), `/halloween` and `/thanksgiving` (Harvest Festival), `/easter` (Egg Hunt Egg-stravaganza), `/summer` or `/sunbreeze` (Sunbreeze swimwear), `/yukata` (Sunbreeze yukata). Same command again turns it off; `/holiday` shows the active one and `/holiday off` turns it off. While on, the first owned item per slot replaces your idle gear when idle (not engaged/resting/casting); weapons are never touched. The choice survives job changes. Gear lists come from the HorizonXI wiki event pages and are easy to edit at the top of holiday.lua.

## v3.3.0

- All jobs - New common\starting.lua: level 1-9 idle gear (all slots except Main/Sub/Range/Ammo), moved out of each job's Idle_Priority. Also the fallback at Lv10+ when a job has nothing for a slot
- All jobs - common\holiday.lua is now common\sets.lua; /xmas added; style lock is turned off when a holiday set is turned on
- All jobs - /healing gear moved from BLM/SMN into common\sets.lua and works on every job
- All jobs - New common\resting.lua: HP / MP recovery gear while resting; your job's own sets.Resting still wins
- All jobs - Removed Rank from gear entries; list order (top = best) decides
- Included manual edits to holiday sets, gcinclude, NIN and DRG

## v3.3.1

- All jobs - removed the job Resting sets and their equip code; common\resting.lua is now the only place resting gear is handled
- Removed the 16 second resting equip delay
- NIN / SAM - Cmp. Eye Circlet now preferred over Ryl.Ftm. Bandana

## v3.3.2

- gcdisplay shows the holiday name in place of IdleSet while a holiday set is on

## v3.3.3

- Resting: HP / MP gear stays off once topped up, until you stand up (stops gear swapping back and forth)

## v3.3.4

- Weapon lock: weapons may now be swapped at 150 TP or less, engaged or not

## v3.3.5

- /equip of Dream Boots or Dream Mittens (xmacro Sneak / Invisible) is no longer swapped off before it can be used
- BST: Pebble stays in the ammo slot

## v3.3.6

- gcdisplay bar moved down to sit just below the addon buttons (positionOnLoad_y)

## v3.3.7

- PLD: Cure set and Cure III / IV self-cure sets turned off (use_cure_set in PLD.lua)

## v3.3.8

- PLD: Cure sets are back on, but cures never change Main, Sub or Range (keeps TP)
- PLD: the self-cure HP sets no longer get around the weapon lock

## v3.3.9

- PLD: cures swap in Holy Maul (+1) at 150 TP or less; above that the weapon stays on

## v3.4.0

- PLD: self Cure III / IV use their own weapons again; Main, Sub, Range and Ammo all swap on cures at 150 TP or less and stay on above that

## v3.4.1

- Gear you change by hand is now put back even if it was the last thing you changed (all jobs)

## v3.4.2

- All jobs - corrected 78 item names the game did not recognize, so those items can be equipped
- /weaponlock and the holiday set now really are kept when you change jobs
- NIN / RDM - self-cure gear no longer changes weapons above 150 TP
- BST / NIN - items your job or synced level cannot use are skipped instead of leaving the slot empty
- NIN / SAM - removed Cmp. Eye Circlet (those jobs cannot wear it)
- PLD - Valor Leggings +1 moved from Legs to Feet so they are worn on Sentinel
- /weapon with a bad number no longer causes errors
- BST - Humus, saps, soil and waters are held like broths after /equip ammo
- README and Commands updated; validate_job.py checks every file it is given

## v3.5.0

- New Gear Lv checkbox and 1-75 dropdown next to the bar, and /gearlevel (/glv): every set only uses gear of that level and below (common/gearlevel.lua)
- DRG - real levels on the Brass and Bronze Spears

## v3.5.1

- Gear Lv: changing it now swaps Main and Sub right away, even above 150 TP (this resets TP); after that the weapon lock works as before
- Gear Lv: when the weapon loadout is above the level, the best weapon from the idle list is used

## v3.5.2

- GearLv is now part of the bar text like the other entries. Click it for the list (Off, 1-75), right-click to turn it on/off

## v3.5.3

- GearLv shows a tooltip with what clicking does
