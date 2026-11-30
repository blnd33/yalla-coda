-- =============================================================
--  Yalla Coda - MySQL schema
--  Import in phpMyAdmin: Import tab -> choose this file -> Go.
--  (It creates the database `yalla_coda` itself.)
-- =============================================================

CREATE DATABASE IF NOT EXISTS `yalla_coda`
  CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE `yalla_coda`;

-- -------------------------------------------------------------
--  Players
-- -------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `users` (
  `id`            INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `username`      VARCHAR(32)  NOT NULL,
  `email`         VARCHAR(191) NULL DEFAULT NULL,
  `password_hash` VARCHAR(255) NOT NULL,
  `avatar`        VARCHAR(32)  NOT NULL DEFAULT 'fox',
  `coins`         INT UNSIGNED NOT NULL DEFAULT 1000,
  `gems`          INT UNSIGNED NOT NULL DEFAULT 50,
  `level`         INT UNSIGNED NOT NULL DEFAULT 1,
  `xp`            INT UNSIGNED NOT NULL DEFAULT 0,
  `games_played`  INT UNSIGNED NOT NULL DEFAULT 0,
  `games_won`     INT UNSIGNED NOT NULL DEFAULT 0,
  `status`        ENUM('active','banned') NOT NULL DEFAULT 'active',
  -- SHA-256 of the bearer token (the raw token only ever lives in the app).
  `auth_token`    CHAR(64)     NULL DEFAULT NULL,
  `created_at`    TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at`    TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_users_username` (`username`),
  UNIQUE KEY `uq_users_email` (`email`),
  KEY `idx_users_auth_token` (`auth_token`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- -------------------------------------------------------------
--  Admin accounts for the control panel
-- -------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `admins` (
  `id`            INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `username`      VARCHAR(64)  NOT NULL,
  `password_hash` VARCHAR(255) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_admins_username` (`username`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- -------------------------------------------------------------
--  Audit trail of every admin change
-- -------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `admin_log` (
  `id`          INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `admin_user`  VARCHAR(64)  NOT NULL,
  `user_id`     INT UNSIGNED NULL DEFAULT NULL,
  `action`      VARCHAR(32)  NOT NULL,
  `details`     TEXT         NULL,
  `created_at`  TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_admin_log_user` (`user_id`),
  KEY `idx_admin_log_created` (`created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- -------------------------------------------------------------
--  Default admin:  username "admin"  /  password "admin123"
--  Hash generated with PHP: password_hash('admin123', PASSWORD_BCRYPT)
--  CHANGE THIS PASSWORD before putting the panel on any network.
-- -------------------------------------------------------------
INSERT INTO `admins` (`username`, `password_hash`) VALUES
  ('admin', '$2y$10$7A.IcLnRrmJpFkkuPGhgiuFlpUWSYrYtgLA1xo.mHD1tfwI/bYHNm')
ON DUPLICATE KEY UPDATE `username` = `username`;
