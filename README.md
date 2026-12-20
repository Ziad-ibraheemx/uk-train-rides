# UK Train Rides \| End-to-End Data Analytics Project


<div align="center">

# UK Train Rides

**Turning UK railway ticket data into operational, commercial, and forecasting insights**

<img src="https://img.shields.io/badge/SQL-MySQL%208.0-blue?logo=mysql" alt="MySQL">
<img src="https://img.shields.io/badge/Python-EDA%20%26%20Forecasting-yellow?logo=python" alt="Python">
<img src="https://img.shields.io/badge/Power%20BI-Interactive%20Dashboard-yellow?logo=powerbi" alt="Power BI">
<img src="https://img.shields.io/badge/Project-End--to--End-success" alt="End-to-End Project">

</div>

## Project Overview

**UK Train Rides** is an end-to-end data analytics project focused on
understanding railway ticket transactions and journey performance across
the United Kingdom.

The project analyzes ticket purchases and journeys between **1 January
and 30 April 2024**. It explores revenue patterns, passenger demand,
popular routes and stations, peak travel periods, delays, cancellations,
and refund requests. The analytical workflow is organized into three
main stages:

1.  **SQL -- Data preparation, data modeling, business analysis, and
    validation**
2.  **Python -- Exploratory data analysis, statistical analysis, and
    forecasting**
3.  **Power BI -- Interactive reporting and business intelligence**

The overall goal is to transform raw transactional data into reliable
insights that can support operational planning and better business
decisions.

---

## 🗺️ Project Roadmap

<p align="center">
  <img
    src="UK Train Rides Analytics Infographic (1).png"
    alt="UK Train Rides - Project Roadmap"
    width="100%"
  />
</p>

---
## 📊 Interactive Power BI Dashboard Showcase

