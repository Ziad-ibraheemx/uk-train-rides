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


-- =====================================================================
-- UK Train Rides Project  |  MySQL Workbench Phase
-- Step 3: Data Exploration (read-only, on TrainRides_Raw)
-- ---------------------------------------------------------------------
-- Findings are written as comments under each query.
-- =====================================================================

USE uk_train_rides;

-- ---------------------------------------------------------------------
-- 1. Show first 10 rows to ensure that data has been uploaded successfully
-- ---------------------------------------------------------------------
SELECT *
FROM TrainRides_Raw
LIMIT 10;

-- ---------------------------------------------------------------------
-- 2. Columns info (names, types, nulls, keys...)
-- ---------------------------------------------------------------------
DESCRIBE TrainRides_Raw;

SELECT COUNT(*) AS Total_Rows FROM TrainRides_Raw;            -- 31,653
SELECT COUNT(*) AS Total_Columns
FROM information_schema.columns
WHERE table_schema = 'uk_train_rides' AND table_name = 'TrainRides_Raw';   -- 17

-- ---------------------------------------------------------------------
-- 3. Check missing values (NULL or empty text)
-- ---------------------------------------------------------------------
SELECT
    SUM(CASE WHEN Transaction_ID      IS NULL OR TRIM(Transaction_ID)      = '' THEN 1 ELSE 0 END) AS Missing_Transaction_ID,
    SUM(CASE WHEN Date_of_Purchase    IS NULL OR TRIM(Date_of_Purchase)    = '' THEN 1 ELSE 0 END) AS Missing_Date_of_Purchase,
    SUM(CASE WHEN Time_of_Purchase    IS NULL OR TRIM(Time_of_Purchase)    = '' THEN 1 ELSE 0 END) AS Missing_Time_of_Purchase,
    SUM(CASE WHEN Purchase_Type       IS NULL OR TRIM(Purchase_Type)       = '' THEN 1 ELSE 0 END) AS Missing_Purchase_Type,
    SUM(CASE WHEN Payment_Method      IS NULL OR TRIM(Payment_Method)      = '' THEN 1 ELSE 0 END) AS Missing_Payment_Method,
    SUM(CASE WHEN Railcard            IS NULL OR TRIM(Railcard)            = '' THEN 1 ELSE 0 END) AS Missing_Railcard,
    SUM(CASE WHEN Ticket_Class        IS NULL OR TRIM(Ticket_Class)        = '' THEN 1 ELSE 0 END) AS Missing_Ticket_Class,
    SUM(CASE WHEN Ticket_Type         IS NULL OR TRIM(Ticket_Type)         = '' THEN 1 ELSE 0 END) AS Missing_Ticket_Type,
    SUM(CASE WHEN Price               IS NULL OR TRIM(Price)               = '' THEN 1 ELSE 0 END) AS Missing_Price,
    SUM(CASE WHEN Departure_Station   IS NULL OR TRIM(Departure_Station)   = '' THEN 1 ELSE 0 END) AS Missing_Departure_Station,
    SUM(CASE WHEN Arrival_Destination IS NULL OR TRIM(Arrival_Destination) = '' THEN 1 ELSE 0 END) AS Missing_Arrival_Destination,
    SUM(CASE WHEN Date_of_Journey     IS NULL OR TRIM(Date_of_Journey)     = '' THEN 1 ELSE 0 END) AS Missing_Date_of_Journey,
    SUM(CASE WHEN Departure_Time      IS NULL OR TRIM(Departure_Time)      = '' THEN 1 ELSE 0 END) AS Missing_Departure_Time,
    SUM(CASE WHEN Arrival_Time        IS NULL OR TRIM(Arrival_Time)        = '' THEN 1 ELSE 0 END) AS Missing_Arrival_Time,
    SUM(CASE WHEN Actual_Arrival_Time IS NULL OR TRIM(Actual_Arrival_Time) = '' THEN 1 ELSE 0 END) AS Missing_Actual_Arrival_Time,
    SUM(CASE WHEN Journey_Status      IS NULL OR TRIM(Journey_Status)      = '' THEN 1 ELSE 0 END) AS Missing_Journey_Status,
    SUM(CASE WHEN Refund_Request      IS NULL OR TRIM(Refund_Request)      = '' THEN 1 ELSE 0 END) AS Missing_Refund_Request
FROM TrainRides_Raw;
-- Finding: no empty cells.

-- Hidden missing values: Actual_Arrival_Time = '0'
SELECT Journey_Status, COUNT(*) AS Count_Of_Zero_Actual_Arrival
FROM TrainRides_Raw
WHERE Actual_Arrival_Time = '0'
GROUP BY Journey_Status;
-- Finding: 1,880 rows, all CANCELLED -> no arrival happened -> will become NULL.

-- ---------------------------------------------------------------------
-- 4. Checking unique values in text columns
-- ---------------------------------------------------------------------
SELECT 'Purchase Type' AS Column_Name, TRIM(Purchase_Type) AS Unique_Value, COUNT(*) AS Count_Of_Value
FROM TrainRides_Raw GROUP BY TRIM(Purchase_Type)
UNION ALL
SELECT 'Payment Method', TRIM(Payment_Method), COUNT(*)
FROM TrainRides_Raw GROUP BY TRIM(Payment_Method)
UNION ALL
SELECT 'Railcard', TRIM(Railcard), COUNT(*)
FROM TrainRides_Raw GROUP BY TRIM(Railcard)
UNION ALL
SELECT 'Ticket Class', TRIM(Ticket_Class), COUNT(*)
FROM TrainRides_Raw GROUP BY TRIM(Ticket_Class)
UNION ALL
SELECT 'Ticket Type', TRIM(Ticket_Type), COUNT(*)
FROM TrainRides_Raw GROUP BY TRIM(Ticket_Type)
UNION ALL
SELECT 'Journey Status', TRIM(Journey_Status), COUNT(*)
FROM TrainRides_Raw GROUP BY TRIM(Journey_Status)
UNION ALL
SELECT 'Refund Request', TRIM(Refund_Request), COUNT(*)
FROM TrainRides_Raw GROUP BY TRIM(Refund_Request);
-- Finding: clean categories, no spelling variations.
-- ('None' in Railcard = no railcard, a real category, not missing.)

-- ---------------------------------------------------------------------
-- 5. Analyze cardinality of stations
-- ---------------------------------------------------------------------
-- i) Count of unique stations
SELECT 'Total Unique Departure Stations' AS Metric,
       COUNT(DISTINCT TRIM(Departure_Station)) AS Value
FROM TrainRides_Raw
UNION ALL
SELECT 'Total Unique Arrival Destinations',
       COUNT(DISTINCT TRIM(Arrival_Destination))
FROM TrainRides_Raw;
-- Finding: 12 departure stations, 32 arrival destinations.

-- ii) The longest station text
SELECT 'Max Station Name Length' AS Metric,
       MAX(CHAR_LENGTH(TRIM(Departure_Station))) AS Value
FROM TrainRides_Raw;

-- iii) The top 10 departure stations
SELECT 'Top 10 Departure Station' AS Metric,
       TRIM(Departure_Station) AS Value,
       COUNT(*) AS Frequency
FROM TrainRides_Raw
GROUP BY TRIM(Departure_Station)
ORDER BY Frequency DESC
LIMIT 10;

-- iv) Same station written in different ways
SELECT Departure_Station, Arrival_Destination, COUNT(*) AS Frequency
FROM TrainRides_Raw
WHERE Arrival_Destination LIKE 'Edinburgh%'
GROUP BY Departure_Station, Arrival_Destination;
-- Finding: 'Edinburgh' (154 rows) and 'Edinburgh Waverley' (178 rows)
--          are the same station -> unify in Step 4.

-- ---------------------------------------------------------------------
-- 6. Duplicates
-- ---------------------------------------------------------------------
SELECT COUNT(*) - COUNT(DISTINCT Transaction_ID) AS Duplicate_Transaction_IDs
FROM TrainRides_Raw;
-- Finding: 0.

-- ---------------------------------------------------------------------
-- 7. Date and time formats (stored as text: dd/mm/yyyy and hh:mm:ss)
-- ---------------------------------------------------------------------
SELECT
    SUM(STR_TO_DATE(Date_of_Purchase, '%d/%m/%Y') IS NULL) AS Invalid_Purchase_Dates,
    SUM(STR_TO_DATE(Date_of_Journey,  '%d/%m/%Y') IS NULL) AS Invalid_Journey_Dates,
    SUM(STR_TO_DATE(Time_of_Purchase, '%H:%i:%s') IS NULL) AS Invalid_Purchase_Times,
    SUM(STR_TO_DATE(Departure_Time,   '%H:%i:%s') IS NULL) AS Invalid_Departure_Times,
    SUM(STR_TO_DATE(Arrival_Time,     '%H:%i:%s') IS NULL) AS Invalid_Arrival_Times,
    SUM(Actual_Arrival_Time <> '0'
        AND STR_TO_DATE(Actual_Arrival_Time, '%H:%i:%s') IS NULL) AS Invalid_Actual_Arrival_Times,
    MIN(STR_TO_DATE(Date_of_Journey, '%d/%m/%Y')) AS First_Journey,
    MAX(STR_TO_DATE(Date_of_Journey, '%d/%m/%Y')) AS Last_Journey
FROM TrainRides_Raw;
-- Finding: all valid. Journeys from 2024-01-01 to 2024-04-30.

