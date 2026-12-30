local horizon_safe_mode = true -- this disables some of the potentially more contentious automation to ensure this LAC profile is not breaking Horizon server rules
local horizon_legal_mode = true -- this disables functionality that is illegal on horizon

local display_messages = true -- Set to true if you want chat log messages to appear on any /gc command used such as DT, or kite gear toggles

local load_stylist = false -- Set to true to just load stylist on game start.

local lockstyle_on_load = true -- Set to true to run /lockstyle on when a job profile loads
local lockstyle_delay = 5 -- Seconds to wait so your gear is equipped before the style locks
local lockstyle_cooldown = 10 -- The game refuses /lockstyle if it was used too recently ("You must wait longer...")
local lockstyle_retry = 3 -- Seconds to wait before trying again after that refusal
local lockstyle_max_tries = 6 -- Give up after this many attempts for one profile load

local displayhead_on_load = true -- Set to true to run /displayhead on when a job profile loads (every job change)
local displayhead_delay = 2 -- Seconds to wait after the profile loads

-- Weapon lock: changing Main, Sub or Range resets your TP to 0. While the lock is on:
--   * no set swaps those slots while you have more than weapon_lock_tp TP
-- At weapon_lock_tp TP or less, weapons change freely (engaged or not), even though that resets the TP.
-- Toggle in game with /weaponlock (or /weaponlock on|off). The choice survives job changes.
local weapon_lock_default = true
local weapon_lock_tp = 150 -- swaps are only blocked above this much TP

-- The following 2 settings force your character model to blink on every spell cast or ability usage for the purposes of animation cancelling.
local setStylistToBlinkSelf = false -- Forces blinks on visible equipment changes.
local toggleDisplayHeadOnAbility = false -- Forces blinks on JA usage. Set to false so abilities no longer blink or drop lock-on.

-- Comment out the equipment within these sets if you do not have them or do not wish to use them
-- Resentment Cape: level 40, no HQ version exists on Horizon.
local resentment_cape = {
    Back = 'Resentment Cape',
}

local kingdom_aketon = {
    Body = 'Kingdom Aketon',
}
local republic_aketon = {
    Body = 'Republic Aketon',
}
local federation_aketon = {
    Body = 'Federation Aketon',
}
local ducal_aketon = {
    Body = 'Ducal Aketon',
}

-- Dream Boots / Dream Mittens have a lower (NQ) and a higher (+1) tier on Horizon, both level 1.
-- These two sets start empty and are filled by gcinclude.RefreshTierSets (see TierDefs below)
-- with the best item you own whenever an item such as Silent Oil / Prism Powder is used.
-- Note: only the +1 versions carry the Sneak / Invisible enchantment; the NQ versions are plain DEF 1 fallbacks.
local dream_boots = {}
local dream_mittens = {}

-- Skulker's Cape: level 50, no HQ version exists on Horizon.
local skulkers_cape = {
    Back = 'Skulker\'s Cape',
}
local storm_crackows = {
    Feet = 'Storm Crackows',
}

-- Disabled on horizon_legal_mode
-- Opo-opo Necklace: level 61, no HQ version exists on Horizon.
local opo_opo_necklace = {
    Neck = 'Opo-opo Necklace',
}

-- Tier lists for the sets above that have more than one tier.
-- Best first: the first one you own and are high enough level for wins.
local TierDefs = {
    dream_boots = {
        Feet = {
            { Name = 'Dream Boots +1', Level = 1 },
            { Name = 'Dream Boots', Level = 1 },
        },
    },
    dream_mittens = {
        Hands = {
            { Name = 'Dream Mittens +1', Level = 1 },
            { Name = 'Dream Mittens', Level = 1 },
        },
    },
}
local TierTargets = {
    dream_boots = dream_boots,
    dream_mittens = dream_mittens,
}

-- Set this to true to confirm that you actually read the README.md and set up the equipment and settings listed above correctly
local i_can_read_and_follow_instructions_test = true

