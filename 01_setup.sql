/* ============================================================================
   Supply Chain BI — SSMS setup
   File: 01_setup.sql
   Purpose: create the SupplyChainBI database and load orders.csv

   Before running:
   1. Save orders.csv on this PC, for example:
      C:\BI\SupplyChain\orders.csv
   2. Change the file path in the BULK INSERT statement below if needed.
      BULK INSERT reads the path on the SQL Server machine. When SSMS and
      SQL Server are on the same PC, your local C:\ path is the right path.
   3. Press F5 to run the whole script, or highlight one section at a time.

   Data grain: one row per order (65,752 orders), built from the public
   DataCo Smart Supply Chain dataset (180,519 order-line rows).
   ============================================================================ */

IF DB_ID(N'SupplyChainBI') IS NULL
BEGIN
    CREATE DATABASE SupplyChainBI;
END;
GO

USE SupplyChainBI;
GO

/* Start clean each time this setup script is run. */
DROP TABLE IF EXISTS dbo.orders;
GO

CREATE TABLE dbo.orders
(
    order_id                INT            NOT NULL,
    order_date              DATE           NOT NULL,
    shipping_date           DATE           NULL,
    shipping_mode           NVARCHAR(30)   NOT NULL,
    delivery_status         NVARCHAR(30)   NOT NULL,
    late_delivery           BIT            NOT NULL,
    market                  NVARCHAR(30)   NOT NULL,
    region                  NVARCHAR(50)   NOT NULL,
    order_country           NVARCHAR(80)   NOT NULL,
    order_city              NVARCHAR(80)   NOT NULL,
    customer_id             INT            NOT NULL,
    customer_segment        NVARCHAR(30)   NOT NULL,
    category                NVARCHAR(80)   NOT NULL,
    department              NVARCHAR(50)   NOT NULL,
    product_name            NVARCHAR(200)  NOT NULL,
    item_count              INT            NOT NULL,
    quantity                INT            NOT NULL,
    category_count          INT            NOT NULL,
    product_count           INT            NOT NULL,
    sales                   DECIMAL(12,2)  NOT NULL,
    net_sales               DECIMAL(12,2)  NOT NULL,
    profit                  DECIMAL(12,2)  NOT NULL,
    days_shipping_real      INT            NOT NULL,
    days_shipping_scheduled INT            NOT NULL,
    order_status            NVARCHAR(30)   NOT NULL,
    payment_type            NVARCHAR(20)   NOT NULL,
    CONSTRAINT PK_orders PRIMARY KEY (order_id)
);
GO

/* Load the CSV.
   FORMAT = 'CSV' needs SQL Server 2017 or later and handles quoted text.
   CODEPAGE 65001 means UTF-8. FIRSTROW = 2 skips the header row. */
BULK INSERT dbo.orders
FROM N'C:\BI\SupplyChain\orders.csv'
WITH
(
    FIRSTROW = 2,
    FORMAT = 'CSV',
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '0x0d0a',
    CODEPAGE = '65001',
    TABLOCK
);
GO

/* Helpful indexes for the filters and groupings used in this analysis. */
CREATE INDEX IX_orders_shipping_mode ON dbo.orders (shipping_mode);
CREATE INDEX IX_orders_delivery_status ON dbo.orders (delivery_status);
CREATE INDEX IX_orders_order_date ON dbo.orders (order_date);
CREATE INDEX IX_orders_market ON dbo.orders (market);
GO

/* ============================================================================
   VERIFICATION — run these after the load.
   Expected results (money totals may differ by a few pence because each
   order is rounded to 2 decimal places in the CSV):
   - Orders: 65,752
   - Late deliveries: 36,048  (54.82%)
   - First Class: 10,079 orders, 9,602 late  (95.27%)
   - Total sales: about $36,784,735
   - Date range: 2015-01-01 to 2018-01-31
   ============================================================================ */

SELECT
    COUNT(*) AS orders_loaded,
    MIN(order_date) AS first_order_date,
    MAX(order_date) AS last_order_date,
    SUM(sales) AS total_sales,
    SUM(net_sales) AS total_net_sales,
    SUM(profit) AS total_profit
FROM dbo.orders;

SELECT
    SUM(CAST(late_delivery AS INT)) AS late_orders,
    COUNT(*) AS total_orders,
    100.0 * SUM(CAST(late_delivery AS INT)) / COUNT(*) AS late_rate_pct
FROM dbo.orders;

SELECT
    shipping_mode,
    COUNT(*) AS orders,
    SUM(CAST(late_delivery AS INT)) AS late_orders,
    100.0 * SUM(CAST(late_delivery AS INT)) / COUNT(*) AS late_rate_pct
FROM dbo.orders
GROUP BY shipping_mode
ORDER BY late_rate_pct DESC;

SELECT
    delivery_status,
    COUNT(*) AS orders
FROM dbo.orders
GROUP BY delivery_status
ORDER BY orders DESC;

/* Duplicate check: this should return no rows. */
SELECT order_id, COUNT(*) AS rows_per_order
FROM dbo.orders
GROUP BY order_id
HAVING COUNT(*) > 1;
GO
