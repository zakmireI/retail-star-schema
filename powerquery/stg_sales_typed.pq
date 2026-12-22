// stg_sales_typed
let
    Source = stg_sales_raw,
    // Explicit types. Culture "en-US" because the source uses a dot as the
    // decimal separator (6.95) and ISO dates (2009-12-01 07:45:00).
    // Without it, a French Windows locale could read "6.95" wrongly.
    #"Typed Columns" = Table.TransformColumnTypes(
        Source,
        {
            {"Source.Name", type text},
            {"Invoice",     type text},      // text: cancellations start with "C"
            {"StockCode",   type text},      // text: codes like "85123A"
            {"Description", type text},
            {"Quantity",    Int64.Type},     // whole number, can be negative
            {"InvoiceDate", type datetime},
            {"Price",       type number},    // decimal
            {"Customer ID", type text},      // an ID is a label, not a number to sum
            {"Country",     type text}
        },
        "en-US"
    )
in
    #"Typed Columns"
