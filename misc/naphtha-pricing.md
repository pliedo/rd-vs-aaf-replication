# Historical naphtha benchmarks and model sensitivity

The [wholesale gasoline proxy note](naphtha-gasoline-proxy.md) explains the product, historical movements, EPA valuation and the 75% benchmark used in the main experiments. This companion note examines the stability of conventional heavy naphtha prices and tests the impact of alternative anchor shares.

## Historical benchmark stability

Across the matched monthly sample, the heavy naphtha share of gasoline averaged 89.2%. The average discount increased from 5.1% through 2015 to 16.4% thereafter (11.3 percentage points, HAC 95% interval 7.6 to 14.9). The April 2015 change to a barge assessment complicates inference.

![Annual differences relative to gasoline and Brent](../output/figure/naphtha_spreads.png)

In 2016–September 2025, same-month Brent tracked conventional heavy naphtha with MAE $0.119/gal. The earlier percentage and fixed-dollar gasoline discounts gave $0.277 and $0.238. These are contemporaneous comparisons, not forecasts of renewable naphtha. Brent is a crude oil benchmark and is not an experiment anchor.

## Sensitivity of experiment 2 to the renewable naphtha valuation

Each row retains the same monthly naphtha AR(2) dynamics, copula, wholesale diesel and jet prices, engineering grid and 1,000 common shock paths. Only the three annual naphtha anchors change proportionally with the gasoline share. The table reports mean AAF premiums in 2025 USD/gal and the share of months away from the fixed joint setting at $2/gal naphtha support.

| Gasoline share | No naphtha support | $1/gal | $2/gal | Switching at $2/gal |
| ---: | ---: | ---: | ---: | ---: |
| 65% | 0.043 | 0.043 | -0.095 | 47.7% |
| 75% | 0.043 | 0.043 | -0.231 | 69.1% |
| 85% | 0.043 | 0.043 | -0.393 | 88.4% |

At the fixed 400°F setting both refineries yield the same quantity of naphtha. Its value cancels in their margin difference there; it affects relative support when the joint refinery changes setting and affects absolute operating break-even even without switching.

Run `Rscript --vanilla code/naphtha_pricing.R` to regenerate this note and table. See [source definitions](../data/SOURCES.txt).
