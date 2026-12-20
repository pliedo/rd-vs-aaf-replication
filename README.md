# Renewable diesel and alternative aviation fuel

This replication compares a renewable diesel (RD) refinery with a joint refinery that produces RD, alternative aviation fuel (AAF), and naphtha. Each month the joint refinery chooses its operating setting after observing fuel prices and the support available. Both refineries process the same 100 kg of soybean oil per batch.

## Run one experiment

Use base R 4.5.0 with the repository root as the working directory. All inputs required for the main replication are included. For example, to see how naphtha support affects the AAF premium, run this command.

```sh
Rscript --vanilla code/experiment_2_relative_support.R
```

In RStudio, open the same script and run the numbered sections in order. After step 1, inspect `q_rd` and `q` for the specialized and joint yields. After step 3, inspect `subset(relative_support, path_id == 700)` to compare all three naphtha cases on the same price path.

Each experiment recreates the 1,000 price paths from the same seed, prints its results and writes its own tables and figures. No earlier experiment or saved simulation is required. To keep a sensitivity run separate, append an output directory to the command, for example `results_trial`.

## Where the assumptions and calculations enter

| File | What to look for |
| --- | --- |
| [model_parameters.csv](data/model_parameters.csv) | Shared assumptions, units and how each value is used. These include the 12% annual discount rate, $0.80/lb hydrogen, 100 kg batch, fuel densities, 240 operating months, seed and plant throughput. |
| [estimate_and_simulate_prices.R](code/estimate_and_simulate_prices.R) | Steps 2 and 3 estimate the fuel-specific AR models and the Gaussian copula. Steps 4–7 turn correlated shocks into monthly fuel prices. |
| [load_hysys.R](code/load_hysys.R) | Selects the specialized RD benchmark and the four joint settings from the [author-checked engineering yields](data/public_hysys_yields.csv). |
| [refinery.R](code/refinery.R) | Matches USDA soybean oil prices to months, converts yields to gallons and calculates margins. Step 5 chooses the most profitable setting each month and solves for support on each path. |

The treatment levels appear in the experiment that varies them. For example, change `naphtha_rates` in experiment 2 or inspect `schedules` in experiment 4. [Source notes](data/SOURCES.txt) document the price series and engineering assumptions.

## Run the full analysis

```sh
Rscript --vanilla code/run_all.R
```

[run_all.R](code/run_all.R) runs the same four scripts, verifies that their price matrices are identical, checks the results and generates the combined summary, volatility tables, price figures, naphtha comparison and wholesale gasoline proxy note. Run it after changing shared inputs to refresh all outputs. The default destinations are `output/table` and `output/figure`.

