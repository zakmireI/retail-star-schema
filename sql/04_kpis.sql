-- 04_kpis.sql: the four dashboard numbers, by year and in total.
WITH sales AS (
    -- ROLLUP adds a total line below the years
    SELECT coalesce(CAST(d.year AS VARCHAR), 'Total') AS period,
           sum(s.quantity * s.price) AS revenue
    FROM fct_sales AS s
    JOIN dim_date AS d USING (date_key)
    GROUP BY ROLLUP (d.year)
),
returned AS (
    -- Returned quantities are negative, so the minus sign makes this positive
    SELECT coalesce(CAST(d.year AS VARCHAR), 'Total') AS period,
           -sum(r.quantity * r.price) AS returned_value
    FROM fct_returns AS r
    JOIN dim_date AS d USING (date_key)
    GROUP BY ROLLUP (d.year)
),
same_days_last_year AS (
    -- Keep only the days that also exist one year later (data stops on 9 Dec 2011)
    SELECT CAST(d.year + 1 AS VARCHAR) AS period,
           sum(s.quantity * s.price) AS revenue_ly
    FROM fct_sales AS s
    JOIN dim_date AS d USING (date_key)
    WHERE s.date_key + INTERVAL 1 YEAR <= (SELECT max(date_key) FROM fct_sales)
    GROUP BY d.year
),
customer_orders AS (
    -- Orders per customer: for each year, then over the whole period
    SELECT coalesce(CAST(d.year AS VARCHAR), 'Total') AS period,
           s.customer_id,
           count(DISTINCT s.invoice) AS orders
    FROM fct_sales AS s
    JOIN dim_date AS d USING (date_key)
    WHERE s.customer_id IS NOT NULL
    GROUP BY GROUPING SETS ((d.year, s.customer_id), (s.customer_id))
),
loyalty AS (
    SELECT period, avg(CASE WHEN orders >= 2 THEN 1 ELSE 0 END) AS repeat_rate
    FROM customer_orders
    GROUP BY period
)
SELECT
    period,
    round(revenue, 2)                              AS revenue,
    round(100 * (revenue / revenue_ly - 1), 1)     AS yoy_growth_pct,
    round(100 * repeat_rate, 1)                    AS repeat_customer_pct,
    round(100 * returned_value / revenue, 1)       AS return_rate_pct
FROM sales
LEFT JOIN same_days_last_year USING (period)
LEFT JOIN loyalty USING (period)
LEFT JOIN returned USING (period)
ORDER BY period;
