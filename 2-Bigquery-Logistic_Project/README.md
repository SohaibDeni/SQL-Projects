# 🚚 Logistics Operations & Fleet Profitability Analytics - Google BigQuery



![Data Pipeline Banner](Images/Data_Pipeline_Banner.jpg)

<!-- PLACEHOLDER 1: Replace with your Data Pipeline Banner image (Bronze -> Silver -> Gold -> 4 Analytical Pillars) -->



An end-to-end SQL data warehousing and operational analytics project evaluating **85,410 freight trips** across **58 U.S. interstate corridors** (`2022–2024`) using **Google BigQuery**. This repository demonstrates dimensional modeling, many-to-many join fan-out prevention, and executive KPI reporting across **$298.62M** in freight revenue.



---



## 📋 Summary for Recruiters



* **Core Objectives:** Engineered a 3-layer SQL pipeline (`Bronze -> Silver -> Gold`) to audit fleet profitability, delivery SLAs, facility detention bottlenecks, fuel leakage, and driver performance.

* **Data Modeling & Grain Integrity:** Resolved many-to-many join fan-out by pre-aggregating `196,442` fuel purchases and `170,820` delivery events to the `trip_id` grain inside a master analytical view (`vw_trip_master`).

* **Advanced SQL Logic:** Applied Common Table Expressions (CTEs), Window Functions (`DENSE_RANK`, `LAG`, rolling 3-month `AVG` frames), `SAFE_DIVIDE`, and `CASE` cohort segmentation.

* **Key Business Impact:** Uncovered a **4.21M/year**multi-yearnetmarginexpansion(`65.53%`in2022to`69.84%`in2024),identifiedshort-haulrouteslosingupto**-1.29M**, and pinpointed **Las Vegas (`FAC00012`)** and **Charlotte (`FAC00044`)** as top delivery detention bottlenecks.



### Quick Code Access

1. [`Queries/01_data_profiling_and_cleaning.sql`](Queries/01_data_profiling_and_cleaning.sql) — Schema profiling, deduplication, and standardization into 6 clean staging tables (`stg_*`).

2. [`Queries/02_analytical_views_and_kpis.sql`](Queries/02_analytical_views_and_kpis.sql) — Grain-safe `vw_trip_master` analytical view and baseline executive KPI validation.

3. [`Queries/03_business_questions.sql`](Queries/03_business_questions.sql) — 9 production queries answering core operational and financial questions across 4 business themes.



---



## 🏗️ Context & Data Architecture



To evaluate network efficiency without distorting financial metrics, the pipeline transforms 6 raw operational tables into a single verified analytical layer:



![Warehouse Schema & Grain Diagram](Images\Warehouse_Schema_Diagram.jpg)

<!-- PLACEHOLDER 2: Replace with your Warehouse Schema & Grain Diagram showing pre-aggregation of fuel_purchases and delivery_events before joining to stg_trips -->



* **Bronze Layer (`SQL_Dataset`):** Raw operational exports (`trips`, `loads`, `routes`, `drivers`, `fuel_purchases`, `delivery_events`).

* **Silver Layer (`logistic_clean_dataset.stg_*`):** Standardized data types, trimmed strings, imputed `'UNASSIGNED'` driver IDs, and derived flags (`is_driver_active`, `schedule_variance_minutes`).

* **Gold Layer (`logistic_clean_dataset.vw_trip_master`):** Pre-aggregated child event tables (`1:1` at `trip_id` grain) joined to trip, load, route, and driver dimensions—preserving exact row integrity (`85,410` rows = `85,410` unique trips).



---



## 🛠️ Tools & Repository Structure



* **Cloud Data Warehouse:** Google BigQuery (Standard SQL)

* **Modeling Pattern:** Medallion Architecture (`Bronze / Silver / Gold`) & Grain Pre-Aggregation

* **Version Control:** Git & GitHub



```text

bigquery-Logistic_Project/

├── Images/

│   ├── 01_data_pipeline_banner.png       # End-to-end BigQuery workflow visual

│   └── 02_warehouse_schema_diagram.png   # Grain & relational join architecture

├── Queries/

│   ├── 01_data_profiling_and_cleaning.sql

│   ├── 02_analytical_views_and_kpis.sql

│   └── 03_business_questions.sql

└── README.md
```

