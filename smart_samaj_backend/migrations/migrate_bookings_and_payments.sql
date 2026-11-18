-- SamajSetu Migration: Bookings and Payments Schema Alignment
-- Safe, non-destructive migration script

USE `samaj_setu`;

-- 1. Ensure `hall_sections` has `has_ac`
SET @col_exists = (
  SELECT COUNT(*) FROM information_schema.COLUMNS
  WHERE TABLE_SCHEMA = DATABASE()
    AND TABLE_NAME = 'hall_sections'
    AND COLUMN_NAME = 'has_ac'
);

SET @sql = IF(@col_exists = 0,
  'ALTER TABLE `hall_sections` ADD COLUMN `has_ac` TINYINT(1) NOT NULL DEFAULT 0 AFTER `price_per_day`',
  'SELECT "Column has_ac already exists on hall_sections"'
);
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

-- 2. Ensure `bookings` has `end_date`
SET @col_exists = (
  SELECT COUNT(*) FROM information_schema.COLUMNS
  WHERE TABLE_SCHEMA = DATABASE()
    AND TABLE_NAME = 'bookings'
    AND COLUMN_NAME = 'end_date'
);
SET @sql = IF(@col_exists = 0,
  'ALTER TABLE `bookings` ADD COLUMN `end_date` DATE DEFAULT NULL AFTER `booking_date`',
  'SELECT "Column end_date already exists on bookings"'
);
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

-- 3. Ensure `bookings` has `time_slot`
SET @col_exists = (
  SELECT COUNT(*) FROM information_schema.COLUMNS
  WHERE TABLE_SCHEMA = DATABASE()
    AND TABLE_NAME = 'bookings'
    AND COLUMN_NAME = 'time_slot'
);
SET @sql = IF(@col_exists = 0,
  'ALTER TABLE `bookings` ADD COLUMN `time_slot` ENUM("morning", "evening", "full_day") NOT NULL DEFAULT "full_day" AFTER `end_date`',
  'SELECT "Column time_slot already exists on bookings"'
);
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

-- 4. Ensure `bookings` has `is_ac`
SET @col_exists = (
  SELECT COUNT(*) FROM information_schema.COLUMNS
  WHERE TABLE_SCHEMA = DATABASE()
    AND TABLE_NAME = 'bookings'
    AND COLUMN_NAME = 'is_ac'
);
SET @sql = IF(@col_exists = 0,
  'ALTER TABLE `bookings` ADD COLUMN `is_ac` TINYINT(1) NOT NULL DEFAULT 0 AFTER `guest_count`',
  'SELECT "Column is_ac already exists on bookings"'
);
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

-- 5. Ensure `bookings` has `special_note`
SET @col_exists = (
  SELECT COUNT(*) FROM information_schema.COLUMNS
  WHERE TABLE_SCHEMA = DATABASE()
    AND TABLE_NAME = 'bookings'
    AND COLUMN_NAME = 'special_note'
);
SET @sql = IF(@col_exists = 0,
  'ALTER TABLE `bookings` ADD COLUMN `special_note` VARCHAR(200) DEFAULT NULL AFTER `is_ac`',
  'SELECT "Column special_note already exists on bookings"'
);
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

-- 6. Ensure `bookings` has `payment_option`
SET @col_exists = (
  SELECT COUNT(*) FROM information_schema.COLUMNS
  WHERE TABLE_SCHEMA = DATABASE()
    AND TABLE_NAME = 'bookings'
    AND COLUMN_NAME = 'payment_option'
);
SET @sql = IF(@col_exists = 0,
  'ALTER TABLE `bookings` ADD COLUMN `payment_option` ENUM("half", "full") NOT NULL DEFAULT "half" AFTER `special_note`',
  'SELECT "Column payment_option already exists on bookings"'
);
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

-- 7. Ensure `payments` has `payment_stage`
SET @col_exists = (
  SELECT COUNT(*) FROM information_schema.COLUMNS
  WHERE TABLE_SCHEMA = DATABASE()
    AND TABLE_NAME = 'payments'
    AND COLUMN_NAME = 'payment_stage'
);
SET @sql = IF(@col_exists = 0,
  'ALTER TABLE `payments` ADD COLUMN `payment_stage` ENUM("first_half", "second_half", "full") NOT NULL DEFAULT "first_half" AFTER `payment_mode`',
  'SELECT "Column payment_stage already exists on payments"'
);
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

-- 8. Add index on `utr_number` in `payments` if not already indexed
SET @index_exists = (
  SELECT COUNT(*) FROM information_schema.STATISTICS
  WHERE TABLE_SCHEMA = DATABASE()
    AND TABLE_NAME = 'payments'
    AND INDEX_NAME = 'idx_payments_utr'
);
SET @sql = IF(@index_exists = 0,
  'CREATE INDEX `idx_payments_utr` ON `payments` (`utr_number`)',
  'SELECT "Index idx_payments_utr already exists"'
);
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

-- Migration completed safely.

