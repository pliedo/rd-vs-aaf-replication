# Rebuild misc/naphtha-gasoline-proxy.md and its two plots from the repository root:
# Rscript --vanilla code/naphtha_gasoline_proxy.R [output_directory]
# An optional directory holds a standalone copy of the note and its figure/ folder.
# This exercise leaves the Brent-based simulated prices and experiments unchanged.

# 1. Match the two Quality Bank series and three EIA series by month.
args <- if (interactive()) character() else commandArgs(trailingOnly = TRUE)
if (length(args) > 1L) stop("Supply at most one output directory.")
out <- file.path(if (length(args)) args[1] else "output", "figure")
note_dir <- if (length(args)) args[1] else "misc"
figure_url <- if (length(args)) "figure" else "../output/figure"
root <- if (length(args)) "https://github.com/pliedo/rd-vs-aaf-replication/blob/main" else ".."
dir.create(note_dir, recursive = TRUE, showWarnings = FALSE)
dir.create(out, recursive = TRUE, showWarnings = FALSE)

params <- read.csv("data/model_parameters.csv")
base_cpi <- params$value[params$parameter == "cpi_u_2025"]
h <- read.csv("data/historical_fuel_and_cpi.csv")
h <- h[order(h$month), ]
date <- as.Date(h$month)
stopifnot(identical(date, seq(as.Date("2006-06-01"), as.Date("2025-09-01"), by = "month")),
          length(base_cpi) == 1L, all(is.finite(as.matrix(h[-1]))), all(h[-1] > 0))
year <- as.integer(format(date, "%Y"))
month <- as.integer(format(date, "%m"))
defl <- base_cpi / h$cpi_u_nsa
n <- defl * h$naphtha_nominal_usd_per_gal
g <- defl * h$qb_gasoline_nominal_usd_per_gal
b <- defl * h$brent_nominal_usd_per_gal
fuels <- data.frame(Gasoline = g, Jet = defl * h$jet_nominal_usd_per_gal,
                    Diesel = defl * h$diesel_nominal_usd_per_gal,
                    EIA_gasoline = defl * h$gasoline_nominal_usd_per_gal)

# 2. Average the monthly ratios and gaps. Brent is quoted per gallon in the input.
share <- 100 * n / g
gap <- g - n
series <- data.frame(gasoline = g, heavy = n, share, gap, gas_brent = g-b, heavy_brent = n-b)
period <- cut(year, c(2005, 2015, 2021, 2023, 2025),
              labels = c("Jun 2006–2015", "2016–2021", "2022–2023", "2024–Sep 2025"))
avg <- aggregate(series, list(period = period), mean)
annual <- aggregate(series, list(year = year), mean)
rownames(annual) <- annual$year
stopifnot(isTRUE(all.equal(gap, (g-b) - (n-b))))
print(annual, digits = 5)
recent <- year >= 2016
season <- tapply(gap[recent], month[recent], mean)

# 3. Restrict prices to 2016 onward before taking differences. There are
# 117 real monthly levels and 116 log changes for every comparison.
a <- n[recent]
compare_fuel <- function(x) {
  z <- x[recent]
  c(level = cor(a, z), change = cor(diff(log(a)), diff(log(z))),
    ratio_sd_pp = sd(100 * a / z))
}
stats <- t(vapply(fuels, compare_fuel, numeric(3)))
print(stats, digits = 5)

# Fit both rules on the same 72 months. Evaluate them at the same observed
# prices over the next 45 months. The target here is conventional heavy naphtha.
train <- recent & year <= 2021
test <- year >= 2022
stopifnot(sum(train) == 72L, sum(test) == 45L, !any(train & test))
ratio <- mean(n[train] / g[train])
deduction <- mean(gap[train])
mae <- function(x) mean(abs(x[test] - n[test]))
errors <- c(parity = mae(g), fixed = mae(g - deduction),
            proportional = mae(g * ratio), Brent = mae(b))
print(errors, digits = 5)

