# Valuing renewable naphtha from wholesale gasoline prices

## Why use gasoline as a benchmark?

When a refinery converts oils and fats into renewable diesel and jet fuel using the hydroprocessed esters and fatty acids (HEFA) process, it also produces a lighter liquid called renewable naphtha. How much could the refinery earn from selling it?

Like [conventional heavy naphtha](https://www.eia.gov/analysis/octanestudy/pdf/octane_study.pdf), renewable naphtha can be used to make gasoline. How much can go directly into the blend depends in part on the minimum octane rating the finished fuel must meet. HEFA naphtha consists mostly of paraffins and has [low octane](https://www.nrel.gov/docs/fy23osti/83755.pdf#page=5). Using more of it may require adding higher-octane ingredients or processing it further. That gives buyers a reason to pay less for it than for finished gasoline.

We use **75% of the wholesale gasoline price** to value renewable naphtha in each simulated month. This lets us use the same three oil and gas supply cases from the U.S. Energy Information Administration’s (EIA) *Annual Energy Outlook 2026* (AEO) for gasoline, diesel and jet fuel. We use the long public price history of conventional heavy naphtha to examine how closely a refinery intermediate tracks gasoline. We draw on the U.S. Environmental Protection Agency’s (EPA) analysis of renewable naphtha to choose the discount.

## How did naphtha prices move relative to gasoline?

The [2016](https://static.conocophillips.com/files/resources/cptai-qb-21-11-0.pdf#page=4) and [2026](https://static.conocophillips.com/files/resources/cptai-ferc-qb-tar-21270.pdf#page=30) Trans Alaska Pipeline System Quality Bank filings provide **232 matched monthly prices** for U.S. Gulf Coast heavy naphtha and regular gasoline from June 2006 through September 2025. Platts, the price reporting agency at S&P Global Commodity Insights, assesses both prices using trades, bids and offers for a specified product, location and delivery method. We found no equally long public series for light or renewable naphtha on the same basis.

![Heavy naphtha as a percentage of gasoline, monthly observations and connected annual averages](../output/figure/heavy_naphtha_share.svg)

![Gasoline minus heavy naphtha in 2025 dollars per gallon, monthly observations and connected annual averages](../output/figure/heavy_naphtha_gap.svg)

*The thin lines show monthly observations. The dark lines connect annual averages. We calculate the price ratio and dollar gap each month, then average those monthly values with equal weights. We use the monthly Consumer Price Index for All Urban Consumers (CPI-U) to express gaps in 2025 dollars per U.S. gallon. The averages for 2006 and 2025 include only the months available.*

| Period | Heavy naphtha as a share of gasoline | Gasoline minus heavy naphtha |
|:---|---:|---:|
| Jun 2006–2015 | 94.9% | $0.17 |
| 2016–2021 | 86.8% | $0.27 |
| 2022–2023 | 74.8% | $0.76 |
| 2024–Sep 2025 | 82.6% | $0.39 |

**2006–2015. The two prices were close.** Heavy naphtha sold for about 95% of the gasoline price and sometimes cost more. The two markets are linked through refining. Refineries use a process called catalytic reforming to turn heavy naphtha into a high-octane ingredient for gasoline. As U.S. shale oil production grew, refiners processed more light crude, which tends to yield more naphtha. [EIA found](https://www.eia.gov/analysis/octanestudy/pdf/octane_study.pdf) that the extra supply made naphtha cheaper for refiners, who in turn processed more of it in their reformers.

In April 2015, the [Quality Bank switched from a cargo price to a barge price for heavy naphtha](https://static.conocophillips.com/files/resources/cptai-qb-21-11-0.pdf#page=24). Part of the shift around that date could reflect the change in delivery terms.

**2016–2021. Naphtha lost ground.** Comparing each price with Brent crude oil helps explain which side of the gap moved. Gasoline averaged about 34¢ per gallon above Brent in both periods. Heavy naphtha’s premium over Brent fell from 17¢ to 6¢.

Petrochemical plants are another buyer of naphtha. They use heat to break larger molecules into smaller ones that go into products such as plastics. This process is called steam cracking. The shale boom also increased supplies of [natural gas liquids such as ethane and propane](https://www.eia.gov/energyexplained/hydrocarbon-gas-liquids/uses-of-hydrocarbon-gas-liquids.php). Plants equipped to use several inputs can buy less naphtha when those alternatives are cheaper.

The gap narrowed in 2018, widened in 2019 and narrowed again in 2020. During the pandemic, people drove less, while [global demand for naphtha grew in 2020 and 2021](https://www.iea.org/files/d54cfc69-ed0f-44ed-b1fe-ad63b2259456/-13JULY2022_OilMarketReport.pdf#page=7). As gasoline prices recovered in 2021, the gap widened again.

**2022–2023. Gasoline pulled sharply ahead.** [Limited refining capacity](https://www.eia.gov/TodayinEnergy/detail.php?id=52718) and [trade disruptions following Russia’s invasion of Ukraine](https://www.eia.gov/TODAYinEnergy/detail.php?id=55880) helped push gasoline prices up relative to crude oil. This difference, known as the gasoline crack spread, averaged 60¢ per gallon against Brent. Heavy naphtha averaged 16¢ below Brent. The Gulf Coast gap between gasoline and naphtha peaked at **$1.46 per gallon in June 2022**.

At the same time, [weak demand for chemicals and high input costs](https://www.iea.org/files/d54cfc69-ed0f-44ed-b1fe-ad63b2259456/-13JULY2022_OilMarketReport.pdf#page=7) made steam cracking less profitable in Asia. In Europe, some plants [had an incentive to switch to propane](https://iea.blob.core.windows.net/assets/9a81c1c8-e64f-478f-bda3-5da3e42ccc07/-14APR2023_OilMarketReport.pdf#page=28). Cheap naphtha also attracted [gasoline blenders in Asia](https://www.spglobal.com/energy/en/news-research/latest-news/crude-oil/062023-asias-gasoline-blenders-keen-to-boost-octane-as-reforming-spread-hits-over-9-month-high), who needed higher-octane ingredients to balance the blend.

**2024–September 2025. The gap narrowed mainly because gasoline became cheaper.** As [gasoline refining margins fell](https://www.eia.gov/TodayinEnergy/detail.php?id=63944), the average gasoline price dropped 33¢ per gallon from 2023 to 2024. Heavy naphtha fell just 1¢. The gap averaged 38¢ in 2024 and 40¢ through September 2025. [S&P Global’s 2024 outlook](https://www.spglobal.com/energy/en/news-research/latest-news/crude-oil/122123-asia-naphtha-to-lean-on-gasoline-aromatics-for-support-in-2024-as-poor-olefins-crimp-demand) pointed to gasoline blending as a source of demand for naphtha even as chemical producers faced weak margins.

Seasonality matters too. Since 2016, the gap has averaged 25¢ per gallon in January and 51¢ in June. [More driving and stricter summer fuel specifications](https://www.eia.gov/finance/markets/products/prices.php) tend to raise gasoline prices in the summer. These market conditions help interpret the Gulf Coast prices. The data alone cannot tell us how much each factor contributed.

## Why gasoline rather than jet fuel or diesel?

We start in 2016, the first full year with the barge quote. Gasoline moved most closely with heavy naphtha from month to month. The ratio of heavy naphtha to gasoline prices also varied less than the corresponding ratios for jet fuel and diesel.

| Benchmark | Real price correlation | Monthly change correlation | Price ratio variability |
|:---|---:|---:|---:|
| Gasoline | 0.904 | 0.909 | 7.4 pp |
| Jet fuel | 0.833 | 0.788 | 11.8 pp |
| Diesel | 0.832 | 0.758 | 10.5 pp |

*January 2016–September 2025. We use 117 real prices and 116 monthly log changes. Variability is the standard deviation of heavy naphtha’s share of each fuel price, in percentage points.*

[Platts uses gasoline as a reference for Gulf Coast naphtha](https://www.spglobal.com/energy/en/pricing-benchmarks/our-methodology/subscriber-notes/082316-details-on-usgc-naphtha-assessments-in-m2m3-transition), which may explain some of the close relationship. Using EIA’s Gulf Coast gasoline prices instead gives a similar correlation of 0.90 in monthly changes.

## Percentage discount or fixed dollar gap?

A fixed deduction takes the same number of cents off every gallon. A percentage discount grows in dollar terms when gasoline becomes more expensive. We calculated both discounts from 2016–2021 prices and applied them to the same observed gasoline prices from January 2022 through September 2025. The table shows how far each estimate was from the actual heavy naphtha price, on average, counting errors in either direction.

| Rule for estimating heavy naphtha | Mean absolute error per gallon |
|:---|---:|
| Gasoline at parity | $0.586 |
| Gasoline less $0.272 per gallon | $0.324 |
| Gasoline less 13.2% | $0.254 |

The percentage discount reduced the average absolute error by **22%** compared with the fixed deduction. Brent tracked conventional heavy naphtha even more closely, with an average error of 12.6¢ per gallon. This comparison tells us how well each rule tracks heavy naphtha. To choose a discount for the renewable product, we need evidence about its value to a buyer.

## What percentage should we use for renewable naphtha?

In its [2026 Renewable Fuel Standard Regulatory Impact Analysis](https://www.epa.gov/system/files/documents/2026-03/420r26011.pdf#page=367), EPA estimates the cost of making jet fuel by breaking renewable diesel into smaller molecules, a process called hydrocracking. Selling the naphtha produced alongside the jet fuel offsets some of that cost. The more a buyer pays for the naphtha, the less of the cost the jet fuel must cover.

EPA’s Table 10.1.2.5.2-1 uses **$1.61/gal** in its low case to reflect naphtha’s low octane. The high case of **$4.64/gal** allows for the additional value a buyer might place on renewable content. Both are modeling assumptions. We use the low case to approximate the commodity value because the experiments account for policy support separately.

EPA separately projects [2026 wholesale gasoline at $2.18/gal](https://www.epa.gov/system/files/documents/2026-03/420r26011.pdf#page=389) in Table 10.2.1.1-1. Both tables use 2024 dollars. Dividing $1.61 by $2.18 gives **73.9%**. This ratio comes from comparing two EPA assumptions. EPA does not prescribe a fixed discount.

**We round this share to 75% of wholesale gasoline.** We apply the 25% discount once, directly to gasoline. Heavy naphtha averaged 83.6% of gasoline from January 2016 through September 2025. At the same gasoline price, our renewable naphtha estimate is about 10% below that benchmark. We also test 65% and 85% to see how much the results depend on the discount.

```math
P_{RN,t} = 0.75 P^{\mathrm{wholesale}}_{G,t}
```

We simulate monthly gasoline prices using the three annual wholesale projections in [AEO 2026 Table 57, row 24](https://www.eia.gov/outlooks/aeo/supplement/excel/suptab_57.xlsx). The table shows 2029–2048 averages in 2025 dollars per US gallon. On each price path we multiply the monthly gasoline price by 0.75. The [robustness check](../misc/naphtha-pricing.md) examines how the results change when monthly fluctuations follow heavy naphtha prices instead.

| Supply case | Wholesale gasoline | Implied renewable naphtha |
|:---|---:|---:|
| High oil and gas supply | $1.51 | $1.13 |
| Counterfactual baseline | $1.70 | $1.27 |
| Low oil and gas supply | $2.24 | $1.68 |

## Reproduce the note

Run `Rscript --vanilla code/naphtha_gasoline_proxy.R` from the repository root. The [script](../code/naphtha_gasoline_proxy.R) rebuilds this page and both figures using [monthly observations](../data/historical_fuel_and_cpi.csv) and [annual wholesale prices](../data/aeo2026_wholesale_gasoline.csv). [Sources and units](../data/SOURCES.txt).
