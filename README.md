# Hospitality Data Warehouse, KNIME ETL & Power BI OLAP Solution

An end-to-end Data Warehousing and Business Intelligence solution for **Menara Hotel** integrating F&B Point-of-Sale (POS) transactions, hotel room reservations, and banquet venue bookings into a centralized **MySQL 8.0 Galaxy Schema (`dw_menara`)**, automated via **KNIME Analytics Platform**, and visualized in **Microsoft Power BI**.

---

## Repository Structure

```text
├── images/
│   ├── dashboard_page1_executive.png     # Power BI Page 1: Executive Overview
│   ├── dashboard_page2_pos.png           # Power BI Page 2: F&B POS Analytics
│   ├── dashboard_page3_rooms_venues.png  # Power BI Page 3: Rooms & Banquet Venues
│   ├── galaxy_schema_eer.png             # MySQL EER Diagram (Galaxy Schema)
│   ├── galaxy_schema_eer2.png            # Power BI Semantic Model Relationships
│   ├── knime_workflow_full.png           # Complete KNIME ETL Pipeline
│   ├── knime_workflow_pt1.png            # KNIME Part 1: Staging & Cleansing
│   └── knime_workflow_pt2.png            # KNIME Part 2: Dimension & Fact Loading
├── knime/
│   ├── MenaraHotel.knwf                  # KNIME ETL workflow (without cached data)
│   └── MenaraHotel2.knwf                 # KNIME ETL workflow (executed snapshot with data)
├── powerbi/
│   ├── pb2.pbix                          # Microsoft Power BI Desktop 3-page interactive report
│   └── dax_measures.dax                  # Documented DAX KPI & measure definitions
├── sql/
│   ├── Hotel_stg_db.sql                  # Staging database DDL (stg_menara)
│   └── Hotel_dw_db.sql                   # Data warehouse DDL & date generator (dw_menara)
├── .gitattributes
├── .gitignore
└── README.md
```

---

## Architecture Overview

- **Source Systems:**
  - `hotel_source.pos_transactions` (MySQL transactional F&B POS table)
  - `Hotel Reservations.xlsx` (Excel workbook for hotel room bookings)
  - `HotelBooking.csv` (CSV extract for banquet venue bookings)
- **Staging Layer (`stg_menara`):** Raw ingestion tables (`stg_pos_transactions`, `stg_room_bookings`, `stg_venue_bookings`) defined in [sql/Hotel_stg_db.sql](sql/Hotel_stg_db.sql).
- **Database Engine & Schema (`dw_menara`):** MySQL 8.0 (InnoDB, `utf8mb4`) implementing a **Galaxy Schema (Fact Constellation)** with **3 Atomic Fact Tables** (`54,569` verified fact rows) and **6 Dimension Tables** (including **2 Conformed Dimensions**: `dim_date` and `dim_booking_profile`), defined in [sql/Hotel_dw_db.sql](sql/Hotel_dw_db.sql).
- **ETL Layer (KNIME):** Automated extraction, type casting, null/outlier filtering, rule-based standardization, surrogate key lookups, and warehouse loading in [knime/MenaraHotel.knwf](knime/MenaraHotel.knwf) and [knime/MenaraHotel2.knwf](knime/MenaraHotel2.knwf).
- **BI & OLAP Layer (Power BI):** VertiPaq in-memory model, custom DAX measures ([powerbi/dax_measures.dax](powerbi/dax_measures.dax)), and a 3-page interactive dashboard ([powerbi/pb2.pbix](powerbi/pb2.pbix)).

---

## Database Schema (`dw_menara`)

