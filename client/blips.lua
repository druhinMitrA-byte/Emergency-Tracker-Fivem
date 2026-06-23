TrackerBlips = {}

local blips = {}

local function remove(source)
    local entry = blips[source]
    if not entry then return end
    if DoesBlipExist(entry.handle) then RemoveBlip(entry.handle) end
    blips[source] = nil
end

local function create(unit)
    local handle = AddBlipForCoord(unit.x, unit.y, unit.z)
    SetBlipAsShortRange(handle, Config.Blip.shortRange)
    SetBlipScale(handle, Config.Blip.scale)
    SetBlipDisplay(handle, 4)
    blips[unit.source] = { handle = handle }
    return handle
end

function TrackerBlips.update(units)
    local seen = {}
    for i = 1, #units do
        local unit = units[i]
        seen[unit.source] = true
        local entry = blips[unit.source]
        local handle = entry and entry.handle or create(unit)

        SetBlipCoords(handle, unit.x, unit.y, unit.z)
        SetBlipSprite(handle, unit.sprite)
        SetBlipColour(handle, unit.color)
        SetBlipScale(handle, Config.Blip.scale)
        SetBlipAsShortRange(handle, Config.Blip.shortRange)
        if Config.Blip.showHeading then
            ShowHeadingIndicatorOnBlip(handle, true)
            SetBlipRotation(handle, unit.heading)
        end
        SetBlipFlashes(handle, Config.Blip.panicFlashes and unit.panic)
        BeginTextCommandSetBlipName('STRING')
        AddTextComponentString(unit.name)
        EndTextCommandSetBlipName(handle)
    end

    for source in pairs(blips) do
        if not seen[source] then remove(source) end
    end
end

function TrackerBlips.clear()
    for source in pairs(blips) do remove(source) end
end

