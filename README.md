# Renewable diesel and alternative aviation fuel

This replication compares a renewable diesel (RD) refinery with a joint refinery that produces RD, alternative aviation fuel (AAF), and naphtha. Each month the joint refinery chooses its operating setting after observing fuel prices and the support available. Both refineries process the same 100 kg of soybean oil per batch.

## Run the analysis

From a clean checkout, run the following command with base R 4.5.0. All inputs are included.

```sh
Rscript --vanilla code/run_all.R
```

The same command runs in [GitHub Actions](https://github.com/pliedo/rd-vs-aaf-replication/actions/workflows/replicate.yml). Each successful run provides a 30-day download of the figures and tables, including path-specific outcomes. The price matrices stay in memory and are shared across experiments. To export the full set separately, run `Rscript --vanilla code/price_paths.R /your/local/path/prices.rds`. The RDS contains three month-by-path price matrices, the matching dates, annual anchors expanded to months, and path IDs.

## Prices

[The price generator](code/price_paths.R) deflates 232 monthly Gulf Coast spot observations (June 2006–September 2025), removes calendar-month effects from log prices, and maps within-fuel ranks to normal scores. AR(1) and AR(2) use the same 230 response months. The diagnostic table reports AIC, BIC, the nested test of the second lag, AR root moduli and Ljung–Box tests at lags 6 and 12. The copula is the correlation of the rank-normalized, month-aligned AR(2) residuals.

The simulation uses centered AR(2) scores with unit stationary variance. Starting with two zero lags, it discards 400 months and retains January 2029–December 2048. The 500 joint shock histories and their sign reversals give 1,000 paths. Interpolation in log prices maps the 5th, 50th and 95th percentiles to the three annual EIA supply-case/baseline prices. The adjacent slopes extend to probabilities zero and one.

[Historical prices](output/figure/historical_prices.png) · [Path 700 and its EIA anchors](output/figure/illustrative_price_path.png) · [All price paths](output/figure/all_price_paths.png)

[AR coefficients](output/table/ar_coefficients.csv) · [Copula correlations](output/table/innovation_correlation.csv) · [Diagnostics](output/table/ar_diagnostics.csv)

## Incentive experiments

| R script | Path-specific outcome |
| --- | --- |
| [Operating break-even](code/experiment_1_break_even.R) | Minimum nonnegative common RD and AAF rate for each refinery and for the first to break even. |
| [Relative support](code/experiment_2_relative_support.R) | AAF premium over RD that equalizes operating margins with naphtha support of $0, $1, or $2 per gallon. Records the chosen fuel mix. |
| [Capital cost](code/experiment_3_capital.R) | AAF premium that recovers $0–$40 million of incremental capital in $10 million steps, including the $20 million reference. |
| [Timing](code/experiment_4_timing.R) | Required AAF rate in paid months for continuous, intermittent, limited-duration, and delayed schedules. Reports the paired change from continuous support and discounted payments on eligible gallons produced. |

The reference RD rate is $0 per gallon. Operating margins deduct the calendar-year-deflated USDA soybean oil price and setting-specific hydrogen costs. Discounting starts at one in the first month and uses 12% effective annually. Operating comparisons use the discounted average margin per 100 kg. The capital experiment uses the unnormalized present-value difference at the common monthly plant throughput. Equality solutions may be signed. Operating break-even has a floor of zero.

[Support distributions](output/table/support_summary.csv) · [Histograms](output/figure) · [Fuel mix at parity](output/table/relative_support_fuel_mix.csv) · [Payment schedules](output/table/timing_payments.csv) · [Volatility deciles](output/table/volatility_deciles.csv)

Each path's volatility score averages three sample standard deviations in USD/gal. The level measure uses each fuel's monthly prices. The baseline-adjusted measure uses monthly price deviations from the corresponding annual EIA baseline. Each measure ranks the joint paths independently, with 100 paths per extreme decile and path ID breaking ties. The tables compare the two groups descriptively.

## Inputs and units

[Source notes](data/SOURCES.txt) document access dates, units and transformations. The public engineering grid uses the four marked joint settings in Rosales Calderon et al. (2024), Figure D-3, and the highest plotted RD setting in Figure D-2. Hydrogen consumption follows the operating line in Figure 9. For a private sensitivity run, switch the two input lines in [load_hysys.R](code/load_hysys.R), set `RD_AAF_PRIVATE_HYSYS` to a local CSV, and pass a separate results directory to `run_all.R`.

Prices and support are in 2025 USD per US gallon. Fuel quantities are gallons per 100 kg batch. In the timing table, discounted gallons and dollars assume one batch processed every month. Multiplication by batches per month gives the plant totals. Scenario settings are in [model_parameters.csv](data/model_parameters.csv) and the four experiment scripts.
