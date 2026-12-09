
# Step 6: Inspect the four original ONS datasets

files <- list.files("data/raw",
                    pattern = "\\.csv$",
                    full.names = TRUE)

stopifnot(length(files) == 4)

for (file in files) {
  
  raw <- read.csv(file, header = FALSE)
  
  # Identify monthly observations, such as "2015 JAN"
  is_monthly <- grepl("^[0-9]{4} [A-Z]{3}$", raw$V1)
  
  monthly <- raw[is_monthly, ]
  
  # Keep observations from 2014 onwards
  year <- as.integer(substr(monthly$V1, 1, 4))
  monthly <- monthly[year >= 2014, ]
  
  # Report the structure
  cat("\nDataset:", basename(file), "\n")
  cat("Monthly observations:", nrow(monthly), "\n")
  cat("First month:", monthly$V1[1], "\n")
  cat("Last month:", tail(monthly$V1, 1), "\n")
  cat("Missing values:",
      sum(is.na(as.numeric(monthly$V2))), "\n")
}
