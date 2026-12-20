# Valuing renewable naphtha from wholesale gasoline prices

## Why gasoline might be a useful benchmark

HEFA production yields renewable diesel, jet fuel, and a lighter liquid coproduct: renewable naphtha. Unlike finished gasoline, naphtha is an intermediate product. Conventional heavy naphtha is commonly reformed into high-octane gasoline components, whereas HEFA naphtha is predominantly paraffinic and has relatively low octane. Its value therefore depends on where it can be blended or upgraded, rather than being equivalent to gasoline. [EIA's octane study](https://www.eia.gov/analysis/octanestudy/pdf/octane_study.pdf) discusses refinery blending components; [NREL](https://www.nrel.gov/docs/fy23osti/83755.pdf#page=5) describes renewable naphtha's low-octane properties.

We examine whether a percentage of gasoline can approximate renewable naphtha's commodity value. It would let us use the **same AEO 2026 oil-and-gas supply cases** as the diesel and jet fuel projections, rather than introducing a separate naphtha forecast. The historical evidence comes from *conventional heavy naphtha*, which has a longer publicly accessible price history; we use EPA's renewable naphtha valuation to account for its different properties. This is an alternative to the **Brent anchors currently used in the four experiments**, not a change to those experiments.

## How did naphtha prices move relative to gasoline?

The Trans Alaska Pipeline System Quality Bank filings provide **232 matched monthly prices**, June 2006–September 2025, for U.S. Gulf Coast heavy naphtha and regular gasoline. Both are **Platts assessments**. Platts (part of S&P Global Commodity Insights) is a commodity price reporting agency that assesses prices under specified quality, location, and delivery conditions using market information such as trades, bids, and offers. We extract the observations from publicly available [2016](https://static.conocophillips.com/files/resources/cptai-qb-21-11-0.pdf#page=4) and [2026](https://static.conocophillips.com/files/resources/cptai-ferc-qb-tar-21270.pdf#page=30) tariff exhibits.

![Monthly heavy naphtha prices relative to gasoline, with connected annual averages](../output/figure/heavy_naphtha_share.svg)

![Monthly gasoline minus heavy naphtha spreads in 2025 dollars, with connected annual averages](../output/figure/heavy_naphtha_gap.svg)

The thin lines represent monthly prices; the darker lines connect annual averages to show the changes across years. The shaded periods correspond to the discussion below. For the first chart, we average the **monthly ratios**; for the second, we average the **monthly gasoline-minus-naphtha gaps**, deflated with CPI-U to 2025 dollars. The partial years 2006 and 2025 include only available months.

| Period | Heavy naphtha / gasoline | Gasoline minus heavy naphtha (2025 $/gal) |
|:--|--:|--:|
| June 2006–2015 | **94.9%** | **$0.17** |
| 2016–2021 | **86.8%** | **$0.27** |
| 2022–2023 | **74.8%** | **$0.76** |
| 2024–September 2025 | **82.6%** | **$0.39** |

**2006–2015: the prices were relatively close.** Heavy naphtha averaged roughly 95% of gasoline's price, with occasional months above parity. Both moved closely with crude oil. The growing supply of light shale crude plausibly increased the availability of light refinery streams, including naphtha. An important measurement qualification is that the tariff adopted a **barge quotation in April 2015**; some of the change across 2015 reflects a different delivery basis, not necessarily a change in the market alone. [EIA](https://www.eia.gov/analysis/octanestudy/pdf/octane_study.pdf); [tariff methodology](https://static.conocophillips.com/files/resources/cptai-qb-21-11-0.pdf#page=24).

**2016–2021: a persistent discount emerged.** Gasoline remained around **34¢/gal above Brent** on average in both the earlier and this period, while heavy naphtha's average premium to Brent fell from **17¢ to 6¢/gal**. Heavy naphtha thus traded at about **87% of gasoline**. The larger supply of light hydrocarbon feedstocks is consistent with this movement, although these comparisons alone cannot establish its cause. The discount was not uniform: it narrowed in 2018 and widened again by 2019–2021.

**2022–2023: gasoline pulled sharply ahead.** During the period of constrained refining capacity and disrupted petroleum trade, gasoline averaged **60¢ above Brent**, whereas heavy naphtha averaged **16¢ below Brent**. The real gasoline–naphtha gap reached **$1.46/gal in June 2022**. Naphtha averaged only **75% of gasoline** across these two years. The exceptional refining margins help explain why applying the pre-2022 relationship mechanically would be unreliable. [EIA on refining margins](https://www.eia.gov/todayinenergy/detail.php?id=62624).

**2024–September 2025: the gap narrowed, but did not disappear.** In 2024, gasoline declined roughly **33¢/gal** from the 2023 annual average, while naphtha declined only **1¢**. The gap returned to about **38¢/gal in 2024** and **40¢/gal through September 2025**, as [gasoline margins eased](https://www.eia.gov/todayinenergy/detail.php?id=64164). Seasonality also matters: since 2016 the average gap was around **25¢ in January versus 51¢ in June**, consistent with stronger summer gasoline blending requirements. [EIA](https://www.eia.gov/finance/markets/products/prices.php).

These developments are interpretations of observed co-movements, not causal estimates. They also show why a single discount calculated over the entire 2006–2025 sample would conceal meaningful changes in relative value.

## Why gasoline rather than jet fuel or diesel?

We compare the same **117 months, January 2016–September 2025**, beginning after the quotation change. Gasoline is the closest of the three price benchmarks both in monthly movements and in the stability of its price ratio with heavy naphtha.

| Benchmark | Real-price correlation | Monthly log-change correlation | SD of naphtha/fuel price ratio |
|:--|--:|--:|--:|
| **Gasoline** | **0.904** | **0.909** | **7.4 pp** |
| Jet fuel | 0.833 | 0.788 | 11.8 pp |
| Diesel | 0.832 | 0.758 | 10.5 pp |

Part of this relationship reflects how prices are assessed: [Platts uses gasoline as a reference for Gulf Coast naphtha](https://www.spglobal.com/energy/en/pricing-benchmarks/our-methodology/subscriber-notes/082316-details-on-usgc-naphtha-assessments-in-m2m3-transition). As a check, replacing the Platts gasoline quote with EIA's independent Gulf Coast gasoline series still gives a **0.90 correlation in monthly changes**.

## Percentage discount or fixed dollar gap?

We estimate the two adjustments using **2016–2021** and evaluate how they track observed heavy naphtha prices from **January 2022 to September 2025**. The comparison holds actual gasoline prices fixed; it is not a forecast of gasoline prices themselves.

| Rule for estimating heavy naphtha | Mean absolute error (2025 $/gal) |
|:--|--:|
| Gasoline at parity | $0.586 |
| Gasoline minus $0.272/gal | $0.324 |
| **Gasoline less 13.2%** | **$0.254** |

The percentage adjustment reduced error by approximately **22%** relative to a fixed dollar deduction. **Brent performed better at tracking heavy naphtha itself ($0.126/gal error)**, an important qualification. Our interest in the gasoline proxy comes from its connection to the *value* of a renewable naphtha blending component and its compatibility with the same AEO scenarios—not from claiming it predicts conventional heavy naphtha better than Brent.

## What percentage should we use for renewable naphtha?

The distinction between conventional and renewable naphtha matters here. In its [2026 Renewable Fuel Standard Regulatory Impact Analysis](https://www.epa.gov/system/files/documents/2026-03/420r26011.pdf#page=367), EPA considers renewable jet fuel production through hydrocracking and explicitly values the renewable naphtha coproduct. It assumes **$1.61/gal in a low-value case**, reflecting the product's low octane, and **$4.64/gal in a high-value case** that recognizes additional value associated with renewability. These are **model assumptions, not observed renewable naphtha transaction prices**. We treat any policy support separately in our experiments.

EPA separately reports a **2026 wholesale gasoline benchmark of $2.18/gal** ([Table 10.2.1.1-1](https://www.epa.gov/system/files/documents/2026-03/420r26011.pdf#page=389)). Both figures are in 2024 dollars. The ratio of EPA's low naphtha valuation to wholesale gasoline is **$1.61 / $2.18 = 73.9%**. EPA does not itself recommend a permanent percentage haircut; this is our comparison of its two assumptions.

We therefore propose **75% of wholesale gasoline** as the central value for renewable naphtha, a **single 25% haircut**. For context, the observed heavy naphtha benchmark averaged **83.6% of gasoline** over 2016–September 2025, making our proposed renewable valuation about **10% lower than conventional heavy naphtha at a given gasoline price**. We are *not* applying an additional 25% discount on top of the heavy naphtha discount. We retain **65% and 85%** as sensitivity cases, not as estimated confidence limits.

```math
P_{RN,t}=0.75 P^{\mathrm{wholesale}}_{G,t}
```

For the annual projection anchors we use [AEO 2026 Table 57, wholesale gasoline](https://www.eia.gov/outlooks/aeo/supplement/excel/suptab_57.xlsx), in 2025 USD/gal, under the same three supply scenarios.

| AEO oil and gas supply case | Average wholesale gasoline, 2029–2048 | Implied renewable naphtha at 75% |
|:--|--:|--:|
| High supply | $1.51 | $1.13 |
| Counterfactual baseline | $1.70 | $1.27 |
| Low supply | $2.24 | $1.68 |

The historical naphtha series would still determine monthly dynamics. **This note evaluates an alternative pricing assumption; the published experiments continue to use Brent as their naphtha price anchor.** The separate question of wholesale versus end-user *diesel and jet* price benchmarks is not changed here.

## Reproduce

From the repository root, run `Rscript --vanilla code/naphtha_gasoline_proxy.R`. The [script](../code/naphtha_gasoline_proxy.R) rebuilds this note and the figures from [monthly historical prices](../data/historical_fuel_and_cpi.csv) and [AEO wholesale gasoline projections](../data/aeo2026_wholesale_gasoline.csv). [Source details](../data/SOURCES.txt).
