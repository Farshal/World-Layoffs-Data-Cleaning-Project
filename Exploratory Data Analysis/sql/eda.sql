-- EXPLORATORY DATA ANALYSIS (EDA): World Layoffs Dataset
-- Database: MySQL
-- Input table: layoffs_staging2 (cleaned in the Data Cleaning
--              project)
-- Goal: explore the cleaned data to answer key business

-- General look at the cleaned dataset before diving into analysis
SELECT *
FROM layoffs_staging2
;

-- ------------------------------------------------------------
-- Q1: What is the single largest layoff event, and the highest percentage of a company's workforce laid off at once?

SELECT MAX(total_laid_off), MAX(percentage_laid_off)
FROM layoffs_staging2
;


-- Q2: Which companies laid off 100% of their workforce (percentage_laid_off = 1), ranked by how large the company was (using funds raised as a proxy for company size)? Useful to spot large, well-funded companies that shut down entirely, vs small startups.

SELECT *
FROM layoffs_staging2
WHERE percentage_laid_off = 1
ORDER BY funds_raised_millions DESC
;

-- Q3: Which companies had the highest total number of employees laid off (summed across all their layoff events)?

SELECT company, SUM(total_laid_off) AS total
FROM layoffs_staging2
GROUP BY company
ORDER BY 2 DESC
;

-- Q4: What time period does this dataset cover? Needed as context before doing any time-based analysis.

SELECT MIN(`date`) AS since, MAX(`date`) AS `until`
FROM layoffs_staging2
;

-- Q5: Which industries were hit hardest by layoffs overall?

SELECT industry, SUM(total_laid_off) AS total
FROM layoffs_staging2
GROUP BY industry
ORDER BY 2 DESC
;


-- Q6: Which countries had the highest total layoffs?

SELECT country, SUM(total_laid_off) AS total
FROM layoffs_staging2
GROUP BY country
ORDER BY 2 DESC
;


-- Q7: How did total layoffs change year over year?

SELECT YEAR(`date`) AS `year`, SUM(total_laid_off) AS total
FROM layoffs_staging2
GROUP BY `year`
ORDER BY 1 DESC
;


-- Q8: Which company funding/growth stage (e.g. Post-IPO, Series C, Acquired) saw the most layoffs? Useful to see whether layoffs concentrate in mature (Post-IPO) companies or early-stage startups.

SELECT stage, SUM(total_laid_off) AS total
FROM layoffs_staging2
GROUP BY stage
ORDER BY 2 DESC
;


-- Q9: What is the month-by-month trend of total layoffs? `SUBSTRING(date,1,7)` extracts the "YYYY-MM" portion of the date to group by month.

SELECT SUBSTRING(`date`, 1, 7) AS `month`,
    SUM(total_laid_off)
FROM layoffs_staging2
WHERE SUBSTRING(`date`, 1, 7) IS NOT NULL
GROUP BY `month`
ORDER BY 1 ASC
;


-- Q10: Same trend but aggregated by year only (`SUBSTRING(date,1,4)` extracts just "YYYY")

SELECT SUBSTRING(`date`, 1, 4) AS `year`,
    SUM(total_laid_off)
FROM layoffs_staging2
WHERE SUBSTRING(`date`, 1, 4) IS NOT NULL
GROUP BY `year`
ORDER BY 1 ASC
;


-- Q11: Rolling (cumulative) total of layoffs by month A CTE first aggregates total layoffs per month, then a window function (SUM() OVER (ORDER BY month)) adds them up progressively - this shows the running total over time, which is useful for a cumulative trend chart.

WITH Rolling_Total AS
(
    SELECT SUBSTRING(`date`, 1, 7) AS `month`,
        SUM(total_laid_off) AS total_off
    FROM layoffs_staging2
    WHERE SUBSTRING(`date`, 1, 7) IS NOT NULL
    GROUP BY `month`
    ORDER BY 1 ASC
)
SELECT `month`, total_off,
    SUM(total_off) OVER (ORDER BY `month`) AS rolling_total
FROM Rolling_Total
;


-- Q12: Same rolling/cumulative total, but by year instead of by month

WITH Rolling_Total AS
(
    SELECT SUBSTRING(`date`, 1, 4) AS `year`,
        SUM(total_laid_off) AS total_off
    FROM layoffs_staging2
    WHERE SUBSTRING(`date`, 1, 4) IS NOT NULL
    GROUP BY `year`
    ORDER BY 1 ASC
)
SELECT `year`, total_off,
    SUM(total_off) OVER (ORDER BY `year`) AS rolling_total
FROM Rolling_Total
;


-- Q13: Which companies had layoffs in MORE THAN ONE calendar year (i.e. repeated layoff events, not just a single round)?
-- Step 1 (CTE `company_year_totals`): total layoffs per company per year - same logic as grouping by company + year.
-- Step 2: count how many distinct years each company appears in, then filter (HAVING) to companies with more than 1 year. HAVING is used instead of WHERE because we are filtering on an aggregated value (COUNT), which WHERE cannot do.

WITH company_year_totals AS (
    SELECT
        company,
        YEAR(`date`) AS `year`,
        SUM(total_laid_off) AS total_off
    FROM layoffs_staging2
    GROUP BY company, `year`
)
SELECT
    company,
    COUNT(DISTINCT `year`) AS num_years,
    GROUP_CONCAT(DISTINCT `year` ORDER BY `year`) AS years_list,
    SUM(total_off) AS total_layoffs_all_years
FROM company_year_totals
GROUP BY company
HAVING COUNT(DISTINCT `year`) > 1
ORDER BY total_layoffs_all_years DESC;


-- Q14: Top 3 companies with the highest layoffs, FOR EACH YEAR
-- Step 1 (CTE `Company_Year`): total layoffs per company per year
-- Step 2 (CTE `Company_Year_Rank`): rank companies within each year using DENSE_RANK() - PARTITION BY year resets the ranking for every year, so "rank 1" means the top company of THAT specific year, not overall.
-- Step 3: keep only rank 1-3 per year -> top 3 companies/year.

WITH Company_Year AS
(
    SELECT company, YEAR(date) AS years, SUM(total_laid_off) AS total_laid_off
    FROM layoffs_staging2
    GROUP BY company, YEAR(date)
),
Company_Year_Rank AS (
    SELECT company, years, total_laid_off,
        DENSE_RANK() OVER (PARTITION BY years ORDER BY total_laid_off DESC) AS ranking
    FROM Company_Year
)
SELECT company, years, total_laid_off, ranking
FROM Company_Year_Rank
WHERE ranking <= 3
AND years IS NOT NULL
ORDER BY years ASC, total_laid_off DESC;
