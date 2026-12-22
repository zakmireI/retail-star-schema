// Transform File
let
    Source = (Parameter1 as binary) => let
        // Read one CSV: UTF-8, comma-delimited.
        // QuoteStyle.Csv = commas AND line breaks inside quotes are kept inside the field.
        // No "Columns=8": the column count is read from the file instead of hardcoded.
        Source = Csv.Document(Parameter1, [Delimiter=",", Encoding=65001, QuoteStyle=QuoteStyle.Csv]),
        // Promote the header row of THIS file (runs once per file, before combining)
        #"Promoted Headers" = Table.PromoteHeaders(Source, [PromoteAllScalars=true])
    in
        #"Promoted Headers"
in
    Source
