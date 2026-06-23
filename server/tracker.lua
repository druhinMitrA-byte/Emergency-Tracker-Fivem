TrackerService = {}

local trackers = {}
local batteries = {}
local framework
local QBCore
local lastToggle = {}
local lastPanic = {}

local function detectFramework()
    if Config.Framework == 'qbx' or (Config.Framework == 'auto' and GetResourceState('qbx_core'):find('start')) then
        framework = 'qbx'
    elseif Config.Framework == 'qb' or (Config.Framework == 'auto' and GetResourceState('qb-core'):find('start')) then
        framework = 'qb'
        QBCore = exports['qb-core']:GetCoreObject()
    else
        error('[emergency_tracker] No supported framework is running.')
    end
    EmergencyTracker.debug('Using framework: %s', framework)
end

local function getPlayer(source)
    if framework == 'qbx' then return exports.qbx_core:GetPlayer(source) end
    return QBCore.Functions.GetPlayer(source)
end

local function getPlayerData(source)
    local player = getPlayer(source)
    return player and player.PlayerData or nil
end

local function characterName(data)
    local info = data.charinfo or {}
    local name = (('%s %s'):format(info.firstname or '', info.lastname or '')):gsub('^%s+', ''):gsub('%s+$', '')
    return name ~= '' and name or GetPlayerName(data.source) or 'Unknown'
end

local function hasItem(source, item)
    if not Config.RequireTrackerItem and item == Config.TrackerItem then return true end
    return (exports.ox_inventory:GetItemCount(source, item) or 0) > 0
end

local function onDuty(job)
    return not Config.RequireDuty or job.onduty == true
end

local function authorized(data)
    return data and data.job and EmergencyTracker.jobConfig(data.job.name) ~= nil
end

local function isDowned(data)
    local metadata = data.metadata or {}
    for i = 1, #Config.DownedMetadata do
        if metadata[Config.DownedMetadata[i]] then return true end
    end
    return false
end

local function isCommandCenter(source, data)
    if not Config.CommandCenter.enabled then return false end
    if Config.CommandCenter.acePermission and IsPlayerAceAllowed(source, Config.CommandCenter.acePermission) then return true end
    local minimum = data and data.job and Config.CommandCenter.jobs[data.job.name]
    return minimum ~= nil and EmergencyTracker.gradeLevel(data.job) >= minimum and onDuty(data.job)
end

local function notify(source, key, replacements)
    local message = Config.Notifications[key]
    if not message then return end
    local payload = {
        title = message.title,
        description = message.description,
        type = message.type,
        duration = 5000
    }
    if replacements then payload.description = EmergencyTracker.replaceTokens(payload.description, replacements) end
    TriggerClientEvent('emergency_tracker:client:notify', source, payload)
end

local function saveState(source, enabled)
    local data = getPlayerData(source)
    if not data then return end
    TrackerDatabase.save(data.citizenid, characterName(data), data.job.name, enabled)
end

local function setStateBag(source, enabled)
    local player = Player(source)
    if player then player.state:set('emergencyTracker', enabled, true) end
end

local function setEnabled(source, enabled, reason)
    local data = getPlayerData(source)
    local tracker = trackers[source]

    if not enabled then
        if tracker then
            trackers[source] = nil
            setStateBag(source, false)
            saveState(source, false)
            TriggerClientEvent('emergency_tracker:client:selfState', source, false, batteries[source] or 0)
            if reason then notify(source, reason) end
        end
        return false
    end

    if not authorized(data) then notify(source, 'emergencyOnly') return false end
    if not onDuty(data.job) then notify(source, 'offDuty') return false end
    if not hasItem(source, Config.TrackerItem) then notify(source, 'unavailable') return false end

    local battery = tracker and tracker.battery or batteries[source] or Config.Battery.defaultLevel
    if Config.Battery.enabled and battery <= 0 then notify(source, 'batteryEmpty') return false end

    trackers[source] = tracker or { battery = battery, panicUntil = 0, lastDrain = os.time() }
    batteries[source] = battery
    setStateBag(source, true)
    saveState(source, true)
    TriggerClientEvent('emergency_tracker:client:selfState', source, true, trackers[source].battery)
    notify(source, 'activated')
    return true
end

local function callsign(data, jobConfig)
    local value = (data.metadata or {}).callsign
    if value and tostring(value) ~= '' then return tostring(value) end
    return EmergencyTracker.replaceTokens(Config.Blip.fallbackCallsignFormat, {
        job = jobConfig.label,
        id = data.source
    })
end

local function buildUnit(source, tracker, now)
    local data = getPlayerData(source)
    if not authorized(data) or not onDuty(data.job) or not hasItem(source, Config.TrackerItem) then return nil end

    local ped = GetPlayerPed(source)
    if not ped or ped == 0 then return nil end

    local entity = ped
    if Config.VehicleTracking.enabled and Config.VehicleTracking.trackVehicleWhenInside then
        local vehicle = GetVehiclePedIsIn(ped, false)
        if vehicle and vehicle ~= 0 then entity = vehicle end
    end

    local coords = GetEntityCoords(entity)
    local jobConfig = EmergencyTracker.jobConfig(data.job.name)
    local unitCallsign = callsign(data, jobConfig)
    local panic = tracker.panicUntil > now
    local downed = isDowned(data)

    return {
        source = source,
        x = math.floor(coords.x * 10 + 0.5) / 10,
        y = math.floor(coords.y * 10 + 0.5) / 10,
        z = math.floor(coords.z * 10 + 0.5) / 10,
        heading = math.floor(GetEntityHeading(entity) + 0.5),
        job = data.job.name,
        label = jobConfig.label,
        callsign = unitCallsign,
        name = EmergencyTracker.replaceTokens(Config.Blip.nameFormat, {
            callsign = unitCallsign,
            name = characterName(data),
            job = jobConfig.label,
            id = source
        }),
        color = panic and Config.Blip.panicColor or (downed and Config.Blip.downedColor or jobConfig.color),
        sprite = panic and Config.Blip.panicSprite or Config.Blip.sprite,
        panic = panic,
        downed = downed,
        battery = tracker.battery
    }
