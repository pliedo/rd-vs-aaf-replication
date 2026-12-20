# Valuing renewable naphtha

We use U.S. Gulf Coast heavy naphtha as the commodity value of the HEFA coproduct. We assume no premium for renewable content and add any naphtha support separately.

The [wholesale gasoline proxy](naphtha-gasoline-proxy.md) evaluates a separate proposal for renewable naphtha. It estimates discounts on 2016–2021 data and tests them from 2022 onward. The comparison here tests whether the earlier 2006–2015 relationship held after 2015.

## How the gasoline discount changed

Gasoline and naphtha move together. The [2016](https://static.conocophillips.com/files/resources/cptai-qb-21-11-0.pdf#page=4) and [2026](https://static.conocophillips.com/files/resources/cptai-ferc-qb-tar-21270.pdf#page=30) TAPS Quality Bank filings report both Gulf Coast prices in Exhibit B. Across 232 months from June 2006 through September 2025, their correlation is **0.960 in real prices and 0.907 in monthly log changes**.

The monthly naphtha-to-gasoline price ratio averaged 89.2%. Naphtha traded above gasoline in 14 months, all before 2016. The mean discount rose from **5.1% through 2015 to 16.4% thereafter**, an increase of 11.3 percentage points (95% confidence interval 7.6–14.9, Newey–West with 12 lags). The two periods follow the filings. The tariff switched to a barge quote in April 2015. Within that series alone, the discount averaged 13.2% in 2016–2021 and 21.5% from 2022 onward.

![Annual price differences between Gulf Coast naphtha and the two benchmarks](../output/figure/naphtha_spreads.png)

## From observed prices to simulated revenue

We estimate monthly dynamics and correlations with diesel and jet fuel from observed naphtha prices. [EIA’s Annual Energy Outlook 2026](https://www.eia.gov/outlooks/aeo/tables_ref.php), Table 12, gives tax-inclusive gasoline prices and omits naphtha. For 2029–2048, we assume naphtha trades at parity with Brent for each annual scenario. We divide the Brent price per barrel by 42 to obtain dollars per US gallon.

From January 2016 to September 2025, [same-month Brent](https://www.eia.gov/dnav/pet/hist/LeafHandler.ashx?f=m&n=pet&s=rbrte) tracked naphtha with a mean absolute error of 12¢ per gallon. Applying the earlier 5.1% gasoline discount gave 28¢, and subtracting the earlier 16.7¢ gap gave 24¢. These errors measure contemporaneous tracking in 2025 dollars. The average spread to Brent also shifted, from +17¢ to less than +1¢, so we test alternative spreads.

## AAF premium needed for parity

We simulate diesel and jet first, then use the same 1,000 paths for both fuels across all rows. This ordering changes individual draws relative to the earlier gasoline-first simulation. The table reports mean AAF premiums in 2025 dollars per gallon by level of naphtha support.

| Monthly dynamics | Annual price anchors | No naphtha support | $1/gal | $2/gal |
| --- | --- | ---: | ---: | ---: |
| Gasoline | Motor gasoline | 1.132 | 1.132 | 0.966 |
| Naphtha | Motor gasoline | 1.132 | 1.132 | 0.966 |
| Naphtha | Brent | 1.132 | 1.132 | 1.132 |

Changing the projected price level drives the result. At \$2 per gallon of naphtha support, the joint refinery departs from its maximum-RD setting in 52.4% of simulated months under gasoline pricing. With Brent anchors it stays at that setting, where both plants produce the same amount of naphtha. Its value therefore cancels in the comparison. Shifting all three anchors by the lowest or highest annual mean spread observed in complete years (−19¢ or +35¢) leaves the mean premium at \$1.132 to three decimals.

[Inputs and definitions](../data/SOURCES.txt) · [Reproduce the comparison](../code/naphtha_pricing.R) with `Rscript --vanilla code/naphtha_pricing.R`.
