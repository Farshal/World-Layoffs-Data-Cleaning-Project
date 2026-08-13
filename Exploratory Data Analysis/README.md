# World Layoffs — SQL Exploratory Data Analysis (EDA)

**Part 2** of the World Layoffs project series. This builds on the cleaned dataset from the [Data Cleaning project](../world-layoffs-sql-data-cleaning) to explore trends and answer key business questions about global tech layoffs (2020-2023).

**Tools:** MySQL · SQL (Window Functions, CTEs, DENSE_RANK, Rolling Aggregations)

---

## Project Goal

After cleaning the raw layoffs dataset, the next step is exploration: which companies, industries, countries, and time periods were hit hardest by layoffs? This EDA answers 14 business questions using progressively more advanced SQL techniques, from simple aggregation to window functions and cumulative trend analysis.

## Input Data

- **Source table**: `layoffs_staging2` — the cleaned output from the companion [Data Cleaning project](../world-layoffs-sql-data-cleaning)
- **Coverage**: 1,995 layoff records, March 2020 - March 2023

## Analysis Overview

Full script with detailed inline comments: [`sql/eda.sql`](sql/eda.sql)

| # | Question | SQL Technique |
|---|---|---|
| Q1 | Largest single layoff event & highest % of workforce cut | `MAX()` |
| Q2 | Companies that laid off 100% of staff, ranked by size | `WHERE` + `ORDER BY` |
| Q3 | Companies with highest total layoffs | `GROUP BY` + `SUM()` |
| Q4 | Date range covered by the dataset | `MIN()` / `MAX()` |
| Q5 | Industries hit hardest | `GROUP BY` |
| Q6 | Countries with highest total layoffs | `GROUP BY` |
| Q7 | Year-over-year layoff totals | `YEAR()` |
| Q8 | Layoffs by company funding/growth stage | `GROUP BY` |
| Q9-10 | Monthly & yearly layoff trend | `SUBSTRING()` |
| Q11-12 | Cumulative (rolling) layoff totals over time | CTE + `SUM() OVER (ORDER BY ...)` |
| Q13 | Companies with layoffs in more than one year | CTE + `COUNT(DISTINCT)` + `HAVING` |
| Q14 | Top 3 companies with highest layoffs, per year | CTE + `DENSE_RANK() OVER (PARTITION BY ...)` |

## Key Findings

### 1. Amazon, Google, and Meta Lead in Total Layoffs
| Company | Total Laid Off |
|---|---|
| Amazon | 18,150 |
| Google | 12,000 |
| Meta | 11,000 |
| Salesforce | 10,090 |
| Philips | 10,000 |

Big tech dominates the top of the list — these are also the companies with the largest headcounts to begin with, so raw totals should be read alongside `percentage_laid_off` for a fairer comparison.

### 2. 2022 Was the Peak Year, But 2023 Was Close Behind (in Just 3 Months of Data)
| Year | Total Laid Off |
|---|---|
| 2020 | ~81,000 |
| 2021 | ~15,800 (lowest — post-initial-pandemic recovery) |
| 2022 | ~160,700 (highest) |
| 2023 | ~125,700 (in just Jan-Mar — the data cuts off in March 2023) |

The sharp jump from 2021 to 2022 suggests broader macroeconomic pressure (rising interest rates, slower growth) rather than a pandemic-specific effect, since 2020's COVID-driven layoffs were actually lower than 2022's.

### 3. Consumer, Retail, and "Other" Are the Hardest-Hit Industries
Consumer (45,182), Retail (43,613), and Other (36,289) top the industry breakdown — followed by Transportation and Finance. Notably, despite tech being the dataset's namesake focus, consumer-facing and retail businesses saw larger cumulative cuts.

### 4. Post-IPO Companies Account for the Largest Share of Layoffs
Companies at the **Post-IPO** stage had by far the most layoffs (204,132 total) — more than double the next stage (Unknown, 40,716; Acquired, 27,576). This suggests layoffs concentrated in large, publicly-traded companies responding to investor pressure, rather than early-stage startups.

### 5. A Small Group of Companies Had Repeated Layoff Rounds
Using the "layoffs in more than one year" analysis (Q13), companies like **Salesforce** (3 separate years, 10,090 total) and **Groupon** (3 years) stand out — indicating sustained restructuring rather than a single correction.

### 6. The United States Dominates by a Wide Margin
United States (256,559) accounts for roughly 7x more total layoffs than the second-highest country, India (35,993) — reflecting both the dataset's US-heavy company coverage and the scale of the US tech sector.

## How to Run

1. Make sure `layoffs_staging2` exists (run the [Data Cleaning project](../world-layoffs-sql-data-cleaning) first)
2. Run [`sql/eda.sql`](sql/eda.sql) query by query in MySQL Workbench (or any MySQL client) — each query is independent and answers one specific question

## Project Structure

```
layoffs-eda-project/
├── sql/
│   └── eda.sql    # 14 business questions, fully commented
└── README.md
```

---
*Part 2 of the World Layoffs SQL portfolio series. Part 1: [Data Cleaning Project](../world-layoffs-sql-data-cleaning)*