-- ---------------------------------------------------------------------
-- 8. Validity checks
-- ---------------------------------------------------------------------
SELECT
    -- A. Non-valid prices (non-numeric, zero or negative)
    SUM(CASE WHEN Price NOT REGEXP '^[0-9]+(\\.[0-9]+)?$'
               OR CAST(Price AS DECIMAL(10,2)) <= 0 THEN 1 ELSE 0 END) AS Invalid_Prices_Count,

    -- B. Actual arrival time before departure time (cancelled rows excluded)
    SUM(CASE WHEN Actual_Arrival_Time <> '0'
              AND TIME(Actual_Arrival_Time) < TIME(Departure_Time) THEN 1 ELSE 0 END) AS Actual_Arrival_Before_Departure_Count,

    -- C. Refund request for on-time journeys
    SUM(CASE WHEN Refund_Request = 'Yes' AND Journey_Status = 'On Time' THEN 1 ELSE 0 END) AS Unjustified_Refund_Count
FROM TrainRides_Raw;
-- Findings:
--   A = 0, C = 0.
--   B = 916: these are NOT errors. They are overnight trains that arrive
--   after midnight (e.g. depart 23:30 -> arrive 01:20). Proof below.

SELECT Departure_Station, Arrival_Destination, Departure_Time, Arrival_Time, Actual_Arrival_Time
FROM TrainRides_Raw
WHERE Actual_Arrival_Time <> '0'
  AND TIME(Actual_Arrival_Time) < TIME(Departure_Time)
LIMIT 10;
-- -> handled in Step 4 by adding 24 hours when calculating durations,
--    instead of deleting the times.

-- ---------------------------------------------------------------------
-- 9. Price statistics and outliers
-- ---------------------------------------------------------------------
-- Min, Max, Average, Median
WITH Ranked AS (
    SELECT CAST(Price AS DECIMAL(10,2)) AS Price,
           ROW_NUMBER() OVER (ORDER BY CAST(Price AS DECIMAL(10,2))) AS rn,
           COUNT(*) OVER () AS n
    FROM TrainRides_Raw
)
SELECT MIN(Price)                 AS Min_Price,
       MAX(Price)                 AS Max_Price,
       ROUND(AVG(Price), 2)       AS Average_Price,
       (SELECT CAST(AVG(Price) AS DECIMAL(10,2)) FROM Ranked
        WHERE rn IN (FLOOR((n + 1) / 2), CEIL((n + 1) / 2))) AS Median_Price
FROM Ranked;
-- Finding: 1 / 267 / 23.44 / 11

-- Q1, Q3, IQR and the upper bound (Q3 + 1.5 * IQR)
WITH Ranked AS (
    SELECT CAST(Price AS DECIMAL(10,2)) AS Price,
           ROW_NUMBER() OVER (ORDER BY CAST(Price AS DECIMAL(10,2))) AS rn,
           COUNT(*) OVER () AS n
    FROM TrainRides_Raw
),
Quartiles AS (
    SELECT
        MAX(CASE WHEN rn = FLOOR(1 + 0.25 * (n - 1)) THEN Price END) AS Q1_Price,
        MAX(CASE WHEN rn = FLOOR(1 + 0.75 * (n - 1)) THEN Price END) AS Q3_Price
    FROM Ranked
)
SELECT Q1_Price,
       Q3_Price,
       Q3_Price - Q1_Price                    AS IQR,
       CAST(Q3_Price + 1.5 * (Q3_Price - Q1_Price) AS DECIMAL(10,2)) AS Upper_Bound
FROM Quartiles;
-- Finding: Q1 = 5, Q3 = 35, IQR = 30, Upper bound = 80

SELECT COUNT(*) AS Outlier_Count
FROM TrainRides_Raw
WHERE CAST(Price AS DECIMAL(10,2)) > 80;
-- Finding: 1,555 tickets above 80.

-- Who are the outliers?
SELECT Ticket_Class, Ticket_Type, COUNT(*) AS Outlier_Tickets,
       MIN(CAST(Price AS DECIMAL(10,2))) AS Min_Price,
       MAX(CAST(Price AS DECIMAL(10,2))) AS Max_Price
FROM TrainRides_Raw
WHERE CAST(Price AS DECIMAL(10,2)) > 80
GROUP BY Ticket_Class, Ticket_Type
ORDER BY Outlier_Tickets DESC;

SELECT Departure_Station, Arrival_Destination, COUNT(*) AS Outlier_Tickets
FROM TrainRides_Raw
WHERE CAST(Price AS DECIMAL(10,2)) > 80
GROUP BY Departure_Station, Arrival_Destination
ORDER BY Outlier_Tickets DESC
LIMIT 10;
-- Finding: high prices are real fares (long routes to/from London,
-- Anytime and First Class tickets), not entry errors.
-- -> kept as they are (see Step 4, section 5).

-- =====================================================================
-- Summary of problems to fix in Step 4 (Data Cleaning)
--   1. All columns are text -> convert to DATE / TIME / DECIMAL.
--   2. Actual_Arrival_Time = '0' for 1,880 cancelled journeys -> NULL.
--   3. 'Edinburgh' and 'Edinburgh Waverley' -> one name.
--   4. 916 overnight journeys -> add 24h when calculating durations.
--   5. Unify text casing; create Journey_Duration_Minutes,
--      Delay_Duration_Minutes and Is_Cancelled.
-- =====================================================================


-- =====================================================================
-- UK Train Rides Project  |  MySQL Workbench Phase
-- Step 4: Data Cleaning
-- ---------------------------------------------------------------------
-- TrainRides_Raw stays untouched (backup of the original file).
-- The cleaned data is in: TrainRides
-- =====================================================================

USE uk_train_rides;

-- Workbench blocks UPDATE without a key column by default
SET SQL_SAFE_UPDATES = 0;

-- ---------------------------------------------------------------------
-- 1. Create the clean table with correct data types and load it:
--    TRIM text, convert types, '0' -> NULL, skip empty rows,
--    keep one row per Transaction_ID
-- ---------------------------------------------------------------------
DROP TABLE IF EXISTS TrainRides;

CREATE TABLE TrainRides (
    Transaction_ID        VARCHAR(30)    NOT NULL,
    Date_of_Purchase      DATE           NOT NULL,
    Time_of_Purchase      TIME           NOT NULL,
    Purchase_Type         VARCHAR(20)    NOT NULL,
    Payment_Method        VARCHAR(20)    NOT NULL,
    Railcard              VARCHAR(20)    NOT NULL,
    Ticket_Class          VARCHAR(20)    NOT NULL,
    Ticket_Type           VARCHAR(20)    NOT NULL,
    Price                 DECIMAL(10,2)  NOT NULL,
    Departure_Station     VARCHAR(50)    NOT NULL,
    Arrival_Destination   VARCHAR(50)    NOT NULL,
    Date_of_Journey       DATE           NOT NULL,
    Departure_Time        TIME           NOT NULL,
    Arrival_Time          TIME           NOT NULL,
    Actual_Arrival_Time   TIME           NULL,       -- NULL = cancelled
    Journey_Status        VARCHAR(20)    NOT NULL,
    Refund_Request        VARCHAR(5)     NOT NULL,
    PRIMARY KEY (Transaction_ID)
);

INSERT INTO TrainRides
SELECT
    Transaction_ID,
    STR_TO_DATE(Date_of_Purchase, '%d/%m/%Y'),
    STR_TO_DATE(Time_of_Purchase, '%H:%i:%s'),
    Purchase_Type,
    Payment_Method,
    Railcard,
    Ticket_Class,
    Ticket_Type,
    CAST(Price AS DECIMAL(10,2)),
    Departure_Station,
    Arrival_Destination,
    STR_TO_DATE(Date_of_Journey, '%d/%m/%Y'),
    STR_TO_DATE(Departure_Time, '%H:%i:%s'),
    STR_TO_DATE(Arrival_Time, '%H:%i:%s'),
    CASE WHEN Actual_Arrival_Time IN ('0', '') THEN NULL
         ELSE STR_TO_DATE(Actual_Arrival_Time, '%H:%i:%s') END,
    Journey_Status,
    Refund_Request
FROM (
    SELECT
        TRIM(Transaction_ID)      AS Transaction_ID,
        TRIM(Date_of_Purchase)    AS Date_of_Purchase,
        TRIM(Time_of_Purchase)    AS Time_of_Purchase,
        TRIM(Purchase_Type)       AS Purchase_Type,
        TRIM(Payment_Method)      AS Payment_Method,
        TRIM(Railcard)            AS Railcard,
        TRIM(Ticket_Class)        AS Ticket_Class,
        TRIM(Ticket_Type)         AS Ticket_Type,
        TRIM(Price)               AS Price,
        TRIM(Departure_Station)   AS Departure_Station,
        TRIM(Arrival_Destination) AS Arrival_Destination,
        TRIM(Date_of_Journey)     AS Date_of_Journey,
        TRIM(Departure_Time)      AS Departure_Time,
        TRIM(Arrival_Time)        AS Arrival_Time,
        TRIM(Actual_Arrival_Time) AS Actual_Arrival_Time,
        TRIM(Journey_Status)      AS Journey_Status,
        TRIM(Refund_Request)      AS Refund_Request,
        ROW_NUMBER() OVER (PARTITION BY TRIM(Transaction_ID)
                           ORDER BY Date_of_Purchase, Time_of_Purchase) AS rn
    FROM TrainRides_Raw
    WHERE TRIM(Transaction_ID) <> ''
) AS r
WHERE rn = 1;

SELECT COUNT(*) AS Clean_Rows FROM TrainRides;          -- 31,653

