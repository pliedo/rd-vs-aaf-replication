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
  paragraph("The hydroprocessed esters and fatty acids (HEFA) process converts oils and fats into renewable diesel and jet fuel. ",
            "It also yields a lighter liquid, renewable naphtha. Like [conventional heavy naphtha](https://www.eia.gov/analysis/octanestudy/pdf/octane_study.pdf), ",
            "it can be upgraded into gasoline components. Its [low octane](https://www.nrel.gov/docs/fy23osti/83755.pdf#page=5) limits its value for direct blending."),
  paragraph("We use heavy naphtha to study price movements and EPA’s analysis to value the renewable coproduct. ",
            "Using gasoline would let us draw on the same Annual Energy Outlook (AEO) scenarios as diesel and jet fuel. ",
            "The [main experiments](", root, "/misc/naphtha-pricing.md) use Brent for the annual naphtha projections."),
  "## How closely do the prices move?", "",
  paragraph("The [2016](https://static.conocophillips.com/files/resources/cptai-qb-21-11-0.pdf#page=4) and ",
            "[2026](https://static.conocophillips.com/files/resources/cptai-ferc-qb-tar-21270.pdf#page=30) Trans Alaska Pipeline System ",
            "Quality Bank filings give us ", length(date), " months of U.S. Gulf Coast heavy naphtha and regular gasoline prices. ",
            "Platts, a commodity price reporting agency, assesses both."),
  paragraph("![Monthly heavy naphtha price as a percentage of gasoline and annual means](", figure_url, "/heavy_naphtha_share.png)"),
  paragraph("![Monthly gasoline minus heavy naphtha prices and annual means in 2025 dollars per gallon](", figure_url, "/heavy_naphtha_gap.png)"),
  paragraph("*We calculate each month’s price ratio and dollar gap before averaging. Each available month gets equal weight. ",
            "We use monthly CPI-U to express gaps in 2025 dollars per US gallon.*"),
  "| Period | Heavy naphtha as a share of gasoline | Gasoline minus heavy naphtha |",
  "|:---|---:|---:|", period_rows, "",
  paragraph("**2006–21.** Gasoline averaged ", cents(avg$gas_brent[1]), " per gallon above Brent through 2015 and ",
            cents(avg$gas_brent[2]), " in 2016–21. Heavy naphtha’s premium fell from ", cents(avg$heavy_brent[1]), " to ",
            cents(avg$heavy_brent[2]), ". Processing [more light shale crude](https://www.eia.gov/analysis/octanestudy/pdf/octane_study.pdf) ",
            "increased naphtha supply. The tariff’s [switch to a barge quote](https://static.conocophillips.com/files/resources/cptai-qb-21-11-0.pdf#page=24) ",
            "in April 2015 also complicates the comparison."),
  paragraph("**2022–23.** Amid [tight refining capacity and disrupted trade](https://www.eia.gov/todayinenergy/detail.php?id=62624), ",
            "gasoline averaged ", cents(avg$gas_brent[3]), " above Brent and heavy naphtha averaged ", cents(-avg$heavy_brent[3]),
            " below it. The gap peaked at ", money(max(gap)), " in ", month.name[month[which.max(gap)]], " ", year[which.max(gap)], "."),
  paragraph("**2024–September 2025.** In 2024, [gasoline margins narrowed](https://www.eia.gov/todayinenergy/detail.php?id=64164). ",
            "Gasoline fell ", cents(change_2024$gasoline), " from 2023 while heavy naphtha fell just ", cents(change_2024$heavy),
            ". The gap averaged ", cents(annual["2024","gap"]), " in 2024 and ", cents(annual["2025","gap"]), " through September 2025."),
  paragraph("The gap also varies within years. Since 2016 it averaged ", cents(season["1"]), " in January and ", cents(season["6"]),
            " in June, consistent with [costlier summer gasoline specifications](https://www.eia.gov/finance/markets/products/prices.php)."),
  "## Which fuel and which discount?", "",
  paragraph("We start in 2016, the first full year under the barge quote. Gasoline tracked heavy naphtha most closely among the three fuels. ",
            "[Platts uses gasoline as a pricing reference](https://www.spglobal.com/energy/en/pricing-benchmarks/our-methodology/subscriber-notes/082316-details-on-usgc-naphtha-assessments-in-m2m3-transition), ",
            "which helps explain the correlation. Substituting EIA’s Gulf Coast gasoline series gives a similar monthly change correlation of ",
            sprintf("%.2f", stats["EIA_gasoline", "change"]), "."),
  "| Benchmark | Real price correlation | Monthly change correlation | Price ratio variability |",
  "|:---|---:|---:|---:|", fuel_rows, "",
  paragraph("*January 2016–September 2025. We use ", length(a), " real prices and ", length(a)-1L,
            " monthly log changes. Variability is the standard deviation of heavy naphtha’s share of each fuel price, in percentage points.*"),
  paragraph("We estimated a percentage discount and a fixed dollar discount in 2016–21 and applied them to observed gasoline prices in January 2022–September 2025. ",
            "The percentage discount reduced mean absolute error by **", sprintf("%.0f%%", 100*(1-errors["proportional"]/errors["fixed"])),
            "** compared with the fixed dollar cut."),
  "| Rule for estimating heavy naphtha | Mean absolute error per gallon |",
  "|:---|---:|",
  sprintf("| Gasoline at parity | $%.3f |", errors["parity"]),
  sprintf("| Gasoline less $%.3f per gallon | $%.3f |", deduction, errors["fixed"]),
  sprintf("| Gasoline less %s | $%.3f |", pct(1-ratio), errors["proportional"]), "",
  paragraph("Brent alone tracked heavy naphtha more closely (", sprintf("%.1f¢", 100*errors["Brent"]),
            "/gal). These errors measure how well each rule tracks conventional heavy naphtha. ",
            "For the renewable coproduct, gasoline provides a reference for its value in blending."),
  "## What share should we use for renewable naphtha?", "",
  paragraph("EPA’s [hydrocracking analysis](https://www.epa.gov/system/files/documents/2026-03/420r26011.pdf#page=367) values low-octane renewable naphtha at **",
            money(epa_low), "/gal**. The ", money(epa_high), " high case allows for renewable value. We model incentives separately."),
  paragraph("EPA reports [2026 wholesale gasoline at ", money(epa_gas), "/gal](https://www.epa.gov/system/files/documents/2026-03/420r26011.pdf#page=389). ",
            "Both prices are in 2024 dollars. Dividing the values in Tables 10.1.2.5.2-1 and 10.2.1.1-1 gives **",
            pct(epa_low/epa_gas), "**. EPA does not prescribe a fixed percentage."),
  paragraph("**We propose valuing renewable naphtha at ", sprintf("%.0f%%", 100*chosen), " of wholesale gasoline.** ",
            "This is a single ", sprintf("%.0f%%", 100*(1-chosen)), " discount. At the same gasoline price, ",
            "it values renewable naphtha about ", sprintf("%.0f%%", 100*(1-chosen/heavy_share)),
            " below the heavy naphtha benchmark (", pct(heavy_share), " of gasoline since 2016). ",
            "We consider ", sprintf("%.0f%%", 100*sensitivity[1]), " and ", sprintf("%.0f%%", 100*sensitivity[3]), " of gasoline as sensitivity cases."),
  "```math", sprintf("P_{RN,t} = %.2f P^{\\mathrm{wholesale}}_{G,t}", chosen), "```", "",
  paragraph("We apply the share to [AEO 2026 Table 57, row 24](https://www.eia.gov/outlooks/aeo/supplement/excel/suptab_57.xlsx) ",
            "for each year and supply case. The table shows 2029–2048 averages in 2025 dollars per US gallon. ",
            "Historical naphtha prices would still determine monthly fluctuations."),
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