| Table Name | Role | Grain / Description | Verified Rows |
| :--- | :--- | :--- | :---: |
| `fact_pos_sales` | Fact Table | One line item per POS menu order (`quantity`, `unit_price`, `discount`, `tax`, `net_amount`, `total_amount`) | 1,687 |
| `fact_room_bookings` | Fact Table | One room reservation transaction (`total_nights`, `total_guests`, `avg_price_per_room`, `total_room_revenue`) | 36,160 |
| `fact_venue_bookings` | Fact Table | One banquet hall event booking (`arrival_week_number`, `adults`, `children`, `babies`, `total_guests`, `is_canceled`) | 16,722 |
| `dim_date` | Conformed Dim | Calendar dates (`2015-01-01` to `2026-12-31`, `YYYYMMDD` integer keys, `is_weekend` flag) | 4,383 |
| `dim_booking_profile` | Conformed Dim | Unique `market_segment` × `meal_plan` × `booking_status` combinations | 75 |
| `dim_menu_item` | Domain Dim | Unique `menu_item` × `modifier` combinations | 151 |
| `dim_pos_channel` | Domain Dim | Unique `daypart` × `service_mode` × `payment_type` combinations | 115 |
| `dim_room_type` | Domain Dim | Hotel room categories (`Room_type 1` – `Room_type 7`) | 7 |
| `dim_hall` | Domain Dim | Banquet halls mapped from codes (`Grand Ballroom (500 Pax)`, `Lotus Banquet Hall (300 Pax)`, `Garden Pavilion (200 Pax)`, `Royal Conference Hall (100 Pax)`, `Executive Lawn`) | 5 |

### Schema & Semantic Model Diagrams

| MySQL EER Diagram (`dw_menara`) | Power BI Model View |
| :---: | :---: |
| ![Galaxy Schema EER](images/galaxy_schema_eer.png) | ![Power BI Semantic Model](images/galaxy_schema_eer2.png) |

---

## Automated KNIME ETL Pipeline & Key Resolutions

1. **Staging & Data Cleansing:**
   - Truncates and reloads staging tables in `stg_menara` before transforming records.
   - Filters invalid quantities/prices, non-positive guest or night counts, and invalid calendar dates (e.g., excluding `20180229` leap-day anomalies in room bookings).
   - Standardizes booking statuses (`Not_Canceled` → `Confirmed`, `Canceled` → `Canceled`), maps month names to numeric keys (`YYYYMMDD`), and translates venue hall codes (`A`–`D`, other) into descriptive hall names.
   - Computes warehouse-ready derived metrics: `net_amount = (quantity * unit_price) - discount`, `total_nights`, `total_guests`, and `total_room_revenue = total_nights * avg_price_per_room`.
2. **Eliminated POS Join Multiplication:** Enforced a 3-column composite surrogate key lookup (`daypart`, `service_mode`, `payment_type`) against `dim_pos_channel` and a 2-column lookup (`menu_item`, `modifier`) against `dim_menu_item`, preserving exact 1:1 grain (`1,687` rows) in `fact_pos_sales`.
3. **Decoupled Dimension Deduplication Branches:** Isolated `dim_hall`, `dim_room_type`, and `dim_booking_profile` deduplication and loading branches so all fact tables resolve clean surrogate keys without truncating transaction streams.
4. **100% Referential Integrity:** All `54,569` fact records across the three fact tables map to valid foreign keys in `dim_date`, `dim_booking_profile`, `dim_menu_item`, `dim_pos_channel`, `dim_room_type`, and `dim_hall`.

![KNIME Full ETL Workflow](images/knime_workflow_full.png)

<details>
<summary>View Detailed KNIME Workflow Stages (Part 1 & Part 2)</summary>

**Part 1 — Staging Ingestion, Type Casting & Cleansing:**
![KNIME Workflow Part 1](images/knime_workflow_pt1.png)

**Part 2 — Dimension Deduplication, Surrogate Key Joins & Fact Loading:**
![KNIME Workflow Part 2](images/knime_workflow_pt2.png)

</details>

---

## Power BI DAX Measures & Business Insights

Custom DAX KPIs are documented in [powerbi/dax_measures.dax](powerbi/dax_measures.dax) and evaluated inside [powerbi/pb2.pbix](powerbi/pb2.pbix):

- **F&B POS Operations:**
  - `POS Gross Sales`: **`$11.34K`** (`POS Net Sales`: **`$10.20K`**) across **`1,687`** orders (`POS Avg Order Value`: **`$6.72`**).
  - Lunch and Dinner drive the majority of POS revenue, while **Card** payments lead at **`55.31%`** (`933` orders), followed by Cash (`21.58%`) and MobilePay (`15.53%`).
  - Weekday transactions account for **`71.18%`** (`$8.07K`) of POS gross sales compared to **`28.82%`** (`$3.27K`) on weekends.
