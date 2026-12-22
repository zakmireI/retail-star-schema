// stg_sales_raw
let
    // Folder comes from the pFolderPath parameter (no hardcoded path)
    Source = Folder.Files(pFolderPath),
    #"Filtered Hidden Files1" = Table.SelectRows(Source, each [Attributes]?[Hidden]? <> true),
    // Keep only .csv files: ignores stray files (notes, Excel temp files...)
    #"Filtered CSV Files" = Table.SelectRows(#"Filtered Hidden Files1", each Text.Lower([Extension]) = ".csv"),
    #"Invoke Custom Function1" = Table.AddColumn(#"Filtered CSV Files", "Transform File", each #"Transform File"([Content])),
    #"Renamed Columns1" = Table.RenameColumns(#"Invoke Custom Function1", {"Name", "Source.Name"}),
    #"Removed Other Columns1" = Table.SelectColumns(#"Renamed Columns1", {"Source.Name", "Transform File"}),
    #"Expanded Transform File" = Table.ExpandTableColumn(#"Removed Other Columns1", "Transform File", {"Invoice", "StockCode", "Description", "Quantity", "InvoiceDate", "Price", "Customer ID", "Country"}, {"Invoice", "StockCode", "Description", "Quantity", "InvoiceDate", "Price", "Customer ID", "Country"})
in
    #"Expanded Transform File"
