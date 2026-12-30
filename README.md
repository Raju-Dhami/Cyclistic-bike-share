# Cyclistic | Where should we test annual membership offers?

**Raju Dhami** · Google Data Analytics capstone · Chicago · December 2025 to November 2026

[Power BI dashboard (PDF)](Cyclistic_Dashboard_Portfolio.pdf) · [Analysis report](Cyclistic_Analyze_Report_v02.pdf) · [Business action plan](Cyclistic_Business_Action_Plan_v01.md)

Cyclistic is a fictional bike-share company looking to convert casual riders to annual members. I analysed 6,386,021 trips to recommend where and when Marketing should test its first offer.

**My recommendation is a post-ride invitation at Navy Pier on summer weekends from 1 to 4 p.m.** Navy Pier led the five shortlisted stations in June, July and August. Over 26 weekend days, 3,463 casual trips started there in the proposed window, compared with 1,827 at the next busiest site.

## Why compare trips per day?

Weekdays accounted for 62.36% of casual trips, but the year included 261 weekdays and only 104 weekend days. To compare a single day of outreach, I divided each total by the number of calendar days of that type.

| Measure | Casual | Annual member |
|---|---:|---:|
| Total trips | 2,268,004 | 4,118,017 |
| Average trips per weekday | 5,419 | 12,041 |
| Average trips per weekend day | 8,209 | 9,379 |
| Median trip duration | 10.67 min | 8.47 min |

Using unrounded averages, casual trips per day rose **51.51%** on weekends while member trips fell **22.11%**. I then compared the same hours across five stations to check whether the annual ranking held during the proposed campaign.

## How I worked through the six phases

| Phase | Decision or check | Original work |
|---|---|---|
| Ask | Defined the marketing decision and six business questions. | [Project charter](Cyclistic_Project_Charter_v02.docx) |
| Prepare | Checked 12 monthly files in Excel and Power Query. The dictionary records the planned rules. Its pending labels reflect the preparation stage. | [Data dictionary](Cyclistic_Data_Dictionary_v02.xlsx) |
| Process | Reconciled 6,386,317 imported rows in PostgreSQL. Removed 35 surplus copies, 12 out-of-period starts and 249 negative durations. | [Cleaning SQL](07_clean_and_reconcile_v01.sql) · [Reconciliation CSV](07_cleaning_summary_v01.csv) |
| Analyze | Compared durations with and without flagged trips, then checked candidate stations by time of day. | [Rider SQL](01_rider_summary_v01.sql) · [Rider results](01_rider_summary_v01.csv) · [Window SQL](08_validation_v01.sql) · [Window results](08_validation_v01.csv) |
| Share | Built a five-page Power BI dashboard and checked model totals against SQL. | [Weekend DAX](05_04f_weekend_change_v01.dax) · [17 model checks](05_05_reconciliation_results_v01.md) |
| Act | Proposed a randomized test of paid annual sign-ups within 30 days. | [Pilot design and measurement](Cyclistic_Business_Action_Plan_v01.md) |

## What remains unknown

A person can take several trips. The 3,463 starts cannot tell us how many accounts qualify or how many will buy a membership. Before launching, I would check the number of eligible accounts, randomly assign each account once and compare paid conversion with the usual experience. No campaign results are claimed.

Origin IDs were available for 79.56% of trips. Station comparisons cover recorded origins only. The overall totals include trips with missing station IDs.

## Data and scope

The original files are available from [Divvy System Data](https://divvybikes.com/system-data) through the [monthly archive](https://divvy-tripdata.s3.amazonaws.com/index.html). Select December 2025 through November 2026, from `202512-divvy-tripdata.zip` through `202611-divvy-tripdata.zip`. See the [Divvy data licence](https://divvybikes.com/data-license-agreement).

This portfolio contains selected scripts and aggregate results. The SQL refers to the project database and requires its tables. The dashboard is a static export.
