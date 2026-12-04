-- =====================================================================
-- UK Train Rides Project  |  MySQL Workbench Phase
-- Step 2: Import Dataset -> Raw Table
-- ---------------------------------------------------------------------
-- TrainRides_Raw keeps the file exactly as it is (all columns as text),
-- so nothing is lost during import. Types are fixed in Step 4.
--
-- File facts: separator ';' | header row | Windows line endings
--             31,653 rows | 17 columns
--
-- Before running LOAD DATA in MySQL Workbench (one time only):
--   1) Database > Manage Connections > your connection > Advanced
--      > in "Others" add the line:  OPT_LOCAL_INFILE=1
--   2) Reconnect, then change the file path below to where the CSV is.
--      Use forward slashes  /  in the path.
-- =====================================================================

USE uk_train_rides;

SET GLOBAL local_infile = 1;

DROP TABLE IF EXISTS TrainRides_Raw;

CREATE TABLE TrainRides_Raw (
    Transaction_ID        VARCHAR(100),
    Date_of_Purchase      VARCHAR(50),
    Time_of_Purchase      VARCHAR(50),
    Purchase_Type         VARCHAR(50),
    Payment_Method        VARCHAR(50),
    Railcard              VARCHAR(50),
    Ticket_Class          VARCHAR(50),
    Ticket_Type           VARCHAR(50),
    Price                 VARCHAR(50),
    Departure_Station     VARCHAR(100),
    Arrival_Destination   VARCHAR(100),
    Date_of_Journey       VARCHAR(50),
    Departure_Time        VARCHAR(50),
    Arrival_Time          VARCHAR(50),
    Actual_Arrival_Time   VARCHAR(50),
    Journey_Status        VARCHAR(50),
    Refund_Request        VARCHAR(50)
);

-- >>> Change this path to the CSV location on your computer <<<
LOAD DATA LOCAL INFILE 'C:/Users/YourName/Downloads/UK_Train_Rides_new_1.csv'
INTO TABLE TrainRides_Raw
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ';'
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES;

-- Expected: 31,653 rows
SELECT COUNT(*) AS Raw_Rows FROM TrainRides_Raw;
