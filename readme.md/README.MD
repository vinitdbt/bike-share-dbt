

# Bike Share Data Pipeline – Full Documentation (dbt Core)

This project implements a complete **local analytics engineering pipeline** using:

* **dbt Core** → transformations
* **DuckDB** → local data warehouse
* **CSV raw data** → public bike-share dataset

It follows modern data engineering best practices with layered modeling, custom macros, tests, and reproducibility.

---

# Project Architecture

```
dbt_usecase/
│
├── dbt_project/              
│   ├── models/
│   │   ├── staging/          
│   │   ├── intermediate/     
│   │   ├── marts/            
│   │   └── example/          
│   ├── macros/               
│   ├── tests/                
│   └── dbt_project.yml
│
├── data/
│   └── bikeshare.csv         # raw input file
│
└── warehouse/
    └── bikeshare.duckdb      # DuckDB local warehouse
```

---

# Data Pipeline Overview

## 1. Transformation Layer (dbt Core)

### Staging Layer (stg_*)

* Applies consistent naming
* Fixes data types
* Parses timestamps
* Standardizes duration fields
* Creates gender mappings

**Key Model:** `stg_rides.sql`

### Intermediate Layer (int_*)

* Enhances staging models
* Computes age and age groups
* Calculates multiple duration metrics
* Adds data validation flags

**Key Model:** `int_rides.sql`

### Mart Layer (fact_*, dim_*)

**dim_stations**

* Unique station_id
* Clean station names
* Coordinates retained

**dim_users**

* Synthetic user_id generated using surrogate keys
* Contains demographic attributes

**fact_rides**

* Core grain: one row per ride
* Uses surrogate_key to ensure uniqueness
* Contains timestamps, stations, and user info

**Additional models**

* `fact_bike_usage` → per-bike metrics
* `fact_station_usage` → station popularity
* `fact_ride_summary` → daily and monthly aggregates

---

# Custom Macros

### compute_age

```jinja
{% macro compute_age(birth_year_column) %}
    extract('year' from current_timestamp) - {{ birth_year_column }}
{% endmacro %}
```

Used in `int_rides` to compute user age.

---

# Testing Coverage

## A) Schema Tests From YAML

Ensures:

* unique
* not_null
* accepted_values
* relationships
* positive_values (custom)

Applied to all models:

* stg_rides
* int_rides
* dim_users
* dim_stations
* fact_rides
* fact_station_usage
* fact_bike_usage
* fact_ride_summary

## B) Custom Generic Test

Example: `positive_values.sql`
Ensures a numeric column is > 0.

## C) Singular Tests

Located in `dbt_project/tests/`

* `start_before_stop.sql` → Detects rides with stop_time < start_time
* `duration_anomaly.sql` → Finds long-duration rides (> 600 min)
* `no_duplicate_rides.sql` → Ensures no duplicate ride_id

---

# How to Run

## Setup

```
python -m venv venv
venv\Scripts\activate
pip install -r requirements.txt
```

## Create Warehouse

```
mkdir warehouse
duckdb warehouse/bikeshare.duckdb
```

## Load Raw Data

```
python load_raw_data.py
```

## Run dbt Models

```
cd dbt_project
dbt run
```

## Run Tests

```
dbt test
```

---

# Data Documentation (dbt Docs)

Generate:

```
dbt docs generate
```

Serve:

```
dbt docs serve
```

This opens a browser showing:

* Data lineage graph
* All models documented
* Test results
* Column-level descriptions

---

# Insights Delivered

**Ride Activity Trends**

* Daily, weekly, monthly ride counts
* Peak usage hours
* Seasonal trends

**User Behavior Analysis**

* Subscription-type patterns
* Gender distribution
* Age segmentation

**Station Utilization**

* Start/end station rank
* Geographic hotspots

**Ride Duration Analysis**

* Distribution & outliers
* By time of day
* By user type

**Bike Usage Insights**

* Most frequently used bikes
* Maintenance signals

These can be visualized in:

* Power BI
* Tableau
* Python notebooks
* DuckDB SQL editors