-- Add additional equipment here that you want to automatically lock when equipping. Ignore's Maat's Cap, Dream Mittens +1, Dream Boots +1 as these will stick on idle.
local LockableEquipment = {
    ['Main'] = T{'Warp Cudgel', 'Rep. Signet Staff', 'Kgd. Signet Staff', 'Fed. Signet Staff', 'Treat Staff II', 'Trick Staff II'},
    ['Sub'] = T{'Warp Cudgel'},
    ['Range'] = T{},
    ['Ammo'] = T{},
    ['Head'] = T{'Reraise Hairpin', 'Blink Band', 'Tinfoil Hat'},
    ['Neck'] = T{'Opo-opo Necklace', 'Reraise Gorget'},
    ['Ear1'] = T{'Reraise Earring', 'Republic Earring', 'Kingdom Earring', 'Federation Earring'},
    ['Ear2'] = T{'Reraise Earring', 'Republic Earring', 'Kingdom Earring', 'Federation Earring'},
    ['Body'] = T{'Custom Gilet +1', 'Custom Top +1', 'Magna Gilet +1', 'Magna Top +1', 'Savage Top +1', 'Elder Gilet +1', 'Wonder Maillot +1', 'Wonder Top +1', 'Mandra. Suit', 'Lord\'s Yukata'},
    ['Hands'] = T{},
    ['Ring1'] = T{'Anniversary Ring', 'Emperor Band', 'Chariot Band', 'Empress Band', 'Homing Ring', 'Return Ring', 'Warp Ring', 'Tavnazian Ring', 'Dem Ring', 'Holla Ring', 'Mea Ring', 'Altep Ring', 'Yhoat Ring', 'Albatross Ring'},
    ['Ring2'] = T{'Anniversary Ring', 'Emperor Band', 'Chariot Band', 'Empress Band', 'Homing Ring', 'Return Ring', 'Warp Ring', 'Tavnazian Ring', 'Dem Ring', 'Holla Ring', 'Mea Ring', 'Altep Ring', 'Yhoat Ring', 'Albatross Ring'},
    ['Back'] = T{},
    ['Waist'] = T{},
    ['Legs'] = T{},
    ['Feet'] = T{'Powder Boots'}
}

--[[
--------------------------------
Everything below can be ignored.
--------------------------------
]]

gearlevel = gFunc.LoadFile('common\\gearlevel.lua')
gcdisplay = gFunc.LoadFile('common\\gcdisplay-rag.lua')
conquest = gFunc.LoadFile('common\\conquest.lua')
holiday = gFunc.LoadFile('common\\sets.lua') -- holiday idle gear and /healing (see sets.lua)
resting = gFunc.LoadFile('common\\resting.lua') -- MP / HP gear while resting (see resting.lua)

local gcinclude = {}

gcinclude.horizon_safe_mode = horizon_safe_mode
gcinclude.horizon_legal_mode = horizon_legal_mode

local Overrides = T{ 'idle','dt','pdt','mdt','healing','fireres','fres','iceres','ires','bres','lightningres','lres','tres','earthres','eres','sres','windres','wires','ares','waterres','wares','wres','evasion','eva','override','or' }
local Commands = T{ 'kite','lock','lockset','horizonmode','weaponlock' }

local Towns = T{
    'Tavnazian Safehold','Al Zahbi','Aht Urhgan Whitegate','Nashmau',
    'Southern San d\'Oria [S]','Bastok Markets [S]','Windurst Waters [S]',
    'San d\'Oria-Jeuno Airship','Bastok-Jeuno Airship','Windurst-Jeuno Airship','Kazham-Jeuno Airship',
    'Southern San d\'Oria','Northern San d\'Oria','Port San d\'Oria','Chateau d\'Oraguille',
    'Bastok Mines','Bastok Markets','Port Bastok','Metalworks',
    'Windurst Waters','Windurst Walls','Port Windurst','Windurst Woods','Heavens Tower',
    'Ru\'Lude Gardens','Upper Jeuno','Lower Jeuno','Port Jeuno',
    'Rabao','Selbina','Mhaura','Kazham','Norg',
    'Mog Garden','Celennia Memorial Library','Western Adoulin','Eastern Adoulin'
}

local Sandy = T{ 'Southern San d\'Oria [S]','Southern San d\'Oria','Northern San d\'Oria','Port San d\'Oria','Chateau d\'Oraguille' }
local Bastok = T{ 'Bastok Markets [S]','Bastok Mines','Bastok Markets','Port Bastok','Metalworks' }
local Windy = T{ 'Windurst Waters [S]','Windurst Waters','Windurst Walls','Port Windurst','Windurst Woods','Heavens Tower' }

local Assault = T{ 'Zhayolm Remnants','Periqia','Ilrusi Atoll','Mamool Ja Training Grounds','Lebros Caverns','Leujoaom Sanctum','Nyzul Isle','The Ashu Talif' }

local OverrideNameTable = {
    ['idle'] = 'Idle',
    ['dt'] = 'DT',
    ['pdt'] = 'DT',
    ['mdt'] = 'MDT',
    ['healing'] = 'Healing',
    ['fireres'] = 'FireRes',
    ['fres'] = 'FireRes',
    ['iceres'] = 'IceRes',
    ['ires'] = 'IceRes',
    ['bres'] = 'IceRes',
    ['lightningres'] = 'LightningRes',
    ['lres'] = 'LightningRes',
    ['tres'] = 'LightningRes',
    ['earthres'] = 'EarthRes',
    ['eres'] = 'EarthRes',
    ['sres'] = 'EarthRes',
    ['windres'] = 'WindRes',
    ['ares'] = 'WindRes',
    ['wires'] = 'WindRes',
    ['waterres'] = 'WaterRes',
    ['wres'] = 'WaterRes',
    ['wares'] = 'WaterRes',
    ['evasion'] = 'Evasion',
    ['eva'] = 'Evasion',
    ['or'] = 'Override',
    ['override'] = 'Override'
}

