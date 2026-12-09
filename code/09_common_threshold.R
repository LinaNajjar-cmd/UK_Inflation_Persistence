
# ==========================================================
# BEEM136 - UK Inflation Persistence Project
# Script 09: Common-Threshold Robustness
# ==========================================================

# 1. Read the existing data
inflation <- read.csv(
  "data/derived/ons_inflation_monthly.csv"
)

baselines <- read.csv(
  "data/derived/inflation_baselines.csv"
)

previous <- read.csv(
  "data/derived/persistence_sensitivity.csv"
)

inflation$date <- as.Date(
  inflation$date,
  format = "%Y-%m-%d"
)

# 2. Check dates and select the study period
expected_dates <- seq(
  as.Date("2015-01-01"),
  as.Date("2026-10-01"),
  by = "month"
)

stopifnot(
  identical(inflation$date, expected_dates),
  nrow(baselines) == 4,
  nrow(previous) == 12
)

study <- subset(
  inflation,
  date >= as.Date("2021-01-01") &
    date <= as.Date("2026-10-01")
)

stopifnot(nrow(study) == 70)

# 3. Define a function to measure duration
measure_duration <- function(values, threshold) {
  
  stopifnot(
    is.numeric(values),
    all(is.finite(values)),
    is.finite(threshold)
  )
  
  elevated <- values > threshold
  runs <- rle(elevated)
  
  longest <- if (any(runs$values)) {
    max(runs$lengths[runs$values])
  } else {
    0L
  }
  
  c(
    months = sum(elevated),
    streak = longest
  )
}

# 4. Compare CPI and CPIH using the SAME cutoff
results <- list()

for (category_name in c("Goods", "Services")) {
  
  cpi_base <- subset(
    baselines,
    measure == "CPI" & category == category_name
  )
  
  cpih_base <- subset(
    baselines,
    measure == "CPIH" & category == category_name
  )
  
  stopifnot(
    nrow(cpi_base) == 1,
    nrow(cpih_base) == 1,
    cpi_base$variable %in% names(study),
    cpih_base$variable %in% names(study)
  )
  
  for (extra_pp in c(1, 2, 3)) {
    
    # Common threshold comes from CPI baseline
    common_threshold <-
      cpi_base$mean_2015_2019 + extra_pp
    
    # Original CPIH threshold, for comparison
    cpih_own_threshold <-
      cpih_base$mean_2015_2019 + extra_pp
    
    # CPI under common threshold
    cpi_result <- measure_duration(
      study[[cpi_base$variable]],
      common_threshold
    )
    
    # CPIH under SAME threshold as CPI
    cpih_common <- measure_duration(
      study[[cpih_base$variable]],
      common_threshold
    )
    
    # CPIH under its OWN original threshold
    cpih_original <- measure_duration(
      study[[cpih_base$variable]],
      cpih_own_threshold
    )
    
    # Verify results against our earlier analysis
    old_cpi <- subset(
      previous,
      measure == "CPI" &
        category == category_name &
        extra_pp == extra_pp
    )
    
    old_cpih <- subset(
      previous,
      measure == "CPIH" &
        category == category_name &
        extra_pp == extra_pp
    )
    
    # Match the requested category and threshold
    old_cpi <- previous[
      previous$measure == "CPI" &
        previous$category == category_name &
        previous$extra_pp == extra_pp,
    ]
    
    old_cpih <- previous[
      previous$measure == "CPIH" &
        previous$category == category_name &
        previous$extra_pp == extra_pp,
    ]
    
    stopifnot(
      nrow(old_cpi) == 1,
      nrow(old_cpih) == 1,
      unname(cpi_result["months"]) ==
        old_cpi$months_elevated,
      unname(cpi_result["streak"]) ==
        old_cpi$longest_streak_months,
      unname(cpih_original["months"]) ==
        old_cpih$months_elevated,
      unname(cpih_original["streak"]) ==
        old_cpih$longest_streak_months
    )
    
    results[[length(results) + 1]] <- data.frame(
      category = category_name,
      extra_pp = extra_pp,
      common_threshold = common_threshold,
      
      cpi_months = unname(cpi_result["months"]),
      cpih_common_months = unname(cpih_common["months"]),
      
      index_effect_months =
        unname(cpih_common["months"] - cpi_result["months"]),
      
      baseline_effect_months =
        unname(cpih_original["months"] - cpih_common["months"]),
      
      cpi_streak = unname(cpi_result["streak"]),
      cpih_common_streak = unname(cpih_common["streak"]),
      
      index_effect_streak =
        unname(cpih_common["streak"] - cpi_result["streak"]),
      
      baseline_effect_streak =
        unname(cpih_original["streak"] - cpih_common["streak"])
    )
  }
}

# 5. Combine and sort
common_results <- do.call(rbind, results)
rownames(common_results) <- NULL

common_results <- common_results[
  order(common_results$extra_pp, common_results$category),
]

stopifnot(nrow(common_results) == 6)

# 6. Save full-precision results
write.csv(
  common_results,
  "data/derived/persistence_common_threshold.csv",
  row.names = FALSE
)

# 7. Create a concise table for the paper
table_5 <- common_results[
  ,
  c(
    "category",
    "extra_pp",
    "common_threshold",
    "index_effect_months",
    "baseline_effect_months",
    "index_effect_streak",
    "baseline_effect_streak"
  )
]

table_5$common_threshold <- round(
  table_5$common_threshold, 2
)

dir.create(
  "output/tables",
  recursive = TRUE,
  showWarnings = FALSE
)

write.csv(
  table_5,
  "output/tables/Table_5_common_threshold.csv",
  row.names = FALSE
)

# 8. Display results
cat("\nCommon-threshold robustness check completed!\n")
print(table_5, row.names = FALSE)

