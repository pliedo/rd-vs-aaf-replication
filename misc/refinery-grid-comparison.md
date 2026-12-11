# Refinery sensitivity to the operating grid

## Published refinery inputs

Rosales Calderon et al. (2024, Appendix D.3) show the fuel mix at different levels of feed conversion for two refinery configurations. [Figure D-2, diesel recovery (printed p. 104)](https://docs.nlr.gov/docs/fy24osti/87803.pdf#page=121) shows the RD-specialized configuration. [Figure D-3, jet recovery (printed p. 105)](https://docs.nlr.gov/docs/fy24osti/87803.pdf#page=122) shows the joint configuration. We digitized the four marked settings in each figure by calibrating their positions against the axes. The model uses the RD maximum from D-2 as the specialized benchmark and all four settings from D-3 as the joint refinery’s operating choices.

The table reproduces the values in the [public input CSV](../data/public_hysys_yields.csv). Fuel yields and hydrogen use are in kg per 100 kg of feed. Fuel yields are approximate readings from the figures. Diesel recovery has no separately recovered jet product. We estimate hydrogen use from the two operating points in [Figure 9](https://docs.nlr.gov/docs/fy24osti/87803.pdf#page=43) using a linear relationship with feed conversion, extrapolated outside the observed range.

| Figure | Setting | Feed conversion (wt. %) | AAF | RD | Naphtha | Estimated hydrogen |
| --- | --- | ---: | ---: | ---: | ---: | ---: |
| D-2 | RD maximum | 60.9 | 0 | 86.8 | 1.0 | 3.895 |
| D-2 | Second marker | 69.4 | 0 | 79.8 | 5.2 | 4.320 |
| D-2 | Third marker | 77.7 | 0 | 69.7 | 13.1 | 4.735 |
| D-2 | Naphtha maximum | 86.1 | 0 | 46.7 | 32.2 | 5.155 |
| D-3 | RD maximum | 59.6 | 45.0 | 41.6 | 0.2 | 3.830 |
| D-3 | AAF maximum | 68.4 | 47.7 | 33.0 | 5.0 | 4.270 |
| D-3 | Third marker | 77.3 | 46.4 | 23.9 | 13.3 | 4.715 |
| D-3 | Naphtha maximum | 86.1 | 32.1 | 14.5 | 30.9 | 5.155 |

The authors provided the underlying process simulations with 17 operating settings. We use the four digitized joint settings so readers can reproduce the main analysis with public data. Using the 17 settings preserves the refinery ranking without support on all 1,000 price paths. The mean AAF parity rate is $1.189/gal with the public inputs and $1.132/gal with the author-provided inputs, a difference of about 6¢/gal. The comparison below shows where the choice of inputs matters.

settings, an increase of **$0.058/gal (5.1%)**. The RD-specialized refinery has the higher unsubsidized discounted operating margin on all 1,000 paths under both input sets. The public inputs change how often the joint refinery covers its own operating costs without support, from **45.1% to 61.5%** of paths.

## Comparison

We generated the 1,000 monthly price paths once and used the same draws for January 2029 through December 2048 in every run. We held feedstock prices, discounting, capital assumptions, and policy schedules fixed. The joint refinery chose its best setting each month given realized prices and the support available in that month. The public run used the four digitized joint settings, estimated hydrogen use, and the published RD-specialized benchmark. The private run used all 17 joint settings, the private hydrogen data, and the private RD-specialized benchmark. The public run reproduced all 24 published summary rows to within 10⁻⁹.

## Results

Rates are means across paths, in 2025 USD per gallon. The final column gives the 5th and 95th percentiles of the **paired** public-minus-private differences.

| Outcome | Private 17 | Public 4 | Mean change | Paired p05 to p95 |
| --- | ---: | ---: | ---: | ---: |
| Joint operating break-even, common RD and AAF rate | 0.018 | 0.011 | −0.007 | −0.016 to 0.000 |
| AAF parity, no naphtha support | 1.132 | 1.189 | +0.058 | +0.056 to +0.059 |
| AAF parity, $1/gal naphtha support | 1.132 | 1.208 | +0.076 | +0.074 to +0.078 |
| AAF parity, $2/gal naphtha support | 0.962 | 1.120 | +0.157 | +0.147 to +0.169 |
| AAF parity with $20 million incremental capital cost | 1.177 | 1.236 | +0.059 | +0.057 to +0.061 |
| AAF parity, four years on and four years off | 1.776 | 1.866 | +0.090 | +0.088 to +0.093 |
| AAF parity, four-year delay | 1.907 | 2.004 | +0.097 | +0.094 to +0.100 |
| AAF parity, eight-year delay | 3.379 | 3.551 | +0.172 | +0.167 to +0.178 |

At zero support, the public inputs raise the joint refinery’s mean discounted operating margin by $0.47 per 100 kg of soybean oil and raise the specialized refinery’s margin by $0.93. The larger gain for the specialized refinery widens its lead by $0.46 per batch. The specialized refinery breaks even without support on every path in both runs. On illustrative path 700, continuous AAF parity is $1.119/gal with the private inputs and $1.176/gal with the public inputs.

The naphtha response is more sensitive than the baseline parity rate. A $1/gal naphtha payment leaves private parity unchanged to numerical precision and raises public parity by 1.8¢/gal. At $2/gal, the payment lowers the required AAF rate in both runs, by 16.9¢/gal with the private inputs and 7.0¢/gal with the public inputs. The naphtha payment applies to both refinery configurations.

## Effect of using fewer settings

We also restricted the private grid to four settings while keeping the private yields, hydrogen inputs, and RD-specialized benchmark. We retained the fixed joint benchmark, the settings with the highest private AAF and naphtha yields, and the remaining setting closest to the intermediate public marker by Euclidean distance in the three product yields. For this subset, the unsubsidized margins, operating break-even rates, capital scenarios, timing schedules, and parity at $0 or $1/gal of naphtha support matched the 17-setting run to numerical precision. At $2/gal of naphtha support, the restriction increased AAF parity by **0.31¢/gal on average**, with a **1.00¢/gal maximum** across paths.

For the four-setting subset tested, the reduction in grid size explains little of the public–private difference. Replacing the private engineering inputs with the published inputs also changes yields, hydrogen requirements, and the specialized benchmark. The published inputs preserve the baseline ranking and the qualitative timing results, while the magnitude of the naphtha response and the share of paths with unsubsidized joint break-even are sensitive to the input choice.
