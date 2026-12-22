// dim_customer
// One row per customer. Rows without a Customer ID are left out.
let
    Source = int_sales_classified,
    #"Removed Other Columns" = Table.SelectColumns(Source,{"Customer ID"}),
    #"Removed Duplicates" = Table.Distinct(#"Removed Other Columns"),
    #"Filtered Rows" = Table.SelectRows(#"Removed Duplicates", each [Customer ID] <> null and [Customer ID] <> "")
in
    #"Filtered Rows"
