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
