# How much does the naphtha price assumption matter?

The [pricing note](../misc/naphtha-gasoline-proxy.md) explains why we value renewable naphtha at 75% of wholesale gasoline. Here we ask two questions. Does the choice of historical price series affect our results? What happens if the refinery receives a different share of gasoline’s value?

## Which monthly price movements should we use?

We use EIA Gulf Coast gasoline, diesel and jet fuel spot prices. This keeps the region and data source consistent and lets us apply the 25% discount to the simulated gasoline price each month. Neither gasoline nor conventional heavy naphtha measures a sale of renewable naphtha.

For comparison, we use Platts Gulf Coast heavy naphtha assessments published in the Trans Alaska Pipeline System Quality Bank filings. We match all 232 months from June 2006 through September 2025, adjust for inflation and remove calendar-month effects. Two lags leave 230 common observations for fitting the regressions and measuring how their unexpected price movements coincide.

| History for the third price | First lag | Second lag | Shock scale | Correlation with diesel shocks | Correlation with jet shocks |
|:---|---:|---:|---:|---:|---:|
| EIA gasoline | 1.073 | -0.154 | 0.363 | 0.729 | 0.731 |
| Platts heavy naphtha | 1.188 | -0.257 | 0.316 | 0.724 | 0.713 |

The first two columns give the AR(2) coefficients on normalized price scores. The shock scale gives the simulation a long-run score variance of one. The last two columns are Gaussian copula correlations based on ranked residuals. Gasoline has a larger shock scale, but both series move similarly with diesel and jet shocks.

## Does that difference change the support needed?

Both simulations use 75% of the same three annual AEO wholesale gasoline projections as naphtha benchmarks. In the alternative, monthly fluctuations around those benchmarks follow heavy naphtha. We use the same random draws, verify identical diesel and jet prices in every month of all 1,000 paths, and let the joint plant choose its best setting each month.

The two middle columns report mean support in 2025 dollars per eligible gallon. Break-even covers operating costs. Parity measures how much more support a gallon of alternative aviation fuel (AAF) needs than a gallon of renewable diesel (RD) for the plants to earn the same discounted margin, with the indicated investment or payment schedule. The last column averages absolute differences across matched paths so that increases and decreases cannot offset each other.

| Outcome | Gasoline | Heavy naphtha | Mean absolute difference (¢/gal) |
|:---|---:|---:|---:|
| Break-even, RD specialist | 0.6182 | 0.6182 | <0.001 |
| Break-even, joint plant | 0.6330 | 0.6330 | <0.001 |
| Parity, no naphtha payment | 0.0434 | 0.0434 | <0.001 |
| Parity, $1 per naphtha gallon | 0.0434 | 0.0434 | <0.001 |
| Parity, $2 per naphtha gallon | -0.2309 | -0.2310 | 0.127 |
| Parity, $20 million investment | 0.0885 | 0.0885 | <0.001 |
| Parity, four-year delay | 0.0731 | 0.0731 | <0.001 |

The largest difference occurs with $2 per gallon of naphtha support. The joint plant moves away from 400°F in 69.10% of months with gasoline and 69.11% with heavy naphtha. The difference in mean AAF premiums is 0.011 cents per gallon.

## What if the discount is different?

Here we keep the gasoline paths fixed and change the share the refinery earns before support. The three payment columns give the mean AAF parity premium in 2025 dollars per gallon. A negative premium means the joint plant could give up revenue on each jet gallon and still match the specialist.

| Gasoline share | No naphtha support | $1/gal | $2/gal | Months away from 400°F at $2/gal |
| ---: | ---: | ---: | ---: | ---: |
| 65% | 0.043 | 0.043 | -0.095 | 47.7% |
| 75% | 0.043 | 0.043 | -0.231 | 69.1% |
| 85% | 0.043 | 0.043 | -0.393 | 88.5% |

At 400°F both plants sell the same amount of naphtha. Its price cancels when we compare margins. With $2 of support, the joint plant often shifts to a setting that produces more naphtha. The assumed value per gallon then matters considerably more than which historical series we use.

## How stable is the historical discount?

Using matched Platts assessments for both products, heavy naphtha averaged 89.2% of gasoline. The average discount rose from 5.1% through 2015 to 16.4% thereafter. The difference was 11.3 percentage points (95% interval 7.6 to 14.9, allowing for serial correlation over 12 months). The switch to a barge quotation in April 2015 complicates interpretation.

![Annual differences relative to gasoline and Brent](../output/figure/naphtha_spreads.png)

In 2016–September 2025, the mean absolute gap between heavy naphtha and same-month Brent was $0.119/gal. Applying the percentage or dollar discounts estimated through 2015 to observed gasoline prices gave errors of $0.277 and $0.238. These comparisons describe conventional heavy naphtha. The experiments use AEO wholesale gasoline for renewable naphtha.

Run [the R script](../code/naphtha_pricing.R) from the repository root with `Rscript --vanilla code/naphtha_pricing.R`. It uses the [source data](../data/SOURCES.txt) and shared price and refinery functions directly. No experiment outputs are required.
