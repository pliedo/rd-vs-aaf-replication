# Rebuild misc/naphtha-gasoline-proxy.md and its two plots from the repository root:
# Rscript --vanilla code/naphtha_gasoline_proxy.R [output_directory]
# An optional directory holds a standalone copy of the note and its figure/ folder.
# Documents the implemented wholesale gasoline anchor.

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
chosen <- params$value[params$parameter == "naphtha_gasoline_share"]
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

# 5. Use one monthly curve and one connected annual series in each format.
draw_png <- function(vals, pct) {
  file <- if (pct) "heavy_naphtha_share.png" else "heavy_naphtha_gap.png"
  png(file.path(out,file), width=2320, height=1080, res=192, pointsize=10, bg="white")
  on.exit(dev.off())
  par(mar=rep(0,4),family="sans",xaxs="i",yaxs="i",lend="round")
  plot.new()
  plot.window(c(0,1160),c(540,0))
  xx <- function(yr) 84+(yr-2006)*1039/20
  low <- if (pct) 55 else -.3
  high <- if (pct) 110 else 1.55
  yy <- function(v) 104+(high-v)*364/(high-low)
  ink <- "#163C5F"
  monthly <- if (pct) "#6CBEB7" else "#E5A47E"
  title <- if (pct) "Heavy naphtha as a percentage of gasoline" else "Gasoline minus heavy naphtha"
  sub <- if (pct) "Monthly observations and annual means, 2006–2025" else "Monthly observations and annual means · 2025 US dollars per gallon"
  text(84,29,title,adj=0,font=2,cex=1.8,col="#17304A")
  text(84,57,sub,adj=0,col="#607080",cex=1.05)
  breaks <- xx(c(2006,2016,2022,2024,2026))
  rect(breaks[-5],104,breaks[-1],468,col=c("#EFF5FA","#EDF8F5","#FFF1EA","#F3F0FA"),border=NA)
  text((breaks[-5]+breaks[-1])/2,83,c("2006–15","2016–21","2022–23","2024–25"),col="#526479",font=2,cex=.9)
  ticks <- if(pct) seq(60,110,10) else seq(-.25,1.5,.25)
  segments(84,yy(ticks),1123,yy(ticks),col="#D9E0E7")
  text(72,yy(ticks),if(pct) paste0(ticks,"%") else sprintf("$%.2f",ticks),adj=1,col="#56687A")
  xm <- xx(year+(month-.5)/12)
  lines(xm,yy(vals),col=adjustcolor(monthly,alpha.f=.83),lwd=1.8)
  lines(xx(unique(year)+.5),yy(tapply(vals,year,mean)),type="o",col=ink,lwd=3.7,pch=16,cex=.7)
  segments(xx(2015.25),104,xx(2015.25),468,lty=2,col="#64748B")
  ticks <- c(seq(2006,2024,2),2025)
  text(xx(ticks+.5),492,ticks,col="#536579")
  ix <- if(pct) which.min(vals) else which.max(vals)
  points(xm[ix],yy(vals[ix]),pch=21,bg="#C95C45",col="white",cex=1.25,lwd=1.6)
  v <- if(pct) sprintf("%.1f%%",vals[ix]) else sprintf("$%.2f",vals[ix])
  text(xm[ix]-15,yy(vals[ix])-15,paste0(month.abb[month[ix]]," ",year[ix],": ",v),adj=1,col="#9F3D2E",font=2)
  segments(c(84,229),511,c(124,276),511,col=c(monthly,ink),lwd=c(2.3,4))
  text(c(131,283),511,c("Monthly","Annual average (connected)"),adj=0,col="#536579")
  text(1123,511,"Apr 2015: quotation change",adj=1,cex=.9,col="#6A7787")
}
draw_png(share, TRUE)
draw_png(gap, FALSE)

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
  add(sprintf('<rect width="%s" height="%s" fill="#FFFFFF"/>',W,H))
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
    add(sprintf('<line x1="%s" y1="%s" x2="%s" y2="%s" stroke="#D9E0E7" stroke-width="1"/>',L,f(y0),W-R,f(y0)))
    label <- if(pct) sprintf("%.0f%%",tick) else if(tick<0) sprintf("−%.2f",abs(tick)) else sprintf("$%.2f",tick)
    add(sprintf('<text x="%s" y="%s" text-anchor="end" fill="#56687A" font-size="13" font-family="Arial, sans-serif">%s</text>', L-12,f(y0+5),label))
  }
  xmon <- xx(year + (month-.5)/12)
  monthly_points <- paste(sprintf("%s,%s",f(xmon),f(yy(vals))),collapse=" ")
  add(sprintf('<polyline points="%s" fill="none" stroke="%s" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" opacity="0.83"/>',
              monthly_points, if(pct) "#6CBEB7" else "#E5A47E"))
  years <- unique(year)
  avg_val <- vapply(years,function(yr) mean(vals[year==yr]),numeric(1))
  xannual <- xx(years+.5); yannual <- yy(avg_val)
  add(sprintf('<polyline points="%s" fill="none" stroke="#163C5F" stroke-width="3.7" stroke-linejoin="round" stroke-linecap="round"/>',
              paste(sprintf("%s,%s",f(xannual),f(yannual)),collapse=" ")))
  for(i in seq_along(years)) add(sprintf('<circle cx="%s" cy="%s" r="3" fill="#163C5F"/>',f(xannual[i]),f(yannual[i])))
  add(sprintf('<line x1="%s" y1="%s" x2="%s" y2="%s" stroke="#64748B" stroke-dasharray="5,4" stroke-width="1.2"/>',
              xx(2015.25),T,xx(2015.25),H-B))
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

