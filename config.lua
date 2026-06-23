Config = {}

-- auto, qbx, or qb
Config.Framework = 'auto'
Config.Debug = true

Config.TrackerItem = 'tracker_device'
Config.RequireTrackerItem = true
Config.RequireDuty = true
Config.UpdateInterval = 100
Config.ValidationInterval = 2000

Config.Blip = {
    sprite = 1,
    scale = 0.75,
    shortRange = false,
    showHeading = true,
    nameFormat = '{callsign} | {name}',
    fallbackCallsignFormat = '{job}-{id}',
    downedColor = 1,
    panicColor = 1,
    panicSprite = 161,
    panicDuration = 60000,
    panicFlashes = true
}

Config.EmergencyJobs = {
    police = { color = 3, label = 'Police' },
    ambulance = { color = 1, label = 'EMS' },
    sheriff = { color = 5, label = 'Sheriff' },
    ranger = { color = 25, label = 'Park Ranger' },
    fire = { color = 47, label = 'Fire' }
}

Config.Battery = {
    enabled = true,
    defaultLevel = 100,
    drainAmount = 1,
    drainInterval = 60000,
    rechargeItem = 'tracker_battery',
    rechargeAmount = 100,
    consumeRechargeItem = true
}

Config.VehicleTracking = {
    enabled = true,
    trackVehicleWhenInside = true
}

Config.DownedMetadata = {
    'isdead',
    'inlaststand'
}

-- These viewers can see active units without enabling their own tracker.
Config.CommandCenter = {
    enabled = true,
    jobs = {
        police = 4,
        ambulance = 4,
        sheriff = 4
    },
    acePermission = 'emergency_tracker.commandcenter'
}

Config.AdminAce = 'emergency_tracker.admin'

Config.Notifications = {
    activated = { title = 'Tracker Activated', description = 'Your emergency tracker is now broadcasting.', type = 'success' },
    deactivated = { title = 'Tracker Deactivated', description = 'Your emergency tracker is no longer broadcasting.', type = 'inform' },
    removed = { title = 'Tracker Removed', description = 'Tracking stopped because the tracker device is unavailable.', type = 'error' },
    unavailable = { title = 'Tracker Unavailable', description = 'You need the required tracker item.', type = 'error' },
    emergencyOnly = { title = 'Emergency Personnel Only', description = 'Your current job cannot use this tracker.', type = 'error' },
    offDuty = { title = 'Tracker Paused', description = 'Go on duty before enabling your tracker.', type = 'error' },
    batteryEmpty = { title = 'Battery Empty', description = 'Recharge the tracker before using it.', type = 'error' },
    recharged = { title = 'Tracker Recharged', description = 'Tracker battery restored to {battery}%.', type = 'success' },
    panic = { title = 'Panic Button', description = 'Emergency alert transmitted to all available units.', type = 'error' },
    noPermission = { title = 'Access Denied', description = 'You do not have permission to use this command.', type = 'error' }
}