-- ---------------------------------------------------------------------
-- 2. Standardize casing and clean up textual inconsistencies
-- ---------------------------------------------------------------------
-- A. Unify casing for low cardinality columns
UPDATE TrainRides
SET
    Purchase_Type  = UPPER(TRIM(Purchase_Type)),
    Payment_Method = UPPER(TRIM(Payment_Method)),
    Railcard       = UPPER(TRIM(Railcard)),
    Ticket_Class   = UPPER(TRIM(Ticket_Class)),
    Ticket_Type    = UPPER(TRIM(Ticket_Type)),
    Journey_Status = UPPER(TRIM(Journey_Status)),
    Refund_Request = UPPER(TRIM(Refund_Request));

-- B. Clean up and unify station columns (high cardinality):
--    UPPER case and remove periods (e.g. 'St. Pancras' -> 'ST PANCRAS')
UPDATE TrainRides
SET
    Departure_Station   = UPPER(REPLACE(TRIM(Departure_Station), '.', '')),
    Arrival_Destination = UPPER(REPLACE(TRIM(Arrival_Destination), '.', ''));

-- C. Same station written two ways -> one name
UPDATE TrainRides
SET Arrival_Destination = 'EDINBURGH WAVERLEY'
WHERE Arrival_Destination = 'EDINBURGH';               -- 154 rows

UPDATE TrainRides
SET Departure_Station = 'EDINBURGH WAVERLEY'
WHERE Departure_Station = 'EDINBURGH';                 -- 0 rows (safety)

-- ---------------------------------------------------------------------
-- 3. Re-check unique counts to confirm standardization
-- ---------------------------------------------------------------------
SELECT 'Unique Departure Stations After Cleaning' AS Metric,
       COUNT(DISTINCT Departure_Station) AS Value
FROM TrainRides
UNION ALL
SELECT 'Unique Arrival Destinations After Cleaning',
       COUNT(DISTINCT Arrival_Destination)
FROM TrainRides;
-- Result: 12 departure stations, 31 arrival destinations (was 32).

SELECT 'Journey Status' AS Column_Name, Journey_Status AS Unique_Value, COUNT(*) AS Count_Of_Value
FROM TrainRides GROUP BY Journey_Status
UNION ALL
SELECT 'Ticket Class', Ticket_Class, COUNT(*) FROM TrainRides GROUP BY Ticket_Class
UNION ALL
SELECT 'Railcard', Railcard, COUNT(*) FROM TrainRides GROUP BY Railcard;

-- ---------------------------------------------------------------------
-- 4. Invalid / impossible time data
-- ---------------------------------------------------------------------
-- No structurally invalid times were found (Step 3, section 7).
-- The 1,880 '0' values were already turned into NULL in section 1.
-- The 916 "arrival before departure" rows are overnight trains, so the
-- times are kept and 24 hours are added in the duration calculation
-- (section 6). Check: they all depart late and arrive after midnight.
SELECT MIN(Departure_Time)    AS Earliest_Departure,
       MAX(Actual_Arrival_Time) AS Latest_Actual_Arrival,
       COUNT(*)               AS Overnight_Journeys
FROM TrainRides
WHERE Actual_Arrival_Time < Departure_Time;

-- ---------------------------------------------------------------------
-- 5. Price outliers
-- ---------------------------------------------------------------------
-- 1,555 prices are above the IQR upper bound (80). They are real fares
-- (First Class / Anytime / long routes), so they are KEPT unchanged.
-- Capping them would change total revenue and every revenue analysis
-- and forecast built on it.
SELECT COUNT(*) AS Prices_Above_80, MAX(Price) AS Max_Price
FROM TrainRides
WHERE Price > 80;

-- ---------------------------------------------------------------------
-- 6. Create and populate the new columns
-- ---------------------------------------------------------------------
-- 6.1 Create Journey_Duration_Minutes, Delay_Duration_Minutes, Is_Cancelled
ALTER TABLE TrainRides
    ADD COLUMN Journey_Duration_Minutes INT,
    ADD COLUMN Delay_Duration_Minutes   INT,
    ADD COLUMN Is_Cancelled             TINYINT(1);

-- 6.2 Journey_Duration_Minutes = departure -> actual arrival
--     (+24h for overnight trains, NULL for cancelled journeys)
UPDATE TrainRides
SET Journey_Duration_Minutes =
    CASE
        WHEN Actual_Arrival_Time IS NULL THEN NULL
        ELSE (TIME_TO_SEC(Actual_Arrival_Time) - TIME_TO_SEC(Departure_Time)
              + CASE WHEN Actual_Arrival_Time < Departure_Time THEN 86400 ELSE 0 END) / 60
    END;

-- 6.3 Delay_Duration_Minutes = actual arrival - scheduled arrival for
--     DELAYED journeys; 0 for ON TIME and CANCELLED
UPDATE TrainRides
SET Delay_Duration_Minutes =
    CASE
        WHEN Journey_Status = 'DELAYED' THEN
             (TIME_TO_SEC(Actual_Arrival_Time) - TIME_TO_SEC(Arrival_Time)
              + CASE WHEN Actual_Arrival_Time < Arrival_Time THEN 86400 ELSE 0 END) / 60
        ELSE 0
    END;

-- 6.4 Is_Cancelled (binary feature)
UPDATE TrainRides
SET Is_Cancelled = CASE WHEN Journey_Status = 'CANCELLED' THEN 1 ELSE 0 END;

-- ---------------------------------------------------------------------
-- 7. Summary after cleaning
-- ---------------------------------------------------------------------
WITH Ranked AS (
    SELECT Price,
           ROW_NUMBER() OVER (ORDER BY Price) AS rn,
           COUNT(*) OVER () AS n
    FROM TrainRides
)
SELECT
    ROUND(AVG(t.Price), 2)                                              AS Final_Average_Price,
    (SELECT CAST(AVG(Price) AS DECIMAL(10,2)) FROM Ranked
     WHERE rn IN (FLOOR((n + 1) / 2), CEIL((n + 1) / 2)))               AS Final_Median_Price,
    MIN(t.Journey_Duration_Minutes)                                     AS Min_Duration_Mins,
    MAX(t.Journey_Duration_Minutes)                                     AS Max_Duration_Mins,
    ROUND(AVG(t.Journey_Duration_Minutes), 1)                           AS Average_Duration_Mins,
    SUM(t.Is_Cancelled)                                                 AS Total_Cancelled_Journeys,
    SUM(t.Journey_Status = 'DELAYED')                                   AS Total_Delayed_Journeys,
    ROUND(AVG(CASE WHEN t.Journey_Status = 'DELAYED'
                   THEN t.Delay_Duration_Minutes END), 1)               AS Average_Delay_Mins_For_Delayed
FROM TrainRides t;

-- ---------------------------------------------------------------------
-- 8. Re-verification of cancellation count
-- ---------------------------------------------------------------------
SELECT 'Count from Status' AS Metric, COUNT(*) AS Value
FROM TrainRides
WHERE Journey_Status = 'CANCELLED'                      -- should return 1880
UNION ALL
SELECT 'Count from Is_Cancelled Feature (Re-checking)', SUM(Is_Cancelled)
FROM TrainRides;                                        -- should also return 1880

DESCRIBE TrainRides;
SELECT * FROM TrainRides LIMIT 10;

SET SQL_SAFE_UPDATES = 1;


-- =====================================================================
-- UK Train Rides Project  |  MySQL Workbench Phase
-- Step 5: Data Modeling (Star Schema)
-- ---------------------------------------------------------------------
--                       Dim_Date (purchase date / journey date)
--                           |
--   Dim_Station ---- Fact_Rides ---- Dim_Ticket
--  (departure / arrival)    |   \
--                    Dim_Purchase  Dim_Journey_Status
--
-- Fact_Rides : one row per ticket (Transaction_ID)
-- Dim_Date and Dim_Station are each used twice (role-playing dimensions)
-- =====================================================================

USE uk_train_rides;

DROP TABLE IF EXISTS Fact_Rides;
DROP TABLE IF EXISTS Dim_Date;
DROP TABLE IF EXISTS Dim_Station;
DROP TABLE IF EXISTS Dim_Ticket;
DROP TABLE IF EXISTS Dim_Purchase;
DROP TABLE IF EXISTS Dim_Journey_Status;

-- ---------------------------------------------------------------------
-- 1. Dim_Date : every day from first purchase to last journey
-- ---------------------------------------------------------------------
CREATE TABLE Dim_Date (
    Date_Key      INT          NOT NULL,   -- yyyymmdd
    Full_Date     DATE         NOT NULL,
    Day_of_Month  TINYINT      NOT NULL,
    Month_Num     TINYINT      NOT NULL,
    Month_Name    VARCHAR(10)  NOT NULL,
    Quarter_Num   TINYINT      NOT NULL,
    Year_Num      SMALLINT     NOT NULL,
    Week_of_Year  TINYINT      NOT NULL,
    Day_of_Week   TINYINT      NOT NULL,   -- 1 = Monday ... 7 = Sunday
    Day_Name      VARCHAR(10)  NOT NULL,
    Is_Weekend    TINYINT(1)   NOT NULL,
    PRIMARY KEY (Date_Key),
    UNIQUE KEY uq_full_date (Full_Date)
);

SET SESSION cte_max_recursion_depth = 5000;

