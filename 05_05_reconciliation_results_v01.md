# Cyclistic | Power BI model reconciliation

Raju Dhami | December 2025 through November 2026 |Cyclistic\_Dashboard\_v03

|No.|Check|Expected|Actual|Difference|Result|
|-:|-|-:|-:|-:|-|
|1|Trip rows|6,386,021|6,386,021|0|PASS|
|2|Distinct nonblank ride IDs|6,386,021|6,386,021|0|PASS|
|3|Casual trips|2,268,004|2,268,004|0|PASS|
|4|Member trips|4,118,017|4,118,017|0|PASS|
|5|Calendar days|365|365|0|PASS|
|6|Trip dates outside calendar|0|0|0|PASS|
|7|Flagged durations|164,075|164,075|0|PASS|
|8|Classic bike trips|1,753,317|1,753,317|0|PASS|
|9|Electric bike trips|4,632,704|4,632,704|0|PASS|
|10|Known origin IDs|1,970|1,970|0|PASS|
|11|Known destination IDs|2,005|2,005|0|PASS|
|12|Unmatched nonblank origins|0|0|0|PASS|
|13|Unmatched nonblank destinations|0|0|0|PASS|
|14|Between-station trips|4,052,688|4,052,688|0|PASS|
|15|Same-station returns|215,631|215,631|0|PASS|
|16|Both station IDs|4,268,319|4,268,319|0|PASS|
|17|Incomplete station pairs|2,117,702|2,117,702|0|PASS|



**Key Validation Findings**



1. All 6,386,021 trips had unique, nonblank ride IDs.
2. All populated station IDs matched their corresponding station dimensions.
3. All trip dates fell within the 365-day reporting period.
4. All 17 reconciliation checks passed with zero discrepancies.



**Reporting Considerations**



The analysis retained 164,075 flagged ride durations. Median ride duration was used to describe typical ride behaviour. Station-pair analysis included 4,268,319 trips with complete station IDs (66.84%). Same-station returns were analyzed separately from between-station trips. Origin station rankings included trips with a known starting station ID.



**Conclusion**



The Power BI data model matched PostgreSQL analytical results across all 17 validation checks, supporting consistent and accurate reporting of trip activity and rider behavior.

The validation covered record counts, data completeness and relationship integrity. Dashboard interactions and visual functionality were outside the scope of these checks.

