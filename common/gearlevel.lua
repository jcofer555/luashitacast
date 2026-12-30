--[[
Gear Level: limits every set to gear of a chosen level and below, as if you were that level.
  * Click GearLv in the bar at the top and pick Off or 1-75. Right-click turns it on/off.
    You can also use /gearlevel <1-75>, /gearlevel on, /gearlevel off (/glv is the short form).
  * Item lists pick the best item for that level. Single items above it are skipped, so the
    idle gear underneath stays on instead.
  * While idle, engaged or resting, worn gear above the level comes off if the set has nothing
    lower for that slot. /lock and enchanted items you put on yourself are left alone.
  * Changing the level swaps your weapons right away, even above 150 TP, and that resets your TP.
    After that the weapon lock works as always.
The choice is kept when you change jobs and starts turned off each time the game is started.
]]

local gearlevel = {}
gearlevel.Commands = T{ 'gearlevel', 'glv' }
gearlevel.Max = 75

if (gPreservedGlobalKeys ~= nil) then
    gPreservedGlobalKeys['gcGearLevel'] = true
    gPreservedGlobalKeys['gcGearLevelFunc'] = true
end
gcGearLevel = gcGearLevel or { On = false, Level = gearlevel.Max }

local Slots = { 'Main','Sub','Range','Ammo','Head','Neck','Ear1','Ear2','Body','Hands','Ring1','Ring2','Back','Waist','Legs','Feet' }
local SlotByLower = {}
for _, slot in ipairs(Slots) do SlotByLower[slot:lower()] = slot end

local queued = {} -- slots that got something in the current HandleDefault

local function RealLevel()
    return AshitaCore:GetMemoryManager():GetPlayer():GetMainJobLevel()
end

-- The level gear is picked for: your (synced) level, or the chosen one if that is lower.
function gearlevel.GetLevel()
    local level = RealLevel()
    if (gcGearLevel.On and level ~= nil and gcGearLevel.Level < level) then
        return gcGearLevel.Level
    end
    return level
end

function gearlevel.IsLimiting()
    if (not gcGearLevel.On) then return false end
    local level = RealLevel()
    return level ~= nil and gcGearLevel.Level < level
end
local IsLimiting = gearlevel.IsLimiting

-- ------------------------------------------------------------
-- Filtering
-- ------------------------------------------------------------
local levelCache = {}
local function ItemLevel(name)
    local key = name:lower()
    if (levelCache[key] == nil) then
        local resource = AshitaCore:GetResourceManager():GetItemByName(name, 0)
        levelCache[key] = (resource ~= nil and resource.Level) or 0 -- displaced / remove / ignore count as 0
    end
    return levelCache[key]
end

local function NameOf(item)
    if (type(item) == 'table') then return item.Name end
    return item
end

local function IsAllowed(item)
    -- Entries from gData.GetEquipment() are worn items being kept on purpose (enchanted items).
    if (type(item) == 'table' and item.Container ~= nil) then return true end
    local name = NameOf(item)
    return type(name) ~= 'string' or ItemLevel(name) <= gcGearLevel.Level
end

local function IsDisplaced(item)
    local name = NameOf(item)
    return type(name) == 'string' and name:lower() == 'displaced'
end

-- 'displaced' only makes sense next to the item that takes up both slots.
local DisplacedBy = { Sub = 'Main', Ammo = 'Range', Range = 'Ammo', Head = 'Body', Hands = 'Body', Legs = 'Body', Feet = 'Legs' }

local function FindSet(set)
    if (type(set) ~= 'string') then return set end
    if (gProfile ~= nil and gProfile.Sets ~= nil) then
        for name, entry in pairs(gProfile.Sets) do
            if (type(name) == 'string' and name:lower() == set:lower()) then return entry end
        end
    end
    return set -- unknown name: LuAshitacast prints its own error
end

