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
