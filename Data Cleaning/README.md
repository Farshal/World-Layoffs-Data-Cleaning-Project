# World Layoffs SQL Data Cleaning Project

A complete data cleaning pipeline for a global tech layoffs dataset, built entirely in MySQL. Raw, duplicate-ridden data is transformed into a clean, standardized, analysis-ready table.

**Tools:** MySQL · SQL (Window Functions, Self-Joins, DDL/DML, String & Date Functions)

## Project Goal

Raw datasets pulled from public sources are rarely analysis-ready, they often contain duplicate records, inconsistent text formatting, and missing values. This project cleans a dataset of company layoffs (company name, location, industry, number of employees laid off, date, funding stage, etc.) so it can be reliably used for trend analysis.

## Dataset

- **File**: [`dataset/layoffs.csv`](dataset/layoffs.csv)
- **Columns**: `company`, `location`, `industry`, `total_laid_off`, `percentage_laid_off`, `date`, `stage`, `country`, `funds_raised_millions`
- **Content**: layoff events reported across companies worldwide, including layoff counts/percentages, industry, funding stage, and funds raised

## Cleaning Process

Full script with detailed inline comments: [`sql/Data Cleaning.sql`](sql/Data Cleaning.sql)

The cleaning pipeline follows 4 stages, each building on a `layoffs_staging2` working table (the raw table is never modified directly):

### Stage 1 Remove Duplicates
- Copy raw data into a staging table (`layoffs_staging`) to keep the original untouched
- Use `ROW_NUMBER() OVER (PARTITION BY ...)` across all columns to flag exact-match duplicate rows
- Since MySQL can't `DELETE` directly from a window-function subquery, results are materialized into a second table (`layoffs_staging2`) before deleting flagged duplicates

### Stage 2 Standardize the Data
- Trim extra whitespace from `company` names
- Unify inconsistent category naming (e.g. `Crypto`, `CryptoCurrency`, `Crypto Currency` → single value `Crypto`)
- Fix trailing punctuation in `country` (e.g. `United States.` → `United States`)
- Convert `date` from text (`3/6/2023`) to a proper SQL `DATE` type using `STR_TO_DATE()`

### Stage 3 Handle NULL / Blank Values
- Convert blank strings to proper `NULL` for consistent missing-value handling
- Use a **self-join** on `company` to fill in missing `industry` values from other rows of the same company where the value IS known
- Remove rows where both `total_laid_off` and `percentage_laid_off` are missing — these carry no usable information for analysis

### Stage 4 Remove Unnecessary Columns
- Drop the helper `row_num` column (only needed for Stage 1 deduplication logic)

## Final Result

A clean table (`layoffs_staging2`) with no duplicates, consistent category/country naming, proper date types, filled-in industry values where inferable, and no rows lacking core layoff metrics.

## How to Run

1. Create a MySQL schema named `world_layoff`
2. Import [`data/layoffs.csv`](data/layoffs.csv) into a table named `layoffs`
3. Run [`sql/data_cleaning.sql`](sql/data_cleaning.sql) top to bottom in MySQL Workbench (or any MySQL client)
4. The final cleaned dataset will be in the `layoffs_staging2` table

## Project Structure

```
Data Cleaning/
├── dataset/
│   └── layoffs.csv          # raw dataset
├── sql/
│   └── Data Cleaning.sql    # full cleaning pipeline (4 stages, commented)
└── README.md
```

---
*Part of a data analytics portfolio project.*
