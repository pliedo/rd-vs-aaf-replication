# Valuing renewable naphtha from wholesale gasoline prices

The hydroprocessed esters and fatty acids (HEFA) process converts oils and fats into renewable diesel and jet fuel. It also yields a lighter liquid, renewable naphtha. Like [conventional heavy naphtha](https://www.eia.gov/analysis/octanestudy/pdf/octane_study.pdf), it can be upgraded into gasoline components. Its [low octane](https://www.nrel.gov/docs/fy23osti/83755.pdf#page=5) limits its value for direct blending.

We use heavy naphtha to study price movements and EPA’s analysis to value the renewable coproduct. Using gasoline would let us draw on the same Annual Energy Outlook (AEO) scenarios as diesel and jet fuel. The [main experiments](../misc/naphtha-pricing.md) use Brent for the annual naphtha projections.

## How closely do the prices move?

The [2016](https://static.conocophillips.com/files/resources/cptai-qb-21-11-0.pdf#page=4) and [2026](https://static.conocophillips.com/files/resources/cptai-ferc-qb-tar-21270.pdf#page=30) Trans Alaska Pipeline System Quality Bank filings give us 232 months of U.S. Gulf Coast heavy naphtha and regular gasoline prices. Platts, a commodity price reporting agency, assesses both.

![Monthly heavy naphtha price as a percentage of gasoline and annual means](../output/figure/heavy_naphtha_share.png)

![Monthly gasoline minus heavy naphtha prices and annual means in 2025 dollars per gallon](../output/figure/heavy_naphtha_gap.png)

*We calculate each month’s price ratio and dollar gap before averaging. Each available month gets equal weight. We use monthly CPI-U to express gaps in 2025 dollars per US gallon.*

| Period | Heavy naphtha as a share of gasoline | Gasoline minus heavy naphtha |
|:---|---:|---:|
| Jun 2006–2015 | 94.9% | $0.17 |
| 2016–2021 | 86.8% | $0.27 |
| 2022–2023 | 74.8% | $0.76 |
| 2024–Sep 2025 | 82.6% | $0.39 |

**2006–21.** Gasoline averaged 34¢ per gallon above Brent through 2015 and 34¢ in 2016–21. Heavy naphtha’s premium fell from 17¢ to 6¢. Processing [more light shale crude](https://www.eia.gov/analysis/octanestudy/pdf/octane_study.pdf) increased naphtha supply. The tariff’s [switch to a barge quote](https://static.conocophillips.com/files/resources/cptai-qb-21-11-0.pdf#page=24) in April 2015 also complicates the comparison.

**2022–23.** Amid [tight refining capacity and disrupted trade](https://www.eia.gov/todayinenergy/detail.php?id=62624), gasoline averaged 60¢ above Brent and heavy naphtha averaged 16¢ below it. The gap peaked at $1.46 in June 2022.

**2024–September 2025.** In 2024, [gasoline margins narrowed](https://www.eia.gov/todayinenergy/detail.php?id=64164). Gasoline fell 33¢ from 2023 while heavy naphtha fell just 1¢. The gap averaged 38¢ in 2024 and 40¢ through September 2025.

The gap also varies within years. Since 2016 it averaged 25¢ in January and 51¢ in June, consistent with [costlier summer gasoline specifications](https://www.eia.gov/finance/markets/products/prices.php).

## Which fuel and which discount?

We start in 2016, the first full year under the barge quote. Gasoline tracked heavy naphtha most closely among the three fuels. [Platts uses gasoline as a pricing reference](https://www.spglobal.com/energy/en/pricing-benchmarks/our-methodology/subscriber-notes/082316-details-on-usgc-naphtha-assessments-in-m2m3-transition), which helps explain the correlation. Substituting EIA’s Gulf Coast gasoline series gives a similar monthly change correlation of 0.90.

| Benchmark | Real price correlation | Monthly change correlation | Price ratio variability |
|:---|---:|---:|---:|
| Gasoline | 0.904 | 0.909 | 7.4 pp |
| Jet fuel | 0.833 | 0.788 | 11.8 pp |
| Diesel | 0.832 | 0.758 | 10.5 pp |

*January 2016–September 2025. We use 117 real prices and 116 monthly log changes. Variability is the standard deviation of heavy naphtha’s share of each fuel price, in percentage points.*

We estimated a percentage discount and a fixed dollar discount in 2016–21 and applied them to observed gasoline prices in January 2022–September 2025. The percentage discount reduced mean absolute error by **22%** compared with the fixed dollar cut.

| Rule for estimating heavy naphtha | Mean absolute error per gallon |
|:---|---:|
| Gasoline at parity | $0.586 |
| Gasoline less $0.272 per gallon | $0.324 |
| Gasoline less 13.2% | $0.254 |

Brent alone tracked heavy naphtha more closely (12.6¢/gal). These errors measure how well each rule tracks conventional heavy naphtha. For the renewable coproduct, gasoline provides a reference for its value in blending.

## What share should we use for renewable naphtha?

EPA’s [hydrocracking analysis](https://www.epa.gov/system/files/documents/2026-03/420r26011.pdf#page=367) values low-octane renewable naphtha at **$1.61/gal**. The $4.64 high case allows for renewable value. We model incentives separately.

EPA reports [2026 wholesale gasoline at $2.18/gal](https://www.epa.gov/system/files/documents/2026-03/420r26011.pdf#page=389). Both prices are in 2024 dollars. Dividing the values in Tables 10.1.2.5.2-1 and 10.2.1.1-1 gives **73.9%**. EPA does not prescribe a fixed percentage.

**We propose valuing renewable naphtha at 75% of wholesale gasoline.** This is a single 25% discount. At the same gasoline price, it values renewable naphtha about 10% below the heavy naphtha benchmark (83.6% of gasoline since 2016). We consider 65% and 85% of gasoline as sensitivity cases.

```math
P_{RN,t} = 0.75 P^{\mathrm{wholesale}}_{G,t}
```

We apply the share to [AEO 2026 Table 57, row 24](https://www.eia.gov/outlooks/aeo/supplement/excel/suptab_57.xlsx) for each year and supply case. The table shows 2029–2048 averages in 2025 dollars per US gallon. Historical naphtha prices would still determine monthly fluctuations.

| Supply case | Wholesale gasoline | Implied renewable naphtha |
|:---|---:|---:|
| High oil and gas supply | $1.51 | $1.13 |
| Counterfactual baseline | $1.70 | $1.27 |
| Low oil and gas supply | $2.24 | $1.68 |

## Reproduce the note

Run `Rscript --vanilla code/naphtha_gasoline_proxy.R` from the repository root. The [script](../code/naphtha_gasoline_proxy.R) rebuilds this page and both figures using [monthly observations](../data/historical_fuel_and_cpi.csv) and [annual wholesale prices](../data/aeo2026_wholesale_gasoline.csv). [Sources and units](../data/SOURCES.txt).
