
# ==========================================================
# BEEM136 - UK Inflation Persistence Project
# Script 07: Threshold Sensitivity Analysis
#
# Inputs:
#   data/derived/ons_inflation_monthly.csv
#   data/derived/inflation_baselines.csv
#   data/derived/persistence_results.csv
#
# Outputs:
#   data/derived/persistence_sensitivity.csv
#   output/tables/Table_3_threshold_robustness.csv
# ==========================================================

# 1. Import data

inflation <- read.csv(
  "data/derived/ons_inflation_monthly.csv"
)

baselines <- read.csv(
  "data/derived/inflation_baselines.csv"
)

main_results <- read.csv(
  "data/derived/persistence_results.csv"
)

inflation$date <- as.Date(
  inflation$date, format = "%Y-%m-%d"
)

# 2. Select our analysis period

study <- subset(
  inflation,
  date >= as.Date("2021-01-01") &
    date <= as.Date("2026-10-01")
)

stopifnot(
  nrow(study) == 70,
  nrow(baselines) == 4,
  !anyNA(study),
  all(baselines$variable %in% names(study))
)

# 3. Function to measure an elevated-inflation episode

calculate_persistence <- function(values, threshold) {
  
  elevated <- values > threshold
  
  stopifnot(!anyNA(elevated))
  
  runs <- rle(elevated)
  
  longest <- if (any(runs$values)) {
    max(runs$lengths[runs$values])
  } else {
    0L
  }
  
  c(
    months_elevated = sum(elevated),
    longest_streak = longest
  )
}

# 4. Recalculate for three thresholds

results <- list()
k <- 1

for (extra_pp in c(1, 2, 3)) {
  
  for (i in seq_len(nrow(baselines))) {
    
    variable <- baselines$variable[i]
    
    threshold <- baselines$mean_2015_2019[i] + extra_pp
    
    p <- calculate_persistence(
      study[[variable]],
      threshold
    )
    
    results[[k]] <- data.frame(
      measure = baselines$measure[i],
      category = baselines$category[i],
      extra_pp = extra_pp,
      threshold = threshold,
      months_elevated = unname(p["months_elevated"]),
      longest_streak_months = unname(p["longest_streak"])
    )
    
    k <- k + 1
  }
}

sensitivity <- do.call(rbind, results)
rownames(sensitivity) <- NULL

# 5. Validate the main +2pp results against Step 11

main_check <- sensitivity[sensitivity$extra_pp == 2, ]

for (i in seq_len(nrow(main_check))) {
  
  j <- which(
    main_results$measure == main_check$measure[i] &
      main_results$category == main_check$category[i]
  )
  
  stopifnot(
    length(j) == 1,
    main_check$months_elevated[i] ==
      main_results$months_elevated[j],
    main_check$longest_streak_months[i] ==
      main_results$longest_streak_months[j]
  )
}

# 6. Save full-precision results

write.csv(
  sensitivity,
  "data/derived/persistence_sensitivity.csv",
  row.names = FALSE
)

# 7. Generate Table 3

dir.create(
  "output/tables",
  recursive = TRUE,
  showWarnings = FALSE
)

table_3 <- sensitivity
table_3$threshold <- round(table_3$threshold, 2)

write.csv(
  table_3,
  "output/tables/Table_3_threshold_robustness.csv",
  row.names = FALSE
)

cat("\nThreshold robustness analysis completed!\n")
cat("Rows:", nrow(table_3), "\n\n")

print(table_3, row.names = FALSE)
