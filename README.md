<div align="center">

# 🏬 SQL Data Warehouse Project

**A SQL Server-based data warehouse project that integrates CRM and ERP source data, processes it through Bronze, Silver, and Gold layers, and delivers business-focused analytics through Power BI dashboards.**

![SQL Server](https://img.shields.io/badge/SQL%20Server-T--SQL-CC2927)
![Power BI](https://img.shields.io/badge/Power%20BI-Dashboard-F2C811)
![License](https://img.shields.io/badge/License-MIT-green)

[Overview](#-project-overview) • [Architecture](#-architecture) • [Dashboards](#-power-bi-dashboards) • [Run](#-how-to-run-the-project) • [Documentation](#-documentation)

</div>

---

## 📌 Project Overview

This project demonstrates an end-to-end data warehousing workflow, from raw CSV ingestion and data cleansing to dimensional modelling, data quality validation, and dashboard reporting.

The warehouse is built in Microsoft SQL Server using T-SQL. Data is organized into a three-layer architecture:

- **Bronze:** Stores raw source data loaded from CRM and ERP CSV files.
- **Silver:** Cleans, standardizes, transforms, and prepares the data for analysis.
- **Gold:** Provides business-ready customer and product dimensions and a sales fact view for reporting.

## 🏗️ Architecture

![Data Architecture](Docs/data_architecture.png)

### Data Flow

![Data Flow](Docs/data_flow.png)

### ETL Process

![ETL Process](Docs/ETL.png)

### Data Integration

![Data Integration](Docs/data_integration.png)

### Data Model

![Data Model](Docs/data_model.png)

For additional layer details, see [Data Layers PDF](Docs/data_layers.pdf).

## 🛠️ Technology Stack

- **Database:** Microsoft SQL Server
- **Language:** T-SQL
- **Development Tool:** SQL Server Management Studio (SSMS)
- **Data Loading:** BULK INSERT and stored procedures
- **Data Transformation:** SQL queries, joins, window functions, CASE expressions
- **Visualization:** Microsoft Power BI
- **Version Control:** Git and GitHub

## 📁 Repository Structure

<details>
<summary><b>View folder tree</b></summary>

```text
SQL-Data-Warehouse-Project/
│
├── Datasets/
│   ├── Source_CRM/
│   │   ├── cust_info.csv
│   │   ├── prd_info.csv
│   │   └── sales_details.csv
│   │
│   └── Source_ERP/
│       ├── CUST_AZ12.csv
│       ├── LOC_A101.csv
│       └── PX_CAT_G1V2.csv
│
├── Docs/
│   ├── ETL.png
│   ├── data_architecture.png
│   ├── data_catalog.md
│   ├── data_flow.png
│   ├── data_integration.png
│   ├── data_layers.pdf
│   └── data_model.png
│
├── Dashboard/
│   ├── 2_Customer_Analysis_Dashboard.png
│   ├── 3_Product_Analysis_Dashboard.png
│   └── 4_Sales_Analysis_Dashboard.png
│
├── Scripts/
│   ├── Bronze Layer/
│   │   ├── ddl_Bronze.SQL
│   │   └── Proc_load_Bronze.SQL
│   │
│   ├── Silver Layer/
│   │   ├── ddl.Silver.SQL
│   │   └── proc_Load_Silver.SQL
│   │
│   ├── Gold layer/
│   │   └── Gold.ddl.SQL
│   │
│   └── init_database.sql
│
├── Tests/
│   ├── Silver.Quality_Check
│   └── Gold.Quality_Check
│
├── LICENSE
└── README.md
```

</details>

## 🗂️ Source Datasets

The project uses six CSV files from two source systems.

| Source | File | Description |
|---|---|---|
| CRM | `cust_info.csv` | Customer details |
| CRM | `prd_info.csv` | Product details |
| CRM | `sales_details.csv` | Sales transactions |
| ERP | `CUST_AZ12.csv` | Customer demographic information |
| ERP | `LOC_A101.csv` | Customer location and country |
| ERP | `PX_CAT_G1V2.csv` | Product category information |

### Source Data Volume

| Dataset | Records (excluding header) |
|---|---:|
| CRM Customer | 18,494 |
| CRM Product | 397 |
| CRM Sales | 60,398 |
| ERP Customer | 18,484 |
| ERP Location | 18,484 |
| ERP Product Category | 37 |

## 🧱 Data Warehouse Layers

### 1. Bronze Layer — Raw Data

The Bronze layer contains the six source tables loaded from the CRM and ERP CSV files.

**CRM tables**
- `Bronze.crm_cust_info`
- `Bronze.crm_prd_info`
- `Bronze.crm_sales_details`

**ERP tables**
- `Bronze.erp_cust_az12`
- `Bronze.erp_loc_a101`
- `Bronze.erp_px_cat_g1v2`

The `Bronze.load_bronze` stored procedure uses `BULK INSERT` to load the source CSV data into the Bronze tables.

### 2. Silver Layer — Cleaned and Transformed Data

The Silver layer prepares the raw data for analytical use.

Key transformations implemented in the SQL scripts include:

- Removing duplicate customer records by retaining the latest customer record.
- Trimming customer text fields.
- Standardizing gender and marital-status values.
- Splitting product category identifiers and product keys.
- Standardizing product line values.
- Deriving product end dates using `LEAD()`.
- Converting integer date values into SQL `DATE` values and handling invalid date values.
- Correcting sales and price values using the available quantity and price data.
- Standardizing ERP customer identifiers, gender, country, and category data.

The `Silver.load_silver` stored procedure loads the transformed data from Bronze into Silver.

### 3. Gold Layer — Business-Ready Data

The Gold layer exposes three analytical views:

| Gold View | Type | Purpose |
|---|---|---|
| `Gold.dim_Customers` | Dimension | Customer details enriched with demographic and country information |
| `Gold.dim_Product` | Dimension | Active product details with category, sub-category, cost, and product-line attributes |
| `Gold.Fact_sales` | Fact | Sales transactions linked to customer and product dimension keys |

The product dimension view filters to current products using `WHERE pn.prd_end_dt IS NULL`.

## ✅ Data Quality Testing

Dedicated SQL scripts are included for validating the Silver and Gold layers.

### Silver Quality Checks

The Silver test script covers:

- Duplicate customer and product IDs.
- NULL customer and product IDs.
- NULL sales identifiers and keys.
- Unmatched customer and product references.
- Missing and invalid sales dates.
- Verification of missing order dates in the original Bronze source.

**Documented source-data issue:** 19 sales records have NULL order dates in the original source data. These missing source values are retained as NULL during transformation rather than being fabricated.

### Gold Quality Checks

The Gold test script validates:

- Row counts for all three Gold views.
- NULL values in important dimension and fact columns.
- Duplicate surrogate keys and business identifiers.
- Product category mapping and negative product costs.
- Customer and product key referential integrity in the fact view.
- Sales date sequence.
- Sales, quantity, and price values.
- Sales calculation mismatches and potential duplicate fact rows.

Run the scripts in the `Tests/` folder after loading the relevant layer.

## 📊 Power BI Dashboards

The Gold views are used to build three comprehensive Power BI dashboard pages.

### Customer Analysis Dashboard

![Customer Analysis Dashboard](Dashboard/2_Customer_Analysis_Dashboard.png)

Highlights:
- Total customers: 18K across 7 countries
- Gender distribution: 9K male, 9K female customers
- Customer distribution by country (United States, Australia, United Kingdom, France, Germany, Canada)
- Customer distribution by age groups (36-45, 46-55, Above 55, Unknown)
- Marital status distribution (46% married, 54% single)

### Product Analysis Dashboard

![Product Analysis Dashboard](Dashboard/3_Product_Analysis_Dashboard.png)

Highlights:
- 295 total products across 37 categories and 37 sub-categories
- Average product cost by category (Bikes: $949.44, Components: $431.07, Clothing: $264.72, Accessories: $23.85)
- Product count by category (Components: 127, Bikes: 97, Clothing: 35, Accessories: 29)
- Product distribution by product line (Road: 30.85%, Mountain: 33.90%, Touring: 17.63%, Other Sales: 11.86%, N/A: 2.37%)

### Sales Analysis Dashboard

![Sales Analysis Dashboard](Dashboard/4_Sales_Analysis_Dashboard.png)

Highlights:
- 27.7K total orders with 60K total quantity
- $60.4K total sales with $27.8K average order value
- Yearly sales trend (2010-2014) showing growth from $0M to $163M
- Sales by category: Bikes ($29M), Accessories ($2M), Clothing ($1M)
- Top 10 products by sales featuring Mountain-200 and Road-150 series

## 🚀 How to Run the Project

### Prerequisites

- Microsoft SQL Server
- SQL Server Management Studio (SSMS)
- Access to the project CSV datasets
- Microsoft Power BI Desktop (for opening or recreating the report)

### Execution Order

1. Clone or download this repository.
2. Open `Scripts/init_database.sql` in SSMS and review it before execution.
3. Execute the Bronze table creation script:
   - `Scripts/Bronze Layer/ddl_Bronze.SQL`
4. Open `Scripts/Bronze Layer/Proc_load_Bronze.SQL`.
5. Update the CSV file paths in the `BULK INSERT` statements to match the location of the downloaded `Datasets` folder and ensure SQL Server can access those files.
6. Execute the Bronze loading procedure.
7. Execute `Scripts/Silver Layer/ddl.Silver.SQL`.
8. Execute `Scripts/Silver Layer/proc_Load_Silver.SQL` to load and transform the Silver data.
9. Execute `Scripts/Gold layer/Gold.ddl.SQL` to create the Gold views.
10. Run `Tests/Silver.Quality_Check` and `Tests/Gold.Quality_Check` to review data quality.
11. Connect the three Gold views to Power BI and build or open the report.

> [!IMPORTANT]
> `Scripts/init_database.sql` drops and recreates the `Datawarehouse` database. The Bronze and Silver DDL scripts also drop and recreate their respective tables. Review these scripts and back up any required data before running them. Do not run them against a database containing data you need to preserve.

## 📑 Documentation

- [Data Catalog](Docs/data_catalog.md)
- [Data Architecture](Docs/data_architecture.png)
- [Data Flow](Docs/data_flow.png)
- [ETL Process](Docs/ETL.png)
- [Data Integration](Docs/data_integration.png)
- [Data Model](Docs/data_model.png)
- [Data Layers](Docs/data_layers.pdf)

## 🔭 Future Improvements

- Add automated ETL execution and logging.
- Add incremental loading instead of full table reloads.
- Add a date dimension and more advanced time-intelligence measures.
- Expand data quality checks and document test outcomes.
- Improve deployment configuration by separating environment-specific file paths from SQL scripts.

## 👨‍💻 Author

**Sujal Kesharwani**

GitHub: [@sujalkesharwani429](https://github.com/sujalkesharwani429)

---

If you find this project useful, feel free to explore the SQL scripts, documentation, and Power BI dashboard screenshots.
