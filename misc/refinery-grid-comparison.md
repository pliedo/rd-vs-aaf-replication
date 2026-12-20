# Refinery sensitivity to the operating grid

This sensitivity exercise values naphtha at the gasoline price and compares four digitized settings with the full engineering grid. The [main estimates](../output/table/support_summary.csv) use [four author-checked settings](../data/public_hysys_yields.csv) and [wholesale price anchors](naphtha-gasoline-proxy.md). The figures and results below belong to the separate grid comparison under its own gasoline-price assumption; they are not estimates under the main wholesale specification.

The 17-setting analysis gives the same refinery ranking without support on all 1,000 price paths, and mean AAF support for parity differs by about 6¢ per gallon. Holding the other engineering inputs fixed, reducing the authors’ grid from 17 to four settings leaves baseline parity unchanged at the reported precision.

## Published refinery inputs

Rosales Calderon et al. (2024, Appendix D.3) plot fuel yields against feed conversion for two refinery configurations. We digitized the four marked settings in each figure by calibrating their positions against the axes. The digitized case uses the highest marked RD yield in Figure D-2 as the RD-specialized benchmark and all four settings in Figure D-3 as the joint refinery’s operating choices. [Figure D-2: diesel recovery](https://docs.nlr.gov/docs/fy24osti/87803.pdf#page=121) · [Figure D-3: jet recovery](https://docs.nlr.gov/docs/fy24osti/87803.pdf#page=122)

The table reports fuel yields and hydrogen use in kilograms per 100 kg of feed. Fuel yields are approximate readings from the figures. The diesel-recovery configuration has no separately recovered jet product. We estimate hydrogen use from two reported operating points using a linear relationship with feed conversion and extrapolate beyond those points. [Digitized inputs for this comparison](https://github.com/pliedo/rd-vs-aaf-replication/blob/8f541015ef3f1cef87467cd823b55f60ae478159/data/public_hysys_yields.csv) · [Figure 9: hydrogen use](https://docs.nlr.gov/docs/fy24osti/87803.pdf#page=43)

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

The authors also shared the underlying process simulations, which give the joint refinery 17 operating settings. The tables below label the digitized case “Public 4” and the full grid “Private 17.”

## How we compared the inputs

We ran the model with each input set on the same 1,000 monthly price paths from January 2029 through December 2048. We held feedstock prices, discounting, capital assumptions, and policy schedules fixed. In each run, the joint refinery chose its most profitable setting each month given realized prices and available support. The public run used the digitized yields, estimated hydrogen use, and published RD-specialized benchmark. The 17-setting run used the author-provided yields, hydrogen requirements, and RD-specialized benchmark. The public run reproduced all 24 published summary rows to within 10⁻⁹.

## Results

The RD-specialized refinery earns the higher discounted operating margin without support on all 1,000 paths under both input sets. With the public inputs, mean AAF support for parity rises from $1.132 to $1.189 per gallon, an increase of $0.058/gal (5.1%) based on the unrounded estimates. The share of paths on which the joint refinery covers its own operating costs without support rises from 45.1% to 61.5%.

Rates in the table are means across paths, in 2025 USD per gallon. The final column gives the 5th and 95th percentiles of the paired public-minus-private differences.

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

Without support, the public inputs raise the mean discounted operating margins of the joint and specialized refineries by $0.47 and $0.93 per 100 kg of soybean oil, respectively. The larger gain for the specialist widens its lead by $0.46 per batch. The specialist covers its operating costs on every path in both runs. On illustrative path 700, continuous AAF parity is $1.119/gal with the private inputs and $1.176/gal with the public inputs.

Naphtha payments apply to both refineries. At $1/gal, the payment leaves private AAF parity unchanged to numerical precision and raises public parity by 1.8¢/gal. At $2/gal, it lowers the required AAF rate by 16.9¢/gal with the private inputs and 7.0¢/gal with the public inputs.

## Effect of using fewer settings

To isolate the effect of the number of settings, we restricted the private grid to four settings and held the private yields, hydrogen inputs, and RD-specialized benchmark fixed. We retained the fixed joint benchmark, the settings with the highest private AAF and naphtha yields, and the remaining setting nearest to the intermediate public marker by Euclidean distance across the three product yields.

With this subset, the unsubsidized margins, break-even rates, capital and timing results, and parity rates at $0 or $1/gal of naphtha support match the 17-setting run to numerical precision. At $2/gal of naphtha support, the restriction raises AAF parity by 0.31¢/gal on average and by at most 1.00¢/gal. For the subset tested, most of the public–private difference therefore comes from switching engineering inputs, which also changes yields, hydrogen requirements, and the specialized benchmark.