# 6. Build the Markdown from the same values as the plots and printed results.
# Edit the prose here so a clean run can recreate the entire note.
paragraph <- function(...) c(paste0(...), "")
cents <- function(x) sprintf("%.0f¢", 100 * x)
money <- function(x) sprintf("$%.2f", x)
pct <- function(x) sprintf("%.1f%%", 100 * x)
period_rows <- sprintf("| %s | %.1f%% | %s |", avg$period, avg$share, money(avg$gap))
fuel_rows <- sprintf("| %s | %.3f | %.3f | %.1f pp |", c("Gasoline", "Jet fuel", "Diesel"),
                     stats[1:3, "level"], stats[1:3, "change"], stats[1:3, "ratio_sd_pp"])
scenario_rows <- sprintf("| %s | %s | %s |", scenarios, money(colMeans(prices)), money(colMeans(proxy)))
change_2024 <- annual["2023", ] - annual["2024", ]
note <- c(
  "# Valuing renewable naphtha from wholesale gasoline prices", "",
  "## Why use gasoline as a benchmark?", "",
  paragraph("When a refinery converts oils and fats into renewable diesel and jet fuel using the hydroprocessed esters and fatty acids (HEFA) process, it also produces a lighter liquid called renewable naphtha. How much could the refinery earn from selling it?"),
  paragraph("Like [conventional heavy naphtha](https://www.eia.gov/analysis/octanestudy/pdf/octane_study.pdf), renewable naphtha can be used to make gasoline. How much can go directly into the blend depends in part on the minimum octane rating the finished fuel must meet. ",
            "HEFA naphtha consists mostly of paraffins and has [low octane](https://www.nrel.gov/docs/fy23osti/83755.pdf#page=5). ",
            "Using more of it may require adding higher-octane ingredients or processing it further. That gives buyers a reason to pay less for it than for finished gasoline."),
  paragraph("We use **", sprintf("%.0f%%", 100*chosen), " of the wholesale gasoline price** to value renewable naphtha in each simulated month. ",
            "This lets us use the same three oil and gas supply cases from the U.S. Energy Information Administration’s (EIA) *Annual Energy Outlook 2026* (AEO) for gasoline, diesel and jet fuel. ",
            "We use the long public price history of conventional heavy naphtha to examine how closely a refinery intermediate tracks gasoline. ",
            "We draw on the U.S. Environmental Protection Agency’s (EPA) analysis of renewable naphtha to choose the discount."),
  "## How did naphtha prices move relative to gasoline?", "",
  paragraph("The [2016](https://static.conocophillips.com/files/resources/cptai-qb-21-11-0.pdf#page=4) and ",
            "[2026](https://static.conocophillips.com/files/resources/cptai-ferc-qb-tar-21270.pdf#page=30) Trans Alaska Pipeline System Quality Bank filings provide **",
            length(date), " matched monthly prices** for U.S. Gulf Coast heavy naphtha and regular gasoline from June 2006 through September 2025. ",
            "Platts, the price reporting agency at S&P Global Commodity Insights, assesses both prices using trades, bids and offers for a specified product, location and delivery method. ",
            "We found no equally long public series for light or renewable naphtha on the same basis."),
  paragraph("![Heavy naphtha as a percentage of gasoline, monthly observations and connected annual averages](", figure_url, "/heavy_naphtha_share.svg)"),
  paragraph("![Gasoline minus heavy naphtha in 2025 dollars per gallon, monthly observations and connected annual averages](", figure_url, "/heavy_naphtha_gap.svg)"),
  paragraph("*The thin lines show monthly observations. The dark lines connect annual averages. ",
            "We calculate the price ratio and dollar gap each month, then average those monthly values with equal weights. ",
            "We use the monthly Consumer Price Index for All Urban Consumers (CPI-U) to express gaps in 2025 dollars per U.S. gallon. ",
            "The averages for 2006 and 2025 include only the months available.*"),
  "| Period | Heavy naphtha as a share of gasoline | Gasoline minus heavy naphtha |",
  "|:---|---:|---:|", period_rows, "",
  paragraph("**2006–2015. The two prices were close.** Heavy naphtha sold for about ", sprintf("%.0f%%", avg$share[1]), " of the gasoline price and sometimes cost more. ",
            "The two markets are linked through refining. Refineries use a process called catalytic reforming to turn heavy naphtha into a high-octane ingredient for gasoline. ",
            "As U.S. shale oil production grew, refiners processed more light crude, which tends to yield more naphtha. ",
            "[EIA found](https://www.eia.gov/analysis/octanestudy/pdf/octane_study.pdf) that the extra supply made naphtha cheaper for refiners, who in turn processed more of it in their reformers."),
  paragraph("In April 2015, the [Quality Bank switched from a cargo price to a barge price for heavy naphtha](https://static.conocophillips.com/files/resources/cptai-qb-21-11-0.pdf#page=24). ",
            "Part of the shift around that date could reflect the change in delivery terms."),
  paragraph("**2016–2021. Naphtha lost ground.** Comparing each price with Brent crude oil helps explain which side of the gap moved. ",
            "Gasoline averaged about ", cents(avg$gas_brent[2]), " per gallon above Brent in both periods. Heavy naphtha’s premium over Brent fell from ",
            cents(avg$heavy_brent[1]), " to ", cents(avg$heavy_brent[2]), "."),
  paragraph("Petrochemical plants are another buyer of naphtha. They use heat to break larger molecules into smaller ones that go into products such as plastics. This process is called steam cracking. ",
            "The shale boom also increased supplies of [natural gas liquids such as ethane and propane](https://www.eia.gov/energyexplained/hydrocarbon-gas-liquids/uses-of-hydrocarbon-gas-liquids.php). ",
            "Plants equipped to use several inputs can buy less naphtha when those alternatives are cheaper."),
  paragraph("The gap narrowed in 2018, widened in 2019 and narrowed again in 2020. During the pandemic, people drove less, while ",
            "[global demand for naphtha grew in 2020 and 2021](https://www.iea.org/files/d54cfc69-ed0f-44ed-b1fe-ad63b2259456/-13JULY2022_OilMarketReport.pdf#page=7). ",
            "As gasoline prices recovered in 2021, the gap widened again."),
  paragraph("**2022–2023. Gasoline pulled sharply ahead.** [Limited refining capacity](https://www.eia.gov/TodayinEnergy/detail.php?id=52718) and ",
            "[trade disruptions following Russia’s invasion of Ukraine](https://www.eia.gov/TODAYinEnergy/detail.php?id=55880) helped push gasoline prices up relative to crude oil. ",
            "This difference, known as the gasoline crack spread, averaged ", cents(avg$gas_brent[3]), " per gallon against Brent. Heavy naphtha averaged ",
            cents(-avg$heavy_brent[3]), " below Brent. The Gulf Coast gap between gasoline and naphtha peaked at **", money(max(gap)), " per gallon in ",
            month.name[month[which.max(gap)]], " ", year[which.max(gap)], "**."),
  paragraph("At the same time, [weak demand for chemicals and high input costs](https://www.iea.org/files/d54cfc69-ed0f-44ed-b1fe-ad63b2259456/-13JULY2022_OilMarketReport.pdf#page=7) made steam cracking less profitable in Asia. ",
            "In Europe, some plants [had an incentive to switch to propane](https://iea.blob.core.windows.net/assets/9a81c1c8-e64f-478f-bda3-5da3e42ccc07/-14APR2023_OilMarketReport.pdf#page=28). ",
            "Cheap naphtha also attracted [gasoline blenders in Asia](https://www.spglobal.com/energy/en/news-research/latest-news/crude-oil/062023-asias-gasoline-blenders-keen-to-boost-octane-as-reforming-spread-hits-over-9-month-high), who needed higher-octane ingredients to balance the blend."),
  paragraph("**2024–September 2025. The gap narrowed mainly because gasoline became cheaper.** As [gasoline refining margins fell](https://www.eia.gov/TodayinEnergy/detail.php?id=63944), the average gasoline price dropped ",
            cents(change_2024$gasoline), " per gallon from 2023 to 2024. Heavy naphtha fell just ", cents(change_2024$heavy), ". The gap averaged ",
            cents(annual["2024","gap"]), " in 2024 and ", cents(annual["2025","gap"]), " through September 2025. ",
            "[S&P Global’s 2024 outlook](https://www.spglobal.com/energy/en/news-research/latest-news/crude-oil/122123-asia-naphtha-to-lean-on-gasoline-aromatics-for-support-in-2024-as-poor-olefins-crimp-demand) pointed to gasoline blending as a source of demand for naphtha even as chemical producers faced weak margins."),
  paragraph("Seasonality matters too. Since 2016, the gap has averaged ", cents(season["1"]), " per gallon in January and ", cents(season["6"]), " in June. ",
            "[More driving and stricter summer fuel specifications](https://www.eia.gov/finance/markets/products/prices.php) tend to raise gasoline prices in the summer. ",
            "These market conditions help interpret the Gulf Coast prices. The data alone cannot tell us how much each factor contributed."),
  "## Why gasoline rather than jet fuel or diesel?", "",
  paragraph("We start in 2016, the first full year with the barge quote. Gasoline moved most closely with heavy naphtha from month to month. ",
            "The ratio of heavy naphtha to gasoline prices also varied less than the corresponding ratios for jet fuel and diesel."),
  "| Benchmark | Real price correlation | Monthly change correlation | Price ratio variability |",
  "|:---|---:|---:|---:|", fuel_rows, "",
  paragraph("*January 2016–September 2025. We use ", length(a), " real prices and ", length(a)-1L,
            " monthly log changes. Variability is the standard deviation of heavy naphtha’s share of each fuel price, in percentage points.*"),
  paragraph("[Platts uses gasoline as a reference for Gulf Coast naphtha](https://www.spglobal.com/energy/en/pricing-benchmarks/our-methodology/subscriber-notes/082316-details-on-usgc-naphtha-assessments-in-m2m3-transition), ",
            "which may explain some of the close relationship. Using EIA’s Gulf Coast gasoline prices instead gives a similar correlation of ",
            sprintf("%.2f", stats["EIA_gasoline", "change"]), " in monthly changes."),
  "## Percentage discount or fixed dollar gap?", "",
  paragraph("A fixed deduction takes the same number of cents off every gallon. A percentage discount grows in dollar terms when gasoline becomes more expensive. ",
            "We calculated both discounts from 2016–2021 prices and applied them to the same observed gasoline prices from January 2022 through September 2025. ",
            "The table shows how far each estimate was from the actual heavy naphtha price, on average, counting errors in either direction."),
  "| Rule for estimating heavy naphtha | Mean absolute error per gallon |",
  "|:---|---:|",
  sprintf("| Gasoline at parity | $%.3f |", errors["parity"]),
  sprintf("| Gasoline less $%.3f per gallon | $%.3f |", deduction, errors["fixed"]),
  sprintf("| Gasoline less %s | $%.3f |", pct(1-ratio), errors["proportional"]), "",
  paragraph("The percentage discount reduced the average absolute error by **", sprintf("%.0f%%", 100*(1-errors["proportional"]/errors["fixed"])),
            "** compared with the fixed deduction. Brent tracked conventional heavy naphtha even more closely, with an average error of ",
            sprintf("%.1f¢", 100*errors["Brent"]), " per gallon. This comparison tells us how well each rule tracks heavy naphtha. ",
            "To choose a discount for the renewable product, we need evidence about its value to a buyer."),
  "## What percentage should we use for renewable naphtha?", "",
  paragraph("In its [2026 Renewable Fuel Standard Regulatory Impact Analysis](https://www.epa.gov/system/files/documents/2026-03/420r26011.pdf#page=367), EPA estimates the cost of making jet fuel by breaking renewable diesel into smaller molecules, a process called hydrocracking. ",
            "Selling the naphtha produced alongside the jet fuel offsets some of that cost. The more a buyer pays for the naphtha, the less of the cost the jet fuel must cover."),
  paragraph("EPA’s Table 10.1.2.5.2-1 uses **", money(epa_low), "/gal** in its low case to reflect naphtha’s low octane. The high case of **",
            money(epa_high), "/gal** allows for the additional value a buyer might place on renewable content. Both are modeling assumptions. ",
            "We use the low case to approximate the commodity value because the experiments account for policy support separately."),
  paragraph("EPA separately projects [2026 wholesale gasoline at ", money(epa_gas), "/gal](https://www.epa.gov/system/files/documents/2026-03/420r26011.pdf#page=389) in Table 10.2.1.1-1. ",
            "Both tables use 2024 dollars. Dividing ", money(epa_low), " by ", money(epa_gas), " gives **", pct(epa_low/epa_gas), "**. ",
            "This ratio comes from comparing two EPA assumptions. EPA does not prescribe a fixed discount."),
  paragraph("**We round this share to ", sprintf("%.0f%%", 100*chosen), " of wholesale gasoline.** We apply the ", sprintf("%.0f%%", 100*(1-chosen)),
            " discount once, directly to gasoline. Heavy naphtha averaged ", pct(heavy_share), " of gasoline from January 2016 through September 2025. ",
            "At the same gasoline price, our renewable naphtha estimate is about ", sprintf("%.0f%%", 100*(1-chosen/heavy_share)), " below that benchmark. ",
            "We also test ", sprintf("%.0f%%", 100*sensitivity[1]), " and ", sprintf("%.0f%%", 100*sensitivity[3]), " to see how much the results depend on the discount."),
  "```math", sprintf("P_{RN,t} = %.2f P^{\\mathrm{wholesale}}_{G,t}", chosen), "```", "",
  paragraph("We simulate monthly gasoline prices using the three annual wholesale projections in [AEO 2026 Table 57, row 24](https://www.eia.gov/outlooks/aeo/supplement/excel/suptab_57.xlsx). ",
            "The table shows 2029–2048 averages in 2025 dollars per US gallon. ",
            "On each price path we multiply the monthly gasoline price by ", sprintf("%.2f",chosen), ". The [robustness check](", root, "/misc/naphtha-pricing.md) examines how the results change when monthly fluctuations follow heavy naphtha prices instead."),
  "| Supply case | Wholesale gasoline | Implied renewable naphtha |", "|:---|---:|---:|", scenario_rows, "",
  "## Reproduce the note", "",
  paragraph("Run `Rscript --vanilla code/naphtha_gasoline_proxy.R` from the repository root. ",
            "The [script](", root, "/code/naphtha_gasoline_proxy.R) rebuilds this page and both figures using ",
            "[monthly observations](", root, "/data/historical_fuel_and_cpi.csv) and ",
            "[annual wholesale prices](", root, "/data/aeo2026_wholesale_gasoline.csv). ",
            "[Sources and units](", root, "/data/SOURCES.txt).")
)
target <- file.path(note_dir, "naphtha-gasoline-proxy.md")
writeLines(enc2utf8(head(note, -1)), target, useBytes = TRUE)
message("Rebuilt ", target, " and both heavy naphtha figures.")