local function Filter(set)
    set = FindSet(set)
    if (type(set) ~= 'table') then return set end
    local out, dropped = {}, {}
    for slot, item in pairs(set) do
        if (IsAllowed(item)) then
            out[slot] = item
        else
            dropped[slot] = true
        end
    end
    for slot, owner in pairs(DisplacedBy) do
        if (dropped[owner] and out[slot] ~= nil and IsDisplaced(out[slot])) then out[slot] = nil end
    end
    -- A staff that was not picked leaves its 'displaced' Sub behind.
    if (out.Main == nil and out.Sub ~= nil and IsDisplaced(out.Sub)) then out.Sub = nil end
    return out
end

local function MarkQueued(set)
    if (type(set) ~= 'table') then return end
    for slot in pairs(set) do
        local name = type(slot) == 'string' and SlotByLower[slot:lower()] or nil
        if (name ~= nil) then queued[name] = true end
    end
end

-- ------------------------------------------------------------
-- Hooks: every set of every job goes through these gFunc functions.
-- ------------------------------------------------------------
function gearlevel.Uninstall()
    if (gcGearLevelFunc == nil) then return end
    for name, original in pairs(gcGearLevelFunc) do gFunc[name] = original end
    gcGearLevelFunc = nil
end

function gearlevel.Install()
    gearlevel.Uninstall()
    local original = {
        EquipSet = gFunc.EquipSet, InterimEquipSet = gFunc.InterimEquipSet, ForceEquipSet = gFunc.ForceEquipSet,
        Equip = gFunc.Equip, InterimEquip = gFunc.InterimEquip, ForceEquip = gFunc.ForceEquip,
    }
    gcGearLevelFunc = original

    for _, name in ipairs({ 'EquipSet', 'InterimEquipSet', 'ForceEquipSet' }) do
        gFunc[name] = function(set)
            if (IsLimiting()) then
                set = Filter(set)
                if (name == 'EquipSet') then MarkQueued(set) end
            end
            return original[name](set)
        end
    end
    for _, name in ipairs({ 'Equip', 'InterimEquip', 'ForceEquip' }) do
        gFunc[name] = function(slot, item)
            if (IsLimiting()) then
                if (not IsAllowed(item)) then return end
                if (name == 'Equip') then MarkQueued({ [slot] = true }) end
            end
            return original[name](slot, item)
        end
    end
end

function gearlevel.BeginDefault()
    queued = {}
end

-- After HandleDefault: take off worn gear above the level where the set had nothing for the slot.
function gearlevel.EndDefault()
    if (not IsLimiting() or gcdisplay.GetToggle('Lock')) then return end
    local remove = {}
    for slot, item in pairs(gData.GetEquipment()) do
        if (not queued[slot] and item.Resource ~= nil and (item.Resource.Level or 0) > gcGearLevel.Level) then
            remove[slot] = 'remove'
        end
    end
    if (next(remove) ~= nil) then gFunc.EquipSet(remove) end
end

-- ------------------------------------------------------------
-- Settings
-- ------------------------------------------------------------
-- Picking a level is a choice to change weapons too, so the weapon lock steps aside for a moment.
local unlock_seconds = 4
local unlockUntil = 0

function gearlevel.WeaponsUnlocked()
    return os.clock() < unlockUntil
end

function gearlevel.ExtendUnlock() -- while casting, so the swap still happens afterwards
    if (gearlevel.WeaponsUnlocked()) then unlockUntil = os.clock() + unlock_seconds end
end

function gearlevel.Set(on, level)
    local before = gearlevel.GetLevel()
    if (level ~= nil) then
        gcGearLevel.Level = math.max(1, math.min(gearlevel.Max, math.floor(level)))
    end
    if (on ~= nil) then gcGearLevel.On = on end
    if (gearlevel.GetLevel() ~= before) then unlockUntil = os.clock() + unlock_seconds end
    if (gcinclude ~= nil and gcinclude.RequestRecheck ~= nil) then gcinclude.RequestRecheck() end
end