---



## 📊 Analysis Breakdown & Key Findings



### Executive Baseline (`vw_trip_master`)

| Total Trips | Total Revenue | Total Fuel Cost | Net Operating Margin | Overall Margin % |
| :--- | :--- | :--- | :--- | :--- |
| **85,410** | **298.62M**|**95.59M** | **$203.03M** | **67.99%** |



---



### Theme 1: Route & Segment Profitability (Q1–Q3)

* **Long-Haul vs. Short-Haul Divergence (Q1):** Long-haul cross-country lanes (`2,060–2,811` miles) generate **6.93M–9.68M** in net margin per route, whereas ultra-short regional lanes under `300` miles operate at severe losses due to fixed fuel and operating overhead.

* **Booking & Equipment Parity (Q2–Q3):** Volume is split evenly between **Dedicated (`49.57%`)**, **Contract (`25.23%`)**, and **Spot (`25.21%`)**, as well as **Refrigerated (`50.28%`)** and **Dry Van (`49.72%`)**—with flat unit revenue at **$2.47/mile** and fuel surcharges recovering only **~31.4%** of actual fuel spend.



<!-- TABLE PLACEHOLDER 1 (Q1: Top 3 & Bottom 3 Routes by Net Margin) -->

| Tier | Route ID | Corridor | Trips | Avg Miles | Revenue | Fuel Cost | Net Margin | Margin % |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| Top 1 | `RTE00044` | Charlotte, NC → Portland, OR | 1,410 | 2,708 | $11.23M | 1.55M|**9.68M** | 86.10% |
| Top 2 | `RTE00016` | Philadelphia, PA → Seattle, WA | 1,465 | 2,811 | $10.86M | 1.61M|**9.25M** | 85.06% |
| Top 3 | `RTE00048` | Columbus, OH → Portland, OR | 1,525 | 2,401 | $10.91M | 1.67M|**9.24M** | 84.67% |
| Bottom 3 | `RTE00033` | Portland, OR → Seattle, WA | 1,491 | 171 | $0.77M | 1.66M|**-0.89M** | -120.45% |
| Bottom 2 | `RTE00015` | Philadelphia, PA → New York, NY | 1,537 | 94 | $0.52M | 1.78M|**-1.26M** | -255.96% |
| Bottom 1 | `RTE00010` | New York, NY → Philadelphia, PA | 1,468 | 94 | $0.35M | 1.64M|**-1.29M** | -419.42% |



---



### Theme 2: Delivery SLA & Facility Bottlenecks (Q4–Q5)

* **System-Wide OTD Compression (Q4):** Even the lowest-performing corridors cluster tightly around **42.4%–43.2% On-Time Delivery**, led by `Seattle, WA → Charlotte, NC` (`RTE00029`, **42.40% OTD**). Detention averages **~180 minutes** on both late and on-time trips, indicating overly tight transit schedule buffers.

* **Delivery Dock Concentration (Q5):** All **15** worst facility bottlenecks occur during **`DELIVERY`** events rather than pickups.



<!-- TABLE PLACEHOLDER 2 (Q5: Top 5 Facility Bottlenecks by Average Detention) -->

| Rank | Facility ID | Location | Event Type | Events | On-Time % | Avg Detention | Total Detention | Avg Schedule Var |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| 1 | `FAC00012` | Las Vegas, NV | DELIVERY | 25 | 52.00% | **149.6 mins** | 3,739 mins | +57.2 mins |
| 2 | `FAC00021` | Las Vegas, NV | DELIVERY | 12 | 41.67% | **148.1 mins** | 1,777 mins | +132.8 mins |
| 3 | `FAC00037` | Atlanta, GA | DELIVERY | 61 | 55.74% | **131.3 mins** | 8,010 mins | +66.9 mins |
| 4 | `FAC00027` | Columbus, OH | DELIVERY | 72 | 54.17% | **131.3 mins** | 9,453 mins | +74.5 mins |
| 10 | `FAC00044` | Charlotte, NC | DELIVERY | 90 | 36.67% | **127.9 mins** | **11,508 mins** | +92.2 mins |



