// Daily prices per bidding zone. Reads the CSV from this repo so the model refreshes anywhere.
let
    Source = Csv.Document(
        Web.Contents("https://raw.githubusercontent.com/LaurasCodes/swedish-electricity-prices/main/data/electricity_daily_prices_SE1-SE4_2022-2026.csv"),
        [Delimiter = ",", Encoding = 65001, QuoteStyle = QuoteStyle.Csv]),
    Headers = Table.PromoteHeaders(Source, [PromoteAllScalars = true]),
    Typed = Table.TransformColumnTypes(Headers, {
        {"date", type date}, {"zone", type text}, {"avg_ore_per_kwh", type number},
        {"min_ore_per_kwh", type number}, {"max_ore_per_kwh", type number},
        {"negative_price_share", type number}, {"intervals", Int64.Type}}, "en-US"),
    Renamed = Table.RenameColumns(Typed, {
        {"date", "Date"}, {"zone", "Zone"}, {"avg_ore_per_kwh", "AvgPrice"},
        {"min_ore_per_kwh", "MinPrice"}, {"max_ore_per_kwh", "MaxPrice"},
        {"negative_price_share", "NegativeShare"}, {"intervals", "Intervals"}}),
    AddYear = Table.AddColumn(Renamed, "Year", each Date.Year([Date]), Int64.Type),
    AddMonth = Table.AddColumn(AddYear, "Month", each Date.StartOfMonth([Date]), type date)
in
    AddMonth
