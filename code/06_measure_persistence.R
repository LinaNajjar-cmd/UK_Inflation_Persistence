
# ==========================================================
# BEEM136 - UK Inflation Persistence Project
# Script 06: Measure Inflation Persistence
#
# Inputs:
#   data/derived/ons_inflation_monthly.csv
#   data/derived/inflation_baselines.csv
#
# Outputs:
#   data/derived/persistence_results.csv
#   output/tables/Table_2_persistence.csv
# ==========================================================

# 1. Import the inflation data and historical baselines

inflation <- read.csv(
  "data/derived/ons_inflation_monthly.csv",
  stringsAsFactors = FALSE
)

baselines <- read.csv(
  "data/derived/inflation_baselines.csv",
  stringsAsFactors = FALSE
)

inflation$date <- as.Date(
  inflation$date,
  format = "%Y-%m-%d"
)

# 2. Validate inputs

expected_dates <- seq(
  as.Date("2015-01-01"),
  as.Date("2026-10-01"),
  by = "month"
)

stopifnot(
  identical(inflation$date, expected_dates),
  nrow(baselines) == 4,
  all(baselines$variable %in% names(inflation)),
  all(is.finite(baselines$threshold_2pp))
)

# 3. Select the period of interest: 2021-2026

study_data <- inflation[
  inflation$date >= as.Date("2021-01-01") &
    inflation$date <= as.Date("2026-10-01"),
]

stopifnot(nrow(study_data) == 70)

# 4. Calculate persistence measures for each series

results_list <- lapply(seq_len(nrow(baselines)), function(i) {
  
  variable <- baselines$variable[i]
  threshold <- baselines$threshold_2pp[i]
  
  values <- study_data[[variable]]
  
  stopifnot(all(is.finite(values)))
  
  # TRUE means inflation exceeds its historical threshold
  elevated <- values > threshold
  
  # Count all elevated months
  total_elevated <- sum(elevated)
  
  # Identify consecutive runs of elevated inflation
  runs <- rle(elevated)
  
  if (any(runs$values)) {
    longest_streak <- max(
      runs$lengths[runs$values]
    )
  } else {
    longest_streak <- 0
  }
  
  # Store results
  data.frame(
    measure = baselines$measure[i],
    category = baselines$category[i],
    baseline_mean = baselines$mean_2015_2019[i],
    threshold = threshold,
    months_elevated = total_elevated,
    total_months = length(elevated),
    share_elevated_pct = 100 * mean(elevated),
    longest_streak_months = longest_streak
  )
})

# 5. Combine all results

results <- do.call(rbind, results_list)

stopifnot(
  nrow(results) == 4,
  all(results$months_elevated <= results$total_months),
  all(results$longest_streak_months <= results$months_elevated)
)

# 6. Save full-precision results

write.csv(
  results,
  "data/derived/persistence_results.csv",
  row.names = FALSE
)

# 7. Create Table 2 for the research paper

dir.create(
  "output/tables",
  recursive = TRUE,
  showWarnings = FALSE
)

table_2 <- results

table_2$baseline_mean <- round(
  table_2$baseline_mean, 2
)

table_2$threshold <- round(
  table_2$threshold, 2
)

table_2$share_elevated_pct <- round(
  table_2$share_elevated_pct, 1
)

write.csv(
  table_2,
  "output/tables/Table_2_persistence.csv",
  row.names = FALSE
)

# 8. Display the findings

cat("\nInflation persistence calculated successfully!\n")
cat("Study period: January 2021 - October 2026\n")
cat("Total months per series:", nrow(study_data), "\n\n")

print(table_2, row.names = FALSE)
