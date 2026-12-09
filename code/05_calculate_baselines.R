
# ==========================================================
# BEEM136 - UK Inflation Persistence Project
# Script 05: Historical Inflation Baselines
#
# Input:  data/derived/ons_inflation_monthly.csv
# Outputs:
#   data/derived/inflation_baselines.csv
#   output/tables/Table_1_baseline_summary.csv
# ==========================================================

# 1. Import the annual inflation dataset
inflation <- read.csv(
  "data/derived/ons_inflation_monthly.csv",
  stringsAsFactors = FALSE
)

# Convert ISO dates
inflation$date <- as.Date(
  inflation$date, format = "%Y-%m-%d"
)

# 2. Define the four inflation variables
series <- c(
  "cpi_goods_inflation",
  "cpi_services_inflation",
  "cpih_goods_inflation",
  "cpih_services_inflation"
)

# 3. Validate dates and values
expected_dates <- seq(
  as.Date("2015-01-01"),
  as.Date("2026-10-01"),
  by = "month"
)

stopifnot(
  identical(inflation$date, expected_dates),
  all(series %in% names(inflation)),
  all(vapply(
    inflation[series],
    function(x) is.numeric(x) && all(is.finite(x)),
    logical(1)
  ))
)

# 4. Select the pre-pandemic baseline period
baseline_data <- inflation[
  inflation$date >= as.Date("2015-01-01") &
    inflation$date <= as.Date("2019-12-01"),
]

stopifnot(nrow(baseline_data) == 60)

# 5. Calculate historical averages and standard deviations
historical_mean <- vapply(
  series,
  function(v) mean(baseline_data[[v]]),
  numeric(1)
)

historical_sd <- vapply(
  series,
  function(v) sd(baseline_data[[v]]),
  numeric(1)
)

# 6. Construct our baseline summary
baselines <- data.frame(
  measure = c("CPI", "CPI", "CPIH", "CPIH"),
  category = c("Goods", "Services", "Goods", "Services"),
  variable = series,
  mean_2015_2019 = unname(historical_mean),
  sd_2015_2019 = unname(historical_sd),
  threshold_2pp = unname(historical_mean) + 2,
  observations = rep(60, 4)
)

# 7. Save full-precision results for later calculations
write.csv(
  baselines,
  "data/derived/inflation_baselines.csv",
  row.names = FALSE
)

# 8. Produce a rounded table for our paper
dir.create(
  "output/tables",
  recursive = TRUE,
  showWarnings = FALSE
)

table_1 <- baselines

table_1$mean_2015_2019 <- round(
  table_1$mean_2015_2019, 2
)

table_1$sd_2015_2019 <- round(
  table_1$sd_2015_2019, 2
)

table_1$threshold_2pp <- round(
  table_1$threshold_2pp, 2
)

write.csv(
  table_1,
  "output/tables/Table_1_baseline_summary.csv",
  row.names = FALSE
)

# 9. Display the results
cat("\nHistorical baselines calculated successfully!\n")
print(table_1, row.names = FALSE)
