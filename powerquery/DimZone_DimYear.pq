// DimZone
let Source = Table.Sort(Table.Distinct(Table.SelectColumns(ElDaily, {"Zone"})), {{"Zone", Order.Ascending}}) in Source

// DimYear
let Source = Table.Sort(Table.Distinct(Table.SelectColumns(ElDaily, {"Year"})), {{"Year", Order.Ascending}}) in Source