INSERT INTO Dim_Date
WITH RECURSIVE Dates AS (
    SELECT LEAST((SELECT MIN(Date_of_Purchase) FROM TrainRides),
                 (SELECT MIN(Date_of_Journey)  FROM TrainRides)) AS d
    UNION ALL
    SELECT d + INTERVAL 1 DAY
    FROM Dates
    WHERE d < GREATEST((SELECT MAX(Date_of_Purchase) FROM TrainRides),
                       (SELECT MAX(Date_of_Journey)  FROM TrainRides))
)
SELECT
    CAST(DATE_FORMAT(d, '%Y%m%d') AS UNSIGNED),
    d,
    DAY(d),
    MONTH(d),
    MONTHNAME(d),
    QUARTER(d),
    YEAR(d),
    WEEK(d, 3),
    WEEKDAY(d) + 1,
    DAYNAME(d),
    CASE WHEN WEEKDAY(d) IN (5, 6) THEN 1 ELSE 0 END
FROM Dates;

-- ---------------------------------------------------------------------
-- 2. Dim_Station : all departure + arrival stations
-- ---------------------------------------------------------------------
CREATE TABLE Dim_Station (
    Station_Key   INT          NOT NULL AUTO_INCREMENT,
    Station_Name  VARCHAR(50)  NOT NULL,
    PRIMARY KEY (Station_Key),
    UNIQUE KEY uq_station (Station_Name)
);

INSERT INTO Dim_Station (Station_Name)
SELECT Station_Name FROM (
    SELECT Departure_Station AS Station_Name FROM TrainRides
    UNION
    SELECT Arrival_Destination FROM TrainRides
) s
ORDER BY Station_Name;

-- ---------------------------------------------------------------------
-- 3. Dim_Ticket : ticket class + ticket type + railcard
-- ---------------------------------------------------------------------
CREATE TABLE Dim_Ticket (
    Ticket_Key    INT          NOT NULL AUTO_INCREMENT,
    Ticket_Class  VARCHAR(20)  NOT NULL,
    Ticket_Type   VARCHAR(20)  NOT NULL,
    Railcard      VARCHAR(20)  NOT NULL,
    PRIMARY KEY (Ticket_Key),
    UNIQUE KEY uq_ticket (Ticket_Class, Ticket_Type, Railcard)
);

INSERT INTO Dim_Ticket (Ticket_Class, Ticket_Type, Railcard)
SELECT DISTINCT Ticket_Class, Ticket_Type, Railcard
FROM TrainRides
ORDER BY Ticket_Class, Ticket_Type, Railcard;

-- ---------------------------------------------------------------------
-- 4. Dim_Purchase : purchase type + payment method
-- ---------------------------------------------------------------------
CREATE TABLE Dim_Purchase (
    Purchase_Key    INT          NOT NULL AUTO_INCREMENT,
    Purchase_Type   VARCHAR(20)  NOT NULL,
    Payment_Method  VARCHAR(20)  NOT NULL,
    PRIMARY KEY (Purchase_Key),
    UNIQUE KEY uq_purchase (Purchase_Type, Payment_Method)
);

INSERT INTO Dim_Purchase (Purchase_Type, Payment_Method)
SELECT DISTINCT Purchase_Type, Payment_Method
FROM TrainRides
ORDER BY Purchase_Type, Payment_Method;

-- ---------------------------------------------------------------------
-- 5. Dim_Journey_Status : journey status + refund request
-- ---------------------------------------------------------------------
CREATE TABLE Dim_Journey_Status (
    Status_Key      INT          NOT NULL AUTO_INCREMENT,
    Journey_Status  VARCHAR(20)  NOT NULL,
    Refund_Request  VARCHAR(5)   NOT NULL,
    Is_Cancelled    TINYINT(1)   NOT NULL,
    PRIMARY KEY (Status_Key),
    UNIQUE KEY uq_status (Journey_Status, Refund_Request)
);

INSERT INTO Dim_Journey_Status (Journey_Status, Refund_Request, Is_Cancelled)
SELECT DISTINCT Journey_Status, Refund_Request, Is_Cancelled
FROM TrainRides
ORDER BY Journey_Status, Refund_Request;

-- ---------------------------------------------------------------------
-- 6. Fact_Rides
-- ---------------------------------------------------------------------
CREATE TABLE Fact_Rides (
    Transaction_ID            VARCHAR(30)    NOT NULL,
    Purchase_Date_Key         INT            NOT NULL,
    Journey_Date_Key          INT            NOT NULL,
    Departure_Station_Key     INT            NOT NULL,
    Arrival_Station_Key       INT            NOT NULL,
    Ticket_Key                INT            NOT NULL,
    Purchase_Key              INT            NOT NULL,
    Status_Key                INT            NOT NULL,
    Time_of_Purchase          TIME           NOT NULL,
    Departure_Time            TIME           NOT NULL,
    Arrival_Time              TIME           NOT NULL,
    Actual_Arrival_Time       TIME           NULL,
    Price                     DECIMAL(10,2)  NOT NULL,
    Journey_Duration_Minutes  INT            NULL,
    Delay_Duration_Minutes    INT            NOT NULL,
    PRIMARY KEY (Transaction_ID),
    CONSTRAINT fk_purchase_date FOREIGN KEY (Purchase_Date_Key)     REFERENCES Dim_Date (Date_Key),
    CONSTRAINT fk_journey_date  FOREIGN KEY (Journey_Date_Key)      REFERENCES Dim_Date (Date_Key),
    CONSTRAINT fk_dep_station   FOREIGN KEY (Departure_Station_Key) REFERENCES Dim_Station (Station_Key),
    CONSTRAINT fk_arr_station   FOREIGN KEY (Arrival_Station_Key)   REFERENCES Dim_Station (Station_Key),
    CONSTRAINT fk_ticket        FOREIGN KEY (Ticket_Key)            REFERENCES Dim_Ticket (Ticket_Key),
    CONSTRAINT fk_purchase      FOREIGN KEY (Purchase_Key)          REFERENCES Dim_Purchase (Purchase_Key),
    CONSTRAINT fk_status        FOREIGN KEY (Status_Key)            REFERENCES Dim_Journey_Status (Status_Key)
);

INSERT INTO Fact_Rides
SELECT
    t.Transaction_ID,
    pd.Date_Key,
    jd.Date_Key,
    ds.Station_Key,
    ast.Station_Key,
    tk.Ticket_Key,
    p.Purchase_Key,
    s.Status_Key,
    t.Time_of_Purchase,
    t.Departure_Time,
    t.Arrival_Time,
    t.Actual_Arrival_Time,
    t.Price,
    t.Journey_Duration_Minutes,
    t.Delay_Duration_Minutes
FROM TrainRides t
JOIN Dim_Date           pd  ON pd.Full_Date      = t.Date_of_Purchase
JOIN Dim_Date           jd  ON jd.Full_Date      = t.Date_of_Journey
JOIN Dim_Station        ds  ON ds.Station_Name   = t.Departure_Station
JOIN Dim_Station        ast ON ast.Station_Name  = t.Arrival_Destination
JOIN Dim_Ticket         tk  ON tk.Ticket_Class   = t.Ticket_Class
                           AND tk.Ticket_Type    = t.Ticket_Type
                           AND tk.Railcard       = t.Railcard
JOIN Dim_Purchase       p   ON p.Purchase_Type   = t.Purchase_Type
                           AND p.Payment_Method  = t.Payment_Method
JOIN Dim_Journey_Status s   ON s.Journey_Status  = t.Journey_Status
                           AND s.Refund_Request  = t.Refund_Request;

CREATE INDEX idx_fact_journey_date ON Fact_Rides (Journey_Date_Key);
CREATE INDEX idx_fact_route        ON Fact_Rides (Departure_Station_Key, Arrival_Station_Key);

-- ---------------------------------------------------------------------
-- 7. Row counts of the model
-- ---------------------------------------------------------------------
SELECT 'Dim_Date' AS Table_Name, COUNT(*) AS Row_Count FROM Dim_Date
UNION ALL SELECT 'Dim_Station',        COUNT(*) FROM Dim_Station
UNION ALL SELECT 'Dim_Ticket',         COUNT(*) FROM Dim_Ticket
UNION ALL SELECT 'Dim_Purchase',       COUNT(*) FROM Dim_Purchase
UNION ALL SELECT 'Dim_Journey_Status', COUNT(*) FROM Dim_Journey_Status
UNION ALL SELECT 'Fact_Rides',         COUNT(*) FROM Fact_Rides;
-- Tip: Database > Reverse Engineer in Workbench draws the ERD of this model.


-- =====================================================================
-- UK Train Rides Project  |  MySQL Workbench Phase
-- Step 6: SQL Analysis - Business Questions (on TrainRides)
-- ---------------------------------------------------------------------
--   Part A: Price & reliability analysis  (Q1 - Q6)
--   Part B: Sales, routes, demand, refunds (Q7 - Q20)
-- All prices are in GBP (£).
-- =====================================================================

USE uk_train_rides;

-- =====================================================================
-- PART A
-- =====================================================================

-- Q1. Ticket class x ticket type: tickets, average / median / max price
WITH ClassAggregates AS (
    SELECT Ticket_Class,
           Ticket_Type,
           COUNT(*)              AS Total_Tickets,
           ROUND(AVG(Price), 2)  AS Avg_Price,
           MAX(Price)            AS Max_Price
    FROM TrainRides
    GROUP BY Ticket_Class, Ticket_Type
),
MedianCalculation AS (
    SELECT Ticket_Class, Ticket_Type, CAST(AVG(Price) AS DECIMAL(10,2)) AS Median_Price
    FROM (
        SELECT Ticket_Class, Ticket_Type, Price,
               ROW_NUMBER() OVER (PARTITION BY Ticket_Class, Ticket_Type ORDER BY Price) AS rn,
               COUNT(*)     OVER (PARTITION BY Ticket_Class, Ticket_Type)                AS n
        FROM TrainRides
    ) r
    WHERE rn IN (FLOOR((n + 1) / 2), CEIL((n + 1) / 2))
    GROUP BY Ticket_Class, Ticket_Type
)
SELECT A.Ticket_Class,
       A.Ticket_Type,
       A.Total_Tickets,
       A.Avg_Price,
       B.Median_Price,
       A.Max_Price
