// dim_country
// One row per country. Built from sales and returns.
let
    Source = int_sales_classified,
    #"Removed Other Columns" = Table.SelectColumns(Source,{"Country"}),
    #"Removed Duplicates" = Table.Distinct(#"Removed Other Columns")
in
    #"Removed Duplicates"
