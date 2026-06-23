CREATE TABLE IF NOT EXISTS `emergency_trackers` (
    `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `citizenid` VARCHAR(64) NOT NULL,
    `name` VARCHAR(100) NOT NULL,
    `job` VARCHAR(50) NOT NULL,
    `tracker_enabled` TINYINT(1) NOT NULL DEFAULT 0,
    `last_updated` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    UNIQUE KEY `uq_emergency_trackers_citizenid` (`citizenid`),
    KEY `idx_emergency_trackers_enabled` (`tracker_enabled`),
    KEY `idx_emergency_trackers_job` (`job`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