[GitHub Actions](https://github.com/pliedo/rd-vs-aaf-replication/actions/workflows/replicate.yml) runs the same command. Each successful run provides a 30-day download of the figures and tables, including path-specific outcomes.

## Prices

We use Gulf Coast diesel, jet fuel and heavy naphtha to estimate monthly price movements. We anchor diesel and jet fuel to AEO 2026 wholesale prices and renewable naphtha to 75% of wholesale gasoline in each of the same three supply cases. The wholesale basis is closer to the refinery's commodity revenue than retail or transportation end-user prices; distribution margins and taxes are not refinery revenue. Renewable fuel support is modeled separately.

The [renewable naphtha and wholesale gasoline note](misc/naphtha-gasoline-proxy.md) explains the coproduct, the historical price relationship and EPA’s valuation. The [naphtha pricing note](misc/naphtha-pricing.md) tests the 65%, 75% and 85% anchor shares while holding the diesel and jet paths fixed. Run `Rscript --vanilla code/naphtha_gasoline_proxy.R` and `Rscript --vanilla code/naphtha_pricing.R` to reproduce the notes and their figures and tables.

[The estimation and simulation script](code/estimate_and_simulate_prices.R) deflates 232 monthly Gulf Coast spot observations (June 2006–September 2025), removes calendar-month effects from log prices, and maps within-fuel ranks to normal scores. AR(1) and AR(2) use the same 230 response months. The diagnostic table reports AIC, BIC, the nested test of the second lag, AR root moduli and Ljung–Box tests at lags 6 and 12. The copula is the correlation of the rank-normalized, month-aligned AR(2) residuals.

The simulation uses centered AR(2) scores with unit stationary variance. The Cholesky ordering puts diesel and jet fuel first so that both price matrices stay identical when the coproduct benchmark changes. Starting with two zero lags, it discards 400 months and retains January 2029–December 2048. The 500 joint shock histories and their sign reversals give 1,000 paths. Interpolation in log prices maps the 5th, 50th and 95th percentiles to three annual price anchors. The anchors come from AEO 2026 Table 57 (High Oil and Gas Supply, Counterfactual Baseline, Low Oil and Gas Supply, assigned to the 5th, 50th and 95th percentiles). Each naphtha anchor equals 0.75 times the corresponding wholesale gasoline price; the simulated monthly fluctuations still use heavy naphtha dynamics. The adjacent slopes extend to probabilities zero and one.

To export the simulated prices separately, run `Rscript --vanilla code/estimate_and_simulate_prices.R prices.rds`. The RDS contains three month-by-path price matrices, dates, monthly anchors, path IDs, historical prices and the seed.

[Historical prices](output/figure/historical_prices.png) · [Path 700 and its price anchors](output/figure/illustrative_price_path.png) · [All price paths](output/figure/all_price_paths.png)

[AR coefficients](output/table/ar_coefficients.csv) · [Copula correlations](output/table/innovation_correlation.csv) · [Diagnostics](output/table/ar_diagnostics.csv)

## End-user price sensitivity

Run the same four experiments using the transportation end-user diesel and jet prices from AEO 2026 Table 12, keeping the naphtha anchors at 75% of wholesale gasoline and all other inputs and draws fixed.

```sh
RD_AAF_PRICE_BASIS=end_user Rscript --vanilla code/run_all.R
```

The default destination is `output/end_user`, separate from the main results. The [comparison table](output/end_user/table/price_basis_comparison.csv) reports the mean and percentile outcomes of both specifications. The end-user case isolates the diesel/jet price-basis choice; it does not price a refinery coproduct at retail gasoline. Wholesale price is a modeled commodity benchmark, not a directly observed renewable-fuel refinery transaction.

## Incentive experiments

| R script | Path-specific outcome |
| --- | --- |
| [Operating break-even](code/experiment_1_break_even.R) | Minimum nonnegative common RD and AAF rate for each refinery and for the first to break even. |
| [Relative support](code/experiment_2_relative_support.R) | AAF premium over RD that equalizes operating margins with naphtha support of $0, $1, or $2 per gallon. Records the chosen fuel mix. |
| [Capital cost](code/experiment_3_capital.R) | AAF premium that recovers $0–$40 million of incremental capital in $10 million steps, including the $20 million reference. |
| [Timing](code/experiment_4_timing.R) | Required AAF rate in paid months for continuous, intermittent, limited-duration, and delayed schedules. Reports the paired change from continuous support and discounted payments on eligible gallons produced. |

The reference RD rate is $0 per gallon. Operating margins deduct the calendar-year-deflated USDA soybean oil price and setting-specific hydrogen costs. Discounting starts at one in the first month and uses 12% effective annually. Operating comparisons use the discounted average margin per 100 kg. The capital experiment uses the unnormalized present-value difference at the common monthly plant throughput. Equality solutions may be signed. Operating break-even has a floor of zero.

[Support distributions](output/table/support_summary.csv) · [Histograms](output/figure) · [Fuel mix at parity](output/table/relative_support_fuel_mix.csv) · [Payment schedules](output/table/timing_payments.csv) · [Volatility deciles](output/table/volatility_deciles.csv)

Each path's volatility score averages three sample standard deviations in USD/gal. The level measure uses each fuel's monthly prices. The baseline-adjusted measure uses monthly price deviations from the corresponding annual baseline. Each measure ranks the joint paths independently, with 100 paths per extreme decile and path ID breaking ties. The tables compare the two groups descriptively.

## Inputs and units

[Source notes](data/SOURCES.txt) document access dates, units and transformations. The engineering grid contains four paired HYSYS settings (400, 660, 720 and 800°F) per configuration corresponding approximately to those plotted in Figures D-2 and D-3 of Rosales Calderon et al. (2024). We cross-checked the digitization against the author-provided mass balances and use the original numerical yields and hydrogen consumption for these eight rows. The specialized benchmark is fixed at 400°F; the joint plant can choose among the four settings. The full precision and temperatures come from the original HYSYS data, not from figure digitization. For a private sensitivity run, switch the two input lines in [load_hysys.R](code/load_hysys.R), set `RD_AAF_PRIVATE_HYSYS` to a local CSV, and pass a separate results directory to `run_all.R`.

Prices and support are in 2025 USD per US gallon. Fuel quantities are gallons per 100 kg batch. In the timing table, discounted gallons and dollars assume one batch processed every month. Multiplication by batches per month gives the plant totals. Scenario settings are in [model_parameters.csv](data/model_parameters.csv) and the four experiment scripts.