FROM ClassAggregates A
JOIN MedianCalculation B
  ON A.Ticket_Class = B.Ticket_Class
 AND A.Ticket_Type  = B.Ticket_Type
ORDER BY A.Ticket_Class, A.Ticket_Type;

-- Q2. Departure station performance: journeys, cancellations, delays
SELECT Departure_Station,
       COUNT(*)                                     AS Total_Journeys,
       SUM(Is_Cancelled)                            AS Total_Cancellations,
       SUM(Journey_Status = 'DELAYED')              AS Total_Delays,
       COALESCE(ROUND(AVG(CASE WHEN Journey_Status = 'DELAYED'
                               THEN Delay_Duration_Minutes END), 1), 0) AS Avg_Delay_Mins
FROM TrainRides
GROUP BY Departure_Station
ORDER BY Total_Journeys DESC;

-- Q3. Top 3 destinations with the most delays from the busiest station
--     (Manchester Piccadilly)
SELECT Arrival_Destination,
       COUNT(*)                              AS Total_Delayed_Journeys,
       ROUND(AVG(Delay_Duration_Minutes), 1) AS Avg_Delay_Mins
FROM TrainRides
WHERE Departure_Station = 'MANCHESTER PICCADILLY'
  AND Journey_Status = 'DELAYED'
GROUP BY Arrival_Destination
ORDER BY Total_Delayed_Journeys DESC
LIMIT 3;

-- Q4. Top 5 high-risk routes
--     Composite risk score = (delays + cancellations) x average delay minutes
--     Routes with 50 journeys or fewer are excluded.
SELECT Departure_Station,
       Arrival_Destination,
       COUNT(*)                                                  AS Total_Journeys_on_Segment,
       SUM(Is_Cancelled) + SUM(Journey_Status = 'DELAYED')       AS Total_Unreliable_Events,
       COALESCE(ROUND(AVG(CASE WHEN Journey_Status = 'DELAYED'
                               THEN Delay_Duration_Minutes END), 1), 0) AS Avg_Delay_Mins_Segment,
       ROUND((SUM(Is_Cancelled) + SUM(Journey_Status = 'DELAYED'))
             * COALESCE(AVG(CASE WHEN Journey_Status = 'DELAYED'
                                 THEN Delay_Duration_Minutes END), 0), 0) AS Composite_Risk_Score
FROM TrainRides
GROUP BY Departure_Station, Arrival_Destination
HAVING COUNT(*) > 50
ORDER BY Composite_Risk_Score DESC
LIMIT 5;

-- Q5. Price insight: average and median price (overall / Standard / First Class)
WITH Ranked AS (
    SELECT Ticket_Class, Price,
           ROW_NUMBER() OVER (ORDER BY Price)                          AS rn_all,
           COUNT(*)     OVER ()                                        AS n_all,
           ROW_NUMBER() OVER (PARTITION BY Ticket_Class ORDER BY Price) AS rn_class,
           COUNT(*)     OVER (PARTITION BY Ticket_Class)               AS n_class
    FROM TrainRides
)
SELECT '1. Final Average Price' AS Metric,
       (SELECT ROUND(AVG(Price), 2) FROM TrainRides) AS Value,
       'GBP' AS Unit
UNION ALL
SELECT '2. Overall Median Price',
       (SELECT CAST(AVG(Price) AS DECIMAL(10,2)) FROM Ranked
        WHERE rn_all IN (FLOOR((n_all + 1) / 2), CEIL((n_all + 1) / 2))),
       'GBP'
UNION ALL
SELECT '3. Standard Class Median Price',
       (SELECT CAST(AVG(Price) AS DECIMAL(10,2)) FROM Ranked
        WHERE Ticket_Class = 'STANDARD'
          AND rn_class IN (FLOOR((n_class + 1) / 2), CEIL((n_class + 1) / 2))),
       'GBP'
UNION ALL
SELECT '4. First Class Median Price',
       (SELECT CAST(AVG(Price) AS DECIMAL(10,2)) FROM Ranked
        WHERE Ticket_Class = 'FIRST CLASS'
          AND rn_class IN (FLOOR((n_class + 1) / 2), CEIL((n_class + 1) / 2))),
       'GBP'
ORDER BY Metric;

-- Q6. Operational risk ranking (top 5 routes, ranked)
SELECT ROW_NUMBER() OVER (ORDER BY Composite_Risk_Score DESC) AS Risk_Rank,
       r.*
FROM (
    SELECT Departure_Station,
           Arrival_Destination,
           SUM(Is_Cancelled) + SUM(Journey_Status = 'DELAYED')  AS Unreliable_Events,
           COALESCE(ROUND(AVG(CASE WHEN Journey_Status = 'DELAYED'
                                   THEN Delay_Duration_Minutes END), 1), 0) AS Avg_Delay_Mins_Segment,
           ROUND((SUM(Is_Cancelled) + SUM(Journey_Status = 'DELAYED'))
                 * COALESCE(AVG(CASE WHEN Journey_Status = 'DELAYED'
                                     THEN Delay_Duration_Minutes END), 0), 0) AS Composite_Risk_Score
    FROM TrainRides
    GROUP BY Departure_Station, Arrival_Destination
    HAVING COUNT(*) > 50
) r
ORDER BY Risk_Rank
LIMIT 5;

-- =====================================================================
-- PART B
-- =====================================================================

-- Q7. Rides and revenue per month
SELECT YEAR(Date_of_Journey)       AS Journey_Year,
       MONTH(Date_of_Journey)      AS Month_Num,
       MONTHNAME(Date_of_Journey)  AS Month_Name,
       COUNT(*)                    AS Total_Rides,
       SUM(Price)                  AS Total_Revenue,
       ROUND(AVG(Price), 2)        AS Avg_Ticket_Price
FROM TrainRides
GROUP BY Journey_Year, Month_Num, Month_Name
ORDER BY Journey_Year, Month_Num;

-- Q8. Revenue by ticket class
SELECT Ticket_Class,
       COUNT(*)                                                    AS Total_Rides,
       SUM(Price)                                                  AS Total_Revenue,
       ROUND(100 * SUM(Price) / SUM(SUM(Price)) OVER (), 2)        AS Revenue_Share_Pct
FROM TrainRides
GROUP BY Ticket_Class
ORDER BY Total_Revenue DESC;

-- Q9. Revenue by ticket type
SELECT Ticket_Type,
       COUNT(*)                                                    AS Total_Rides,
       SUM(Price)                                                  AS Total_Revenue,
       ROUND(100 * SUM(Price) / SUM(SUM(Price)) OVER (), 2)        AS Revenue_Share_Pct
FROM TrainRides
GROUP BY Ticket_Type
ORDER BY Total_Revenue DESC;

-- Q10. Railcard usage
SELECT Railcard,
       COUNT(*)                                          AS Total_Rides,
       ROUND(100 * COUNT(*) / SUM(COUNT(*)) OVER (), 2)  AS Rides_Share_Pct,
       SUM(Price)                                        AS Total_Revenue,
       ROUND(AVG(Price), 2)                              AS Avg_Ticket_Price
FROM TrainRides
GROUP BY Railcard
ORDER BY Total_Rides DESC;

-- Q11. Purchase type and payment method
SELECT Purchase_Type,
       Payment_Method,
       COUNT(*)                                          AS Total_Rides,
       ROUND(100 * COUNT(*) / SUM(COUNT(*)) OVER (), 2)  AS Rides_Share_Pct,
       SUM(Price)                                        AS Total_Revenue
FROM TrainRides
GROUP BY Purchase_Type, Payment_Method
ORDER BY Total_Rides DESC;

-- Q12. Top 10 most popular routes
SELECT Departure_Station,
       Arrival_Destination,
       COUNT(*)              AS Total_Rides,
       SUM(Price)            AS Total_Revenue,
       ROUND(AVG(Price), 2)  AS Avg_Ticket_Price
FROM TrainRides
GROUP BY Departure_Station, Arrival_Destination
ORDER BY Total_Rides DESC
LIMIT 10;

-- Q13. Top 10 routes by revenue
SELECT Departure_Station,
       Arrival_Destination,
       COUNT(*)              AS Total_Rides,
       SUM(Price)            AS Total_Revenue,
       ROUND(AVG(Price), 2)  AS Avg_Ticket_Price
FROM TrainRides
GROUP BY Departure_Station, Arrival_Destination
ORDER BY Total_Revenue DESC
LIMIT 10;

-- Q14. Peak travel hours (departure hour)
SELECT HOUR(Departure_Time) AS Departure_Hour,
       COUNT(*)             AS Total_Rides,
       SUM(Price)           AS Total_Revenue
FROM TrainRides
GROUP BY Departure_Hour
ORDER BY Departure_Hour;

-- Q15. Peak purchase hours
SELECT HOUR(Time_of_Purchase) AS Purchase_Hour,
       COUNT(*)               AS Tickets_Sold
