\# Measuring UK Inflation Persistence: CPI and CPIH Goods and Services, 2015–2026



\## Overview



This project investigates the research question:



\*\*How sensitive is the measured persistence of UK goods and services inflation to the choice of inflation measure?\*\*



Using monthly UK data, the analysis compares four inflation series: CPI Goods, CPI Services, CPIH Goods, and CPIH Services.



Inflation persistence is measured using two descriptive indicators: the total number of months inflation remains above a specified threshold and the longest consecutive period above that threshold.



The primary threshold is defined as each series' average inflation during January 2015–December 2019 plus 2 percentage points.



The analysis tests robustness to alternative thresholds of 1 and 3 percentage points. It also compares CPI and CPIH under common numerical thresholds to distinguish differences associated with the inflation index from those associated with historical benchmarks.



The main finding is that measured goods-inflation duration is nearly identical across CPI and CPIH, whereas services-inflation duration is more sensitive to the inflation measure and threshold definition.



The measures used are descriptive indicators of elevated-inflation duration, rather than estimates of autoregressive persistence or causal effects.



\## Requirements



The project uses \*\*R\*\*, with no additional packages required beyond base R.



The analysis was developed using R 4.6.1 on Windows.



All original datasets are included in the repository. An internet connection is not required to reproduce the calculations.



RStudio is optional. The project can be run from a standard command-line Terminal.



\## Data



The data originate from the \*\*UK Office for National Statistics (ONS)\*\*.



| ONS series code | Description |

|---|---|

| D7F4 | CPI Goods Index |

| D7F5 | CPI Services Index |

| L52F | CPIH Goods Index |

| L52G | CPIH Services Index |



Official ONS sources:



\- \[CPI Goods](https://www.ons.gov.uk/economy/inflationandpriceindices/timeseries/d7f4/mm23)

\- \[CPI Services](https://www.ons.gov.uk/economy/inflationandpriceindices/timeseries/d7f5/mm23)

\- \[CPIH Goods](https://www.ons.gov.uk/economy/inflationandpriceindices/timeseries/l52f/mm23)

\- \[CPIH Services](https://www.ons.gov.uk/economy/inflationandpriceindices/timeseries/l52g/mm23)



The four original CSV files, downloaded on 8 December 2026, are preserved in `data/raw/`.



Price-index observations cover January 2014–October 2026 (154 months). Annual inflation rates are calculated as:



\*\*Annual inflation (%) = 100 × (P\_t / P\_(t−12) − 1)\*\*



This produces 142 monthly observations of annual inflation from January 2015 to October 2026.



The baseline period is January 2015–December 2019 (60 observations per series). The main persistence analysis covers January 2021–October 2026 (70 observations per series).



All processed datasets in `data/derived/` are generated programmatically from the original ONS files.



\## How to run



Clone or download this repository and open a Terminal in its root directory.



Run the following command:



`Rscript run\_all.R`



The master script executes the nine R scripts in `code/` in numerical order.



It reads the original data, validates and merges the monthly price indices, calculates year-on-year inflation, computes historical baselines, measures elevated-inflation duration, carries out robustness checks, and generates the figures and tables.



A successful run ends with:



\*\*ALL SCRIPTS COMPLETED SUCCESSFULLY\*\*



\*\*All expected outputs are present.\*\*



The workflow uses relative file paths and does not require manual data modifications.



\## Output map



| Location | Contents |

|---|---|

| `run\_all.R` | Master script for reproducing the full analysis |

| `code/01\_inspect\_raw.R` | Inspect and validate original ONS CSV files |

| `code/02\_clean\_merge.R` | Clean and merge monthly price indices |

| `code/03\_calculate\_inflation.R` | Calculate annual inflation rates |

| `code/04\_plot\_inflation.R` | Generate Figure 1 |

| `code/05\_calculate\_baselines.R` | Calculate historical inflation baselines and Table 1 |

| `code/06\_measure\_persistence.R` | Calculate main persistence measures and Table 2 |

| `code/07\_threshold\_robustness.R` | Test alternative thresholds and generate Table 3 |

| `code/08\_compare\_measures.R` | Compare CPI and CPIH; generate Table 4 and Figure 2 |

| `code/09\_common\_threshold.R` | Conduct common-threshold robustness analysis and generate Table 5 |

| `data/raw/` | Four original ONS CSV datasets |

| `data/derived/` | Six generated analytical datasets |

| `output/tables/` | Five generated results tables |

| `output/figures/` | Two generated research figures |

| `paper/` | Research paper source and final PDF (to be added) |



The main research outputs are:



| Output | Description |

|---|---|

| Table 1 | Historical inflation baselines, 2015–2019 |

| Table 2 | Main persistence results, 2021–2026 |

| Table 3 | Threshold robustness at +1, +2 and +3 percentage points |

| Table 4 | Differences between CPI and CPIH duration measures |

| Table 5 | Common-threshold comparison |

| Figure 1 | CPI and CPIH goods and services inflation trends |

| Figure 2 | Sensitivity of measured persistence to the choice of inflation index |



\## Use of AI tools



ChatGPT (OpenAI) was used to support methodological development, and interpreting empirical results.

The author executed the R scripts, inspected the generated results, and remains responsible for verifying all calculations, methodological decisions, interpretations, references, and submitted materials.



All original statistical data were obtained from the Office for National Statistics. No AI-generated observations were used.

