-- 01_staging.sql: load the 25 monthly CSV files, then set the types.

-- Raw layer: every column stays text, exactly as it arrived
CREATE OR REPLACE TABLE stg_sales_raw AS
SELECT *
FROM read_csv(
    '../retail-ingestion-powerquery/data/monthly/*.csv',
    header = true, all_varchar = true,
    delim = ',', quote = '"', escape = '"'
);

-- Typed layer: CAST stops with an error if a value can't be converted
CREATE OR REPLACE TABLE stg_sales_typed AS
SELECT
    "Invoice"                        AS invoice,
    "StockCode"                      AS stock_code,
    "Description"                    AS description,
    CAST("Quantity" AS INTEGER)      AS quantity,
    CAST("InvoiceDate" AS TIMESTAMP) AS invoice_date,
    CAST("Price" AS DOUBLE)          AS price,
    "Customer ID"                    AS customer_id,
    "Country"                        AS country
FROM stg_sales_raw;

-- Check: must equal 1,067,371
SELECT count(*) AS total_rows, min(invoice_date) AS first_sale, max(invoice_date) AS last_sale
FROM stg_sales_typed;