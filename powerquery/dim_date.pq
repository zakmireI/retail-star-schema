// dim_date
// Full calendar, one row per day. Generated, not read from the data.
let
    // Full years, so year-over-year comparisons work
    StartDate = #date(2009, 1, 1),
    EndDate = #date(2011, 12, 31),
    DayCount = Duration.Days(EndDate - StartDate) + 1,

    // One row per day
    Days = List.Dates(StartDate, DayCount, #duration(1, 0, 0, 0)),
    Calendar = Table.FromColumns({Days}, type table [Date = date]),

    // Columns to filter and group by
    AddYear = Table.AddColumn(Calendar, "Year", each Date.Year([Date]), Int64.Type),
    AddMonthNo = Table.AddColumn(AddYear, "MonthNo", each Date.Month([Date]), Int64.Type),
    AddMonth = Table.AddColumn(AddMonthNo, "Month", each Date.ToText([Date], "MMM", "en-US"), type text),
    AddQuarter = Table.AddColumn(AddMonth, "Quarter", each "Q" & Text.From(Date.QuarterOfYear([Date])), type text)
in
    AddQuarter
