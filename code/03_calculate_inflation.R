
# ============================================================
# BEEM136 - UK Inflation Persistence Research Project
# Script 03: Calculate Annual Inflation Rates
#
# Input:  data/derived/ons_price_indices_monthly.csv
# Output: data/derived/ons_inflation_monthly.csv
#
# Purpose:
# Calculate year-on-year inflation for CPI and CPIH,
# separately for goods and services.
# ============================================================


# 1. Import the cleaned price index dataset

prices <- read.csv(
  "data/derived/ons_price_indices_monthly.csv",
  stringsAsFactors = FALSE
)


# 2. Correctly convert the date column

# Accept either UK dates (DD/MM/YYYY) or ISO dates (YYYY-MM-DD).

date_text <- prices$date

if (all(grepl("^\\d{2}/\\d{2}/\\d{4}$", date_text))) {
  
  prices$date <- as.Date(
    date_text,
    format = "%d/%m/%Y"
  )
  
} else if (all(grepl("^\\d{4}-\\d{2}-\\d{2}$", date_text))) {
  
  prices$date <- as.Date(
    date_text,
    format = "%Y-%m-%d"
  )
  
} else {
  stop("Unexpected date format in cleaned dataset.")
}

stopifnot(!anyNA(prices$date))


# 3. Define the four price index variables

price_vars <- c(
  "cpi_goods",
  "cpi_services",
  "cpih_goods",
  "cpih_services"
)

stopifnot(all(price_vars %in% names(prices)))


# 4. Verify data quality and date alignment

expected_dates <- seq(
  from = as.Date("2014-01-01"),
  to = as.Date("2026-10-01"),
  by = "month"
)

stopifnot(
  nrow(prices) == 154,
  identical(prices$date, expected_dates),
  !anyDuplicated(prices$date),
  all(sapply(
    prices[price_vars],
    function(x) is.numeric(x) &&
      all(is.finite(x) & x > 0)
  ))
)

cat("Date validation successful!\n")
cat("Start:", format(min(prices$date), "%Y-%m-%d"), "\n")
cat("End:", format(max(prices$date), "%Y-%m-%d"), "\n")


# 5. Calculate year-on-year inflation rates

# Inflation = 100 * (P_t / P_(t-12) - 1)

n <- nrow(prices)

inflation <- data.frame(
  date = prices$date[13:n]
)

for (variable in price_vars) {
  
  current_prices <- prices[[variable]][13:n]
  
  previous_year_prices <- prices[[variable]][1:(n - 12)]
  
  inflation[[paste0(variable, "_inflation")]] <-
    100 * (
      current_prices / previous_year_prices - 1
    )
}


# 6. Validate the inflation dataset

stopifnot(
  nrow(inflation) == 142,
  ncol(inflation) == 5,
  !anyNA(inflation),
  all(is.finite(as.matrix(inflation[-1])))
)




# 7. Save inflation data using ISO date format

inflation_export <- inflation

# Make sure dates are stored as proper R dates
stopifnot(inherits(inflation_export$date, "Date"))

# Explicitly convert dates to YYYY-MM-DD
inflation_export$date <- format(
  inflation_export$date,
  format = "%Y-%m-%d"
)

# Save the corrected CSV
write.csv(
  inflation_export,
  file = "data/derived/ons_inflation_monthly.csv",
  row.names = FALSE
)

# Read the saved CSV back to verify the export
check <- read.csv(
  "data/derived/ons_inflation_monthly.csv",
  stringsAsFactors = FALSE
)

stopifnot(identical(
  check$date,
  inflation_export$date
))

cat("Dates successfully saved:\n")
print(head(check$date, 5))


# 8. Report results

cat("\nAnnual inflation calculated successfully!\n")
cat("Observations:", nrow(inflation), "\n")
cat("Variables:", ncol(inflation), "\n")

cat("\nFirst three observations:\n")
print(head(inflation, 3))

cat("\nLast three observations:\n")
print(tail(inflation, 3))


