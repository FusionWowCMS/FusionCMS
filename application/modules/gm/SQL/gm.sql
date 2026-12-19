-- ---------------------------------------------------------------------------
-- Game Master - module tables
-- ---------------------------------------------------------------------------
-- These tables live in the CMS database. They only store the data that the
-- realm databases cannot hold: ticket priority/assignment, private GM notes
-- and the announcements that were sent.
--
-- The same tables are part of the installer schema
-- (application/modules/install/SQL/fusion_final_full.sql), so a fresh install
-- creates them automatically. This file is kept as a standalone reference and
-- can be imported manually on an existing database. Everything is written
-- with "CREATE TABLE IF NOT EXISTS" so running it twice is harmless.
-- ---------------------------------------------------------------------------

-- ---------------------------------------------------------------------------
-- Extra data of a ticket. One row per ticket and realm; the row is created
-- the first time somebody changes the priority or assigns the ticket.
-- ticket_id points at the id of gm_ticket in the characters database.
-- ---------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS `gm_ticket_meta` (
    `id`          INT(11) UNSIGNED NOT NULL AUTO_INCREMENT,
    `realm_id`    INT(11) UNSIGNED NOT NULL DEFAULT 0,
    `ticket_id`   INT(11) UNSIGNED NOT NULL DEFAULT 0,
    `priority`    ENUM('low','normal','high','urgent') NOT NULL DEFAULT 'normal',
    `assigned_to` INT(11) UNSIGNED NOT NULL DEFAULT 0,
    `note`        TEXT             NULL,
    `updated_by`  INT(11) UNSIGNED NOT NULL DEFAULT 0,
    `updated_at`  INT(11) UNSIGNED NOT NULL DEFAULT 0,
    PRIMARY KEY (`id`),
    UNIQUE KEY `uniq_realm_ticket` (`realm_id`, `ticket_id`),
    KEY `idx_assigned` (`assigned_to`),
    KEY `idx_priority` (`priority`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ---------------------------------------------------------------------------
-- Private notes of the staff about a character. Never shown to the player,
-- they are only visible on the character profile inside the GM dashboard.
-- ---------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS `gm_character_notes` (
    `id`         INT(11) UNSIGNED NOT NULL AUTO_INCREMENT,
    `realm_id`   INT(11) UNSIGNED NOT NULL DEFAULT 0,
    `guid`       INT(11) UNSIGNED NOT NULL DEFAULT 0,
    `note`       TEXT             NULL,
    `created_by` INT(11) UNSIGNED NOT NULL DEFAULT 0,
    `created_at` INT(11) UNSIGNED NOT NULL DEFAULT 0,
    PRIMARY KEY (`id`),
    KEY `idx_character` (`realm_id`, `guid`, `created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ---------------------------------------------------------------------------
-- Announcements that were sent through the dashboard, so the next GM can see
-- what was already broadcasted today.
-- ---------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS `gm_announcements` (
    `id`         INT(11) UNSIGNED NOT NULL AUTO_INCREMENT,
    `realm_id`   INT(11) UNSIGNED NOT NULL DEFAULT 0,
    `message`    TEXT             NOT NULL,
    `sent_by`    INT(11) UNSIGNED NOT NULL DEFAULT 0,
    `sent_at`    INT(11) UNSIGNED NOT NULL DEFAULT 0,
    PRIMARY KEY (`id`),
    KEY `idx_realm_time` (`realm_id`, `sent_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
