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
