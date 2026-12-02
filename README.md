# Flight Delay Analysis: American Airlines vs Delta Air Lines

**University group project · Bayesian Statistics · 2026**

**Team members:** Nazerke Sabitova, Aigerim Sagymbayeva, Tangsholpan Meiirkhan, Raiymbek Omirbekov, and Anel Orynbekova.

## Question

For flights recorded in **January 2024**, was American Airlines (AA) more likely than Delta Air Lines (DL) to arrive at least **15 minutes late**? We also examined whether the difference in their delay probabilities exceeded **2 percentage points**.

## Data

- **Source:** [Flight Delay Dataset 2018–2024 (Kaggle)](https://www.kaggle.com/datasets/shubhamsingh42/flight-delay-dataset-2018-2024), based on Bureau of Transportation Statistics (BTS) airline on-time performance records.
- **Period analyzed:** January 2024; data file analyzed **November 27, 2026**.
- **One row:** one flight record.
- **Original data subset:** **582,425 rows and 120 columns**; the R script selects **10 relevant columns**.
- **After excluding cancelled or diverted flights and invalid arrival outcomes:** **558,715 eligible flights** across ten airlines.
- **Main comparison:** **142,515 AA flights** and **113,771 DL flights** (**256,286** combined).
- **Outcome:** `ArrDel15`, where 1 means arriving at least 15 minutes late and 0 means not late.

## Method

We used a **Binomial likelihood** to model each airline's number of delayed flights, with a **Beta prior** for its unknown late-arrival probability. The Beta–Binomial model allows us to calculate posterior distributions and **95% credible intervals** directly.

We compared the airlines using **300,000 paired posterior draws** to estimate the difference between their delay probabilities. We also tested **Beta(1,1)** and **Beta(20,80)** priors to check sensitivity, and performed posterior predictive checks against observed daily delay rates.

## Main result

In January 2024, **27.09%** of eligible AA flights were at least 15 minutes late, compared with **20.54%** of DL flights. The estimated posterior difference (**AA minus DL**) was **6.54 percentage points**, with a **95% credible interval of 6.21–6.87 percentage points**, under the model. The difference exceeded the 2-percentage-point practical threshold with approximately 100% posterior probability in the simulation.

![Posterior distribution of the difference in delay probabilities between AA and DL](posterior_difference.png)

**Important limitation:** The constant-probability model did not capture daily fluctuations well: observed daily rates fell outside pointwise 95% posterior predictive bands on **28 of 31 days for AA** and **29 of 31 days for DL**. Its narrow credible intervals may therefore understate real-world uncertainty, and the comparison is **not causal**.

## What I learned

This project helped me interpret Bayesian posterior probabilities, credible intervals, and prior sensitivity in a real-data comparison. It also showed why a strong numerical result still needs model checking before we trust its uncertainty estimates.

## Files and reproducibility

| File | Description |
|---|---|
| [Group4_Analysis.R](Group4_Analysis.R) | Original R analysis script (data cleaning, posterior calculations, plots, sensitivity analysis, predictive checks) |
| [Group4_Presentation.pdf](Group4_Presentation.pdf) | Original group presentation |
| [posterior_difference.png](posterior_difference.png) | Key result plot extracted from the presentation |

**How to run:** Download the Kaggle data and prepare the **January 2024 CSV subset** used in the analysis. Run `Group4_Analysis.R` in R / RStudio, then select the local CSV when the file picker opens. The script uses base R functions and writes analysis outputs to `results/`.

**Reproducibility note:** The script checks that the selected CSV contains **582,425 January 2024 flight rows** and that cleaning leaves **558,715 eligible rows**. A differently filtered or updated source file may fail those checks or produce different results. The original analysis CSV is **not included** in this repository, so an exact fresh end-to-end run has not been verified here.