* 🎬 **Project Teaser Video:** [Watch the quick teaser on YouTube](https://youtu.be/7jbnNEA0Km4)
* 🎥 **Full Walkthrough Video:** [Watch the full dashboard demo on YouTube](https://youtu.be/sCJZrzr3Xq4)

---

### 1. Executive Overview
High-level KPIs covering total revenue (£742K), total journeys (32K), average ticket price (£23.44), cancellation rate (5.94%), monthly trends, and ticket class breakdown.

![Executive Overview](images/executive-overview.png)

### 2. Station, Journey & Revenue Analysis
Breakdown of top departure stations by revenue, journey status distribution (on-time, delayed, cancelled), and arrivals vs. departures across top stations.

![Station, Journey & Revenue Analysis](images/station-journey-revenue.png)

### 3. Station Details (Drill-Through)
Detailed station-level view showcasing monthly departures vs. arrivals, ticket class distribution, journey status, and monthly departure revenue.

![Station Details](images/station-details.png)

### 4. Service Reliability & Delay Analysis
Operational reliability metrics including on-time performance (86.8%), delayed journeys (7.2%), average delay time (42.2 min), and monthly/weekly delay trends.

![Service Reliability & Delay Analysis](images/service-reliability-delay.png)

### 5. Tickets & Purchase Insights
Analysis of booking behavior, online purchase share (58.51%), ticket types, payment methods, and revenue distribution across price bins.

![Ticket & Purchase Insights](images/ticket-purchase-insights.png)

### 6. What-If Analysis
Interactive scenario modeling allowing stakeholders to adjust price changes and elasticity across ticket types to simulate projected journeys and revenue.

![What if Analysis](images/what-if-analysis.png)

## Business Problem

Railway operators need to understand both the commercial and operational
performance of their services. Raw ticket transactions alone do not
clearly explain:

-   Which routes and stations attract the highest demand?
-   When are passengers most likely to travel?
-   Which ticket classes and ticket types are most popular?
-   How do ticket prices and purchase channels relate to sales?
-   How frequently are journeys delayed or cancelled?
-   How are refunds and journey statuses distributed?
-   What do historical patterns suggest about demand and revenue in the
    following month?

This project addresses these questions through structured data analysis
and visualization, then explores short-term forecasting to support
planning.

## Dataset Description

The source dataset is a semicolon-separated CSV file containing **31,653
records and 17 original columns**.

-   Each row represents one ticket transaction / journey record.
-   The journey period analyzed is 1 January--30 April 2024.
-   Advance ticket purchases begin on 8 December 2023, so purchase dates
    can precede the journey period.
-   The dataset includes purchase information, ticket attributes,
    stations, scheduled and actual journey times, and journey outcomes.

### Data Dictionary

  -----------------------------------------------------------------------
  Column                              Description
  ----------------------------------- -----------------------------------
  `Transaction_ID`                    Unique identifier for each ticket
                                      transaction.

  `Date_of_Purchase`                  Date on which the ticket was
                                      purchased.

  `Time_of_Purchase`                  Time at which the ticket was
                                      purchased.

  `Purchase_Type`                     Ticket purchase channel, such as
                                      Online or Station.

  `Payment_Method`                    Payment method used for the
                                      transaction, such as Contactless.

  `Railcard`                          Railcard or discount category
                                      associated with the ticket, where
                                      applicable.

  `Ticket_Class`                      Travel class, such as Standard or
                                      First Class.

  `Ticket_Type`                       Ticket flexibility/type, such as
                                      Advance, Anytime, or Off-Peak.

  `Price`                             Ticket price in British pounds (£).

  `Departure_Station`                 Station where the journey starts.

  `Arrival_Destination`               Intended arrival station.

  `Date_of_Journey`                   Scheduled date of the journey.

  `Departure_Time`                    Scheduled departure time.

  `Arrival_Time`                      Scheduled arrival time.

  `Actual_Arrival_Time`               Actual arrival time; the source
                                      uses `0` for cancelled journeys.

  `Journey_Status`                    Journey outcome, such as On Time,
                                      Delayed, or Cancelled.

  `Refund_Request`                    Indicates whether a refund was
                                      requested.
  -----------------------------------------------------------------------

> **Note:** The source data contains 17 columns. Some related attributes
> are presented together in the original source documentation; the table
> above lists them individually for clarity.

## Tools & Technologies

  -----------------------------------------------------------------------
  Tool                                Role in the project
  ----------------------------------- -----------------------------------
  **MySQL 8.0 / MySQL Workbench**     Importing, exploring, cleaning,
                                      transforming, modeling, querying,
                                      KPI calculation, and validation.

  **Python**                          Data inspection, quality analysis,
                                      feature engineering, EDA,
                                      statistical analysis, and
                                      forecasting.

  **Pandas & NumPy**                  Data manipulation and numerical
                                      operations.

  **Matplotlib**                      Data visualization.

  **Scikit-learn**                    Forecast model training and
                                      evaluation.

  **Power BI**                        Interactive dashboard, DAX
                                      measures, and business reporting.
  -----------------------------------------------------------------------

## Project Workflow

### 1. SQL -- Data Preparation & Business Analysis

The SQL phase was implemented using **MySQL 8.0.46**.

#### Data loading and exploration

-   Created the `uk_train_rides` database.
-   Imported the original CSV into a raw table named `TrainRides_Raw`.
-   Preserved the source fields as text in the raw layer to avoid
    premature type conversion.
-   Performed 11 exploratory checks to inspect missing values,
    duplicates, category consistency, date/time formats, prices, and
    unusual journey durations.

#### Data cleaning and transformation

A separate clean table, `TrainRides`, was created to prepare the data
for analysis.

Key preparation decisions included: - Converting date, time, numeric,
and categorical fields into appropriate data types. - Treating the
source value `0` in `Actual_Arrival_Time` as a missing actual arrival
time for cancelled journeys. - Standardizing station names, including
consolidating `Edinburgh` and `Edinburgh Waverley`. - Trimming
unnecessary spaces and punctuation. - Preserving valid overnight
journeys. When an arrival clock time is earlier than the departure clock
time, the journey duration calculation accounts for crossing midnight
rather than treating it as a negative duration. - Adding derived fields
for downstream analysis.

#### Data modeling

Designed a **Star Schema** to support analytical queries and reporting,
consisting of: - A central fact table: `Fact_Rides` - Five dimension
tables describing relevant journey, date, station, ticket, and
transaction attributes.

#### Business analysis

Created and executed **20 SQL business analysis queries** to investigate
commercial and operational performance.

#### KPIs, views, and validation

-   Calculated 15 overall KPIs and 6 monthly KPIs.
-   Created 6 SQL views to make prepared analytical data available to
    Python and Power BI.
-   Executed 34 automated validation checks; the documented SQL
    validation result was **34/34 PASS**.

### 2. Python -- EDA, Insights & Forecasting

The Python phase builds on the prepared project data and focuses on
deeper analysis and short-term forecasting.

#### Data quality and preparation

-   Loaded and inspected the analysis dataset.
-   Generated a data quality report and a summary of validation checks.
-   Reviewed data types, missing values, and analytical consistency.
-   Prepared journey dates and time-related features.
-   Created useful features such as weekday and departure hour where
    required.

#### Exploratory Data Analysis

The analysis investigates: - Overall journeys and ticket revenue. -
Journey status: On Time, Delayed, and Cancelled. - Refund requests. -
Ticket Class and Ticket Type distributions. - Purchase Type and Payment
Method patterns. - Demand by weekday and departure hour. - Peak-hour
demand and demand heatmaps. - Route and station performance. - Daily and
monthly trends.

#### Forecasting

The forecasting phase evaluates five approaches for four daily targets:

1.  Daily rides
2.  Daily revenue
3.  Standard Class rides
4.  First Class rides

Models are compared using a time-ordered holdout approach with the final
14 historical days reserved for testing. Evaluation metrics include:

-   **MAE** -- Mean Absolute Error
-   **RMSE** -- Root Mean Squared Error
-   **MAPE** -- Mean Absolute Percentage Error

The project also produces daily forecasts and a summary for **May
2024**. Forecast outputs should be interpreted as exploratory estimates,
not guaranteed future results.

#### Python outputs

The notebook exports reusable CSV outputs, including:

-   `data_quality_report.csv`
-   `data_quality_checks_summary.csv`
-   `daily_historical_metrics.csv`
-   `monthly_historical_metrics.csv`
-   `forecast_model_metrics.csv`
-   `forecast_error_analysis.csv`
-   `may_2024_daily_forecast.csv`
-   `may_2024_forecast_summary.csv`
-   `route_performance.csv`
-   `journey_status_summary.csv`
-   `source_dataset_copy.csv`

These outputs can be used by the Power BI stage without requiring the
dashboard team to rerun every analysis cell.

### 3. Power BI -- Interactive Dashboard

Power BI is the presentation and decision-support layer of the project.

The dashboard brings together the prepared data, KPIs, and analytical
outputs to help users explore:

-   Overall business performance.
-   Journey volume and revenue trends.
-   Route and station performance.
-   Ticket class and ticket type patterns.
-   Peak travel periods and passenger demand.
-   Delays, cancellations, and refund requests.
-   Forecast results and model performance.

The final report is intended to provide an interactive view of the
business rather than a collection of disconnected charts.

## Key Project Metrics

The following figures are documented in the SQL/Python project outputs
and provide a high-level snapshot of the analyzed data:

  Metric                                 Value
  --------------------------------- ----------
  Total ticket records / journeys       31,653
  Total `Price` sum                   £741,921
  Average ticket price                  £23.44
  Cancelled journeys                     1,880
  Delayed journeys                       2,292
  First Class journeys                   3,058

**Important revenue definition:** In the current project implementation,
Revenue is calculated as `SUM(Price)` across all transaction rows,
including cancelled journeys. Therefore, this metric represents the
total recorded ticket-price value in the dataset. It must **not** be
interpreted as realized cash revenue, net revenue, or revenue after
refunds. Any alternative revenue definition must be explicitly agreed
and applied consistently across SQL, Python, and Power BI.

## Data Quality & Analytical Decisions

Some important observations and decisions from the preparation stage:

-   The raw dataset contains 31,653 rows and 17 columns.
-   The SQL report documented no duplicate transaction IDs and no
    empty/NULL source cells in the imported raw data.
-   The source uses `0` as a special value for actual arrival time in
    cancelled journeys; this is treated as missing actual-arrival
    information rather than a real time.
-   There are 1,880 cancelled journeys in the documented KPI snapshot.
-   There are 916 overnight journeys where the arrival clock time is
    earlier than the departure clock time. These are valid journeys and
    require midnight-aware duration logic.
-   Station naming was standardized, including the Edinburgh station
    variants.
-   Valid high ticket prices were not automatically removed simply for
    being statistical outliers.

The project distinguishes between **source-data preservation** and
**analytical preparation**. Cleaning and feature engineering are applied
in prepared tables or analysis copies; the original raw records are
retained as a reference.

## Repository Structure

A suggested GitHub repository structure is:

``` text
UK-Train-Rides/
│
├── README.md
│
├── data/
│   ├── raw/
│   │   └── UK Train Rides new.csv
│   └── processed/
│       ├── daily_historical_metrics.csv
│       ├── monthly_historical_metrics.csv
│       ├── route_performance.csv
│       └── ...
│
├── SQL/
│   ├── 01_create_database.sql
│   ├── 02_import_dataset.sql
│   ├── 03_data_exploration.sql
│   ├── 04_data_cleaning.sql
│   ├── 05_data_modeling.sql
│   ├── 06_sql_analysis.sql
│   ├── 07_kpis.sql
│   ├── 08_create_views.sql
│   ├── 09_data_validation.sql
│   └── full_script_all_steps.sql
│
├── Python/
│   └── UK_Train_Rides_Python_Analysis_Forecasting.ipynb
│
├── PowerBI/
│   └── UK_Train_Rides_Dashboard.pbix
│
└── docs/
    └── project-documentation.pdf
```

> This is a recommended structure. Keep only folders and filenames that
> actually exist in your repository, and update the names above to match
> your final files.

## How to Run the Project

### SQL

1.  Install MySQL Server 8.0 or a compatible version and open MySQL
    Workbench.
2.  Place the source CSV in an accessible local directory.
3.  Review the file path and `LOCAL INFILE` configuration in the import
    script.
4.  Execute the SQL scripts in numerical order, from `01` to `09`, or
    use the combined script if configured for your environment.
5.  Review the validation outputs and confirm that the expected checks
    pass.

### Python

1.  Install Python and Jupyter Notebook.

2.  Install the required libraries:

    ``` bash
    pip install pandas numpy matplotlib scikit-learn jupyter
    ```

3.  Place the required source/prepared dataset where the notebook
    expects it, or update the input path.

4.  Run the notebook cells in order.

5.  Review the generated reports, charts, model metrics, and forecast
    CSV files.

### Power BI

1.  Open the `.pbix` file in Power BI Desktop.
2.  Update source paths if the project files are stored in a different
    location.
3.  Refresh the data.
4.  Review the report pages and interact with the available filters and
    visuals.

## Limitations & Future Improvements

-   The historical journey period covers only four months, which limits
    the ability to identify annual seasonality.
-   The forecasting models are trained on a relatively short history;
    predictions may not capture holidays, special events, timetable
    changes, or unexpected disruptions.
-   The May 2024 forecast is a short-term, exploratory forecast based on
    the available historical data.
-   Forecast intervals based on backtest RMSE are indicative and should
    not be treated as formal confidence intervals.
-   Revenue interpretation depends on the agreed business definition,
    especially how cancellations and refunds should be handled.
-   Future work could incorporate a longer historical period, external
    events and holiday calendars, more advanced time-series models, and
    a clearly defined net-revenue measure.

## Team & Contributions

This project was developed collaboratively by a six-member team, with responsibilities distributed across project leadership, Python analysis, SQL data preparation, and Power BI reporting.

| Team Member | Role & Responsibilities |
|---|---|
| **Ziad Ibrahim** | **Team Leader & Python Analyst** – Led team coordination and was responsible for the Python phase, including exploratory data analysis, business insights, and forecasting. |
| **Hamad Essam** | **Python Team Member** – Collaborated on the Python analysis phase. |
| **Safa Nasser** | **SQL Analyst** – Responsible for the SQL phase, including data preparation and SQL-based analysis. |
| **Eman Abdullah** | **SQL Analyst** – Responsible for the SQL phase, including data preparation and SQL-based analysis. |
| **Rehab Maher** | **Power BI Developer** – Responsible for the Power BI dashboard and reporting. |
| **gana Ahmed** | **Power BI Developer** – Responsible for the Power BI dashboard and reporting. |

## Acknowledgements

Thanks to everyone who contributed to the project, reviewed the work,
and supported the learning process.

------------------------------------------------------------------------


---

<div align="center">

**UK Train Rides — From Raw Data to Business Insights**

</div>

