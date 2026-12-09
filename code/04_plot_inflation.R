
# ==========================================================
# BEEM136 - UK Inflation Persistence Project
# Script 04: Plot CPI and CPIH inflation trends
#
# Input:  data/derived/ons_inflation_monthly.csv
# Output: output/figures/Figure_1_inflation_trends.png
# ==========================================================

# 1. Import inflation data

inflation <- read.csv(
  "data/derived/ons_inflation_monthly.csv"
)

inflation$date <- as.Date(
  inflation$date, format = "%Y-%m-%d"
)

variables <- c(
  "cpi_goods_inflation",
  "cpi_services_inflation",
  "cpih_goods_inflation",
  "cpih_services_inflation"
)

# 2. Validate data

stopifnot(
  nrow(inflation) == 142,
  !anyNA(inflation[, c("date", variables)]),
  all(sapply(inflation[variables], is.numeric))
)

# 3. Use the same vertical scale in both panels

y_limits <- range(inflation[variables])

# 4. Create the output folder if necessary

dir.create(
  "output/figures",
  recursive = TRUE,
  showWarnings = FALSE
)

# 5. Export Figure 1

png(
  "output/figures/Figure_1_inflation_trends.png",
  width = 1700,
  height = 1100,
  res = 150
)

par(mfrow = c(2, 1), mar = c(4, 5, 3, 2))

# CPI panel

plot(
  inflation$date,
  inflation$cpi_goods_inflation,
  type = "l",
  col = "steelblue",
  lwd = 2,
  ylim = y_limits,
  xlab = "Year",
  ylab = "Annual inflation (%)",
  main = "A. CPI: Goods versus services"
)

lines(
  inflation$date,
  inflation$cpi_services_inflation,
  col = "darkorange",
  lwd = 2
)

abline(h = 0, col = "grey70", lty = 3)
abline(v = as.Date("2021-01-01"),
       col = "grey50", lty = 2)

legend(
  "topleft",
  legend = c("Goods", "Services"),
  col = c("steelblue", "darkorange"),
  lty = 1,
  lwd = 2,
  bty = "n"
)

# CPIH panel

plot(
  inflation$date,
  inflation$cpih_goods_inflation,
  type = "l",
  col = "steelblue",
  lwd = 2,
  ylim = y_limits,
  xlab = "Year",
  ylab = "Annual inflation (%)",
  main = "B. CPIH: Goods versus services"
)

lines(
  inflation$date,
  inflation$cpih_services_inflation,
  col = "darkorange",
  lwd = 2
)

abline(h = 0, col = "grey70", lty = 3)
abline(v = as.Date("2021-01-01"),
       col = "grey50", lty = 2)

legend(
  "topleft",
  legend = c("Goods", "Services"),
  col = c("steelblue", "darkorange"),
  lty = 1,
  lwd = 2,
  bty = "n"
)

dev.off()

cat("Figure 1 created successfully!\n")


# Check the saved inflation dataset
data <- read.csv(
  "data/derived/ons_inflation_monthly.csv"
)

# Check how dates were saved
print(head(data$date, 5))
print(tail(data$date, 5))

# Count missing values in every column
print(colSums(is.na(data)))

# Test whether R can read the dates
test_dates <- as.Date(data$date, format = "%Y-%m-%d")

cat("Unrecognised dates:", sum(is.na(test_dates)), "\n")