# 4. EPA-420-R-26-011, Tables 10.1.2.5.2-1 and 10.2.1.1-1, both 2024 USD/gal.
# Apply one factor directly to wholesale gasoline. No extra heavy-grade discount.
epa_low <- 1.61
epa_high <- 4.64
epa_gas <- 2.18
chosen <- 0.75
heavy_share <- mean(n[recent] / g[recent])
wholesale <- read.csv("data/aeo2026_wholesale_gasoline.csv")
stopifnot(identical(wholesale$year, 2029:2048), all(is.finite(as.matrix(wholesale))),
          all(wholesale$high_ogs > 0), all(wholesale$high_ogs < wholesale$baseline),
          all(wholesale$baseline < wholesale$low_ogs))
prices <- as.matrix(wholesale[c("high_ogs", "baseline", "low_ogs")])
scenarios <- c("High oil and gas supply", "Counterfactual baseline", "Low oil and gas supply")
sensitivity <- c(0.65, chosen, 0.85)
proxy <- prices * chosen
print(data.frame(year = wholesale$year, proxy))
print(sapply(setNames(sensitivity, paste0(100 * sensitivity, "%")),
             function(s) colMeans(prices * s)))

# 5. Draw monthly histories with separate annual means, including partial years.
extreme_date <- function(i) paste(month.abb[month[i]], year[i])
x <- year+(month-0.5)/12
ink <- "#172E47"
muted <- "#465E72"
draw <- function(y, pct) {
  file <- if (pct) "heavy_naphtha_share.png" else "heavy_naphtha_gap.png"
  accent <- if (pct) "#208480" else "#BA5934"
  monthly <- if (pct) "#51A7A2" else "#DA8B63"
  ticks <- if (pct) seq(60,110,10) else seq(-0.25,1.5,0.25)
  labels <- if (pct) paste0(ticks,"%") else sprintf("%.2f",ticks)
  extrema <- if (pct) which.min(y) else which.max(y)
  title <- if (pct) "Heavy naphtha as a share of gasoline" else "Gasoline minus heavy naphtha"
  unit <- if (pct) "Percent of the gasoline price" else "2025 US dollars per gallon"
  png(file.path(out,file), width=2040, height=790, res=180, pointsize=12, bg="white")
  on.exit(dev.off())
  par(mar=c(2.7,4.25,4.4,1.25), family="sans", xaxs="i", yaxs="i", lend="butt")
  plot.new()
  plot.window(c(2006.25,2026.05), if (pct) c(56,111) else c(-0.32,1.56))
  abline(h=ticks, col="#D8E1E8", lwd=0.9)
  abline(h=if (pct) 100 else 0, lwd=1.3, col="#899AA8", lty=2)
  axis(2, at=ticks, labels=labels, tick=FALSE, las=1, mgp=c(0,.47,0), col.axis=muted, cex.axis=.94)
  yy <- c(seq(2006,2024,2), 2025)
  axis(1, at=yy+.5, labels=yy, tick=FALSE, mgp=c(0,.58,0), col.axis=muted)
  abline(v=2015.25,lty=3,lwd=1.4,col="#8A9CAB")
  lines(x,y,lwd=1.85,col=monthly)
  for (yr in unique(year)) {
    take <- year==yr
    segments(min(x[take])-.024,mean(y[take]),max(x[take])+.024,mean(y[take]),col=ink,lwd=3.6)
  }
  par(xpd=NA)
  mtext(title,side=3,line=2.42,adj=0,cex=1.34,col=ink,font=2)
  mtext(unit,side=3,line=.72,adj=0,cex=.99,col=muted)
  legend("topright",inset=c(0,-.218),horiz=TRUE,legend=c("Monthly","Annual mean"),
         col=c(monthly,ink),text.col=ink,lwd=c(2,3.6),bty="n",cex=.98,seg.len=2)
  text(2015.05,if (pct) 61 else 1.34,"Apr 2015",adj=1,col=muted,cex=.85,font=2)
  text(2015.05,if (pct) 57 else 1.2,"Tariff adopts barge quote",adj=1,col=muted,cex=.85)
  points(x[extrema],y[extrema],pch=21,bg=accent,col="white",cex=1.22,lwd=1.1)
  value <- if (pct) sprintf("%.1f%%", y[extrema]) else sprintf("$%.2f", y[extrema])
  tag <- paste0(extreme_date(extrema), "   ", value)
  text(x[extrema]-.22,y[extrema],tag,adj=1,col=ink,font=2,cex=.94)
}
draw(share,TRUE)
draw(gap,FALSE)


