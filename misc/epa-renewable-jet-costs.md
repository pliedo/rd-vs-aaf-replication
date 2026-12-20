# How does the value of naphtha affect the cost of making renewable jet fuel?

A refinery that produces jet fuel also sells diesel and naphtha. If buyers pay more for naphtha, the refinery can recover more of its costs from those sales. In its [2026 Renewable Fuel Standard Regulatory Impact Analysis, §10.1.2.5](https://www.epa.gov/system/files/documents/2026-03/420r26011.pdf#page=365), the U.S. Environmental Protection Agency (EPA) estimates that the extra cost of making jet fuel by hydrocracking falls from about **$1.10 to $0.15 per jet gallon** across its two naphtha valuations. It holds the quantities of each product fixed.

What if the refinery can also choose how much of each fuel to make? In [Experiment 2](../code/experiment_2_relative_support.R), a sufficiently high payment for naphtha lets the joint plant match the diesel plant’s earnings with less support per jet gallon, even as **jet output falls by 21%**. The difference comes from how the refinery operates.

## From renewable diesel to jet fuel

The starting point in [§10.1.2.4](https://www.epa.gov/system/files/documents/2026-03/420r26011.pdf#page=362) is a plant that treats oils with hydrogen and sells the diesel and jet-range molecules together as renewable diesel (RD). For every 100 gallons of vegetable oil, EPA assumes 93.5 gallons of RD, 5 of naphtha and 9 of light fuel gas. Soybean oil accounts for $5.07 of the $5.95 per RD gallon in EPA’s 2026 control case. The estimate includes hydrogen, other operating expenses, fixed costs and capital recovery, less proceeds from naphtha and fuel gas.

EPA considers two ways to recover jet fuel from this stream. Its estimates below are in **2024 dollars**.

| Route | How the plant makes jet fuel | Investment in added equipment | Extra cost per jet gallon |
|:---|:---|---:|---:|
| [Distillation, §10.1.2.5.1](https://www.epa.gov/system/files/documents/2026-03/420r26011.pdf#page=366) | Separate molecules already in the jet boiling range. EPA recovers 20% of the RD stream as jet. | $2.2 million | 4.3¢ |
| [Hydrocracking, §10.1.2.5.2](https://www.epa.gov/system/files/documents/2026-03/420r26011.pdf#page=367) | Use hydrogen and a catalyst to split longer molecules, then separate the products. EPA assumes 64% jet, 20% naphtha, 10% RD and 6% light hydrocarbons. | $120 million | About 15¢ to $1.10 |

Distillation raises the soybean-based RD cost from $5.95 to about $5.99 per gallon. Hydrocracking recovers more jet but also produces more light products. EPA illustrates this route with yields from a used-cooking-oil study and allows for 3% volume expansion. It recognizes that catalysts and operating conditions can change yields, then uses one mix for both valuations.

## Why the extra cost falls by almost a dollar

In [Table 10.1.2.5.2-1](https://www.epa.gov/system/files/documents/2026-03/420r26011.pdf#page=367), EPA charges the hydrocracker $4.40 per gallon for the incoming RD. It deducts revenue from the other products and divides the remaining cost by jet gallons. The low case discounts naphtha for its expected low octane. The high case allows buyers to pay more for its renewable content.

| EPA case | Value per naphtha gallon | Naphtha revenue per jet gallon | Net cost per jet gallon | Extra cost over $4.40 RD |
|:---|---:|---:|---:|---:|
| Low | $1.61 | $0.504 | $5.505 | $1.105 |
| High | $4.64 | $1.451 | $4.557 | $0.157 |

For every 64 gallons of jet, EPA obtains 20 gallons of naphtha. An extra dollar per naphtha gallon therefore reduces the cost assigned to each jet gallon by **20 ÷ 64 = 31.25¢**. Raising naphtha’s value by $3.03 explains about 95¢ of cost relief even though jet output stays the same.

> **Reading the EPA tables.** The [RD discussion and tables](https://www.epa.gov/system/files/documents/2026-03/420r26011.pdf#page=364) contain different numbers. The prose gives $4.64, while Table 10.1.2.4-3 reports $5.95 and its rounded per-gallon entries sum to $5.94. Table 10.1.2.4-5 lists $5.95 for the soybean control case and $4.64 under “Low Price 2025” for 2026. The hydrocracking calculation uses its own $4.40 input. Subtracting $5.95 from its jet costs would mix cases.

## What the joint refinery can change

The [National Renewable Energy Laboratory (NREL) report by Rosales Calderon et al. (2024), Appendix D.3, Figures D-2 and D-3](https://docs.nlr.gov/docs/fy24osti/87803.pdf#page=121) shows how output changes as the refinery converts more of the heavier molecules. We use four points along the jet recovery curve. Each row below starts with **100 kg of soybean oil**. The RD specialist stays at 400°F and produces 29.40 gallons of RD, 0.004 gallons of naphtha and no jet. The joint plant chooses a setting each month after observing prices and payments.

| Joint setting | Jet (gal) | RD (gal) | Naphtha (gal) | Jet share | Naphtha share | Hydrogen (kg) |
|---:|---:|---:|---:|---:|---:|---:|
| 400°F | 16.04 | 13.77 | 0.004 | 53.8% | <0.1% | 3.875 |
| 660°F | 16.63 | 11.19 | 1.70 | 56.3% | 5.8% | 4.258 |
| 720°F | 16.05 | 7.65 | 5.22 | 55.5% | 18.1% | 4.815 |
| 800°F | 11.15 | 4.91 | 11.18 | 40.9% | 41.0% | 5.240 |

*Shares use the combined gallons of jet, RD and naphtha from the [Aspen HYSYS mass balances](../data/public_hysys_yields.csv) and [product densities](../data/model_parameters.csv). EPA starts with an RD stream and includes light hydrocarbons in its product mix. The denominators differ.*

**Jet output peaks at 660°F.** Cracking more severely eventually breaks some jet-range molecules into lighter products. From 660°F to 800°F, the plant gains 9.48 gallons of naphtha while giving up 5.48 gallons of jet and 6.28 gallons of RD. Moving to 800°F pays only if the additional naphtha revenue covers the forgone sales and the extra hydrogen.

## When does paying for naphtha change the fuel mix?

We value renewable naphtha at [75% of wholesale gasoline](naphtha-gasoline-proxy.md) before additional support. The share rounds the ratio of EPA’s $1.61 low case to its separate [2026 wholesale gasoline projection of $2.18](https://www.epa.gov/system/files/documents/2026-03/420r26011.pdf#page=389). We use the low case because the experiment values policy payments separately.

Experiment 2 adds the same payment per gallon of naphtha at both plants. On each price path we solve for the payment per gallon of alternative aviation fuel (AAF) that lets the joint plant match the specialist’s discounted operating margin. RD support is zero. This **parity premium** measures what the joint plant needs to earn relative to its alternative. EPA measures the cost of producing a gallon of jet.

| Extra payment per naphtha gallon | Mean AAF parity premium | Months away from 400°F | Jet gal per batch | Naphtha gal per batch |
|---:|---:|---:|---:|---:|
| $0 | 4.34¢ | 0% | 16.04 | 0.004 |
| $1 | 4.34¢ | 0% | 16.04 | 0.004 |
| $2 | −23.1¢ | 69.1% | 12.66 | 7.72 |

*Means across [1,000 paths](../output/table/support_summary.csv) in 2025 dollars. [Output and setting choices](../output/table/relative_support_fuel_mix.csv) are evaluated at each path’s parity premium over 240 months.*

At 400°F, the two plants use the same hydrogen and produce the same small amount of naphtha. A higher payment on those gallons benefits them equally. At $2, the joint plant often earns more by shifting production toward naphtha. The negative premium means that, on average, it could give up 23.1¢ per jet gallon and still match the specialist. **The plant needs less support per jet gallon to compete, but it supplies less jet.**

<details>
<summary>What if both plants receive EPA’s two naphtha prices directly?</summary>

As a separate illustration, replace the entire naphtha price on every path with each EPA value, converted to 2025 dollars using the [annual CPI-U](https://www.govinfo.gov/content/pkg/FR-2026-07-30/html/2026-15342.htm). Keep diesel and jet paths unchanged and add no naphtha payment.

| Fixed naphtha price (2025 $/gal) | AAF premium if held at 400°F | AAF premium with flexibility | Setting chosen at parity | Jet gal per batch |
|---:|---:|---:|---:|---:|
| $1.65 | $0.043 | $0.043 | 400°F throughout | 16.04 |
| $4.76 | $0.043 | −$1.606 | 800°F throughout | 11.15 |

This deliberately holds a single valuation constant for 20 years. At the high value, naphtha earns considerably more than the average simulated wholesale diesel price ($2.50/gal). It isolates the effect of allowing the plant to change its mix. EPA’s high case includes possible renewable value and is an extreme assumption for a long-run commodity price.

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

## How much does the soybean oil cost?

EPA’s [2026 feedstock table](https://www.epa.gov/system/files/documents/2026-03/420r26011.pdf#page=354) distinguishes three prices in 2024 dollars. **Which price applies depends on the policy question.**

- **42¢/lb without the Renewable Fuel Standard (RFS).** EPA starts with the February 2025 USDA projections, converts them to 2024 dollars and [adjusts for the different crude oil prices assumed by USDA and EIA](https://www.epa.gov/system/files/documents/2026-03/420r26011.pdf#page=353).
- **49¢/lb under the 2025 baseline.** EPA holds the 2025 average price fixed.
- **66¢/lb in the 2026 control case.** EPA projects that biofuel producers will use 84% more soybean oil than in 2025. Applying the [demand and price relationship in §9.3](https://www.epa.gov/system/files/documents/2026-03/420r26011.pdf#page=342) raises the price by about 34% from 49¢. This is the price behind the **$5.07 of soybean oil per RD gallon** in §10.1.2.4.

We use the [February 2026 USDA projections, Table 11](https://www.ers.usda.gov/media/20856/oce-2026-1.pdf#page=49), directly. The [replication](../code/refinery.R) assigns each [nominal price](../data/usda_soybean_oil_prices.csv) to its October–September marketing year. We convert it to 2025 dollars by multiplying by the [AEO 2026 baseline GDP price index](../data/aeo2026_gdp_price_index.csv) for 2025 divided by the index for the calendar year of purchase. All fuel price paths face the same soybean oil price. We hold the September 2036 real price constant through December 2048.

| Replication period | 2025 cents per lb | Cost per 100 kg of oil | Oil cost per specialist RD gallon |
|:---|---:|---:|---:|
| January 2029 | 42.62¢ | $93.95 | $3.20 |
| September 2036 onward | 34.40¢ | $75.83 | $2.58 |
| Discounted average over 240 months | 36.88¢ | $81.30 | $2.77 |

Each batch uses 220.46 lb of oil and the specialist produces 29.40 gallons of RD. The last row weights monthly costs at the study’s 12% annual discount rate. EPA’s 66¢/lb is about 67.74¢/lb in 2025 dollars. Applying that price to the same batch would cost **$149.33**. This illustration holds the quantity fixed. The EPA policy case and the USDA path cover different years.

Soybean oil matters for [whether each plant covers its costs](../code/experiment_1_break_even.R). In Experiment 2, both plants buy the same 100 kg each month at the same price. Subtracting one margin from the other cancels the oil bill. Hydrogen use and product sales can differ across settings, so those differences remain.

## How do hydrogen and capital costs compare?

**Hydrogen.** EPA estimates the cost of producing hydrogen from natural gas by steam methane reforming. The RD plant uses about 2,000 standard cubic feet (scf) per barrel of oil. The hydrocracker uses an additional 250 scf per barrel of incoming RD. The two stages have different input streams and EPA assigns them different hydrogen prices.

| Input | Price as reported | Approximate 2025 dollars per lb of hydrogen |
|:---|---:|---:|
| [EPA RD plant, Table 10.1.2.4-1](https://www.epa.gov/system/files/documents/2026-03/420r26011.pdf#page=363) | $2.82 per 1,000 scf (2024) | $0.56 |
| [EPA hydrocracker, Table 10.1.2.5.2-1](https://www.epa.gov/system/files/documents/2026-03/420r26011.pdf#page=367) | $3.32 per 1,000 scf (2024) | $0.65 |
| [Replication](../data/model_parameters.csv), based on [NREL Table G-3](https://docs.nlr.gov/docs/fy24osti/87803.pdf#page=136) | $0.791/lb in NREL | $0.80 assumed |

We convert EPA’s prices using [192 scf per pound](https://afdc.energy.gov/files/u/publication/TEDB_Ed_40.pdf#page=404) and the CPI-U ratio 321.943/313.689. The replication uses one rounded price for the full process. We count soybean oil and hydrogen as operating costs and omit separate fuel gas revenue and plant overhead. Hydrogen expense rises from $6.83 per batch at 400°F to $9.24 at 800°F. A higher hydrogen price therefore makes the more severe settings less attractive.

**Capital.** EPA prices a hydrocracker with separation equipment at 14,400 barrels of RD per day. Of the $120 million investment, EPA charges $13.2 million per year to production, or **10.1¢ per jet gallon**. That charge is already included in both hydrocracking cases.

[Experiment 3](../code/experiment_3_capital.R) compares building two complete plants that each process 100 million gallons of soybean oil per year. The approximate gap between the average new-build curves in NREL [Figure G-2](https://docs.nlr.gov/docs/fy24osti/87803.pdf#page=139) and [Figure G-3](https://docs.nlr.gov/docs/fy24osti/87803.pdf#page=140) motivates a **$20 million** incremental investment. We treat it as a rounded 2025-dollar assumption and test $0–40 million. Both designs include much of the same equipment, so the difference in their costs need not equal the cost of installing a hydrocracker at an existing plant.

With no naphtha payment, the joint plant produces 16.04 jet gallons per batch. At 12% annual discounting over 20 years, this gives 442.75 million discounted jet gallons. Recovering $20 million adds **4.52¢ per jet gallon**, raising the mean AAF premium from **4.34¢ to 8.85¢** using unrounded values. EPA’s 10.1¢ charge and this 4.52¢ increment reflect different equipment, throughput and capital recovery assumptions.