local notResentmentCapeJobs = T{ 'WHM', 'BLM', 'SMN', 'SCH', 'PUP' }

local isMageJobs = T{ 'RDM','BLM','WHM','SMN','BRD' }

local lastIdleSet = 'Normal'

local ver_loaded = nil

-- LuAshitacast deletes every global a profile made when it switches jobs, except the ones listed in
-- gPreservedGlobalKeys. Listing ours keeps them: weapon lock, holiday, dream gear hold, lockstyle timer.
if (gPreservedGlobalKeys ~= nil) then
    for _, key in ipairs({ 'gcWeaponLock', 'gcHoliday', 'gcDreamHold', 'gcLockstyleLastSent' }) do
        gPreservedGlobalKeys[key] = true
    end
end

-- Global so the /weaponlock choice survives a job change.
if (gcWeaponLock == nil) then gcWeaponLock = weapon_lock_default end

-- Called after every handler (see WrapHandlersForWeaponLock). 'ignore' cancels any Main/Sub/Range
-- equip queued earlier in the same handler, so the weapons you have on stay on.
gcinclude.WeaponLockTP = weapon_lock_tp -- also used by gcmage.lua

function gcinclude.KeepWeapons(isDefault)
    if (not gcWeaponLock) then return end
    if (isDefault and gearlevel.WeaponsUnlocked()) then return end -- a new Gear Lv was just picked
    local player = gData.GetPlayer()
    if (player == nil) then return end
    if (player.TP ~= nil and player.TP > weapon_lock_tp) then
        gFunc.EquipSet({ Main = 'ignore', Sub = 'ignore', Range = 'ignore' })
        gFunc.InterimEquipSet({ Main = 'ignore', Sub = 'ignore', Range = 'ignore' })
    end
end

-- For ForceEquipSet, which the lock above can't stop: returns the set without weapons while they are
-- locked, or the set itself when they may change. Ammo is dropped too when the set has a Range item.
function gcinclude.WithoutLockedWeapons(set)
    if (type(set) == 'string') then set = gProfile.Sets[set] end
    local player = gData.GetPlayer()
    if (set == nil or not gcWeaponLock or player == nil or (player.TP or 0) <= weapon_lock_tp) then return set end
    local out = {}
    for slot, item in pairs(set) do
        if (slot ~= 'Main' and slot ~= 'Sub' and slot ~= 'Range' and (slot ~= 'Ammo' or set.Range == nil)) then
            out[slot] = item
        end
    end
    return out
end

-- Dream gear hold: when a macro (xmacro Sneak / Invisible) or you /equip Dream Boots or Dream Mittens,
-- that slot is left alone so no set swaps them off during the 30s equip delay. The hold ends when the
-- slot is taken off (/equip feet, /equip hands), something else is /equip'd there, or after the hold time.
-- The same hold covers a broth or pet food you /equip as ammo, so the idle ammo doesn't replace it first.
local HeldGear = {
    feet = { slot = 'Feet', seconds = 75, names = { 'dream boots' } },
    hands = { slot = 'Hands', seconds = 75, names = { 'dream mittens' } },
    ammo = { slot = 'Ammo', seconds = 5, names = { 'broth', 'pet food', 'pet fd', 'alchemist water', 'sun water', 'humus', 'tree sap', 'scarlet sap', 'seedbed soil' } },
}
gcDreamHold = gcDreamHold or {} -- Global so a job change keeps a hold that is running

local function HandleDreamEquip(e)
    local slot, item = e.command:lower():match('^/equip%s+(%a+)(.*)$')
    local gear = slot and HeldGear[slot]
    if (gear == nil) then return end
    gcDreamHold[gear.slot] = nil
    for _, name in ipairs(gear.names) do
        if (item:find(name, 1, true)) then
            gcDreamHold[gear.slot] = os.clock() + gear.seconds
        end
    end
end

function gcinclude.KeepDreamGear()
    for slot, untilTime in pairs(gcDreamHold) do
        if (os.clock() < untilTime) then
            gFunc.EquipSet({ [slot] = 'ignore' })
            gFunc.InterimEquipSet({ [slot] = 'ignore' })
        else
            gcDreamHold[slot] = nil
        end
    end
