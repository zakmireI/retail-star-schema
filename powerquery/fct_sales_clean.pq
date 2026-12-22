// fct_sales_clean
// Final output: valid sales only (Category = "sale"), ready for modelling (Project 2).
let
    Source = int_sales_classified,
    #"Sales Only" = Table.SelectRows(Source, each [Category] = "sale"),
    #"Removed Helper Columns" = Table.RemoveColumns(#"Sales Only", {"Reason", "Category"}),
    #"Inserted Date" = Table.AddColumn(#"Removed Helper Columns", "Date", each DateTime.Date([InvoiceDate]), type date)
in
    #"Inserted Date"