---



### Theme 3: Fleet Efficiency & Fuel Cost Leakage (Q6–Q7)

* **Route Detours & Idle Burn (Q6):** Cross-country corridors average **+66.7 to +88.7 excess miles** over planned distance (`Miami, FL → Seattle, WA` leads at **+88.7 miles**) and **~7.0 idle hours per trip**, burning **18.3K–26.9K** in avoidable idle fuel per corridor.

* **High-Volume Fuel Hubs (Q7):** State diesel prices vary narrowly (**3.890–3.908/gal**), but **Texas (`3.900/gal`,15,669txns)**and**Tennessee(`3.896/gal`, 15,690 txns)** generate double the fill-up volume of any other state (**~$7.6M** spend each).



<!-- TABLE PLACEHOLDER 3 (Q6: Top 5 Corridors by Excess Detour Miles & Idle Fuel Leakage) -->

| Route ID | Corridor | Planned Miles | Actual Miles | Excess Miles | Avg Idle Hrs | Est. Idle Fuel Cost |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `RTE00025` | Miami, FL → Seattle, WA | 3,141 | 3,230 | **+88.7 mi** | 7.00 hrs | $18,296.49 |
| `RTE00016` | Philadelphia, PA → Seattle, WA | 2,729 | 2,811 | **+82.4 mi** | 7.03 hrs | $20,828.21 |
| `RTE00044` | Charlotte, NC → Portland, OR | 2,627 | 2,708 | **+80.8 mi** | 7.05 hrs | $20,830.07 |
| `RTE00042` | Charlotte, NC → Seattle, WA | 2,623 | 2,704 | **+80.6 mi** | 6.98 hrs | $21,523.83 |
| `RTE00029` | Seattle, WA → Charlotte, NC | 2,623 | 2,702 | **+79.4 mi** | 7.04 hrs | $22,924.03 |



---



### Theme 4: Driver Performance & 36-Month Trajectory (Q8–Q9)

* **Dispatch Volume Drives Driver Margin (Q8):** Across **124 active drivers**, #1 **Thomas Gonzalez (`DRV00127`)** generated **1,820,796**(`702`trips)vs.**1,295,622** (`608` trips) for #124—a **$525.2K** gap driven by trip volume rather than MPG (`6.47–6.53 MPG` across all tiers).

* **Multi-Year Margin Expansion (Q9):** Annual net margin expanded by **+4.21M(+4.31pts)**from2022to2024asannualfuelspenddroppedby**4.34M**, while unassigned dispatches stayed controlled at **~2.01%** and terminated drivers logged **0.0%** active trips.



<!-- TABLE PLACEHOLDER 4 (Q9: Annual Operational & Financial Summary, 2022–2024) -->

| Year | Total Trips | Gross Revenue | Fuel Cost | Net Margin | Net Margin % | Avg OTD % | Unassigned % |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **2022** | 28,589 | $99.92M | 34.44M|**65.48M** | 65.53% | 44.71% | 2.01% |
| **2023** | 28,165 | $98.91M | 31.05M|**67.86M** | 68.61% | 44.49% | 1.98% |
| **2024** | 28,656 | $99.79M | 30.10M|**69.69M** | **69.84%** | 44.61% | 2.03% |



---



## ⚙️ Technical Proficiencies Demonstrated



* **Data Warehousing & Modeling:** Medallion staging layers, star/grain alignment, and pre-aggregation CTEs to prevent fan-out across one-to-many child tables.

* **Analytical SQL:** `DENSE_RANK()`, `LAG()` for month-over-month growth, rolling 3-month window frames (`ROWS BETWEEN 2 PRECEDING AND CURRENT ROW`), `COUNTIF()`, `SAFE_DIVIDE()`, and `TIMESTAMP_DIFF()`.

* **Data Hygiene:** Type casting, string normalization, null handling, and business-rule validation checks.
