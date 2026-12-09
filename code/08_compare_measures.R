
# ==========================================================
# BEEM136 - UK Inflation Persistence Project
# Script 08: Compare CPI and CPIH Persistence
#
# Input:
#   data/derived/persistence_sensitivity.csv
#
# Outputs:
#   output/tables/Table_4_measure_comparison.csv
#   output/figures/Figure_2_measure_sensitivity.png
# ==========================================================

# 1. Import threshold sensitivity results

sensitivity <- read.csv(
  "data/derived/persistence_sensitivity.csv"
)

stopifnot(
  nrow(sensitivity) == 12,
  !anyNA(sensitivity)
)

# 2. Separate CPI and CPIH results

cpi <- subset(sensitivity, measure == "CPI")

cpih <- subset(sensitivity, measure == "CPIH")

# 3. Match observations by category and threshold

comparison <- merge(
  cpi,
  cpih,
  by = c("category", "extra_pp"),
  suffixes = c("_cpi", "_cpih")
)

stopifnot(nrow(comparison) == 6)

# 4. Calculate CPIH minus CPI differences

comparison$extra_elevated_months <-
  comparison$months_elevated_cpih -
  comparison$months_elevated_cpi

comparison$extra_streak_months <-
  comparison$longest_streak_months_cpih -
  comparison$longest_streak_months_cpi

comparison <- comparison[
  order(comparison$extra_pp, comparison$category),
]

# 5. Create Table 4

table_4 <- comparison[
  ,
  c(
    "category",
    "extra_pp",
    "extra_elevated_months",
    "extra_streak_months"
  )
]

write.csv(
  table_4,
  "output/tables/Table_4_measure_comparison.csv",
  row.names = FALSE
)

# 6. Prepare data for plotting

goods <- subset(table_4, category == "Goods")
services <- subset(table_4, category == "Services")

# 7. Create Figure 2

png(
  "output/figures/Figure_2_measure_sensitivity.png",
  width = 1800,
  height = 850,
  res = 170
)

par(mfrow = c(1, 2), mar = c(5, 5, 4, 2))

plot_panel <- function(variable, title) {
  
  ymax <- max(1, table_4[[variable]])
  
  plot(
    services$extra_pp,
    services[[variable]],
    type = "b",
    col = "darkorange",
    lwd = 3,
    pch = 16,
    ylim = c(0, ymax + 1),
    xaxt = "n",
    xlab = "Threshold above baseline (pp)",
    ylab = "Additional months: CPIH minus CPI",
    main = title
  )
  
  lines(
    goods$extra_pp,
    goods[[variable]],
    type = "b",
    col = "steelblue",
    lwd = 3,
    pch = 17
  )
  
  axis(
    1,
    at = c(1, 2, 3),
    labels = c("+1", "+2", "+3")
  )
  
  abline(h = 0, col = "grey60", lty = 3)
  
  legend(
    "topright",
    legend = c("Services", "Goods"),
    col = c("darkorange", "steelblue"),
    lwd = 2,
    pch = c(16, 17),
    bty = "n"
  )
}

plot_panel(
  "extra_elevated_months",
  "A. Total elevated months"
)

plot_panel(
  "extra_streak_months",
  "B. Longest consecutive episode"
)

dev.off()

# 8. Display results

cat("\nCPI versus CPIH comparison completed!\n")
print(table_4, row.names = FALSE)
cat("\nFigure 2 saved successfully!\n")
