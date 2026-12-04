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
