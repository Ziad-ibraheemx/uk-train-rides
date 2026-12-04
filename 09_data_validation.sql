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
