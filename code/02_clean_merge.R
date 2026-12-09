
# ======================================================
# Script 02: Clean and merge ONS monthly price indices
# ======================================================

# 1. Locate the original ONS files
files <- list.files(
  "data/raw",
  pattern = "\\.csv$",
  full.names = TRUE
)

stopifnot(length(files) == 4)

# 2. Identify the four inflation series
series_names <- c(
  D7F4 = "cpi_goods",
  D7F5 = "cpi_services",
  L52F = "cpih_goods",
  L52G = "cpih_services"
)

# 3. Create the complete monthly calendar
expected_dates <- seq(
  as.Date("2014-01-01"),
  as.Date("2026-10-01"),
  by = "month"
)

combined <- data.frame(
  date = format(expected_dates, "%Y-%m-%d")
)

found_codes <- character(0)

# 4. Clean each original dataset
for (file in files) {
  
  raw <- read.csv(
    file,
    header = FALSE,
    stringsAsFactors = FALSE
  )
  
  labels <- toupper(trimws(as.character(raw[[1]])))
  
  # Identify the ONS series code
  cdid_row <- which(labels == "CDID")
  stopifnot(length(cdid_row) == 1)
  
  cdid <- toupper(
    trimws(as.character(raw[[2]][cdid_row]))
  )
  
  if (!cdid %in% names(series_names)) {
    stop(paste("Unexpected series:", cdid))
  }
  
  if (cdid %in% found_codes) {
    stop(paste("Duplicate series:", cdid))
  }
  
  found_codes <- c(found_codes, cdid)
  variable <- unname(series_names[cdid])
  
  # Keep monthly observations (e.g. 2014 JAN)
  monthly_rows <- grepl(
    "^[0-9]{4} (JAN|FEB|MAR|APR|MAY|JUN|JUL|AUG|SEP|OCT|NOV|DEC)$",
    labels
  )
  
  month_labels <- labels[monthly_rows]
  
  years <- as.integer(substr(month_labels, 1, 4))
  
  months <- match(
    substr(month_labels, 6, 8),
    toupper(month.abb)
  )
  
  dates <- as.Date(
    sprintf("%04d-%02d-01", years, months)
  )
  
  values <- as.numeric(
    gsub(
      ",",
      "",
      as.character(raw[[2]][monthly_rows])
    )
  )
  
  # Align each series by month
  positions <- match(expected_dates, dates)
  
  if (anyNA(positions)) {
    stop(paste("Missing months in", variable))
  }
  
  selected_values <- values[positions]
  
  if (any(!is.finite(selected_values))) {
    stop(paste("Invalid values in", variable))
  }
  
  combined[[variable]] <- selected_values
  
  cat(
    "Cleaned:", variable,
    "-", length(selected_values), "months\n"
  )
}

# 5. Validate the merged dataset
stopifnot(
  setequal(found_codes, names(series_names)),
  nrow(combined) == 154,
  ncol(combined) == 5,
  !anyNA(combined)
)

# 6. Save the dataset
dir.create(
  "data/derived",
  recursive = TRUE,
  showWarnings = FALSE
)

write.csv(
  combined,
  "data/derived/ons_price_indices_monthly.csv",
  row.names = FALSE
)

# 7. Verify that the saved file is correct
check <- read.csv(
  "data/derived/ons_price_indices_monthly.csv"
)

stopifnot(
  nrow(check) == 154,
  identical(check$date, combined$date)
)

cat("\nScript 02 completed successfully!\n")
cat("Observations:", nrow(check), "\n")
cat("Start:", check$date[1], "\n")
cat("End:", tail(check$date, 1), "\n")

