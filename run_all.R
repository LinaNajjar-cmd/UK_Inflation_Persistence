
# ==========================================================
# BEEM136 - UK Inflation Persistence Project
# Master script: reproduce all empirical results
#
# Run from the project root using:
# Rscript run_all.R
# ==========================================================

# 1. Check required project folders

stopifnot(
  dir.exists("code"),
  dir.exists("data/raw")
)

# Check that the four original ONS CSV files are present

raw_files <- list.files(
  "data/raw",
  pattern = "\\.csv$",
  full.names = TRUE
)

if (length(raw_files) != 4) {
  stop("Expected exactly four original ONS CSV files.")
}

# 2. Create output directories if needed

dir.create(
  "data/derived",
  recursive = TRUE,
  showWarnings = FALSE
)

dir.create(
  "output/tables",
  recursive = TRUE,
  showWarnings = FALSE
)

dir.create(
  "output/figures",
  recursive = TRUE,
  showWarnings = FALSE
)

# 3. Run all scripts in the correct order

scripts <- c(
  "code/01_inspect_raw.R",
  "code/02_clean_merge.R",
  "code/03_calculate_inflation.R",
  "code/04_plot_inflation.R",
  "code/05_calculate_baselines.R",
  "code/06_measure_persistence.R",
  "code/07_threshold_robustness.R",
  "code/08_compare_measures.R",
  "code/09_common_threshold.R"
)

for (script in scripts) {
  
  if (!file.exists(script)) {
    stop(paste("Missing script:", script))
  }
  
  cat("\nRunning:", script, "\n")
  
  # Give each script a separate environment
  sys.source(
    script,
    envir = new.env(parent = globalenv())
  )
}

# 4. Confirm all key outputs were created

expected_outputs <- c(
  "data/derived/ons_price_indices_monthly.csv",
  "data/derived/ons_inflation_monthly.csv",
  "data/derived/inflation_baselines.csv",
  "data/derived/persistence_results.csv",
  "data/derived/persistence_sensitivity.csv",
  "data/derived/persistence_common_threshold.csv",
  "output/figures/Figure_1_inflation_trends.png",
  "output/figures/Figure_2_measure_sensitivity.png",
  "output/tables/Table_1_baseline_summary.csv",
  "output/tables/Table_2_persistence.csv",
  "output/tables/Table_3_threshold_robustness.csv",
  "output/tables/Table_4_measure_comparison.csv",
  "output/tables/Table_5_common_threshold.csv"
)

source("code/02_clean_merge.R")


missing_outputs <- expected_outputs[
  !file.exists(expected_outputs)
]

if (length(missing_outputs) > 0) {
  stop(
    paste(
      "Missing outputs:",
      paste(missing_outputs, collapse = ", ")
    )
  )
}

cat("\n====================================\n")
cat("ALL SCRIPTS COMPLETED SUCCESSFULLY\n")
cat("All expected outputs are present.\n")
cat("====================================\n")






