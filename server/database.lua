TrackerDatabase = {}

local upsertQuery = [[
    INSERT INTO emergency_trackers (citizenid, name, job, tracker_enabled, last_updated)
    VALUES (?, ?, ?, ?, CURRENT_TIMESTAMP)
    ON DUPLICATE KEY UPDATE
        name = VALUES(name),
        job = VALUES(job),
        tracker_enabled = VALUES(tracker_enabled),
        last_updated = CURRENT_TIMESTAMP
]]

MySQL.ready(function()
    MySQL.query.await([[
        CREATE TABLE IF NOT EXISTS emergency_trackers (
            id INT UNSIGNED NOT NULL AUTO_INCREMENT,
            citizenid VARCHAR(64) NOT NULL,
            name VARCHAR(100) NOT NULL,
            job VARCHAR(50) NOT NULL,
            tracker_enabled TINYINT(1) NOT NULL DEFAULT 0,
            last_updated TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
            PRIMARY KEY (id),
            UNIQUE KEY uq_emergency_trackers_citizenid (citizenid),
            KEY idx_emergency_trackers_enabled (tracker_enabled),
            KEY idx_emergency_trackers_job (job)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
    ]])
    MySQL.update.await('UPDATE emergency_trackers SET tracker_enabled = 0 WHERE tracker_enabled = 1')
end)

function TrackerDatabase.save(citizenid, name, job, enabled)
    if not citizenid then return end
    MySQL.prepare.await(upsertQuery, {
        citizenid,
        name or 'Unknown',
        job or 'unknown',
        enabled and 1 or 0
    })
end

