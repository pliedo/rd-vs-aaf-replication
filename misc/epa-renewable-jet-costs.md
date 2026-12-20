# Renewable diesel and jet fuel production in EPA’s analysis and the RD–AAF replication

A refinery can sell jet-range molecules as part of renewable diesel (RD), separate them as jet fuel, or crack longer molecules to recover more jet. How much does it cost to make that choice, and when would a producer find it worthwhile?

The [U.S. Environmental Protection Agency (EPA) estimates](https://www.epa.gov/system/files/documents/2026-03/420r26011.pdf#page=362) how much each production route adds to the cost of a gallon of jet fuel. The [public RD–AAF replication](../README.md) estimates what payment would make a plant producing alternative aviation fuel (AAF) and RD as profitable as a plant specializing in RD.

**The main difference is how the two analyses treat flexibility.** EPA recognizes that operating conditions influence yields and uses one product mix per route to calculate costs. We let the joint plant choose its most profitable mix each month. An incentive that makes joint production attractive can also lead the plant to supply less jet.

*We use US gallons and 2025 dollars, converting EPA’s 2024 dollars with the [annual CPI-U](https://www.govinfo.gov/content/pkg/FR-2026-07-30/html/2026-15342.htm) ratio 321.943/313.689. EPA’s 2026 cost estimates and our 2029–2048 simulations cover different market conditions.*

## 1. What can each refinery produce?

**Producing RD.** In [§10.1.2.4](https://www.epa.gov/system/files/documents/2026-03/420r26011.pdf#page=364), EPA uses UOP and Eni yields (Holmgren et al., 2007). Like our specialist, this plant leaves the jet-range molecules in the diesel stream. EPA notes that many operating plants already separate jet fuel.

**Recovering jet.** In §10.1.2.5, EPA distinguishes [distillation](https://www.epa.gov/system/files/documents/2026-03/420r26011.pdf#page=366), which recovers an estimated 20% of the RD stream as jet, from [hydrocracking](https://www.epa.gov/system/files/documents/2026-03/420r26011.pdf#page=367), which uses hydrogen and a catalyst to break longer molecules before separation. For hydrocracking, EPA draws on [El-Araby et al. (2020)](https://doi.org/10.1186/s42269-020-00425-6) and assumes 64% jet, 20% naphtha, 10% RD and 6% light hydrocarbons. It explains that operating conditions and catalyst choice can change those shares.

**Choosing the mix.** We use the National Renewable Energy Laboratory (NREL) study by Rosales Calderon et al. (2024). [Figure D-2](https://docs.nlr.gov/docs/fy24osti/87803.pdf#page=121) describes diesel recovery and [Figure D-3](https://docs.nlr.gov/docs/fy24osti/87803.pdf#page=122) describes jet recovery. The specialist stays at the highest diesel yield. The joint plant chooses among four temperatures from the authors’ [Aspen HYSYS simulations](../data/public_hysys_yields.csv).

### Output and hydrogen use per 100 kg of oil

| Plant or operating setting | RD (gal) | Jet (gal) | Naphtha (gal) | Jet share | Hydrogen (kg) |
|:---|---:|---:|---:|---:|---:|
| EPA · RD without jet separation | 26.91 | 0 | 1.44 | 0% | 3.24 |
| EPA · RD followed by distillation | 21.53 | 5.38 | 1.44 | 19.0% | 3.24 |
| EPA · RD followed by hydrocracking | 2.77 | 17.74 | 6.98 | 64.5% | 3.62 |
| Our RD specialist · 400°F | 29.40 | 0 | 0.004 | 0% | 3.88 |
| Our joint plant · 400°F | 13.77 | 16.04 | 0.004 | 53.8% | 3.88 |
| Our joint plant · 660°F | 11.19 | 16.63 | 1.70 | 56.3% | 4.26 |
| Our joint plant · 720°F | 7.65 | 16.05 | 5.22 | 55.5% | 4.82 |
| Our joint plant · 800°F | 4.91 | 11.15 | 11.18 | 40.9% | 5.24 |

*We combine separate EPA examples to illustrate a common batch. EPA’s hydrocracking yields come from a used-cooking-oil study. Our yields use soybean oil. Jet share is jet gallons divided by total jet, RD and naphtha gallons, excluding light gases.*

At 400°F, both plants use the same hydrogen and make the same amount of naphtha. Separating jet changes what they sell. Jet output peaks at 660°F. Further cracking shifts output toward lighter products. At 800°F, the plant makes roughly a gallon of naphtha for every gallon of jet.

<details>
<summary>How we put EPA’s yields and ours on the same basis</summary>

At [7.66 lb of soybean oil per gallon](../data/SOURCES.txt), 100 kg is 28.78 gallons. EPA’s Table 10.1.2.4-2 gives 93.5 gallons of RD and 5 gallons of naphtha per 100 gallons of vegetable oil. That gives 26.91 and 1.44 gallons respectively. We either separate 20% of that RD as jet or pass all of it through the hydrocracker. In the latter case we allow for EPA’s 3% volume expansion, apply the four output shares and add the 1.44 gallons of upstream naphtha once. Only the hydrocracker’s additional naphtha enters the comparison below.

EPA assumes 2,000 standard cubic feet of hydrogen per barrel of oil and another 250 per barrel of RD hydrocracked. We use 42 gallons per barrel and [192 standard cubic feet per pound of hydrogen](https://afdc.energy.gov/files/u/publication/TEDB_Ed_40.pdf#page=404). The replication converts product masses to gallons using [densities](../data/model_parameters.csv) of 780, 760 and 740 kg/m³ for RD, jet and naphtha, respectively. We calculate shares before rounding.

</details>

## 2. Where do the input costs and fuel prices come from?

| Input or product | EPA | Public replication |
|:---|:---|:---|
| Soybean oil, per lb | **43.1¢** without the Renewable Fuel Standard (RFS), **50.3¢** under the 2025 baseline and **67.7¢** in the 2026 control case. [Table 10.1.1.2-3](https://www.epa.gov/system/files/documents/2026-03/420r26011.pdf#page=354) | **42.6¢** in January 2029, falling to **34.4¢** in September 2036 and held there through 2048. [USDA Table 11](https://www.ers.usda.gov/media/20856/oce-2026-1.pdf#page=49) |
| Hydrogen, per lb | **$0.56** for [RD production](https://www.epa.gov/system/files/documents/2026-03/420r26011.pdf#page=363) and **$0.65** for the [additional hydrocracking step](https://www.epa.gov/system/files/documents/2026-03/420r26011.pdf#page=367) | **$0.80** for all settings, a rounded assumption based on [NREL Table G-3](https://docs.nlr.gov/docs/fy24osti/87803.pdf#page=136) |
| Fuel prices, per gallon | EPA uses wholesale prices from the U.S. Energy Information Administration (EIA) [Annual Energy Outlook 2025 (AEO)](https://www.epa.gov/system/files/documents/2026-03/420r26011.pdf#page=389) for 2026. Gasoline is **$2.24** and diesel **$2.34**. EPA calculates renewable jet production cost separately. | [EIA AEO 2026, Table 57](https://www.eia.gov/outlooks/aeo/supplement/excel/suptab_57.xlsx) provides wholesale gasoline, diesel and jet in three supply cases. Simulated prices average **$1.79, $2.50 and $2.40**, respectively. |
| Renewable naphtha, per gallon | **$1.65** reflecting low octane or **$4.76** if buyers attach additional value to renewable content. [Table 10.1.2.5.2-1](https://www.epa.gov/system/files/documents/2026-03/420r26011.pdf#page=367) | **$1.34** on average before support. We apply [75% of wholesale gasoline](naphtha-gasoline-proxy.md) in each month, rounding the ratio of EPA’s low valuation to its gasoline projection (73.9%). |

**Soybean oil.** Both analyses draw on the U.S. Department of Agriculture (USDA). EPA’s [no-RFS baseline](https://www.epa.gov/system/files/documents/2026-03/420r26011.pdf#page=353) adjusts the February 2025 USDA forecast for differences between USDA and EIA crude oil projections. Its [control case](https://www.epa.gov/system/files/documents/2026-03/420r26011.pdf#page=342) instead starts from the 2025 average. EPA estimates that an 84% increase in soybean oil demand for biofuels raises its price by about 34%.

We take [USDA’s February 2026 prices](../data/usda_soybean_oil_prices.csv) for each October–September marketing year and deflate them with the [AEO 2026 GDP price index](../data/aeo2026_gdp_price_index.csv). A 100 kg batch costs **$149.33 at EPA’s control price** and **$93.95 in our first month**. Oil costs affect whether each refinery breaks even. They cancel when comparing profits because both plants process the same amount.

**Hydrogen.** Both analyses use natural gas reforming. EPA draws on Duke Biofuels for hydrogen requirements and Meyers’ *Handbook of Petroleum Refining Processes* for production costs. NREL treats hydrogen as a purchased operating input and lists $0.791/lb. We use the rounded $0.80/lb as a 2025-dollar assumption. At EPA’s rates and quantities, hydrogen costs about **$3.97 per batch for RD and $4.51 including hydrocracking**. Our cost rises from **$6.83 to $9.24** across the four settings. Both the price and the amount consumed contribute to the gap.

**Fuel prices.** We estimate monthly movements from [EIA Gulf Coast spot prices](../data/historical_fuel_and_cpi.csv) and use [annual wholesale projections](../data/aeo2026_fuel_anchors.csv) for price levels. The means above cover 1,000 paths and 240 months. The engineering data are independent of EPA. The naphtha valuation explicitly draws on EPA.

## 3. How much investment does jet production require?

EPA asks what it costs to **add equipment** to an RD facility. We ask how much more it costs to **build a joint plant** than to build an RD specialist at the same intake. Dividing the investment charges by jet output gives a common unit, although the equipment and plant sizes still differ.

| Investment | Capacity used to cost the equipment | Capital outlay | Capital charge per jet gallon |
|:---|:---|---:|---:|
| EPA distillation column | About 220 million gal RD/year | $2.26 million | 0.57¢ |
| EPA hydrocracker and separation | About 220 million gal RD/year | $123.16 million | 10.37¢ |
| Replication, difference between new plants | 100 million gal soybean oil/year each | $20 million | 4.52¢ |

EPA scales [Mobil Oil’s estimate for a separation column](https://www.epa.gov/system/files/documents/2026-03/420r26011.pdf#page=365) and uses [Meyers for a single-stage hydrocracker](https://www.epa.gov/system/files/documents/2026-03/420r26011.pdf#page=366). It spreads annual capital charges over the jet gallons produced. Our $20 million is the approximate gap between the average new-build curves in NREL [Figure G-2](https://docs.nlr.gov/docs/fy24osti/87803.pdf#page=139) and [Figure G-3](https://docs.nlr.gov/docs/fy24osti/87803.pdf#page=140). NREL draws on several process technologies and industry estimates. Both designs include much of the same equipment.

[Experiment 3](../code/experiment_3_capital.R) tests $0–40 million. With no naphtha payment, the joint plant produces 16.04 jet gallons per batch. Discounting 20 years of output at 12% gives 442.75 million discounted jet gallons. Dividing $20 million by that volume gives the 4.52¢ investment increment.

## 4. What does it take to produce jet fuel?

**EPA calculates production costs.** Its soybean RD estimate includes feedstock, hydrogen, other operating expenses, capital recovery and fixed costs, less proceeds from naphtha and fuel gas. The hydrocracking example starts with a separate RD input price. We use that price to measure its extra cost.

| EPA route | RD starting value per gal | Cost per jet gal | Extra cost per jet gal |
|:---|---:|---:|---:|
| Simple separation | $6.11 | $6.15 | 4.41¢ |
| Hydrocracking, low naphtha value | $4.52 | $5.65 | $1.13 |
| Hydrocracking, high naphtha value | $4.52 | $4.68 | $0.16 |

**The replication calculates payments.** It starts with revenue from selling RD, AAF and naphtha at market prices and deducts soybean oil and hydrogen expenses. It excludes plant overhead and separate fuel gas revenue. The [four experiments](../output/table/support_summary.csv) ask how much support closes a specified gap.

| Question | Mean payment or premium per eligible gallon |
|:---|---:|
| [1. Cover operating costs](../code/experiment_1_break_even.R) with the same rate on RD and AAF | 61.82¢ for the specialist, 63.30¢ for the joint plant |
| [2. Match the specialist’s operating margin](../code/experiment_2_relative_support.R) with no RD or naphtha payment | 4.34¢ per AAF gallon |
| [3. Also recover the extra $20 million](../code/experiment_3_capital.R) | 8.85¢ per AAF gallon |
| [4. Delay AAF support by four years](../code/experiment_4_timing.R) and match operating margins over the full horizon | 7.31¢ per AAF gallon in eligible months |

EPA’s 4.41¢ for separation and our 4.34¢ for operating parity happen to be close. EPA calculates equipment, utility and fixed costs. Our figure reflects the value of the diesel sales the operator gives up, net of what it earns selling jet. A refinery can match its competitor’s operating margin while both still lose money.

## 5. Where operating flexibility changes the answer

EPA’s two hydrocracking cases give a direct test of how coproduct revenue matters. The plant produces 20 gallons of naphtha for every 64 gallons of jet. Each additional dollar per naphtha gallon reduces the cost assigned to jet by **31.25¢ per gallon**. This accounts for the roughly **97¢** fall in EPA’s jet cost between its two valuations.

We can calculate the same effect at any fixed setting by subtracting the specialist’s naphtha output from the joint plant’s and dividing by jet gallons. At 720°F we get **32.52¢**, close to EPA’s 31.25¢. At 400°F the effect is zero because the two plants sell the same amount of naphtha. At 800°F it is about a dollar.

In [Experiment 2](../output/table/relative_support_fuel_mix.csv), we let the operator choose the setting. Adding $1 per naphtha gallon to the market price leaves the joint plant at 400°F. At $2 it switches away in **69.1% of months**. The mean AAF premium falls from 4.34¢ to −23.1¢ per gallon, meaning the joint plant could give up some jet revenue and still match the specialist. Jet output falls from 16.04 to 12.66 gallons per batch, **a 21% decline**.

EPA’s calculation shows how higher coproduct revenue can lower the cost attributed to jet. Allowing the plant to respond adds a second effect. The same incentive can make joint production more profitable while encouraging the operator to produce less jet.

<details>
<summary>Source values, conversions and a direct check using EPA’s two naphtha prices</summary>

EPA reports its original estimates in **2024 dollars**. We use the unrounded conversion factor throughout.

- [Tables 10.1.2.4-3 and 10.1.2.4-5](https://www.epa.gov/system/files/documents/2026-03/420r26011.pdf#page=364) give $5.95 per RD gallon for the 2026 soybean control case, including $5.07 for oil at 66¢/lb. The adjacent text gives $4.64, which Table 10.1.2.4-5 lists under “Low Price 2025.” We use the control-case tables. EPA’s separate [hydrocracking example](https://www.epa.gov/system/files/documents/2026-03/420r26011.pdf#page=367) uses RD at $4.40 and jet costs of $5.505 and $4.557 per gallon.
- EPA quotes hydrogen at $2.82 and $3.32 per 1,000 standard cubic feet. Multiply each by 192/1,000 and the CPI-U ratio for dollars per pound. The distillation and hydrocracking investments are $2.2 million and $120 million, with capital charges of 0.56¢ and 10.1¢ per jet gallon.
- For oil we multiply the price per pound by 220.46 lb per batch. The [replication’s discounted average](../code/refinery.R) is 36.88¢/lb in 2025 dollars, or $81.30 per batch and $2.77 per specialist RD gallon. All calculations use unrounded inputs.
- EPA’s $1.61 and $4.64 per naphtha gallon become $1.65 and $4.76. The 73.9% share is $1.61 divided by EPA’s $2.18 wholesale gasoline projection, both in 2024 dollars.

**Illustration using the two EPA valuations directly.** Replace the entire naphtha price at both plants with each converted price, keep the diesel and jet paths fixed, and add no naphtha payment. At $1.65 the joint plant chooses 400°F throughout and requires $0.043 per jet gallon for parity. At $4.76 it chooses 800°F throughout and the signed premium is −$1.606. Holding the plant at 400°F gives $0.043 in either case. Holding the high value above the average simulated diesel price for 20 years is an extreme assumption. We use it only to illustrate the incentive to switch.

Run from the repository root in a fresh R session with the default wholesale prices.

```r
source("code/estimate_and_simulate_prices.R")
source("code/load_hysys.R")
for (price in c(1.61, 4.64) * 321.943 / 313.689) {
  sim$prices$naphtha[] <- price
  source("code/refinery.R")
  fixed <- colSums((model$specialized - model$joint[[model$fixed]]) * discount) /
           sum(discount) / q$aaf[model$fixed]
  z <- solve_support(model)
  print(c(price = price, fixed = mean(fixed), flexible = mean(z$rate),
          away = mean(z$away_from_fixed_share), jet = mean(z$mean_aaf_gal)))
}
```

</details>