FROM TrainRides
GROUP BY Purchase_Hour
ORDER BY Purchase_Hour;

-- Q16. Demand by day of the week
SELECT DAYOFWEEK(Date_of_Journey)                          AS Day_Num,   -- 1 = Sunday
       DAYNAME(Date_of_Journey)                            AS Day_Name,
       COUNT(*)                                            AS Total_Rides,
       SUM(Price)                                          AS Total_Revenue,
       ROUND(COUNT(*) / COUNT(DISTINCT Date_of_Journey))   AS Avg_Rides_Per_Day
FROM TrainRides
GROUP BY Day_Num, Day_Name
ORDER BY Day_Num;

-- Q17. Journey status breakdown
SELECT Journey_Status,
       COUNT(*)                                          AS Total_Rides,
       ROUND(100 * COUNT(*) / SUM(COUNT(*)) OVER (), 2)  AS Rides_Share_Pct
FROM TrainRides
GROUP BY Journey_Status
ORDER BY Total_Rides DESC;

-- Q18. On-time performance by month
SELECT MONTH(Date_of_Journey)                                        AS Month_Num,
       MONTHNAME(Date_of_Journey)                                    AS Month_Name,
       COUNT(*)                                                      AS Total_Rides,
       ROUND(100 * SUM(Journey_Status = 'ON TIME')   / COUNT(*), 2)  AS On_Time_Pct,
       ROUND(100 * SUM(Journey_Status = 'DELAYED')   / COUNT(*), 2)  AS Delayed_Pct,
       ROUND(100 * SUM(Journey_Status = 'CANCELLED') / COUNT(*), 2)  AS Cancelled_Pct
FROM TrainRides
GROUP BY Month_Num, Month_Name
ORDER BY Month_Num;

-- Q19. Refund requests by journey status
SELECT Journey_Status,
       COUNT(*)                                                       AS Total_Rides,
       SUM(Refund_Request = 'YES')                                    AS Refund_Requests,
       ROUND(100 * SUM(Refund_Request = 'YES') / COUNT(*), 2)         AS Refund_Rate_Pct,
       SUM(CASE WHEN Refund_Request = 'YES' THEN Price ELSE 0 END)    AS Refund_Amount
FROM TrainRides
GROUP BY Journey_Status
ORDER BY Refund_Requests DESC;

-- Q20. Revenue affected by delays, cancellations and refunds
SELECT SUM(Price)                                                       AS Total_Revenue,
       SUM(CASE WHEN Journey_Status = 'DELAYED'   THEN Price ELSE 0 END) AS Delayed_Revenue,
       SUM(CASE WHEN Journey_Status = 'CANCELLED' THEN Price ELSE 0 END) AS Cancelled_Revenue,
       SUM(CASE WHEN Refund_Request = 'YES'       THEN Price ELSE 0 END) AS Refund_Requested_Revenue,
       ROUND(100 * SUM(CASE WHEN Refund_Request = 'YES' THEN Price ELSE 0 END)
             / SUM(Price), 2)                                           AS Refund_Pct_of_Revenue
FROM TrainRides;


-- =====================================================================
-- UK Train Rides Project  |  MySQL Workbench Phase
-- Step 7: KPIs Calculation
-- =====================================================================

USE uk_train_rides;

-- ---------------------------------------------------------------------
-- 1. Key Performance Indicators (whole period)
-- ---------------------------------------------------------------------
SELECT
    COUNT(*)                                                           AS Total_Analyzed_Journeys,
    SUM(Price)                                                         AS Total_Revenue,
    ROUND(AVG(Price), 2)                                               AS Avg_Ticket_Price,
    ROUND(COUNT(*) / COUNT(DISTINCT Date_of_Journey), 0)               AS Avg_Rides_Per_Day,
    ROUND(SUM(Price) / COUNT(DISTINCT Date_of_Journey), 2)             AS Avg_Revenue_Per_Day,

    ROUND(100 * SUM(Journey_Status = 'ON TIME') / COUNT(*), 2)         AS On_Time_Rate_Pct,
    SUM(Journey_Status = 'DELAYED')                                    AS Total_Delayed_Journeys,
    ROUND(100 * SUM(Journey_Status = 'DELAYED') / COUNT(*), 2)         AS Delay_Rate_Pct,
    SUM(Is_Cancelled)                                                  AS Total_Cancellations,
    ROUND(100 * SUM(Is_Cancelled) / COUNT(*), 2)                       AS Cancellation_Rate_Pct,

    ROUND(AVG(Journey_Duration_Minutes), 1)                            AS Avg_Journey_Duration_Mins,
    ROUND(AVG(CASE WHEN Journey_Status = 'DELAYED'
                   THEN Delay_Duration_Minutes END), 1)                AS Avg_Delay_Mins_If_Delayed,

    SUM(Refund_Request = 'YES')                                        AS Total_Refund_Requests,
    ROUND(100 * SUM(Refund_Request = 'YES') / COUNT(*), 2)             AS Refund_Rate_Pct,
    SUM(CASE WHEN Refund_Request = 'YES' THEN Price ELSE 0 END)        AS Refund_Amount,

    ROUND(100 * SUM(Purchase_Type = 'ONLINE') / COUNT(*), 2)           AS Online_Sales_Pct,
    ROUND(100 * SUM(Railcard <> 'NONE') / COUNT(*), 2)                 AS Railcard_Usage_Pct,
    ROUND(100 * SUM(Ticket_Class = 'FIRST CLASS') / COUNT(*), 2)       AS First_Class_Share_Pct
FROM TrainRides;

-- ---------------------------------------------------------------------
-- 2. Monthly KPIs with month-over-month growth
-- ---------------------------------------------------------------------
WITH Monthly AS (
    SELECT YEAR(Date_of_Journey)                                       AS Journey_Year,
           MONTH(Date_of_Journey)                                      AS Month_Num,
           MONTHNAME(Date_of_Journey)                                  AS Month_Name,
           COUNT(*)                                                    AS Total_Rides,
           SUM(Price)                                                  AS Total_Revenue,
           ROUND(AVG(Price), 2)                                        AS Avg_Ticket_Price,
           ROUND(100 * SUM(Journey_Status = 'ON TIME') / COUNT(*), 2)  AS On_Time_Rate_Pct,
           ROUND(100 * SUM(Is_Cancelled) / COUNT(*), 2)                AS Cancellation_Rate_Pct,
           SUM(Refund_Request = 'YES')                                 AS Refund_Requests
    FROM TrainRides
    GROUP BY Journey_Year, Month_Num, Month_Name
)
SELECT *,
       ROUND(100 * (Total_Rides - LAG(Total_Rides) OVER (ORDER BY Journey_Year, Month_Num))
             / LAG(Total_Rides) OVER (ORDER BY Journey_Year, Month_Num), 2)     AS Rides_MoM_Growth_Pct,
       ROUND(100 * (Total_Revenue - LAG(Total_Revenue) OVER (ORDER BY Journey_Year, Month_Num))
             / LAG(Total_Revenue) OVER (ORDER BY Journey_Year, Month_Num), 2)   AS Revenue_MoM_Growth_Pct
FROM Monthly
ORDER BY Journey_Year, Month_Num;


-- =====================================================================
-- UK Train Rides Project  |  MySQL Workbench Phase
-- Step 8: Create Views (for Power BI and Python)
-- ---------------------------------------------------------------------
-- Power BI : import the star schema (Fact_Rides + Dim_*) for the model;
--            the summary views can be used for KPI cards / quick visuals.
-- Python   : vw_TrainRides_Full  -> EDA and statistics (one row per ticket)
--            vw_Daily_Demand, vw_Daily_Class_Demand -> forecasting
--            (rides next month, daily revenue, demand per ticket class)
-- =====================================================================

USE uk_train_rides;

-- ---------------------------------------------------------------------
-- 1. vw_TrainRides_Full : full cleaned table rebuilt from the star schema
-- ---------------------------------------------------------------------
CREATE OR REPLACE VIEW vw_TrainRides_Full AS
SELECT
    f.Transaction_ID,
    pd.Full_Date               AS Date_of_Purchase,
    f.Time_of_Purchase,
    p.Purchase_Type,
    p.Payment_Method,
    t.Railcard,
    t.Ticket_Class,
    t.Ticket_Type,
    f.Price,
    ds.Station_Name            AS Departure_Station,
    ast.Station_Name           AS Arrival_Destination,
    jd.Full_Date               AS Date_of_Journey,
    f.Departure_Time,
    f.Arrival_Time,
    f.Actual_Arrival_Time,
    s.Journey_Status,
    s.Refund_Request,
    f.Journey_Duration_Minutes,
    f.Delay_Duration_Minutes,
    s.Is_Cancelled
FROM Fact_Rides f
JOIN Dim_Date           pd  ON pd.Date_Key     = f.Purchase_Date_Key
JOIN Dim_Date           jd  ON jd.Date_Key     = f.Journey_Date_Key
JOIN Dim_Station        ds  ON ds.Station_Key  = f.Departure_Station_Key
JOIN Dim_Station        ast ON ast.Station_Key = f.Arrival_Station_Key
JOIN Dim_Ticket         t   ON t.Ticket_Key    = f.Ticket_Key
JOIN Dim_Purchase       p   ON p.Purchase_Key  = f.Purchase_Key
JOIN Dim_Journey_Status s   ON s.Status_Key    = f.Status_Key;

