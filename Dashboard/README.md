# World Layoffs — Interactive Dashboard (Looker Studio)

**Part 3** of the World Layoffs project series. This dashboard visualizes the cleaned and analyzed dataset from [Part 1: Data Cleaning](../world-layoffs-sql-data-cleaning) and [Part 2: SQL EDA](../world-layoffs-sql-eda) as an interactive, shareable report built in Google Looker Studio.

**Tools:** Google Looker Studio · Google Sheets (data source) · SQL (upstream cleaning & analysis)

🔗 **[View Live Interactive Dashboard](https://datastudio.google.com/reporting/51c565cd-9682-434d-a8e9-68ea4d1a2608)**

![Dashboard](assets/World_Layoffs_Dashboard.pdf)

---

## Project Goal

Turn the cleaned layoffs dataset and SQL analysis into a single, interactive dashboard that a non-technical audience (recruiters, hiring managers, stakeholders) can explore in seconds — combining headline KPIs, geographic distribution, trend over time, and top-affected companies/industries/countries.

## Data Source

Cleaned dataset (`layoffs_staging2`) from the [Data Cleaning project](../world-layoffs-sql-data-cleaning), covering 2020-2023 global tech layoffs across 39 countries.

## Dashboard Components

| Section | What It Shows |
|---|---|
| KPI Cards | Total Laid Off, Companies Affected, Industries Affected, Countries Covered |
| Total Layoff Growth Yearly (Line Chart) | Cumulative layoff trend, 2020-2023 |
| Distribution of Layoffs by Country (Map) | Geographic concentration, color-coded by severity |
| Top Countries / Top Company / Top Industries (Tables) | Ranked breakdown by total layoffs |
| Total Layoff per Year (Bar Chart) | Year-over-year comparison |
| Date Range Selector | Interactive filter applied across all visuals |

## Key Insights

### 1. Scale of Impact
The dataset captures **193,367 total layoffs** across **827 companies**, spanning **31 industries** and **39 countries** — reflecting how broad and cross-sector the 2020-2023 tech downturn was, rather than being isolated to a single industry or region.

### 2. 2022 Was the Peak Year — But the Trend Didn't Start There
Year-over-year totals show a clear pattern:

| Year | Total Laid Off |
|---|---|
| 2020 | 80,998 |
| 2021 | 15,823 (sharp drop — recovery period) |
| 2022 | 160,661 (peak) |
| 2023 | 125,677 (in partial-year data) |

The **cumulative growth chart** shows the steepest climb happening from 2021 into 2022 — layoffs didn't taper off after the initial COVID shock in 2020, they *re-accelerated* two years later, pointing to a separate macroeconomic driver (rising interest rates, slower growth, post-pandemic hiring correction) rather than a lingering pandemic effect.

### 3. The United States Dominates, by a Wide Margin
The country map and Top Countries table both make this immediately visible: **United States (130.8K)** accounts for roughly **10x more layoffs than the next country (India, 13.3K)**. This is partly a reflection of the dataset's coverage (US-headquartered companies are more heavily represented), but also reflects the sheer scale of the US tech sector.

### 4. Big Tech Leads Individual Company Totals
**Amazon (18.2K)** and **Google (12K)** top the Top Company table, ahead of companies like Ericsson, Dell, and Booking.com. Large, established companies show up at the top not because they are struggling most severely (proportionally), but because their absolute headcounts are large enough that even modest percentage cuts produce large raw numbers — a reminder that total counts should be read alongside `percentage_laid_off` for a fairer per-company comparison.

### 5. Retail and Consumer Sectors Were Hit Hardest — Not Just "Tech"
Despite this being framed as a "tech layoffs" dataset, the Top Industries table shows **Retail (30.5K)** and **Consumer (20.6K)** as the top two categories — ahead of more traditionally "tech" categories like Hardware. This suggests the downturn hit consumer-facing digital businesses (e-commerce, delivery, consumer apps) as hard as, or harder than, core technology/hardware companies.

##  How This Was Built

1. Data cleaned and analyzed via SQL (see [Part 1](../world-layoffs-sql-data-cleaning) and [Part 2](../world-layoffs-sql-eda))
2. Cleaned data exported and loaded into Google Sheets as the Looker Studio data source
3. Dashboard built in Looker Studio: KPI scorecards, geo map, trend line, ranked tables, and an interactive date range control
4. Published and shared as a live interactive report (link above)

## Project Structure

```
layoffs-dashboard-looker/
├── assets/
│   └── dashboard_screenshot.png
└── README.md
```

---
*Part 3 of the World Layoffs SQL + BI portfolio series.*
*Part 1: [Data Cleaning Project](../world-layoffs-sql-data-cleaning) · Part 2: [SQL EDA](../world-layoffs-sql-eda)*
