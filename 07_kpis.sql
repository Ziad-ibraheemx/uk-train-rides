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