-- ---------------------------------------------------------------------
-- 2. vw_Daily_Demand : rides and revenue per journey day
-- ---------------------------------------------------------------------
CREATE OR REPLACE VIEW vw_Daily_Demand AS
SELECT
    d.Full_Date                         AS Date_of_Journey,
    d.Year_Num,
    d.Month_Num,
    d.Day_of_Month,
    d.Day_of_Week,
    d.Day_Name,
    d.Is_Weekend,
    COUNT(*)                            AS Total_Rides,
    SUM(f.Price)                        AS Total_Revenue,
    ROUND(AVG(f.Price), 2)              AS Avg_Ticket_Price,
    SUM(s.Journey_Status = 'DELAYED')   AS Delayed_Rides,
    SUM(s.Is_Cancelled)                 AS Cancelled_Rides,
    SUM(s.Refund_Request = 'YES')       AS Refund_Requests
FROM Fact_Rides f
JOIN Dim_Date d           ON d.Date_Key   = f.Journey_Date_Key
JOIN Dim_Journey_Status s ON s.Status_Key = f.Status_Key
GROUP BY d.Full_Date, d.Year_Num, d.Month_Num, d.Day_of_Month,
         d.Day_of_Week, d.Day_Name, d.Is_Weekend;

-- ---------------------------------------------------------------------
-- 3. vw_Daily_Class_Demand : rides and revenue per day per ticket class
-- ---------------------------------------------------------------------
CREATE OR REPLACE VIEW vw_Daily_Class_Demand AS
SELECT
    d.Full_Date      AS Date_of_Journey,
    d.Day_Name,
    d.Is_Weekend,
    t.Ticket_Class,
    COUNT(*)         AS Total_Rides,
    SUM(f.Price)     AS Total_Revenue
FROM Fact_Rides f
JOIN Dim_Date d   ON d.Date_Key   = f.Journey_Date_Key
JOIN Dim_Ticket t ON t.Ticket_Key = f.Ticket_Key
GROUP BY d.Full_Date, d.Day_Name, d.Is_Weekend, t.Ticket_Class;

-- ---------------------------------------------------------------------
-- 4. vw_Route_Summary : performance of each route
-- ---------------------------------------------------------------------
CREATE OR REPLACE VIEW vw_Route_Summary AS
SELECT
    ds.Station_Name                                                   AS Departure_Station,
    ast.Station_Name                                                  AS Arrival_Destination,
    COUNT(*)                                                          AS Total_Journeys,
    SUM(f.Price)                                                      AS Total_Revenue,
    ROUND(AVG(f.Price), 2)                                            AS Avg_Ticket_Price,
    ROUND(AVG(f.Journey_Duration_Minutes), 0)                         AS Avg_Duration_Mins,
    ROUND(100 * SUM(s.Journey_Status = 'ON TIME') / COUNT(*), 2)      AS On_Time_Rate_Pct,
    SUM(s.Journey_Status = 'DELAYED')                                 AS Total_Delays,
    SUM(s.Is_Cancelled)                                               AS Total_Cancellations,
    ROUND(AVG(CASE WHEN s.Journey_Status = 'DELAYED'
                   THEN f.Delay_Duration_Minutes END), 1)             AS Avg_Delay_Mins,
    SUM(s.Refund_Request = 'YES')                                     AS Refund_Requests
FROM Fact_Rides f
JOIN Dim_Station ds       ON ds.Station_Key  = f.Departure_Station_Key
JOIN Dim_Station ast      ON ast.Station_Key = f.Arrival_Station_Key
JOIN Dim_Journey_Status s ON s.Status_Key    = f.Status_Key
GROUP BY ds.Station_Name, ast.Station_Name;

-- ---------------------------------------------------------------------
-- 5. vw_Monthly_KPIs : KPIs per month
-- ---------------------------------------------------------------------
CREATE OR REPLACE VIEW vw_Monthly_KPIs AS
SELECT
    d.Year_Num,
    d.Month_Num,
    d.Month_Name,
    COUNT(*)                                                          AS Total_Rides,
    SUM(f.Price)                                                      AS Total_Revenue,
    ROUND(AVG(f.Price), 2)                                            AS Avg_Ticket_Price,
    ROUND(100 * SUM(s.Journey_Status = 'ON TIME') / COUNT(*), 2)      AS On_Time_Rate_Pct,
    ROUND(100 * SUM(s.Journey_Status = 'DELAYED') / COUNT(*), 2)      AS Delay_Rate_Pct,
    ROUND(100 * SUM(s.Is_Cancelled) / COUNT(*), 2)                    AS Cancellation_Rate_Pct,
    SUM(s.Refund_Request = 'YES')                                     AS Refund_Requests,
    SUM(CASE WHEN s.Refund_Request = 'YES' THEN f.Price ELSE 0 END)   AS Refund_Amount
FROM Fact_Rides f
JOIN Dim_Date d           ON d.Date_Key   = f.Journey_Date_Key
JOIN Dim_Journey_Status s ON s.Status_Key = f.Status_Key
GROUP BY d.Year_Num, d.Month_Num, d.Month_Name;

-- ---------------------------------------------------------------------
-- 6. vw_KPI_Summary : one-row KPI card
-- ---------------------------------------------------------------------
CREATE OR REPLACE VIEW vw_KPI_Summary AS
SELECT
    COUNT(*)                                                              AS Total_Journeys,
    SUM(f.Price)                                                          AS Total_Revenue,
    ROUND(AVG(f.Price), 2)                                                AS Avg_Ticket_Price,
    ROUND(100 * SUM(s.Journey_Status = 'ON TIME') / COUNT(*), 2)          AS On_Time_Rate_Pct,
    ROUND(100 * SUM(s.Journey_Status = 'DELAYED') / COUNT(*), 2)          AS Delay_Rate_Pct,
    ROUND(100 * SUM(s.Is_Cancelled) / COUNT(*), 2)                        AS Cancellation_Rate_Pct,
    ROUND(AVG(f.Journey_Duration_Minutes), 1)                             AS Avg_Journey_Duration_Mins,
    ROUND(AVG(CASE WHEN s.Journey_Status = 'DELAYED'
                   THEN f.Delay_Duration_Minutes END), 1)                 AS Avg_Delay_Mins_If_Delayed,
    SUM(s.Refund_Request = 'YES')                                         AS Total_Refund_Requests,
    SUM(CASE WHEN s.Refund_Request = 'YES' THEN f.Price ELSE 0 END)       AS Refund_Amount,
    ROUND(100 * SUM(p.Purchase_Type = 'ONLINE') / COUNT(*), 2)            AS Online_Sales_Pct,
    ROUND(100 * SUM(t.Railcard <> 'NONE') / COUNT(*), 2)                  AS Railcard_Usage_Pct,
    ROUND(100 * SUM(t.Ticket_Class = 'FIRST CLASS') / COUNT(*), 2)        AS First_Class_Share_Pct
FROM Fact_Rides f
JOIN Dim_Journey_Status s ON s.Status_Key   = f.Status_Key
JOIN Dim_Purchase p       ON p.Purchase_Key = f.Purchase_Key
JOIN Dim_Ticket t         ON t.Ticket_Key   = f.Ticket_Key;

-- ---------------------------------------------------------------------
-- 7. Check the views
-- ---------------------------------------------------------------------
SELECT table_name AS View_Name
FROM information_schema.views
WHERE table_schema = 'uk_train_rides';

SELECT * FROM vw_TrainRides_Full    LIMIT 10;
SELECT * FROM vw_Daily_Demand       ORDER BY Date_of_Journey LIMIT 10;
SELECT * FROM vw_Daily_Class_Demand ORDER BY Date_of_Journey, Ticket_Class LIMIT 10;
SELECT * FROM vw_Route_Summary      ORDER BY Total_Journeys DESC LIMIT 10;
SELECT * FROM vw_Monthly_KPIs       ORDER BY Year_Num, Month_Num;
SELECT * FROM vw_KPI_Summary;

-- Export for the Python team (if they use CSV instead of a direct
-- connection): run  SELECT * FROM vw_TrainRides_Full;  then click
-- "Export recordset to an external file" in the Workbench result grid.


-- =====================================================================
-- UK Train Rides Project  |  MySQL Workbench Phase
-- Step 9: Data Validation
-- ---------------------------------------------------------------------
-- Every check returns: Check_Name | Expected | Actual | Result
-- All rows should show PASS.
-- =====================================================================

USE uk_train_rides;

SELECT Check_Name,
       Expected,
       Actual,
       CASE WHEN Expected = Actual THEN 'PASS' ELSE 'FAIL' END AS Result
