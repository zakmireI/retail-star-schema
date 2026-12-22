-- 02_classify.sql: give every row a reason and a category (sale, return, rejected).
CREATE OR REPLACE TABLE int_sales_classified AS
WITH deduplicated AS (
    -- Remove exact duplicates first, on the untouched values
    SELECT DISTINCT * FROM stg_sales_typed
),
cleaned AS (
    -- Trim spaces; an empty customer ID becomes NULL
    SELECT
        invoice,
        trim(stock_code)               AS stock_code,
        trim(description)              AS description,
        quantity,
        invoice_date,
        price,
        nullif(trim(customer_id), '')  AS customer_id,
        trim(country)                  AS country,
        -- A real product code starts with a digit
        coalesce(regexp_matches(trim(stock_code), '^[0-9]'), false) AS is_product
    FROM deduplicated
),
with_reason AS (
    -- The first matching rule wins, so the order matters
    SELECT *,
        CASE
            WHEN quantity IS NULL OR price IS NULL        THEN 'missing quantity or price'
            WHEN invoice LIKE 'C%' AND NOT is_product     THEN 'non-product cancellation'
            WHEN invoice LIKE 'C%'                        THEN 'cancellation'
            WHEN quantity < 0                             THEN 'negative quantity (not a cancellation)'
            WHEN price < 0                                THEN 'negative price'
            WHEN price = 0                                THEN 'zero price'
            WHEN NOT is_product                           THEN 'non-product stock code'
            WHEN description IS NULL OR description = ''  THEN 'missing description'
        END AS reason
    FROM cleaned
)
SELECT *,
    CASE
        WHEN reason IS NULL           THEN 'sale'
        WHEN reason = 'cancellation'  THEN 'return'
        ELSE 'rejected'
    END AS category
FROM with_reason;

-- Check: compare with chk_classification in Excel
SELECT category, reason, count(*) AS row_count
FROM int_sales_classified
GROUP BY category, reason
UNION ALL
SELECT 'removed', 'exact duplicate',
    (SELECT count(*) FROM stg_sales_typed) - (SELECT count(*) FROM int_sales_classified)
ORDER BY category, row_count DESC;