end

-- Re-check after you change gear by hand. LuAshitacast only checks your gear when the game sends a
-- packet, so while standing still the last item you changed stayed on until you changed another one.
-- After an equip you make yourself (menu, /equip, /equipset), the idle/engaged gear is checked again at
-- these times (seconds after the last change). It never runs on its own.
local recheck_delays = { 0.7, 1.5, 3.0 }
local recheckFrom, recheckNext = nil, 1

local function RecheckPacketOut(e)
    if (not e.injected and (e.id == 0x50 or e.id == 0x51)) then
        recheckFrom, recheckNext = os.clock(), 1
    end
end

local function RecheckPresent()
    if (recheckFrom == nil or os.clock() < recheckFrom + recheck_delays[recheckNext]) then return end
    if (gState == nil) then return end
    if (gState.PlayerAction ~= nil) then -- casting or using something: start counting again when it's done
        recheckFrom, recheckNext = os.clock(), 1
        gearlevel.ExtendUnlock()
        return
    end
    recheckNext = recheckNext + 1
    if (recheck_delays[recheckNext] == nil) then recheckFrom = nil end
    gState.HandleEquipEvent('HandleDefault', 'auto')
end

-- Checks the gear shortly after a setting changed, also while standing still.
function gcinclude.RequestRecheck()
    recheckFrom, recheckNext = os.clock() - 0.5, 1
end

local function StopRecheck()
    recheckFrom = nil
    ashita.events.unregister('packet_out', 'gcinclude_recheck_packet_cb')
    ashita.events.unregister('d3d_present', 'gcinclude_recheck_present_cb')
end

local function StartRecheck()
    StopRecheck()
    ashita.events.register('packet_out', 'gcinclude_recheck_packet_cb', RecheckPacketOut)
    ashita.events.register('d3d_present', 'gcinclude_recheck_present_cb', RecheckPresent)
end

-- Wraps the job profile's handlers once per load so KeepWeapons runs after each of them
-- (and the shared /healing, resting and holiday gear after HandleDefault),
-- for every job, without editing each job file.
local function WrapHandlersForWeaponLock()
    if (gProfile == nil or gProfile.gcWeaponLockWrapped) then return end
    gProfile.gcWeaponLockWrapped = true
    local handlers = {
        'HandleDefault', 'HandlePrecast', 'HandleMidcast', 'HandleAbility', 'HandleItem',
        'HandlePreshot', 'HandleMidshot', 'HandleWeaponskill',
    }
    for _, name in ipairs(handlers) do
        local original = gProfile[name]
        if (type(original) == 'function') then
            gProfile[name] = function(...)
                if (name == 'HandleDefault') then gearlevel.BeginDefault() end
                original(...)
                if (name == 'HandleDefault' and holiday ~= nil) then
                    holiday.ApplyHealing(gProfile)
                    if (resting ~= nil) then resting.Apply(holiday.Build) end
                    holiday.Apply()
                end
                if (name == 'HandleDefault') then gearlevel.EndDefault() end
                gcinclude.KeepWeapons(name == 'HandleDefault')
                gcinclude.KeepDreamGear()
            end
        end
    end
end

function gcinclude.Load(version)
    ver_loaded = version

    gSettings.AllowAddSet = true
    gcinclude.SetAlias(Overrides)
    gcinclude.SetAlias(Commands)
    if (holiday ~= nil) then gcinclude.SetAlias(holiday.Commands) end
    gcinclude.SetAlias(gearlevel.Commands)
    gearlevel.Install()
    StartRecheck()

    gcdisplay.CreateToggle('Kite', false)
    gcdisplay.CreateToggle('Lock', false)

    gcinclude.RetryLoad()
end

-- ------------------------------------------------------------
local lockstyleAt = nil -- when to run /lockstyle on, nil once done
local displayheadAt = nil -- when to run /displayhead on, nil once done
local lockstyleTries = 0
local lockstyleWaiting = nil -- os.clock() deadline while waiting to hear whether the lock took
-- Global so it survives a job change (the new profile is a fresh copy of this file).
gcLockstyleLastSent = gcLockstyleLastSent or -1000

local function ScheduleLockstyle(delay)
    local at = os.clock() + delay
    local earliest = gcLockstyleLastSent + lockstyle_cooldown
    if (at < earliest) then at = earliest end
    lockstyleAt = at
    lockstyleWaiting = nil
end

