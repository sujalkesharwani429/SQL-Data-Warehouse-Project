
/*
===============================================================================
  Project      : SQL Data Warehouse Project
  Script Name  : gold_views.sql
  Layer        : Gold (Business-Ready Data Layer)
  Description  : Creates Gold Layer views for analytical reporting.
  Author       : Sujal Kesharwani
  Created Date : 2026-11-30

  Views Created:
      1. Gold.dim_Customers
      2. Gold.dim_Product
      3. Gold.Fact_sales

  Notes:
      - Combines data from Silver Layer tables.
      - Creates business-friendly analytical views.
      - Supports reporting and Power BI dashboard development.

  WARNING:
      Existing views with the same names may need to be dropped
      before recreating them.
===============================================================================
*/

USE Datawarehouse;
GO

-- ============================================================
-- 1. CUSTOMER DIMENSION VIEW
-- ============================================================

CREATE VIEW Gold.dim_Customers AS
SELECT
    ROW_NUMBER() OVER (ORDER BY cst_id) AS Customer_key,
    ci.cst_id AS Customer_Id,
    ci.cst_key AS Customer_No,
    ci.cst_firstname AS Firstname,
    ci.cst_lastname AS Lastname,
    la.cntry AS Country,
    CASE
        WHEN ci.cst_gender != 'n\a' THEN ci.cst_gender
        ELSE COALESCE(ca.gen, 'n/a')
    END AS Gender,
    ci.cst_marital_status,
    ca.bdate AS Birthdate,
    ci.cst_Create_date

FROM Silver.crm_cust_info AS ci
LEFT JOIN Silver.erp_cust_az12 AS ca
    ON ci.cst_key = ca.cid
LEFT JOIN Silver.erp_loc_a101 AS la
    ON ci.cst_key = la.cid;
GO


-- ============================================================
-- 2. PRODUCT DIMENSION VIEW
-- ============================================================

CREATE VIEW Gold.dim_Product AS
SELECT
    ROW_NUMBER() OVER (
        ORDER BY pn.prd_start_dt, pn.prd_end_dt
    ) AS product_key,
    pn.prd_id AS Product_Id,
    pn.prd_key AS Product_No,
    pn.prd_nm AS Product_Name,
    pn.cat_id AS Category_Id,
    pc.cat AS Category,
    pc.subcat AS Sub_Category,
    pc.maintanance,
    pn.prd_cost AS Product_Cost,
    pn.prd_line AS Product_Line,
    pn.prd_start_dt

FROM Silver.crm_prd_info AS pn
LEFT JOIN Silver.erp_px_cat_g1v2 AS pc
    ON pn.cat_id = pc.id
WHERE pn.prd_end_dt IS NULL;
GO


-- ============================================================
-- 3. SALES FACT VIEW
-- ============================================================

CREATE VIEW Gold.Fact_sales AS
SELECT
    sd.sls_ord_num AS Order_No,
    pd.Product_Key,
    c.Customer_Key,
    sd.sls_order_dt AS Order_Id,
    sd.sls_ship_dt AS Ship_Date,
    sd.sls_due_dt AS Due_Dt,
    sd.sls_sales AS Sales,
    sd.sls_quantity AS Quantity,
    sd.sls_price AS Price,
    sd.dwh_create_date

FROM Silver.crm_sales_details AS sd
LEFT JOIN Gold.dim_Customers AS c
    ON sd.sls_cust_id = c.Customer_Id
LEFT JOIN Gold.dim_Product AS pd
    ON sd.sls_prd_key = pd.Product_No;
GO


-- ============================================================
-- GOLD LAYER VIEW CREATION COMPLETED
-- ============================================================

PRINT 'Gold Layer Views Created Successfully!';
GO
