# Swedish Electricity Prices SE1–SE4 (2022–2026)

A Power BI dashboard that compares day-ahead spot electricity prices across Sweden's four bidding zones, from the 2022 energy crisis to November 2026.

![Dashboard](images/dashboard.jpg)

## Questions it answers

- How much more do households and businesses in southern Sweden (SE3, SE4) pay than those in the north (SE1, SE2)?
- How did prices move from the 2022 crisis to today?
- How wide is the north–south gap, and when does it open up?
- At what time of day is electricity most expensive in each zone?
- How often do prices go below zero?

## Key findings

| Zone | 2022 | 2023 | 2024 | 2025 | 2026* | All years |
|---|---|---|---|---|---|---|
| SE1 (Luleå) | 63.4 | 45.6 | 28.6 | 18.5 | 45.8 | 40.3 |
| SE2 (Sundsvall) | 66.4 | 45.6 | 28.1 | 18.3 | 47.6 | 41.1 |
| SE3 (Stockholm) | 137.9 | 59.0 | 40.9 | 51.2 | 85.1 | 74.6 |
| SE4 (Malmö) | 162.1 | 74.2 | 56.9 | 67.0 | 114.3 | 94.5 |

Average spot price, öre/kWh excl. VAT. *2026 = 1 January to 25 November.

- **The south pays more than twice as much.** Over the whole period SE4 averaged 94.5 öre/kWh against 40.3 in SE1, a gap of 54 öre/kWh.
- **2022 was the outlier.** SE4 hit its highest daily average, 577 öre/kWh, on 22 August 2022. Prices fell every year to 2024.
- **The gap is widening again in 2026.** The north stayed cheap in 2025 (about 18 öre/kWh), while SE3 and SE4 rose. In November 2026 the monthly SE4–SE1 gap reached 226 öre/kWh, the widest since August 2022 (287).
- **Two daily peaks in the south.** SE3 and SE4 are most expensive around 08:00 and 18:00–19:00, and cheapest around 03:00. The northern zones have a much flatter curve.
- **Negative prices peaked in 2024.** About 7.5% of all price intervals in 2024 were below zero, up from 0.3% in 2022, as wind and solar output grew.

## Data source

| Data | Source | Notes |
|---|---|---|
| Day-ahead spot prices, SE1–SE4 | [elprisetjustnu.se](https://www.elprisetjustnu.se/elpris-api) open API, which republishes Nord Pool day-ahead prices | One JSON file per zone per day, `https://www.elprisetjustnu.se/api/v1/prices/YYYY/MM-DD_SEx.json`. Prices in SEK/kWh, excl. VAT, grid fees and taxes. |

Period: 1 January 2022 to 25 November 2026 (1,790 days × 4 zones = 7,160 rows).

## Data collection and cleaning

1. **Collection.** Fetched every daily file for all four zones from the API (about 7,200 requests), with retries for failed calls.
2. **Units.** Converted `SEK_per_kWh` to öre/kWh (× 100), which is the unit Swedish consumers see on their bills.
3. **Mixed resolution.** The market moved from hourly prices to 15-minute prices in autumn 2025, so a day has either 24 or 96 intervals. Each day was summarised to one row per zone with:
   - `avg_ore_per_kwh`: simple average of all the day's intervals
   - `min_ore_per_kwh` and `max_ore_per_kwh`: lowest and highest interval price
   - `negative_price_share`: share of the day's intervals below zero
   - `intervals`: number of intervals (24 or 96), kept so shares can be weighted correctly
4. **Hourly profile.** 15-minute prices were grouped to their clock hour, then averaged by zone, year and hour (0–23) → `electricity_hourly_profile_SE1-SE4.csv` (480 rows).
5. **Checks.** 1,790 days for every zone (no gaps) and no duplicate date/zone pairs.

## Data model

```
DimYear (Year) ──┬──< ElDaily   (Date, Zone, Year, Month, AvgPrice, MinPrice, MaxPrice, NegativeShare, Intervals)
                 └──< ElProfile (Zone, Year, Hour, ProfilePrice)
DimZone (Zone) ──┬──< ElDaily
                 └──< ElProfile
```

`DimYear` and `DimZone` are built in Power Query from `ElDaily`, so the Year and Zone slicers filter both fact tables.

## Measures

See [`dax/measures.dax`](dax/measures.dax). The main ones:

- **Avg Price**: average daily price in the current filter context
- **North-South Gap**: `[Avg Price SE4] - [Avg Price SE1]`
- **Peak Daily Price**: highest daily average
- **Negative Price Share**: weighted by the number of intervals per day, so 15-minute days are not over- or under-counted
- **Avg Daily Swing**: average of (daily max − daily min), a simple volatility measure

## Dashboard design

- **Header:** title, LinkedIn link, Year slicer (tiles) and Price zone slicer (dropdown)
- **KPI cards:** average price, north–south gap, highest daily average, share of negative-price intervals, average daily swing
- **Left column:** average price by zone (bar), and a zone × year matrix with a heat-map background
- **Right column:** three single-colour line charts: monthly spot price, monthly SE4–SE1 gap, and the typical 24-hour price curve. Pick a zone in the Price zone slicer to see one zone's line; with all zones selected the line shows the average across zones
- Year slicer filters the cards, bar and matrix; the trend lines always show the full 2022–2026 period so the context stays visible. The zone slicer filters everything.

## Repository contents

```
├── Swedish_Electricity_Prices_SE1-SE4.pbix   Power BI report
├── data/
│   ├── electricity_daily_prices_SE1-SE4_2022-2026.csv
│   └── electricity_hourly_profile_SE1-SE4.csv
├── powerquery/   M code for each query (reads the CSVs from this repo)
├── dax/          All DAX measures
└── images/       Dashboard screenshot
```

## Limitations

- Spot prices only. Consumer bills also include grid fees, energy tax, VAT and supplier margins.
- Daily averages are simple averages of the intervals, not weighted by consumption.
- 2026 is a partial year (to 25 November), so it includes no full winter.

## Tools

Power BI Desktop · Power Query (M) · DAX · Python (data collection)

---

**Laura Ikwechegh** · BI & Data Analyst · [LinkedIn](https://www.linkedin.com/in/chidinma-laura-ikwechegh-4619a311b/) · [Portfolio](https://laurascodes.github.io/Portfolio)
