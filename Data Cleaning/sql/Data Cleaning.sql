-- Farshal's First Project
-- DATA CLEANING PROJECT: World Layoffs Dataset
-- Database: MySQL
-- Goal: Clean a raw dataset of global company layoffs so it is
--       ready for analysis. Four stages:
--         1. Remove duplicates
--         2. Standardize the data
--         3. Handle NULL / blank values
--         4. Remove unnecessary columns/rows

USE world_layoff;

-- Quick look at the raw data before doing anything
SELECT *
FROM layoffs
;

-- Create a staging (working copy) table
-- Best practice: never clean data directly on the raw/original table. 
-- I duplicate the structure first, then copy the data,
-- so the raw table stays untouched as a backup.

CREATE TABLE layoffs_staging
LIKE layoffs;

SELECT *
FROM layoffs_staging
;

INSERT layoffs_staging
SELECT *
FROM layoffs;

-- STAGE 1: REMOVE DUPLICATES
-- Checking Duplicate
-- MySQL has no built-in "remove duplicate rows" command, so i use ROW_NUMBER() as a workaround rows that share the exact same values across every column get row_num > 1, which flags them as duplicates.

SELECT *
FROM (
	SELECT company, location, industry, total_laid_off,percentage_laid_off,`date`,stage,country,funds_raised_millions,
		ROW_NUMBER() OVER (
			PARTITION BY company, location, industry, total_laid_off,percentage_laid_off,`date`,stage,country,funds_raised_millions
			) AS row_num
	FROM layoffs_staging
) duplicates
WHERE row_num > 1;

-- Deleting Duplicates
-- MySQL cannot DELETE directly from a query that uses a window function in a subquery, so we materialize the row_num result into a second staging table (layoffs_staging2) and delete from there instead. This table becomes our main working table for the rest of the cleaning process.

CREATE TABLE `layoffs_staging2` (
  `company` text,
  `location` text,
  `industry` text,
  `total_laid_off` int DEFAULT NULL,
  `percentage_laid_off` text,
  `date` text,
  `stage` text,
  `country` text,
  `funds_raised_millions` int DEFAULT NULL,
  `row_num` int
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;


INSERT INTO layoffs_staging2
SELECT *,
ROW_NUMBER() OVER (
			PARTITION BY company, location, industry, total_laid_off,percentage_laid_off,`date`,stage,country,funds_raised_millions
			) AS row_num
	FROM layoffs_staging
;

-- Delete every row flagged as a duplicate (row_num > 1), keeping only the first occurrence of each unique record.

DELETE
FROM layoffs_staging2
WHERE row_num > 1
;

-- After delete check, this should now return 0 rows if the delete worked
SELECT *
FROM layoffs_staging2
WHERE row_num > 1
;


-- STAGE 2: STANDARDIZE THE DATA
-- Goal: fix inconsistent text formatting so the same real-world value isn't stored as multiple different strings.

-- Checking Data
-- General look at the deduplicated table before standardizing
SELECT *
FROM layoffs_staging2
;

-- Example issue: multiple variants of "Crypto" industry (e.g. "Crypto", "CryptoCurrency", "Crypto Currency")

SELECT DISTINCT industry
FROM layoffs_staging2
WHERE industry LIKE 'Crypto%'
;

-- Check location values for inconsistencies (typos, extra spaces)
SELECT DISTINCT location
FROM layoffs_staging2
ORDER BY 1
;

-- Check country values for inconsistencies (e.g. "United States" vs "United States.")
SELECT DISTINCT country
FROM layoffs_staging2
ORDER BY 1
;

-- Updating Data
-- Remove leading/trailing whitespace from company names
UPDATE layoffs_staging2
SET company = TRIM(company)
;

-- Unify every "Crypto..." variant into a single value: "Crypto"
UPDATE layoffs_staging2
SET industry = 'Crypto'
WHERE industry LIKE 'Crypto%'
;

-- Verify the fix worked, should only show "Crypto" now
SELECT company, industry
FROM layoffs_staging2
WHERE industry LIKE 'Crypto%'
;

-- Remove a trailing period from "United States." so it matches the plain "United States" values
UPDATE layoffs_staging2
SET country = TRIM(TRAILING '.' FROM country)
WHERE country LIKE 'United States%'
;

-- Verify the update worked
SELECT DISTINCT country
FROM layoffs_staging2
ORDER BY 1
;

-- Convert the `date` column from text (e.g. "3/6/2023") into a real DATE value, so it can be used with date functions later
UPDATE layoffs_staging2
SET `date` = STR_TO_DATE(`date`, '%m/%d/%Y')
;

-- Change the column's data type from TEXT to DATE permanently
ALTER TABLE layoffs_staging2
MODIFY COLUMN `date` DATE;

-- Verify the column is now a proper date type
SELECT `date`
FROM layoffs_staging2
;

-- STAGE 3: HANDLE NULL / BLANK VALUES

-- Checking Null or Blank
-- Find rows where `industry` is missing (either NULL or empty string)
SELECT *
FROM layoffs_staging2
WHERE industry IS NULL
OR industry = ''
ORDER BY industry
;

-- Convert blank strings to proper NULL, so all "missing" values are represented consistently (makes filtering easier later)
UPDATE layoffs_staging2
SET industry = NULL
WHERE industry = ''
;

-- Spot-check specific companies known to have missing industry values, to decide how to fill them in
SELECT *
FROM layoffs_staging2
WHERE company = 'Airbnb'
OR company = 'Carvana'
OR company = 'Juul'
;

-- Logic: if the SAME company appears in multiple rows, and one row has the industry filled in while another doesn't, we can use the known value to fill the gap. Check whether this situation exists in the data:
SELECT t1.industry, t2.industry
FROM layoffs_staging t1
JOIN layoffs_staging t2
	ON (t1.company = t2.company)
WHERE (t1.industry IS NULL)
AND t2.industry IS NOT NULL
;

-- Updating NULL or blank
-- Self-join layoffs_staging2 on company name: for rows missing an industry, copy the industry value from another row of the same company that DOES have it filled in.
UPDATE layoffs_staging2 t1
JOIN layoffs_staging2 t2
	ON t1.company = t2.company
SET t1.industry = t2.industry
WHERE (t1.industry IS NULL OR t1.industry = '')
AND t2.industry IS NOT NULL
;

-- Checking non-useful row
-- Rows where BOTH total_laid_off AND percentage_laid_off are missing carry no usable information for layoffs analysis.
SELECT *
FROM layoffs_staging2
WHERE total_laid_off IS NULL AND
percentage_laid_off IS NULL
;

-- Deleting non-useful row
-- Remove those rows since they can't contribute to any analysis of layoff numbers or percentages.
DELETE
FROM layoffs_staging2
WHERE total_laid_off IS NULL AND
percentage_laid_off IS NULL
;

-- Checking again to confirm the cleanup
SELECT *
FROM layoffs_staging2
;

-- STAGE 4: REMOVE UNNECESSARY COLUMNS

-- Drop the helper `row_num` column - it was only needed to identify duplicates in Stage 1 and has no analytical value
ALTER TABLE layoffs_staging2
DROP COLUMN row_num;


-- FINAL RESULT: clean, deduplicated, standardized data
-- ready for analysis

SELECT *
FROM layoffs_staging2
;