# 5b. A companion SVG makes changes across periods easier to see on GitHub.
# The monthly curve remains visible, while annual means are connected.
write_trend_svg <- function(vals, pct) {
  W <- 1160; H <- 540; L <- 84; R <- 37; T <- 104; B <- 72
  low <- if (pct) 55 else -0.3
  high <- if (pct) 110 else 1.55
  xx <- function(yr) L + (yr - 2006) / 20 * (W-L-R)
  yy <- function(value) T + (high - value) / (high-low) * (H-T-B)
  f <- function(z) sprintf("%.1f", z)
  line <- character()
  add <- function(s) line <<- c(line, s)
  add(sprintf('<svg xmlns="http://www.w3.org/2000/svg" width="%s" height="%s" viewBox="0 0 %s %s">', W,H,W,H))
  add(sprintf('<rect width="%s" height="%s" fill="white"/>',W,H))
  add(sprintf('<text x="%s" y="37" font-size="24" font-family="Arial, sans-serif" fill="#17304A" font-weight="700">%s</text>',
              L, if (pct) "Heavy naphtha as a percentage of gasoline" else "Gasoline minus heavy naphtha"))
  add(sprintf('<text x="%s" y="62" font-size="14" font-family="Arial, sans-serif" fill="#607080">%s</text>',
              L, if (pct) "Monthly observations and annual means, 2006–2025" else "Monthly observations and annual means · 2025 US dollars per gallon"))
  starts <- c(2006,2016,2022,2024); ends <- c(2015,2021,2023,2025)
  shades <- c("#EFF5FA","#EDF8F5","#FFF1EA","#F3F0FA")
  for (i in seq_along(starts)) {
    x1 <- xx(starts[i]); x2 <- xx(ends[i]+1)
    add(sprintf('<rect x="%s" y="%s" width="%s" height="%s" fill="%s"/>',f(x1),T,f(x2-x1),H-T-B,shades[i]))
    add(sprintf('<text x="%s" y="87" text-anchor="middle" fill="#526479" font-family="Arial, sans-serif" font-size="12" font-weight="600">%s–%s</text>',f((x1+x2)/2),starts[i],substring(as.character(ends[i]),3)))
  }
  ticks <- if(pct) seq(60,110,10) else seq(-.25,1.5,.25)
  for (tick in ticks) {
    y0 <- yy(tick)
    add(sprintf('<line x1="%s" y1="%s" x2="%s" y2="%s" stroke="#D9E0E7"/>',L,f(y0),W-R,f(y0)))
    label <- if(pct) sprintf("%.0f%%",tick) else if(tick<0) sprintf("−$%.2f",abs(tick)) else sprintf("$%.2f",tick)
    add(sprintf('<text x="%s" y="%s" text-anchor="end" fill="#56687A" font-size="13" font-family="Arial, sans-serif">%s</text>', L-12,f(y0+5),label))
  }
  xmon <- xx(year + (month-.5)/12)
  monthly_points <- paste(sprintf("%s,%s",f(xmon),f(yy(vals))),collapse=" ")
  add(sprintf('<polyline points="%s" fill="none" stroke="%s" stroke-width="1.8" stroke-linejoin="round" opacity=".83"/>',
              monthly_points, if(pct) "#6CBEB7" else "#E5A47E"))
  years <- unique(year)
  avg_val <- vapply(years,function(yr) mean(vals[year==yr]),numeric(1))
  xannual <- xx(years+.5); yannual <- yy(avg_val)
  add(sprintf('<polyline points="%s" fill="none" stroke="#163C5F" stroke-width="3.7" stroke-linejoin="round"/>',
              paste(sprintf("%s,%s",f(xannual),f(yannual)),collapse=" ")))
  for(i in seq_along(years)) add(sprintf('<circle cx="%s" cy="%s" r="3" fill="#163C5F"/>',f(xannual[i]),f(yannual[i])))
  add(sprintf('<line x1="%s" y1="%s" x2="%s" y2="%s" stroke="#64748B" stroke-dasharray="5,4" stroke-width="1.2"/>',
              f(xx(2015.25)),T,f(xx(2015.25)),H-B))
  for (yr in c(seq(2006,2024,2),2025))
    add(sprintf('<text x="%s" y="%s" text-anchor="middle" fill="#536579" font-size="13" font-family="Arial, sans-serif">%s</text>', f(xx(yr+.5)),H-B+29,yr))
  ix <- if(pct) which.min(vals) else which.max(vals)
  add(sprintf('<circle cx="%s" cy="%s" r="5" fill="#C95C45" stroke="white" stroke-width="1.6"/>',f(xmon[ix]),f(yy(vals[ix]))))
  tag <- sprintf("%s %s: %s",month.abb[month[ix]],year[ix],if(pct) sprintf("%.1f%%",vals[ix]) else sprintf("$%.2f",vals[ix]))
  add(sprintf('<text x="%s" y="%s" text-anchor="%s" fill="#9F3D2E" font-family="Arial, sans-serif" font-size="13" font-weight="700">%s</text>',
              f(pmin(W-R-100,pmax(L+70,xmon[ix]+if(xmon[ix]>750) -15 else 15))),f(yy(vals[ix])-13),
              if(xmon[ix]>750) "end" else "start",tag))
  add(sprintf('<line x1="%s" y1="%s" x2="%s" y2="%s" stroke="%s" stroke-width="2.3"/>',
              L,H-29,L+40,H-29,if(pct) "#6CBEB7" else "#E5A47E"))
  add(sprintf('<text x="%s" y="%s" font-family="Arial, sans-serif" font-size="13" fill="#536579">Monthly</text>',L+47,H-24))
  add(sprintf('<line x1="%s" y1="%s" x2="%s" y2="%s" stroke="#163C5F" stroke-width="4"/>',L+145,H-29,L+192,H-29))
  add(sprintf('<text x="%s" y="%s" font-family="Arial, sans-serif" font-size="13" fill="#536579">Annual average (connected)</text>',L+199,H-24))
  add(sprintf('<text x="%s" y="%s" text-anchor="end" font-family="Arial, sans-serif" font-size="12" fill="#6A7787">Apr 2015: quotation change</text>',W-R,H-24))
  add("</svg>")
  writeLines(enc2utf8(line),file.path(out,if(pct) "heavy_naphtha_share.svg" else "heavy_naphtha_gap.svg"),useBytes=TRUE)
}
write_trend_svg(share,TRUE)
write_trend_svg(gap,FALSE)