function gearlevel.DoCommand(args)
    if (not gearlevel.Commands:contains(args[1])) then return false end
    local value = args[2] and args[2]:lower() or nil
    if (value == nil) then
        gearlevel.Set(not gcGearLevel.On)
    elseif (value == 'on') then
        gearlevel.Set(true)
    elseif (value == 'off') then
        gearlevel.Set(false)
    elseif (tonumber(value) ~= nil) then
        gearlevel.Set(true, tonumber(value))
    end
    print(chat.header('GCInclude'):append(chat.message(gcGearLevel.On and ('Gear level: ' .. gcGearLevel.Level) or 'Gear level: off')))
    return true
end

-- ------------------------------------------------------------
-- Bar entry. gcdisplay writes the text below in the bar like every other entry and calls Draw
-- with its position; an invisible button on top of it opens the level list.
-- ------------------------------------------------------------
local imgui = require('imgui')
local drawFailed = false
local hovered = false

-- The entry as written in the bar, e.g. 'GearLv: 30' or 'GearLv: Off'.
function gearlevel.BarText()
    local value = gcGearLevel.On and tostring(gcGearLevel.Level) or 'Off'
    local color = gcGearLevel.On and '|cFF5FFF5F|' or '|cFF989898|'
    if (hovered) then color = '|cFFFFD700|' end
    return 'GearLv: ' .. color .. value .. '|r'
end

local function LevelRow(label, selected)
    imgui.PushStyleColor(ImGuiCol_Text, selected and { 0.37, 1.0, 0.37, 1.0 } or { 1.0, 1.0, 1.0, 1.0 })
    local clicked = imgui.Selectable(label, selected)
    imgui.PopStyleColor(1)
    if (selected and imgui.IsWindowAppearing()) then imgui.SetScrollHereY(0.5) end
    return clicked
end

local function DrawButton(x, y, width, height)
    imgui.SetNextWindowPos({ x, y })
    imgui.SetNextWindowSize({ width, height })
    imgui.PushStyleVar(ImGuiStyleVar_WindowPadding, { 0, 0 })
    imgui.PushStyleVar(ImGuiStyleVar_WindowMinSize, { 1, 1 })
    local flags = bit.bor(ImGuiWindowFlags_NoDecoration, ImGuiWindowFlags_NoBackground, ImGuiWindowFlags_NoMove,
        ImGuiWindowFlags_NoSavedSettings, ImGuiWindowFlags_NoFocusOnAppearing, ImGuiWindowFlags_NoNav)
    local open = false
    if (imgui.Begin('##gcGearLevel', { true }, flags)) then
        open = imgui.InvisibleButton('##gcGearLevelButton', { width, height })
        hovered = imgui.IsItemHovered()
        if (imgui.IsItemClicked(1)) then gearlevel.Set(not gcGearLevel.On) end
    end
    imgui.PopStyleVar(2)

    if (hovered) then
        if (gcGearLevel.On) then
            imgui.SetTooltip('Only using gear of level ' .. gcGearLevel.Level .. ' and below.\nClick to change the level.\nRight-click to turn off.')
        else
            imgui.SetTooltip('Limit your gear to a level.\nClick to pick a level.\nRight-click to turn on at level ' .. gcGearLevel.Level .. '.')
        end
    end

    if (open) then imgui.OpenPopup('##gcGearLevelList') end
    imgui.SetNextWindowPos({ x, y + height + 2 })
    imgui.SetNextWindowSizeConstraints({ 70, 0 }, { 70, 320 })
    if (imgui.BeginPopup('##gcGearLevelList')) then
        if (LevelRow('Off', not gcGearLevel.On)) then gearlevel.Set(false) end
        for level = 1, gearlevel.Max do
            if (LevelRow(tostring(level), gcGearLevel.On and level == gcGearLevel.Level)) then
                gearlevel.Set(true, level)
            end
        end
        imgui.EndPopup()
    end
    imgui.End()
end

function gearlevel.Draw(x, y, width, height)
    if (drawFailed) then return end
    local ok, err = pcall(DrawButton, x, y, width, height)
    if (not ok) then
        drawFailed = true -- say it once instead of every frame; /gearlevel still works
        hovered = false
        print(chat.header('GCInclude'):append(chat.message('The GearLv list could not be drawn, use /gearlevel instead. ' .. tostring(err))))
    end
end

return gearlevel