-- Watches the chat log for the answer to our /lockstyle on.
local function LockstyleTextIn(e)
    if (lockstyleWaiting == nil or e.message == nil) then return end
    local msg = e.message
    if (msg:find('Style lock mode enabled', 1, true)) then
        lockstyleWaiting = nil
        ashita.events.unregister('text_in', 'gcinclude_lockstyle_cb')
    elseif (msg:find('must wait longer before repeating', 1, true)) then
        if (lockstyleTries < lockstyle_max_tries) then
            ScheduleLockstyle(lockstyle_retry)
        else
            lockstyleWaiting = nil
            ashita.events.unregister('text_in', 'gcinclude_lockstyle_cb')
        end
    end
end

function gcinclude.RetryLoad()
    local player = gData.GetPlayer()
    if (player.MainJob ~= 'NON') then
        gcdisplay.Load()
        WrapHandlersForWeaponLock()

        if (displayhead_on_load) then
            displayheadAt = os.clock() + displayhead_delay -- sent from DoDefaultOverride
        end

        if (lockstyle_on_load) then
            lockstyleTries = 0
            ScheduleLockstyle(lockstyle_delay) -- checked in DoDefaultOverride, nothing waits here
            ashita.events.unregister('text_in', 'gcinclude_lockstyle_cb')
            ashita.events.register('text_in', 'gcinclude_lockstyle_cb', LockstyleTextIn)
        end

        if (load_stylist) then
            AshitaCore:GetChatManager():QueueCommand(-1, '/load Stylist')
            AshitaCore:GetChatManager():QueueCommand(-1, '/stylist load default')
            if (setStylistToBlinkSelf) then
                AshitaCore:GetChatManager():QueueCommand(-1, '/stylist self off')
            end
        end

        if (ver_loaded ~= gcinclude.GetVer()) then
            print(chat.header('GCInclude'):append(chat.message('Version mismatch found. Read the README.md')))
        end
    else
        gcinclude.RetryLoad:once(1)
    end
end

function gcinclude.DoCancel(spell, delay)
    if (not horizon_legal_mode) then
        local index = spell.Resource.Index
        local recast = AshitaCore:GetMemoryManager():GetRecast():GetSpellTimer(index)

        if (recast == 0) then
            if (spell.Name == 'Utsusemi: Ichi') then
                local function delayUtsusemiCancel()
                    if (gData.GetBuffCount(66) == 1) then
                        AshitaCore:GetChatManager():QueueCommand(-1, '/cancel 66')
                    elseif (gData.GetBuffCount(444) == 1) then
                        AshitaCore:GetChatManager():QueueCommand(-1, '/cancel 444')
                    end
                end

                delayUtsusemiCancel:once(delay)
            elseif (spell.Name == 'Stoneskin') then
                local function delayStoneskinCancel()
                    if (gData.GetBuffCount('Stoneskin') == 1) then
                        AshitaCore:GetChatManager():QueueCommand(-1, '/cancel Stoneskin')
                    end
                end

                delayStoneskinCancel:once(delay)
            elseif (spell.Name == 'Sneak') then
                local function delaySneakCancel()
                    if (gData.GetBuffCount('Sneak') == 1) then
                        AshitaCore:GetChatManager():QueueCommand(-1, '/cancel Sneak')
                    end
                end

                delaySneakCancel:once(delay - 0.4)
            end
        end
    end
end

function gcinclude.Unload()
    gcinclude.ClearAlias(Overrides)
    gcinclude.ClearAlias(Commands)
    if (holiday ~= nil) then gcinclude.ClearAlias(holiday.Commands) end
    gcinclude.ClearAlias(gearlevel.Commands)
    gearlevel.Uninstall()
    gcdisplay.Unload()
    ashita.events.unregister('text_in', 'gcinclude_lockstyle_cb')
    ashita.events.unregister('command', 'gcinclude_dreamgear_cb')
    StopRecheck()
end

-- Shortcuts such as /dt are handled here instead of with /alias, so nothing is
-- printed to chat when they are added or removed. Global so that every loaded
-- copy of this file shares one list.
gcShortcuts = gcShortcuts or {}

