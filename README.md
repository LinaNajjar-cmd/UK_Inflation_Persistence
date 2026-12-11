Measuring UK Inflation Persistence: CPI and CPIH Goods and Services, 2015–2026
Overview
This project began with a question I had while following the UK inflation debate, particularly the attention given to services inflation in the Financial Times: would our assessment of how long inflation stayed elevated change if we used CPIH rather than CPI?

I examine four monthly ONS series—CPI goods, CPI services, CPIH goods and CPIH services—and compare two straightforward duration measures:
- Elevated months: the total number of months inflation exceeds a historical threshold.
- Longest streak: the longest uninterrupted run of months above that threshold.
For the main results, each series is compared with its average year-on-year inflation rate in 2015–2019 plus 2 percentage points. I repeat the calculations at +1 and +3 percentage points, and then apply a common CPI-based threshold to CPI and CPIH within each category.

The central result is that CPI and CPIH give the same duration statistics for goods at the thresholds considered, but different results for services. At the main threshold, the longest elevated services-inflation episode is 32 months under CPI and 44 months under CPIH. The common-threshold comparison helps show how much of that difference is associated with the inflation series and how much with the benchmark used.

These are descriptive measures of time above a threshold, not estimates of autoregressive or structural inflation persistence and not causal effects.
Requirements
- Language: R 4.6.1 (2026-06-24); developed on Windows.
- Packages: base R only. No additional R packages are needed.
- Software: RStudio is optional. A terminal with Rscript available is sufficient.
- Internet: not required for replication, because the original ONS files are included in data/raw/.
Data
All four series are monthly price indices, obtained from the UK Office for National Statistics (ONS) on 8 December 2026.
ONS code	Series	Source
D7F4	CPI goods index	ONS D7F4
D7F5	CPI services index	ONS D7F5
L52F	CPIH goods index	ONS L52F
L52G	CPIH services index	ONS L52G


The original CSV files are kept unchanged in data/raw/. The scripts extract and align monthly observations, calculate annual inflation, and save the processed files in data/derived/.
- Price-index sample: January 2014–October 2026 (154 monthly observations per series).
- Year-on-year inflation sample: January 2015–October 2026 (142 observations), computed as 100 * (P[t] / P[t-12] - 1).
- Historical baseline: January 2015–December 2019 (60 monthly inflation observations per series).
- Persistence sample: January 2021–October 2026 (70 monthly observations per series).
The 2020 observations remain in the full inflation dataset but are not part of either the pre-pandemic baseline or the persistence sample. The analysis uses each series' own baseline except in the explicitly labelled common-threshold check. An observation is counted as elevated only if inflation is strictly greater than the threshold.
How to run
From the root of the repository, run:
Rscript run_all.R
On my Windows computer, using R 4.6.1, the full analysis took approximately 1.2 seconds (0.02 minutes) to complete. Runtime may vary across machines.

The run_all.R script executes the nine numbered scripts in code/. The workflow reads the original ONS CSV files, checks and merges the monthly observations, calculates annual inflation rates and historical baselines, and reproduces the derived datasets, tables and figures.

All file paths are relative to the repository root. No manual editing of the original data is required.

A successful run ends with the following messages:
ALL SCRIPTS COMPLETED SUCCESSFULLY
All expected outputs are present.
Output map
The numbers below refer to the labels in the paper, which differ from two of the original R output filenames. All numerical results come from the scripts listed here.
Paper item	Generated file	Script
Table 1 — historical baselines	output/tables/Table_1_baseline_summary.csv	code/05_calculate_baselines.R
Figure 1 — inflation trends	output/figures/Figure_1_inflation_trends.png	code/04_plot_inflation.R
Table 2 — main persistence results	output/tables/Table_2_persistence.csv	code/06_measure_persistence.R
Table 3 — threshold sensitivity	output/tables/Table_3_threshold_robustness.csv	code/07_threshold_robustness.R
Figure 2 — CPIH minus CPI differences	output/figures/Figure_2_measure_sensitivity.png	code/08_compare_measures.R
Table 4 — common-threshold comparison	output/tables/Table_5_common_threshold.csv	code/09_common_threshold.R
Table A1 — CPIH minus CPI duration differences	output/tables/Table_4_measure_comparison.csv	code/08_compare_measures.R


The six regenerated analytical datasets are stored in data/derived/: ons_price_indices_monthly.csv, ons_inflation_monthly.csv, inflation_baselines.csv, persistence_results.csv, persistence_sensitivity.csv, and persistence_common_threshold.csv.

The final submission will also include the editable paper source and the compiled paper/paper.pdf in paper/.
Use of AI tools
I used ChatGPT to discuss the measurement approach, troubleshoot parts of the R workflow, review interpretations of the results, and help edit the paper and project documentation. I ran the scripts locally, checked the output tables and figures, and remain responsible for the code, calculations and conclusions.

The inflation data come from the ONS. No AI-generated data observations were used.