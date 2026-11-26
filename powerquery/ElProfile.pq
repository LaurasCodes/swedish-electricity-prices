// Average price for each hour of the day, per zone and year.
let
    Source = Csv.Document(
        Web.Contents("https://raw.githubusercontent.com/LaurasCodes/swedish-electricity-prices/main/data/electricity_hourly_profile_SE1-SE4.csv"),
        [Delimiter = ",", Encoding = 65001, QuoteStyle = QuoteStyle.Csv]),
    Headers = Table.PromoteHeaders(Source, [PromoteAllScalars = true]),
    Typed = Table.TransformColumnTypes(Headers, {
        {"zone", type text}, {"year", Int64.Type}, {"hour", Int64.Type}, {"avg_ore_per_kwh", type number}}, "en-US"),
    Renamed = Table.RenameColumns(Typed, {
        {"zone", "Zone"}, {"year", "Year"}, {"hour", "Hour"}, {"avg_ore_per_kwh", "ProfilePrice"}})
in
    Renamed
