# Decisions log

## 1. Grain of fact_sales
One row = one product line on an invoice.
Why: it is the most detailed level in the data, so we can
total it by customer, product, date or country.

## 2. Growth compares the same days
2011 data stops on 9 December, so it is compared with the same
days in 2010. Result: 5.2% growth instead of a misleading 1.0%.

## 3. Cancelled fees are not returns
Problem: the return rate was 7.4%, but the largest "returns" were
Amazon fees, bank charges and manual adjustments.
Fix: cancelled non-product rows (1,190) are now rejected with the
reason "non-product cancellation".
Result: the return rate is 3.6%. Sales are unchanged.

## 4. Rebuild the model in SQL
Why: to check the Excel numbers with a second tool.
How: 4 SQL files in DuckDB, starting from the raw CSV files.
Trap: SQL joins are case-sensitive, Power Pivot links are not, so
product codes are uppercased in both the dimension and the facts.
Result: all row counts, revenue and rates match Excel.