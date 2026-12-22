# Retail Star Schema and Sales Dashboard

A star-schema data model and one-page sales dashboard, built in Excel with Power Query, Power Pivot and DAX on 1,067,371 rows of real retail data.

![Sales dashboard, 2011](images/dashboard.png)

## Problem

A UK online gift shop has two years of transactions in one flat table that mixes sales, returns, fees and duplicates. In that form, simple questions are hard to answer reliably: is revenue growing, do customers come back, and how much is returned?

This project turns the cleaned data into a model where each of those questions is one measure.

It is the second of three connected projects:

1. Messy multi-file ingestion with Power Query
2. **Star schema and dashboard (this repo)**
3. Automated Python pipeline (planned)

## Architecture

```mermaid
flowchart LR
    A[Monthly CSV files] --> B[stg_sales_raw]
    B --> C[stg_sales_typed]
    C --> D[int_sales_classified]
    D --> E[fct_sales_clean]
    D --> F[fct_returns]
    D --> G[rej_sales]
    D --> H[dim_country, dim_customer, dim_product]
    I[Generated calendar] --> J[dim_date]
    E --> K[Data Model]
    F --> K
    H --> K
    J --> K
    K --> L[DAX measures]
    L --> M[Dashboard]
```

## Data model

![Star schema](images/star_schema.png)

| Table | Rows | One row is |
|---|---|---|
| `fct_sales_clean` | 1,003,214 | one product line on an invoice |
| `fct_returns` | 17,914 | one cancelled product line |
| `dim_product` | 4,721 | one product code |
| `dim_customer` | 5,942 | one customer |
| `dim_date` | 1,095 | one day |
| `dim_country` | 43 | one country |

Sales and returns share the same four dimensions, so one filter applies to both.

## Results

| Year | Revenue | YoY growth | Repeat customers | Return rate |
|---|---|---|---|---|
| 2009 (December only) | £797,738 | n/a | 29.5% | 2.5% |
| 2010 | £9,373,705 | not meaningful | 66.4% | 2.5% |
| 2011 (to 9 December) | £9,471,249 | 5.2% | 64.1% | 4.8% |
| **Total** | **£19,642,692** | | **72.4%** | **3.6%** |

- Sales climb from September and peak in November in both full years.
- The UK brings in about 85% of revenue. Ireland and the Netherlands lead the rest.
- The return rate almost doubled between 2010 and 2011.

## Key decisions

- **Growth compares the same days.** The 2011 data stops on 9 December. Comparing it with all of 2010 would show 1.0% growth; comparing the same days shows 5.2%.
- **Cancelled fees are not returns.** The first return rate was 7.4%. Checking the largest rows showed Amazon fees, bank charges and manual adjustments. Moving those 1,190 rows to the rejected table brought it down to 3.6%.
- **Nothing is deleted silently.** Rejected rows are kept in `rej_sales` with a reason, and all categories add up to the original 1,067,371 rows.
- **Sales without a customer ID stay in revenue**, but are left out of the repeat-customer rate.

The full log is in [docs/decisions.md](docs/decisions.md).

## Repository structure

```
powerquery/   Power Query (M) code, one file per query
dax/          DAX measures
docs/         Decisions log
images/       Screenshots
```

## How to run

The workbook is not in the repo because it embeds over a million rows. To rebuild it in Excel for Windows:

1. Download [Online Retail II](https://archive.ics.uci.edu/dataset/502/online+retail+ii) and split it into one CSV file per month.
2. In Power Query, create one blank query per file in `powerquery/`, named as in the first line of each file, and paste the code. Set `pFolderPath` to your CSV folder.
3. Load the two `fct_` and four `dim_` tables to the Data Model.
4. Link `Country`, `Customer ID`, `StockCode` and `Date` from both fact tables to the matching dimensions, and mark `dim_date` as the date table.
5. Add the measures from `dax/measures.dax`.

## Limitations

- Returns are counted on the date they were cancelled, not the date of the original sale.
- When a product code has several descriptions, only one is kept.

## Next steps

- Rebuild the same star schema in SQL with DuckDB and check that the totals match.

## Data source

Chen, D. *Online Retail II*. UCI Machine Learning Repository. Licensed under CC BY 4.0.