end

function TrackerService.toggle(source)
    local now = GetGameTimer()
    if lastToggle[source] and now - lastToggle[source] < 1000 then return end
    lastToggle[source] = now
    if trackers[source] then
        setEnabled(source, false)
        notify(source, 'deactivated')
    else
        setEnabled(source, true)
    end
end

function TrackerService.disable(source, reason)
    setEnabled(source, false, reason)
end

function TrackerService.panic(source)
    local tracker = trackers[source]
    if not tracker then notify(source, 'unavailable') return end
    local now = GetGameTimer()
    if lastPanic[source] and now - lastPanic[source] < 3000 then return end
    lastPanic[source] = now
    tracker.panicUntil = os.time() + math.ceil(Config.Blip.panicDuration / 1000)
    notify(source, 'panic')
end

function TrackerService.recharge(source)
    local data = getPlayerData(source)
    if not authorized(data) then notify(source, 'emergencyOnly') return end

    if Config.Battery.consumeRechargeItem then
        if not hasItem(source, Config.Battery.rechargeItem) then notify(source, 'unavailable') return end
        local removed = exports.ox_inventory:RemoveItem(source, Config.Battery.rechargeItem, 1)
        if not removed then notify(source, 'unavailable') return end
    end

    local tracker = trackers[source]
    local currentBattery = tracker and tracker.battery or batteries[source] or Config.Battery.defaultLevel
    local chargedBattery = math.min(100, currentBattery + Config.Battery.rechargeAmount)
    batteries[source] = chargedBattery
    if tracker then
        tracker.battery = chargedBattery
        tracker.lastDrain = os.time()
        TriggerClientEvent('emergency_tracker:client:selfState', source, true, tracker.battery)
    end
    notify(source, 'recharged', { battery = chargedBattery })
end

function TrackerService.status()
    local result = {}
    local now = os.time()
    for source, tracker in pairs(trackers) do
        local unit = buildUnit(source, tracker, now)
        if unit then result[#result + 1] = unit end
    end
    return result
end

function TrackerService.reloadConfig()
    local sourceCode = LoadResourceFile(GetCurrentResourceName(), 'config.lua')
    local chunk, loadError = load(sourceCode, '@emergency_tracker/config.lua', 't', _ENV)
    if not chunk then return false, loadError end
    chunk()
    TriggerClientEvent('emergency_tracker:client:config', -1, Config)
    return true
end

CreateThread(function()
    detectFramework()
    while true do
        Wait(Config.UpdateInterval)
        local now = os.time()
        local units = {}

        for source, tracker in pairs(trackers) do
            local data = getPlayerData(source)
            if not data or not authorized(data) then
                setEnabled(source, false)
            elseif not hasItem(source, Config.TrackerItem) then
                setEnabled(source, false, 'removed')
            else
                if Config.Battery.enabled then
                    local interval = math.max(1, math.ceil(Config.Battery.drainInterval / 1000))
                    if now - tracker.lastDrain >= interval then
                        local ticks = math.floor((now - tracker.lastDrain) / interval)
                        tracker.battery = math.max(0, tracker.battery - ticks * Config.Battery.drainAmount)
                        batteries[source] = tracker.battery
                        tracker.lastDrain = tracker.lastDrain + ticks * interval
                        TriggerClientEvent('emergency_tracker:client:selfState', source, true, tracker.battery)
                        if tracker.battery <= 0 then
                            notify(source, 'batteryEmpty')
                            setEnabled(source, false)
                        end
                    end
                end

                if trackers[source] and onDuty(data.job) then
                    local unit = buildUnit(source, tracker, now)
                    if unit then units[#units + 1] = unit end
                end
            end
        end

        for _, playerId in ipairs(GetPlayers()) do
            local source = tonumber(playerId)
            local data = getPlayerData(source)
            if data and authorized(data) and (trackers[source] or isCommandCenter(source, data)) and onDuty(data.job) then
                TriggerClientEvent('emergency_tracker:client:update', source, units)
            else
                TriggerClientEvent('emergency_tracker:client:update', source, {})
            end
        end
    end
end)

AddEventHandler('playerDropped', function()
    local source = source
    if trackers[source] then saveState(source, false) end
    trackers[source] = nil
    batteries[source] = nil
    lastToggle[source] = nil
    lastPanic[source] = nil
end)

AddEventHandler('QBCore:Server:OnPlayerUnload', function(source)
    if trackers[source] then saveState(source, false) end
    trackers[source] = nil
    batteries[source] = nil
    lastToggle[source] = nil
    lastPanic[source] = nil
end)

AddEventHandler('QBCore:Server:OnJobUpdate', function(source, job)
    if trackers[source] and not EmergencyTracker.jobConfig(job.name) then setEnabled(source, false) end
end)
