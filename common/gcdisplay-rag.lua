local visibilityOnLoad = true -- Default visibility of the UI element on loading the game / switching jobs.
local positionOnLoad_x = 0 -- Default X position of the UI element. Ignored while centerOnScreen is true.
local positionOnLoad_y = 30 -- Pixels from the top of the screen (30 = just below the row of addon buttons, 0 = very top).
local centerOnScreen = true -- Keeps the UI element centered horizontally.
local centerOffset_x = 0 -- Pixels to nudge the centered element right (positive) or left (negative).

--[[
--------------------------------
Everything below can be ignored.
--------------------------------
]]

-- Modified from https://github.com/GetAwayCoxn/Luashitacast-Profiles

local Toggles = {}
local Cycles = {}
local fonts = require('fonts')

local gcdisplay = {
    IdleSet = 'Normal'
}

local fontSettings = {
    visible = visibilityOnLoad,
    font_family = 'Consolas',
    font_height = 12,
    color = 0xFFFFFFFF,
    color_outline = 0xFF000000,
    position_x = positionOnLoad_x,
    position_y = positionOnLoad_y,
    draw_flags = 0x10,
    background =
    T{
        visible = false,
    },
}

-- ------------------------------------------------------------
-- Zone / region readout shown to the right of IdleSet at all times.
-- Zone name comes from the game's zone resource table. Region name comes
-- from conquest.lua (conquest:GetZoneRegion) and shows N/A for zones that
-- have no region there (cities, Dynamis, Jeuno, Adoulin, etc).
-- ------------------------------------------------------------
local lastZoneId = -1
local cachedZoneName = 'Unknown'

local function GetZoneAndRegion()
    local zoneName = 'Unknown'
    local regionName = 'N/A'

    local okId, zoneId = pcall(function()
        return AshitaCore:GetMemoryManager():GetParty():GetMemberZone(0)
    end)

    if (okId and zoneId ~= nil and zoneId > 0) then
        -- Only look the zone name up again when the zone actually changes.
        if (zoneId ~= lastZoneId) then
            lastZoneId = zoneId
            local okName, name = pcall(function()
                return AshitaCore:GetResourceManager():GetString('zones.names', zoneId)
            end)
            if (okName and name ~= nil and name ~= '') then
                cachedZoneName = name
            else
                cachedZoneName = 'Zone ' .. tostring(zoneId)
            end
        end
        zoneName = cachedZoneName

        -- conquest is a global loaded by gcinclude-rag.lua. Wrapped so the
        -- display keeps working even if conquest.lua is not updated yet.
        if (conquest ~= nil and conquest.GetZoneRegion ~= nil) then
            local okRegion, region = pcall(function()
                return conquest:GetZoneRegion(zoneId)
            end)
            if (okRegion and region ~= nil and region ~= '') then
                regionName = region
            end
        end
    end

    return zoneName, regionName
end

-- ------------------------------------------------------------
-- Horizontal centering. The font has no center alignment, so X is worked out
-- from the screen width and the rendered text width.
-- ------------------------------------------------------------
local function GetScreenWidth()
    local ok, width = pcall(function()
        local res, viewport = require('d3d8').get_device():GetViewport()
        if (res == 0 and viewport ~= nil) then
            return viewport.Width
        end
    end)
    if (ok and width ~= nil and width > 0) then
        return width
    end

    -- Fall back to the window width from the Ashita boot profile.
    return AshitaCore:GetConfigurationManager():GetInt32('boot', 'ffxi.registry', '0001', 0)
end

-- The text as drawn, without the color tags.
local function PlainText(text)
    return (text:gsub('|c%x%x%x%x%x%x%x%x|', ''):gsub('|r', ''))
end