# 6. Rebuild the explanatory Markdown from this single maintained source.
# The summary statistics and charts above can be recomputed independently.
note <- "# Valuing renewable naphtha from wholesale gasoline prices\n\n## Why gasoline might be a useful benchmark\n\nHEFA production yields renewable diesel, jet fuel, and a lighter liquid coproduct: renewable naphtha. Unlike finished gasoline, naphtha is an intermediate product. Conventional heavy naphtha is commonly reformed into high-octane gasoline components, whereas HEFA naphtha is predominantly paraffinic and has relatively low octane. Its value therefore depends on where it can be blended or upgraded, rather than being equivalent to gasoline. [EIA's octane study](https://www.eia.gov/analysis/octanestudy/pdf/octane_study.pdf) discusses refinery blending components; [NREL](https://www.nrel.gov/docs/fy23osti/83755.pdf#page=5) describes renewable naphtha's low-octane properties.\n\nWe examine whether a percentage of gasoline can approximate renewable naphtha's commodity value. It would let us use the **same AEO 2026 oil-and-gas supply cases** as the diesel and jet fuel projections, rather than introducing a separate naphtha forecast. The historical evidence comes from *conventional heavy naphtha*, which has a longer publicly accessible price history; we use EPA's renewable naphtha valuation to account for its different properties. This is an alternative to the **Brent anchors currently used in the four experiments**, not a change to those experiments.\n\n## How did naphtha prices move relative to gasoline?\n\nThe Trans Alaska Pipeline System Quality Bank filings provide **232 matched monthly prices**, June 2006–September 2025, for U.S. Gulf Coast heavy naphtha and regular gasoline. Both are **Platts assessments**. Platts (part of S&P Global Commodity Insights) is a commodity price reporting agency that assesses prices under specified quality, location, and delivery conditions using market information such as trades, bids, and offers. We extract the observations from publicly available [2016](https://static.conocophillips.com/files/resources/cptai-qb-21-11-0.pdf#page=4) and [2026](https://static.conocophillips.com/files/resources/cptai-ferc-qb-tar-21270.pdf#page=30) tariff exhibits.\n\n![Monthly heavy naphtha prices relative to gasoline, with connected annual averages](../output/figure/heavy_naphtha_share.svg)\n\n![Monthly gasoline minus heavy naphtha spreads in 2025 dollars, with connected annual averages](../output/figure/heavy_naphtha_gap.svg)\n\nThe thin lines represent monthly prices; the darker lines connect annual averages to show the changes across years. The shaded periods correspond to the discussion below. For the first chart, we average the **monthly ratios**; for the second, we average the **monthly gasoline-minus-naphtha gaps**, deflated with CPI-U to 2025 dollars. The partial years 2006 and 2025 include only available months.\n\n| Period | Heavy naphtha / gasoline | Gasoline minus heavy naphtha (2025 $/gal) |\n|:--|--:|--:|\n| June 2006–2015 | **94.9%** | **$0.17** |\n| 2016–2021 | **86.8%** | **$0.27** |\n| 2022–2023 | **74.8%** | **$0.76** |\n| 2024–September 2025 | **82.6%** | **$0.39** |\n\n**2006–2015: the prices were relatively close.** Heavy naphtha averaged roughly 95% of gasoline's price, with occasional months above parity. Both moved closely with crude oil. The growing supply of light shale crude plausibly increased the availability of light refinery streams, including naphtha. An important measurement qualification is that the tariff adopted a **barge quotation in April 2015**; some of the change across 2015 reflects a different delivery basis, not necessarily a change in the market alone. [EIA](https://www.eia.gov/analysis/octanestudy/pdf/octane_study.pdf); [tariff methodology](https://static.conocophillips.com/files/resources/cptai-qb-21-11-0.pdf#page=24).\n\n**2016–2021: a persistent discount emerged.** Gasoline remained around **34¢/gal above Brent** on average in both the earlier and this period, while heavy naphtha's average premium to Brent fell from **17¢ to 6¢/gal**. Heavy naphtha thus traded at about **87% of gasoline**. The larger supply of light hydrocarbon feedstocks is consistent with this movement, although these comparisons alone cannot establish its cause. The discount was not uniform: it narrowed in 2018 and widened again by 2019–2021.\n\n**2022–2023: gasoline pulled sharply ahead.** During the period of constrained refining capacity and disrupted petroleum trade, gasoline averaged **60¢ above Brent**, whereas heavy naphtha averaged **16¢ below Brent**. The real gasoline–naphtha gap reached **$1.46/gal in June 2022**. Naphtha averaged only **75% of gasoline** across these two years. The exceptional refining margins help explain why applying the pre-2022 relationship mechanically would be unreliable. [EIA on refining margins](https://www.eia.gov/todayinenergy/detail.php?id=62624).\n\n**2024–September 2025: the gap narrowed, but did not disappear.** In 2024, gasoline declined roughly **33¢/gal** from the 2023 annual average, while naphtha declined only **1¢**. The gap returned to about **38¢/gal in 2024** and **40¢/gal through September 2025**, as [gasoline margins eased](https://www.eia.gov/todayinenergy/detail.php?id=64164). Seasonality also matters: since 2016 the average gap was around **25¢ in January versus 51¢ in June**, consistent with stronger summer gasoline blending requirements. [EIA](https://www.eia.gov/finance/markets/products/prices.php).\n\nThese developments are interpretations of observed co-movements, not causal estimates. They also show why a single discount calculated over the entire 2006–2025 sample would conceal meaningful changes in relative value.\n\n## Why gasoline rather than jet fuel or diesel?\n\nWe compare the same **117 months, January 2016–September 2025**, beginning after the quotation change. Gasoline is the closest of the three price benchmarks both in monthly movements and in the stability of its price ratio with heavy naphtha.\n\n| Benchmark | Real-price correlation | Monthly log-change correlation | SD of naphtha/fuel price ratio |\n|:--|--:|--:|--:|\n| **Gasoline** | **0.904** | **0.909** | **7.4 pp** |\n| Jet fuel | 0.833 | 0.788 | 11.8 pp |\n| Diesel | 0.832 | 0.758 | 10.5 pp |\n\nPart of this relationship reflects how prices are assessed: [Platts uses gasoline as a reference for Gulf Coast naphtha](https://www.spglobal.com/energy/en/pricing-benchmarks/our-methodology/subscriber-notes/082316-details-on-usgc-naphtha-assessments-in-m2m3-transition). As a check, replacing the Platts gasoline quote with EIA's independent Gulf Coast gasoline series still gives a **0.90 correlation in monthly changes**.\n\n## Percentage discount or fixed dollar gap?\n\nWe estimate the two adjustments using **2016–2021** and evaluate how they track observed heavy naphtha prices from **January 2022 to September 2025**. The comparison holds actual gasoline prices fixed; it is not a forecast of gasoline prices themselves.\n\n| Rule for estimating heavy naphtha | Mean absolute error (2025 $/gal) |\n|:--|--:|\n| Gasoline at parity | $0.586 |\n| Gasoline minus $0.272/gal | $0.324 |\n| **Gasoline less 13.2%** | **$0.254** |\n\nThe percentage adjustment reduced error by approximately **22%** relative to a fixed dollar deduction. **Brent performed better at tracking heavy naphtha itself ($0.126/gal error)**, an important qualification. Our interest in the gasoline proxy comes from its connection to the *value* of a renewable naphtha blending component and its compatibility with the same AEO scenarios—not from claiming it predicts conventional heavy naphtha better than Brent.\n\n## What percentage should we use for renewable naphtha?\n\nThe distinction between conventional and renewable naphtha matters here. In its [2026 Renewable Fuel Standard Regulatory Impact Analysis](https://www.epa.gov/system/files/documents/2026-03/420r26011.pdf#page=367), EPA considers renewable jet fuel production through hydrocracking and explicitly values the renewable naphtha coproduct. It assumes **$1.61/gal in a low-value case**, reflecting the product's low octane, and **$4.64/gal in a high-value case** that recognizes additional value associated with renewability. These are **model assumptions, not observed renewable naphtha transaction prices**. We treat any policy support separately in our experiments.\n\nEPA separately reports a **2026 wholesale gasoline benchmark of $2.18/gal** ([Table 10.2.1.1-1](https://www.epa.gov/system/files/documents/2026-03/420r26011.pdf#page=389)). Both figures are in 2024 dollars. The ratio of EPA's low naphtha valuation to wholesale gasoline is **$1.61 / $2.18 = 73.9%**. EPA does not itself recommend a permanent percentage haircut; this is our comparison of its two assumptions.\n\nWe therefore propose **75% of wholesale gasoline** as the central value for renewable naphtha, a **single 25% haircut**. For context, the observed heavy naphtha benchmark averaged **83.6% of gasoline** over 2016–September 2025, making our proposed renewable valuation about **10% lower than conventional heavy naphtha at a given gasoline price**. We are *not* applying an additional 25% discount on top of the heavy naphtha discount. We retain **65% and 85%** as sensitivity cases, not as estimated confidence limits.\n\n```math\nP_{RN,t}=0.75 P^{\\mathrm{wholesale}}_{G,t}\n```\n\nFor the annual projection anchors we use [AEO 2026 Table 57, wholesale gasoline](https://www.eia.gov/outlooks/aeo/supplement/excel/suptab_57.xlsx), in 2025 USD/gal, under the same three supply scenarios.\n\n| AEO oil and gas supply case | Average wholesale gasoline, 2029–2048 | Implied renewable naphtha at 75% |\n|:--|--:|--:|\n| High supply | $1.51 | $1.13 |\n| Counterfactual baseline | $1.70 | $1.27 |\n| Low supply | $2.24 | $1.68 |\n\nThe historical naphtha series would still determine monthly dynamics. **This note evaluates an alternative pricing assumption; the published experiments continue to use Brent as their naphtha price anchor.** The separate question of wholesale versus end-user *diesel and jet* price benchmarks is not changed here.\n\n## Reproduce\n\nFrom the repository root, run `Rscript --vanilla code/naphtha_gasoline_proxy.R`. The [script](../code/naphtha_gasoline_proxy.R) rebuilds this note and the figures from [monthly historical prices](../data/historical_fuel_and_cpi.csv) and [AEO wholesale gasoline projections](../data/aeo2026_wholesale_gasoline.csv). [Source details](../data/SOURCES.txt).\n"
writeLines(enc2utf8(strsplit(note, "\n", fixed=TRUE)[[1]]), file.path(note_dir,"naphtha-gasoline-proxy.md"), useBytes=TRUE)
message("Rebuilt the naphtha note and both SVG charts.")
