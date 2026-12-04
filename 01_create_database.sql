-- =====================================================================
-- UK Train Rides Project  |  MySQL Phase
-- Step 1: Create Database
-- =====================================================================

DROP DATABASE IF EXISTS uk_train_rides;

CREATE DATABASE uk_train_rides
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_0900_ai_ci;

USE uk_train_rides;

-- Check
SHOW DATABASES LIKE 'uk_train_rides';
