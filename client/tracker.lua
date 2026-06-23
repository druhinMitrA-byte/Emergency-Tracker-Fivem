local enabled = false
local battery = 0

exports('useTracker', function()
    TriggerServerEvent('emergency_tracker:server:toggle')
end)

RegisterNetEvent('emergency_tracker:client:selfState', function(state, level)
    enabled = state
    battery = level or 0
end)

RegisterNetEvent('emergency_tracker:client:notify', function(payload)
    lib.notify(payload)
end)

RegisterNetEvent('emergency_tracker:client:status', function(units)
    local options = {}
    for i = 1, #units do
        local unit = units[i]
        options[#options + 1] = {
            title = unit.name,
            description = ('Job: %s | Battery: %d%% | ID: %d'):format(unit.label, unit.battery, unit.source),
            icon = unit.panic and 'triangle-exclamation' or 'location-dot',
            iconColor = unit.panic and '#ef4444' or '#22c55e'
        }
    end
    if #options == 0 then options[1] = { title = 'No active trackers', icon = 'location-crosshairs' } end

    lib.registerContext({
        id = 'emergency_tracker_status',
        title = 'Active Emergency Trackers',
        options = options
    })
    lib.showContext('emergency_tracker_status')
end)

RegisterNetEvent('emergency_tracker:client:config', function(newConfig)
    Config = newConfig
end)

exports('isTrackerEnabled', function()
    return enabled, battery
end)

