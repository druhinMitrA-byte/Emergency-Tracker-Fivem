# Emergency Tracker

Production-ready emergency GPS tracking for QBX Core and QBCore. Coordinates are read from server entities; clients cannot submit positions, jobs, duty state, names, or blip data.

## Features

- Physical `tracker_device` item and `/tracker` toggle
- Configurable emergency jobs, colors, labels, sprite, scale, and name formatting
- Server-authoritative live player or vehicle coordinates
- Duty, job, item-removal, disconnect, downed, and battery handling
- Panic beacon with a flashing emergency blip
- Callsigns from player metadata with a configurable fallback
- Command-center viewing by job grade or ACE
- MariaDB activity state/logging
- QBX Core and QBCore support

## Installation

1. Keep this folder at `[coustom_scripts]/emergency_tracker`.
2. The item definitions are installed in `ox_inventory/data/items.lua`.
3. The table creates itself on resource start. You can also import `sql/emergency_tracker.sql`.
4. Add `ensure emergency_tracker` after `ox_lib`, `oxmysql`, `ox_inventory`, and your framework in `server.cfg`.
5. Restart the server so ox_inventory reloads its item definitions.

Optional ACE permissions:

```cfg
add_ace group.admin emergency_tracker.admin allow
add_ace group.admin emergency_tracker.commandcenter allow
```

Give an emergency employee a tracker:

```text
/giveitem [id] tracker_device 1
/giveitem [id] tracker_battery 1
```

## Commands

- `/tracker` toggles the tracker.
- `/panic` activates the panic beacon while the tracker is on.
- `/trackercharge` consumes a configured battery item and recharges the tracker.
- `/trackerstatus` lists active units; requires `emergency_tracker.admin`.
- `/trackerreload` reloads `config.lua`; requires `emergency_tracker.admin`.

## Configuration

Add jobs only in `Config.EmergencyJobs`; no core logic changes are needed. Callsign/name templates support `{callsign}`, `{name}`, `{job}`, and `{id}`.

Battery is online-session state by design. Database state is intended for logging/future expansion and is reset to disabled after a resource/server restart.

