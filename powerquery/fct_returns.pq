// fct_returns
// Final output: cancellations (Invoice starting with "C"), kept separately from sales.
// Needed for the return-rate measure in Project 2.
let
    Source = int_sales_classified,
    #"Returns Only" = Table.SelectRows(Source, each [Category] = "return"),
    #"Removed Helper Columns" = Table.RemoveColumns(#"Returns Only", {"Reason", "Category"}),
    #"Inserted Date" = Table.AddColumn(#"Removed Helper Columns", "Date", each DateTime.Date([InvoiceDate]), type date)
in
    #"Inserted Date"
