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
