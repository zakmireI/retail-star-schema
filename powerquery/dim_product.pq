// dim_product
// One row per product code. Codes are uppercased and one description is kept per code.
let
    Source = int_sales_classified,
    #"Filtered Rows" = Table.SelectRows(Source, each ([Category] <> "rejected")),
    #"Uppercased Text" = Table.TransformColumns(#"Filtered Rows",{{"StockCode", Text.Upper, type text}}),
    #"Grouped Rows" = Table.Group(#"Uppercased Text", {"StockCode"}, {{"Description", each List.Max([Description]), type text}})
in
    #"Grouped Rows"