local function GetTextWidth(fontObject, text)
    local ok, width = pcall(function()
        local size = SIZE.new()
        fontObject:GetTextSize(size)
        return size.cx
    end)
    if (ok and width ~= nil and width > 0) then
        return width
    end

    -- Estimate if the size can't be read: Consolas is monospaced.
    return math.floor(#PlainText(text) * fontSettings.font_height * 0.73)
end

local function CenterFont(fontObject, text)
    local screenWidth = GetScreenWidth()
    if (screenWidth == nil or screenWidth <= 0) then
        return
    end

    local x = math.floor((screenWidth - GetTextWidth(fontObject, text)) / 2) + centerOffset_x
    fontObject.position_x = math.max(x, 0)
end

function gcdisplay.AdvanceCycle(name)
    local ctable = Cycles[name]
    if (type(ctable) ~= 'table') then
        return
    end

    ctable.Index = ctable.Index + 1
    if (ctable.Index > #ctable.Array) then
        ctable.Index = 1
    end
end

function gcdisplay.SetCycleIndex(name, index)
    local ctable = Cycles[name]
    if (type(ctable) ~= 'table') then
        return
    end

    if (type(index) == 'number' and ctable.Array[index] ~= nil) then
        ctable.Index = index
    end
end

function gcdisplay.AdvanceToggle(name)
    if (type(Toggles[name]) ~= 'boolean') then
        return
    elseif Toggles[name] then
        Toggles[name] = false
    else
        Toggles[name] = true
    end
end

function gcdisplay.CreateToggle(name, default)
    Toggles[name] = default
end

function gcdisplay.GetToggle(name)
    if (Toggles[name] ~= nil) then
        return Toggles[name]
    else
        return false
    end
end

function gcdisplay.CreateCycle(name, values)
    local newCycle = {
        Index = 1,
        Array = values
    }
    Cycles[name] = newCycle
end

function gcdisplay.GetCycle(name)
    local ctable = Cycles[name]
    if (type(ctable) == 'table') then
        return ctable.Array[ctable.Index]
    else
        return 'Unknown'
    end
end

function gcdisplay.Unload()
    if (gcdisplay.FontObject ~= nil) then
        gcdisplay.FontObject:SetVisible(false)
        gcdisplay.FontObject:destroy()
        gcdisplay.FontObject = nil
    end
    ashita.events.unregister('d3d_present', 'gcdisplay_present_cb')
    ashita.events.unregister('command', 'gcdisplay_command_cb')
end

function gcdisplay.Load()
    if (gcdisplay.FontObject ~= nil) then
        gcdisplay.FontObject:SetVisible(false)
        gcdisplay.FontObject:destroy()
        gcdisplay.FontObject = nil
    end
    gcdisplay.FontObject = fonts.new(fontSettings)

    local player = gData.GetPlayer()
    local job = player.MainJob

    ashita.events.register('d3d_present', 'gcdisplay_present_cb', function ()
        local display = '  ' .. job

        for k, v in pairs(Toggles) do
            display = display .. ' '
            if (v == true) then
                display = display .. '|cFF5FFF5F|' .. k .. '|r'
            else
                display = display .. '|cFF989898|' .. k .. '|r'
            end
        end

        local tpOff = gcdisplay.GetCycle('TP') == 'Off'
        for key, value in pairs(Cycles) do
            if (not (tpOff and key == 'Weapon Loadout')) then
                display = display .. '   ' .. key .. ': ' .. '|cFF5FFF5F|' .. value.Array[value.Index] .. '|r'
            end
        end
        -- While a holiday set is on (see sets.lua), show its name here instead of IdleSet.
        -- gcdisplay.IdleSet is not changed, so it comes back when the holiday is turned off.
        local holidayName = (holiday ~= nil and holiday.DisplayName ~= nil) and holiday.DisplayName() or nil
        if (holidayName ~= nil) then
            display = display .. '   ' .. 'IdleSet' .. ': ' .. '|cFFFFD700|' .. holidayName .. '|r' .. ' '
        else
            display = display .. '   ' .. 'IdleSet' .. ': ' .. '|cFF5FFF5F|' .. gcdisplay.IdleSet .. '|r' .. ' '
        end

        -- Gear level entry; its position is remembered for the click area below.
        local gearStart, gearLength = nil, 0
        if (gearlevel ~= nil) then
            local gearText = gearlevel.BarText()
            display = display .. '  '
            gearStart, gearLength = #PlainText(display), #PlainText(gearText)
            display = display .. gearText .. ' '
        end

        -- Zone and region, always shown to the right of IdleSet.
        local zoneName, regionName = GetZoneAndRegion()
        display = display .. '  ' .. 'Zone' .. ': ' .. '|cFF5FBFFF|' .. zoneName .. '|r'
        if (regionName == 'N/A') then
            display = display .. '  ' .. 'Region' .. ': ' .. '|cFF989898|' .. regionName .. '|r' .. ' '
        else
            display = display .. '  ' .. 'Region' .. ': ' .. '|cFF5FBFFF|' .. regionName .. '|r' .. ' '
        end

        gcdisplay.FontObject.text = display

        if (centerOnScreen) then
            CenterFont(gcdisplay.FontObject, display)
        end

        -- Clickable area on top of the GearLv entry (gearlevel.lua). The font is monospaced, so its
        -- place follows from the number of characters in front of it.
        if (gearStart ~= nil and gcdisplay.FontObject.visible) then
            local charWidth = GetTextWidth(gcdisplay.FontObject, display) / #PlainText(display)
            gearlevel.Draw(
                math.floor(gcdisplay.FontObject.position_x + gearStart * charWidth),
                gcdisplay.FontObject.position_y,
                math.ceil(gearLength * charWidth),
                math.ceil(fontSettings.font_height * 1.6)
            )
        end
    end)

    ashita.events.register('command', 'gcdisplay_command_cb', function (e)
        local args = e.command:args()
        if #args == 0 or args[1] ~= '/gcdisplay' then
            return
        end

        e.blocked = true

        if #args == 1 and gcdisplay.FontObject ~= nil then
            gcdisplay.FontObject.visible = not gcdisplay.FontObject.visible
        end
    end)
end

return gcdisplay