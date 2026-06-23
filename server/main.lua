RegisterNetEvent('emergency_tracker:server:toggle', function()
    TrackerService.toggle(source)
end)

RegisterNetEvent('emergency_tracker:server:panic', function()
    TrackerService.panic(source)
end)

lib.addCommand('tracker', { help = 'Toggle your emergency tracker' }, function(source)
    TrackerService.toggle(source)
end)

lib.addCommand('panic', { help = 'Activate your emergency panic beacon' }, function(source)
    TrackerService.panic(source)
end)

lib.addCommand('trackercharge', { help = 'Recharge your emergency tracker' }, function(source)
    TrackerService.recharge(source)
end)

lib.addCommand('trackerstatus', { help = 'List active emergency trackers' }, function(source)
    if source ~= 0 and not IsPlayerAceAllowed(source, Config.AdminAce) then
        TriggerClientEvent('emergency_tracker:client:notify', source, Config.Notifications.noPermission)
        return
    end

    local units = TrackerService.status()
    if source == 0 then
        print(('[emergency_tracker] %d active tracker(s)'):format(#units))
        for i = 1, #units do
            print(('[%d] %s - %s - battery %d%%'):format(units[i].source, units[i].name, units[i].job, units[i].battery))
        end
    else
        TriggerClientEvent('emergency_tracker:client:status', source, units)
    end
end)

lib.addCommand('trackerreload', { help = 'Reload emergency tracker configuration' }, function(source)
    if source ~= 0 and not IsPlayerAceAllowed(source, Config.AdminAce) then
        TriggerClientEvent('emergency_tracker:client:notify', source, Config.Notifications.noPermission)
        return
    end

    local success, loadError = TrackerService.reloadConfig()
    local message = success and 'Configuration reloaded.' or ('Reload failed: %s'):format(loadError)
    if source == 0 then
        print('[emergency_tracker] ' .. message)
    else
        TriggerClientEvent('emergency_tracker:client:notify', source, {
            title = 'Emergency Tracker',
            description = message,
            type = success and 'success' or 'error'
        })
    end
end)