local function HandleShortcut(e)
    local trigger = e.command:match('^/(%S+)')
    if (trigger == nil or not gcShortcuts[trigger:lower()]) then
        return
    end

    e.blocked = true
    local rest = e.command:sub(#trigger + 2)
    AshitaCore:GetChatManager():QueueCommand(-1, '/lac fwd ' .. trigger:lower() .. rest)
end

function gcinclude.SetAlias(aliasList)
    for _, v in ipairs(aliasList) do
        gcShortcuts[v:lower()] = true
    end
    ashita.events.unregister('command', 'gcinclude_shortcut_cb')
    ashita.events.register('command', 'gcinclude_shortcut_cb', HandleShortcut)
    ashita.events.unregister('command', 'gcinclude_dreamgear_cb')
    ashita.events.register('command', 'gcinclude_dreamgear_cb', HandleDreamEquip)
end

function gcinclude.ClearAlias(aliasList)
    for _, v in ipairs(aliasList) do
        gcShortcuts[v:lower()] = nil
    end
    if (next(gcShortcuts) == nil) then
        ashita.events.unregister('command', 'gcinclude_shortcut_cb')
    end
end

function gcinclude.DoCommands(args)
    if (gearlevel.DoCommand(args) or (holiday ~= nil and holiday.DoCommand(args))) then
        do return end
    end

    local isOverride = Overrides:contains(args[1])

    if not (isOverride or Commands:contains(args[1])) then
        do return end
    end

    local player = gData.GetPlayer()
    local isMage = isMageJobs:contains(player.MainJob)

    if (isOverride) then
        gcinclude.ToggleIdleSet(OverrideNameTable[args[1]])
        gcinclude.Message('IdleSet', gcdisplay.IdleSet)
    elseif (args[1] == 'kite') then
        gcdisplay.AdvanceToggle('Kite')
        gcinclude.Message('Kite', gcdisplay.GetToggle('Kite'))
    elseif (args[1] == 'lockset') then
        if (tonumber(args[2]) ~= nil) then
            AshitaCore:GetChatManager():QueueCommand(-1, '/lac set LockSet' .. args[2])
            AshitaCore:GetChatManager():QueueCommand(-1, '/lac disable all')
            gcdisplay.CreateToggle('Lock', true)
            gcinclude.Message('Equip Lock', gcdisplay.GetToggle('Lock'))
        end
    elseif (args[1] == 'weaponlock') then
        if (args[2] == 'on') then
            gcWeaponLock = true
        elseif (args[2] == 'off') then
            gcWeaponLock = false
        else
            gcWeaponLock = not gcWeaponLock
        end
        gcinclude.Message('Weapon Lock', gcWeaponLock)
    elseif (args[1] == 'lock') then
        local player = gData.GetPlayer()
        gcdisplay.AdvanceToggle('Lock')
        gcinclude.Message('Equip Lock', gcdisplay.GetToggle('Lock'))
        if (not gcdisplay.GetToggle('Lock')) then
            AshitaCore:GetChatManager():QueueCommand(-1, '/lac enable all')
        else
            AshitaCore:GetChatManager():QueueCommand(-1, '/lac disable all')
        end
    end
end

function gcinclude.Message(toggle, status)
    if (display_messages) then
        print(chat.header('Ashitacast'):append(chat.message(toggle .. ' is ' .. tostring(status))))
    end
end

function gcinclude.ToggleIdleSet(idleSet)
    if (idleSet == 'Idle') then
        if (gcdisplay.IdleSet == 'Normal') then
            gcdisplay.IdleSet = 'Alternate'
        else
            gcdisplay.IdleSet = 'Normal'
        end
        lastIdleSet = gcdisplay.IdleSet
    else
        if (idleSet == gcdisplay.IdleSet) then
            gcdisplay.IdleSet = lastIdleSet
        else
            gcdisplay.IdleSet = idleSet
        end
    end
end

function gcinclude.DoDefaultIdle()
    gFunc.EquipSet('Idle')
    if (gcdisplay.IdleSet == 'Alternate') then gFunc.EquipSet('IdleALT') end
end


function gcinclude.DoDefaultOverride(isMelee)
    local now = os.clock()
    if (displayheadAt ~= nil and now >= displayheadAt) then
        displayheadAt = nil
        AshitaCore:GetChatManager():QueueCommand(-1, '/displayhead on')
    end
    -- A holiday set is on: keep style lock off so the gear shows.
    if (gcHoliday ~= nil and lockstyleAt ~= nil and now >= lockstyleAt) then
        lockstyleAt = nil
        AshitaCore:GetChatManager():QueueCommand(-1, '/lockstyle off')
    end
    if (lockstyleAt ~= nil and now >= lockstyleAt) then
        lockstyleAt = nil
        lockstyleTries = lockstyleTries + 1
        lockstyleWaiting = now + 4
        gcLockstyleLastSent = now
        AshitaCore:GetChatManager():QueueCommand(-1, '/lockstyle on')
    elseif (lockstyleWaiting ~= nil and now >= lockstyleWaiting) then
        -- No refusal seen within a few seconds: assume it worked and stop listening.
        lockstyleWaiting = nil
        ashita.events.unregister('text_in', 'gcinclude_lockstyle_cb')
    end

    local environment = gData.GetEnvironment()
    local player = gData.GetPlayer()

    if (environment.Area ~= nil) and (Towns:contains(environment.Area)) then
        gFunc.EquipSet('Town')
        gFunc.EquipSet('ducal_aketon')
    end
    if (environment.Area ~= nil) and (Sandy:contains(environment.Area)) then gFunc.EquipSet('kingdom_aketon') end
    if (environment.Area ~= nil) and (Bastok:contains(environment.Area)) then gFunc.EquipSet('republic_aketon') end
    if (environment.Area ~= nil) and (Windy:contains(environment.Area)) then gFunc.EquipSet('federation_aketon') end

    if (gcdisplay.IdleSet == 'DT') then
        gFunc.EquipSet('DT')
        if (not isMelee) then
            -- DTNight only exists for RDM (see gcmage.SetupInterimEquipSet); night is 18:00-06:00.
            if (player.MainJob == 'RDM' and (environment.Time < 6 or environment.Time >= 18)) then
                gFunc.EquipSet('DTNight')
            end
        end
    end
    if (gcdisplay.IdleSet == 'Evasion') then gFunc.EquipSet('Evasion') end
    if (gcdisplay.IdleSet == 'Override') then gFunc.EquipSet('Override') end

    if (player.IsMoving == true) then
        if (gcdisplay.IdleSet == 'Normal'
            or gcdisplay.IdleSet == 'Alternate'
            or gcdisplay.IdleSet == 'DT'
            or gcdisplay.IdleSet == 'Evasion'
            or gcdisplay.IdleSet == 'Override'
        ) then
            if (gcinclude.IsInAssault()) then
                gFunc.EquipSet('storm_crackows')
            end
            gFunc.EquipSet('Movement')
        end

        if (player.Status == 'Engaged') then
            if (gcinclude.IsInAssault()) then
                gFunc.EquipSet('storm_crackows')
            end
            gFunc.EquipSet('Movement')
            gFunc.EquipSet('Movement_TP')
        end
    end

    if (gcdisplay.IdleSet == 'MDT') then 
        gFunc.EquipSet('MDT')
        if (conquest:GetOutsideControl() and not notResentmentCapeJobs:contains(player.MainJob)) then
            gFunc.EquipSet('resentment_cape')
        end
    end
    if (gcdisplay.IdleSet == 'FireRes') then gFunc.EquipSet('FireRes') end
    if (gcdisplay.IdleSet == 'IceRes') then gFunc.EquipSet('IceRes') end
    if (gcdisplay.IdleSet == 'LightningRes') then
        gFunc.EquipSet('LightningRes')
        local barthunder = gData.GetBuffCount('Barthunder')
        if (barthunder == 0) then
            gFunc.EquipSet('LightningRes_NoBarthunder')
        else
            local carol = gData.GetBuffCount('Carol')
            if (carol > 0) then
                gFunc.EquipSet('LightningRes_WithBarthunderCarol')
            end
        end
    end
    if (gcdisplay.IdleSet == 'EarthRes') then gFunc.EquipSet('EarthRes') end
    if (gcdisplay.IdleSet == 'WindRes') then gFunc.EquipSet('WindRes') end
    if (gcdisplay.IdleSet == 'WaterRes') then gFunc.EquipSet('WaterRes') end
    if (gcdisplay.GetToggle('Kite') == true) then gFunc.EquipSet('Movement') end


    if (gData.GetBuffCount('Sleep') > 0 and not horizon_legal_mode) then
        if (isMelee or (player.MainJob ~= 'BLM' and gcdisplay.GetCycle('TP') ~= 'Off')) then
            gFunc.EquipSet('opo_opo_necklace')
        end
    end
end

-- Counts how many copies of an item you own in Inventory + Wardrobes 1-8.
local TierContainers = { 0, 8, 10, 11, 12, 13, 14, 15, 16 } -- inventory + wardrobes
local function CountOwned(name)
    local resource = AshitaCore:GetResourceManager():GetItemByName(name, 0)
    if (resource == nil) then
        return 0
    end

    local invMgr = AshitaCore:GetMemoryManager():GetInventory()
    local total = 0
    for _, c in ipairs(TierContainers) do
        local ok, max = pcall(function() return invMgr:GetContainerCountMax(c) end)
        if (ok and max ~= nil and max > 0) then
            for i = 0, max do
                local item = invMgr:GetContainerItem(c, i)
                if (item ~= nil and item.Id == resource.Id) then
                    total = total + math.max(item.Count or 1, 1)
                end
            end
        end
    end
    return total
end

-- Fills the tiered sets (dream_boots, dream_mittens) in place from TierDefs: for each slot
-- the first entry that you own and meet the Level of wins. If you own none of the
-- entries the slot is left empty so nothing is equipped. Called when an item is used.
function gcinclude.RefreshTierSets()
    local level = gearlevel.GetLevel() or 99

    for setName, defs in pairs(TierDefs) do
        local target = TierTargets[setName]
        for slot, entries in pairs(defs) do
            local ordered = {}
            for i, e in ipairs(entries) do
                ordered[i] = { e = e, i = i }
            end
            table.sort(ordered, function(a, b)
                local ra, rb = a.e.Rank or 0, b.e.Rank or 0
                if (ra ~= rb) then return ra > rb end
                return a.i < b.i
            end)

            target[slot] = nil
            for _, o in ipairs(ordered) do
                local e = o.e
                if (e.Level <= level and CountOwned(e.Name) > 0) then
                    if (e.Priority) then
                        target[slot] = { Name = e.Name, Priority = e.Priority }
                    else
                        target[slot] = e.Name
                    end
                    break
                end
            end
        end
    end
end

function gcinclude.DoItem()
    if (not i_can_read_and_follow_instructions_test) then
        print(chat.header('GCInclude'):append(chat.message('Failed to follow instructions. Read the README.md')))
    end

    gcinclude.RefreshTierSets()

    local item = gData.GetAction()

    if (item.Name == 'Silent Oil') then
        gFunc.EquipSet('dream_boots')
        gFunc.EquipSet('skulkers_cape')
    elseif (item.Name == 'Prism Powder') then
        gFunc.EquipSet('dream_mittens')
        gFunc.EquipSet('skulkers_cape')
    elseif (item.Name:startswith("Vile Elixir")) then
        gFunc.EquipSet('VileElixir')
    end
end

function gcinclude.DoAbility()
    if (toggleDisplayHeadOnAbility) then
        AshitaCore:GetChatManager():QueueCommand(-1, '/displayhead')
    end
end

function gcinclude.DoWeaponBash()
    local action = gData.GetAction()
    if (action.Name == 'Weapon Bash') then
        local main = gData.GetEquipment().Main
        if (main ~= nil) then
            if (main.Resource.Slots ~= 1) then -- if this is not a 2h weapon
                gFunc.EquipSet('WeaponBash')
            elseif (main.Resource.Skill == 1) then -- if this is a h2h weapon
                gFunc.EquipSet('WeaponBash')
            end
        else
            gFunc.EquipSet('WeaponBash')
        end
    end
end

function gcinclude.IsInAssault()
    local environment = gData.GetEnvironment()

    if (environment.Area ~= nil) and (Assault:contains(environment.Area)) then
        return true
    end

    return false
end

local timePointer = ashita.memory.find('FFXiMain.dll', 0, '8B0D????????8B410C8B49108D04808D04808D04808D04C1C3', 2, 0)
function gcinclude.GetTimeUTC()
    local ptr = ashita.memory.read_uint32(timePointer)
    ptr = ashita.memory.read_uint32(ptr)
    return ashita.memory.read_uint32(ptr + 0x0C)
end

local vanaOffset = 0x3C307D70
function gcinclude.ItemEnchantmentIsReady(item)
    local currentTime = gcinclude.GetTimeUTC()
    local useTimeRemaining = (struct.unpack('L', item.Item.Extra, 5) + vanaOffset) - currentTime
    return useTimeRemaining <= 0
end

function gcinclude.BuildLockableSet(equipment)
    local lockableSet = {}

    for slot, item in pairs(equipment) do
        if (LockableEquipment[slot]:contains(item.Name) and gcinclude.ItemEnchantmentIsReady(item)) then
            lockableSet[slot] = item
            if (
                item.Name == 'Custom Gilet +1'
                or item.Name == 'Custom Top +1'
                or item.Name == 'Magna Gilet +1'
                or item.Name == 'Magna Top +1'
                or item.Name == 'Savage Top +1'
                or item.Name == 'Elder Gilet +1'
                or item.Name == 'Wonder Maillot +1'
                or item.Name == 'Wonder Top +1'
            ) then
                lockableSet['Hands'] = 'Displaced'
            elseif (item.Name == 'Mandra. Suit') then
                lockableSet['Hands'] = 'Displaced'
                lockableSet['Legs'] = 'Displaced'
                lockableSet['Feet'] = 'Displaced'
            elseif (slot == 'Main') then
                lockableSet['Sub'] = 'Displaced'
            end
        end
    end

    return lockableSet
end

function gcinclude.AppendSets(sets)
    sets.resentment_cape = resentment_cape
    sets.kingdom_aketon = kingdom_aketon
    sets.republic_aketon = republic_aketon
    sets.federation_aketon = federation_aketon
    sets.ducal_aketon = ducal_aketon
    sets.dream_boots = dream_boots
    sets.dream_mittens = dream_mittens
    sets.skulkers_cape = skulkers_cape
    sets.storm_crackows = storm_crackows
    sets.opo_opo_necklace = opo_opo_necklace

    return sets
end


function gcinclude.GetVer()
    return 310
end

return gcinclude