FROM (

-- -------------------------------------------------------------------
-- 1. Completeness: no rows or revenue lost raw -> clean -> model -> views
-- -------------------------------------------------------------------
SELECT '01 raw rows = clean rows' AS Check_Name,
       (SELECT COUNT(*) FROM TrainRides_Raw) AS Expected,
       (SELECT COUNT(*) FROM TrainRides)     AS Actual
UNION ALL
SELECT '02 clean rows = fact rows',
       (SELECT COUNT(*) FROM TrainRides),
       (SELECT COUNT(*) FROM Fact_Rides)
UNION ALL
SELECT '03 fact rows = vw_TrainRides_Full rows',
       (SELECT COUNT(*) FROM Fact_Rides),
       (SELECT COUNT(*) FROM vw_TrainRides_Full)
UNION ALL
SELECT '04 raw revenue = clean revenue',
       (SELECT SUM(CAST(Price AS DECIMAL(10,2))) FROM TrainRides_Raw),
       (SELECT SUM(Price) FROM TrainRides)
UNION ALL
SELECT '05 clean revenue = fact revenue',
       (SELECT SUM(Price) FROM TrainRides),
       (SELECT SUM(Price) FROM Fact_Rides)
UNION ALL
SELECT '06 fact revenue = daily view revenue',
       (SELECT SUM(Price) FROM Fact_Rides),
       (SELECT SUM(Total_Revenue) FROM vw_Daily_Demand)
UNION ALL
SELECT '07 fact rides = daily class view rides',
       (SELECT COUNT(*) FROM Fact_Rides),
       (SELECT SUM(Total_Rides) FROM vw_Daily_Class_Demand)
UNION ALL
SELECT '08 fact rides = route view rides',
       (SELECT COUNT(*) FROM Fact_Rides),
       (SELECT SUM(Total_Journeys) FROM vw_Route_Summary)
UNION ALL
SELECT '09 fact revenue = monthly view revenue',
       (SELECT SUM(Price) FROM Fact_Rides),
       (SELECT SUM(Total_Revenue) FROM vw_Monthly_KPIs)
UNION ALL
SELECT '10 cancelled count kept (raw vs clean)',
       (SELECT COUNT(*) FROM TrainRides_Raw WHERE Journey_Status = 'Cancelled'),
       (SELECT COUNT(*) FROM TrainRides     WHERE Journey_Status = 'CANCELLED')
UNION ALL
SELECT '11 refund count kept (raw vs clean)',
       (SELECT COUNT(*) FROM TrainRides_Raw WHERE Refund_Request = 'Yes'),
       (SELECT COUNT(*) FROM TrainRides     WHERE Refund_Request = 'YES')

-- -------------------------------------------------------------------
-- 2. Uniqueness and integrity of the model
-- -------------------------------------------------------------------
UNION ALL
SELECT '12 duplicate Transaction_ID in fact', 0,
       (SELECT COUNT(*) - COUNT(DISTINCT Transaction_ID) FROM Fact_Rides)
UNION ALL
SELECT '13 orphan date keys', 0,
       (SELECT COUNT(*) FROM Fact_Rides f
        LEFT JOIN Dim_Date a ON a.Date_Key = f.Purchase_Date_Key
        LEFT JOIN Dim_Date b ON b.Date_Key = f.Journey_Date_Key
        WHERE a.Date_Key IS NULL OR b.Date_Key IS NULL)
UNION ALL
SELECT '14 orphan station keys', 0,
       (SELECT COUNT(*) FROM Fact_Rides f
        LEFT JOIN Dim_Station a ON a.Station_Key = f.Departure_Station_Key
        LEFT JOIN Dim_Station b ON b.Station_Key = f.Arrival_Station_Key
        WHERE a.Station_Key IS NULL OR b.Station_Key IS NULL)
UNION ALL
SELECT '15 orphan ticket / purchase / status keys', 0,
       (SELECT COUNT(*) FROM Fact_Rides f
        LEFT JOIN Dim_Ticket t         ON t.Ticket_Key   = f.Ticket_Key
        LEFT JOIN Dim_Purchase p       ON p.Purchase_Key = f.Purchase_Key
        LEFT JOIN Dim_Journey_Status s ON s.Status_Key   = f.Status_Key
        WHERE t.Ticket_Key IS NULL OR p.Purchase_Key IS NULL OR s.Status_Key IS NULL)

-- -------------------------------------------------------------------
-- 3. Cleaning rules applied correctly
-- -------------------------------------------------------------------
UNION ALL
SELECT '16 no NULL dates / times / price', 0,
       (SELECT COUNT(*) FROM TrainRides
        WHERE Date_of_Purchase IS NULL OR Date_of_Journey IS NULL OR Time_of_Purchase IS NULL
           OR Departure_Time IS NULL OR Arrival_Time IS NULL OR Price IS NULL)
UNION ALL
SELECT '17 no ''EDINBURGH'' short name left', 0,
       (SELECT COUNT(*) FROM TrainRides
        WHERE Departure_Station = 'EDINBURGH' OR Arrival_Destination = 'EDINBURGH')
UNION ALL
SELECT '18 text columns are upper case', 0,
       (SELECT COUNT(*) FROM TrainRides
        WHERE BINARY Purchase_Type     <> UPPER(Purchase_Type)
           OR BINARY Payment_Method    <> UPPER(Payment_Method)
           OR BINARY Railcard          <> UPPER(Railcard)
           OR BINARY Ticket_Class      <> UPPER(Ticket_Class)
           OR BINARY Ticket_Type       <> UPPER(Ticket_Type)
           OR BINARY Journey_Status    <> UPPER(Journey_Status)
           OR BINARY Refund_Request    <> UPPER(Refund_Request)
           OR BINARY Departure_Station <> UPPER(Departure_Station)
           OR BINARY Arrival_Destination <> UPPER(Arrival_Destination))
UNION ALL
SELECT '19 valid category values', 0,
       (SELECT COUNT(*) FROM TrainRides
        WHERE Purchase_Type  NOT IN ('ONLINE', 'STATION')
           OR Payment_Method NOT IN ('CREDIT CARD', 'DEBIT CARD', 'CONTACTLESS')
           OR Railcard       NOT IN ('NONE', 'ADULT', 'SENIOR', 'DISABLED')
           OR Ticket_Class   NOT IN ('STANDARD', 'FIRST CLASS')
           OR Ticket_Type    NOT IN ('ADVANCE', 'OFF-PEAK', 'ANYTIME')
           OR Journey_Status NOT IN ('ON TIME', 'DELAYED', 'CANCELLED')
           OR Refund_Request NOT IN ('YES', 'NO'))
UNION ALL
SELECT '20 cancelled rows have NULL actual arrival',
       (SELECT COUNT(*) FROM TrainRides WHERE Journey_Status = 'CANCELLED'),
       (SELECT COUNT(*) FROM TrainRides WHERE Journey_Status = 'CANCELLED' AND Actual_Arrival_Time IS NULL)
UNION ALL
SELECT '21 non-cancelled rows have actual arrival', 0,
       (SELECT COUNT(*) FROM TrainRides WHERE Journey_Status <> 'CANCELLED' AND Actual_Arrival_Time IS NULL)
UNION ALL
SELECT '22 Is_Cancelled matches Journey_Status',
       (SELECT COUNT(*) FROM TrainRides WHERE Journey_Status = 'CANCELLED'),
       (SELECT SUM(Is_Cancelled) FROM TrainRides)
UNION ALL
SELECT '23 all durations positive (overnight fixed)', 0,
       (SELECT COUNT(*) FROM TrainRides WHERE Journey_Duration_Minutes <= 0)
UNION ALL
SELECT '24 duration filled for every non-cancelled journey', 0,
       (SELECT COUNT(*) FROM TrainRides WHERE Is_Cancelled = 0 AND Journey_Duration_Minutes IS NULL)
UNION ALL
SELECT '25 no negative delay', 0,
       (SELECT COUNT(*) FROM TrainRides WHERE Delay_Duration_Minutes < 0)
UNION ALL
SELECT '26 on-time and cancelled rows have 0 delay', 0,
       (SELECT COUNT(*) FROM TrainRides WHERE Journey_Status <> 'DELAYED' AND Delay_Duration_Minutes <> 0)
UNION ALL
SELECT '27 prices kept (max price unchanged = 267)', 267,
       (SELECT MAX(Price) FROM TrainRides)
UNION ALL
SELECT '28 no zero / negative price', 0,
       (SELECT COUNT(*) FROM TrainRides WHERE Price <= 0)
UNION ALL
SELECT '29 no purchase after journey', 0,
       (SELECT COUNT(*) FROM TrainRides WHERE Date_of_Purchase > Date_of_Journey)
UNION ALL
SELECT '30 refunds only for delayed / cancelled', 0,
       (SELECT COUNT(*) FROM TrainRides WHERE Refund_Request = 'YES' AND Journey_Status = 'ON TIME')

-- -------------------------------------------------------------------
-- 4. KPI results match when calculated two different ways
-- -------------------------------------------------------------------
UNION ALL
SELECT '31 KPI revenue (view) = clean table revenue',
       (SELECT SUM(Price) FROM TrainRides),
       (SELECT Total_Revenue FROM vw_KPI_Summary)
UNION ALL
SELECT '32 KPI on-time % (view) = clean table on-time %',
       (SELECT ROUND(100 * SUM(Journey_Status = 'ON TIME') / COUNT(*), 2) FROM TrainRides),
       (SELECT On_Time_Rate_Pct FROM vw_KPI_Summary)
UNION ALL
SELECT '33 KPI refund amount (view) = clean table refund amount',
       (SELECT SUM(CASE WHEN Refund_Request = 'YES' THEN Price ELSE 0 END) FROM TrainRides),
       (SELECT Refund_Amount FROM vw_KPI_Summary)
UNION ALL
SELECT '34 status % add up to 100',
       100.00,
       (SELECT On_Time_Rate_Pct + Delay_Rate_Pct + Cancellation_Rate_Pct FROM vw_KPI_Summary)

) AS Validation
ORDER BY Check_Name;

-- ---------------------------------------------------------------------
-- 5. Known data note (not an error, kept as recorded in the source)
-- ---------------------------------------------------------------------
-- 18 journeys are marked 'DELAYED' but arrived at the scheduled time
-- (Delay_Duration_Minutes = 0). They are kept as 'DELAYED' because the
-- status is the operator's record.
SELECT COUNT(*) AS Delayed_With_Zero_Minutes
FROM TrainRides
WHERE Journey_Status = 'DELAYED' AND Delay_Duration_Minutes = 0;