- **Accommodation Yield:**
  - `Realized Room Revenue`: **`$8.76M`** (`$8,756,348.65` confirmed revenue) across **`36,160`** bookings, with an overall `Room Cancellation Rate %` of **`28%`** (`0.28`).
  - **Direct** bookings achieve a **`15%`** cancellation rate (`$3.93M` realized revenue), whereas **Offline TA/TO** experiences **`42%`** and **Corporate** reaches **`98%`**.
  - `Room_type 1` dominates room pricing share (`71.93%` of `avg_price_per_room`) and realized room revenue, followed by `Room_type 4` (`20.22%`).
- **Banquet Venue Utilization:**
  - `Confirmed Venue Events`: **`11,240`** events (`35K` total guests) across 5 halls, with a `Venue Cancellation Rate %` of **`33%`** (`0.33`).
  - **Grand Ballroom (500 Pax)** captures **`52.91%`** of confirmed events, followed by **Executive Lawn** (`26.17%`) and **Royal Conference Hall (100 Pax)** (`18.79%`).
  - Weekly banquet demand peaks between **ISO Weeks 28 and 45**.

---

## Dashboard Preview

### 1. Executive Overview
![Executive Overview](images/dashboard_page1_executive.png)

### 2. F&B POS Analytics
![F&B POS Analytics](images/dashboard_page2_pos.png)

### 3. Rooms & Banquet Venues
![Rooms & Banquet Venues](images/dashboard_page3_rooms_venues.png)

---

## Setup & Reproduction

1. **Create Staging & Warehouse Databases (MySQL 8.0):**
   - Execute [sql/Hotel_stg_db.sql](sql/Hotel_stg_db.sql) to initialize `stg_menara` staging tables.
   - Execute [sql/Hotel_dw_db.sql](sql/Hotel_dw_db.sql) to create `dw_menara` dimension/fact tables and populate `dim_date` (`2015-01-01` – `2026-12-31`).
2. **Run ETL in KNIME Analytics Platform:**
   - Open [knime/MenaraHotel.knwf](knime/MenaraHotel.knwf) (or inspect pre-executed [knime/MenaraHotel2.knwf](knime/MenaraHotel2.knwf)).
   - Update the Excel/CSV file paths (`Hotel Reservations.xlsx`, `HotelBooking.csv`) and MySQL connector credentials (`hotel_source`, `stg_menara`, `dw_menara`), then execute the workflow.
3. **Explore the Report in Power BI Desktop:**
   - Open [powerbi/pb2.pbix](powerbi/pb2.pbix) in Microsoft Power BI Desktop and refresh the MySQL connection to `dw_menara` if modifying data.


---

## Setup & Reproduction

1. **Create Staging & Warehouse Databases (MySQL 8.0):**
   - Execute [sql/Hotel_stg_db.sql](sql/Hotel_stg_db.sql) to initialize `stg_menara` staging tables.
   - Execute [sql/Hotel_dw_db.sql](sql/Hotel_dw_db.sql) to create `dw_menara` dimension/fact tables and populate `dim_date` (`2015-01-01` – `2026-12-31`).
2. **Run ETL in KNIME Analytics Platform:**
   - Open [knime/MenaraHotel.knwf](knime/MenaraHotel.knwf) (or inspect pre-executed [knime/MenaraHotel2.knwf](knime/MenaraHotel2.knwf)).
   - Update the Excel/CSV file paths (`Hotel Reservations.xlsx`, `HotelBooking.csv`) and MySQL connector credentials (`hotel_source`, `stg_menara`, `dw_menara`), then execute the workflow.
3. **Explore the Report in Power BI Desktop:**
   - Open [powerbi/pb2.pbix](powerbi/pb2.pbix) in Microsoft Power BI Desktop and refresh the MySQL connection to `dw_menara` if modifying data.