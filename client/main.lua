RegisterNetEvent('emergency_tracker:client:update', function(units)
    TrackerBlips.update(units)
end)

RegisterNetEvent('QBCore:Client:OnPlayerUnload', function()
    TrackerBlips.clear()
end)

AddEventHandler('onResourceStop', function(resource)
    if resource == GetCurrentResourceName() then TrackerBlips.clear() end
end)

