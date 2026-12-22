-- 03_star.sql: build the star, 4 dimensions around 2 fact tables.

-- Dimensions: each key appears exactly once
CREATE OR REPLACE TABLE dim_country AS
SELECT DISTINCT country FROM int_sales_classified;

CREATE OR REPLACE TABLE dim_customer AS
SELECT DISTINCT customer_id FROM int_sales_classified
WHERE customer_id IS NOT NULL;

CREATE OR REPLACE TABLE dim_product AS
SELECT upper(stock_code) AS stock_code, max(description) AS description
FROM int_sales_classified
WHERE category <> 'rejected'
GROUP BY upper(stock_code);

CREATE OR REPLACE TABLE dim_date AS
SELECT
    CAST(d AS DATE)        AS date_key,
    year(d)                AS year,
    month(d)               AS month_no,
    strftime(d, '%b')      AS month,
    'Q' || quarter(d)      AS quarter
FROM generate_series(DATE '2009-01-01', DATE '2011-12-31', INTERVAL 1 DAY) AS t(d);

-- Facts: one row = one product line on an invoice
CREATE OR REPLACE TABLE fct_sales AS
SELECT invoice, upper(stock_code) AS stock_code, customer_id, country,
       CAST(invoice_date AS DATE) AS date_key, quantity, price
FROM int_sales_classified
WHERE category = 'sale';

CREATE OR REPLACE TABLE fct_returns AS
SELECT invoice, upper(stock_code) AS stock_code, customer_id, country,
       CAST(invoice_date AS DATE) AS date_key, quantity, price
FROM int_sales_classified
WHERE category = 'return';

-- Check: row counts, then rows that match no product or date (must be 0)
SELECT 'dim_country' AS check_name, count(*) AS row_count FROM dim_country
UNION ALL SELECT 'dim_customer', count(*) FROM dim_customer
UNION ALL SELECT 'dim_product',  count(*) FROM dim_product
UNION ALL SELECT 'dim_date',     count(*) FROM dim_date
UNION ALL SELECT 'fct_sales',    count(*) FROM fct_sales
UNION ALL SELECT 'fct_returns',  count(*) FROM fct_returns
UNION ALL SELECT 'sales without a product', count(*) FROM fct_sales ANTI JOIN dim_product USING (stock_code)
UNION ALL SELECT 'sales without a date',    count(*) FROM fct_sales ANTI JOIN dim_date USING (date_key);