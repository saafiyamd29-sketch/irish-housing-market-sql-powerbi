-- ============================================================================
-- IRISH RESIDENTIAL PROPERTY PRICE INDEX (RPPI) ANALYSIS (CSO HPM09)
-- Author: Saafiya Mudanaldesai | Tool: SQLite | Source: CSO Ireland (Base 2015=100)
-- ============================================================================
-- 1. DATA QUALITY & COMPLETENESS AUDIT
SELECT
COUNT(*) AS total_rows,
SUM(CASE WHEN VALUE IS NULL OR TRIM(VALUE) = '' THEN 1 ELSE 0 END) AS missing_values,
COUNT(DISTINCT "Type of Residential Property") AS property_categories,
MIN(Month) AS earliest_period,
MAX(Month) AS latest_period
FROM housing_data;
-- 2. LATEST REGIONAL PROPERTY PRICE INDEX RANKING (HOUSES VS. APARTMENTS)
WITH LatestMonth AS (
SELECT MAX(Month) AS max_month
FROM housing_data
WHERE VALUE IS NOT NULL AND TRIM(VALUE) != ''
)
SELECT
h.Month,
h."Type of Residential Property" AS region_property_type,
CAST(h.VALUE AS REAL) AS price_index,
ROUND(CAST(h.VALUE AS REAL) - 100, 1) AS pct_change_since_2015,
RANK() OVER (ORDER BY CAST(h.VALUE AS REAL) DESC) AS index_rank
FROM housing_data h
JOIN LatestMonth lm ON h.Month = lm.max_month
WHERE h."Statistic Label" = 'Residential Property Price Index'
AND h.VALUE IS NOT NULL
AND TRIM(h.VALUE) != ''
ORDER BY price_index DESC;
-- 3. DUBLIN VS. NATIONAL EXCLUDING DUBLIN VS. MID-WEST (LIMERICK REGION)
SELECT
SUBSTR(Month, 1, 4) AS year,
"Type of Residential Property" AS market_segment,
ROUND(AVG(CAST(VALUE AS REAL)), 2) AS avg_annual_index
FROM housing_data
WHERE "Statistic Label" = 'Residential Property Price Index'
AND "Type of Residential Property" IN (
'National - all residential properties',
'Dublin - all residential properties',
'National excluding Dublin - all residential properties',
'Mid-West - houses'
)
AND VALUE IS NOT NULL AND TRIM(VALUE) != ''
GROUP BY SUBSTR(Month, 1, 4), "Type of Residential Property"
ORDER BY year DESC, avg_annual_index DESC;
-- 4. YEAR-OVER-YEAR (YoY) ANNUAL GROWTH USING LAG() WINDOW FUNCTION
WITH AnnualIndex AS (
SELECT
SUBSTR(Month, 1, 4) AS year,
"Type of Residential Property" AS segment,
ROUND(AVG(CAST(VALUE AS REAL)), 2) AS avg_index
FROM housing_data
WHERE "Statistic Label" = 'Residential Property Price Index'
AND "Type of Residential Property" IN (
'National - all residential properties',
'Dublin - all residential properties',
'National excluding Dublin - all residential properties'
)
AND VALUE IS NOT NULL AND TRIM(VALUE) != ''
GROUP BY SUBSTR(Month, 1, 4), "Type of Residential Property"
)
SELECT
year,
segment,
avg_index,
LAG(avg_index) OVER (PARTITION BY segment ORDER BY year) AS prev_year_index,
ROUND(
((avg_index - LAG(avg_index) OVER (PARTITION BY segment ORDER BY year)) /
LAG(avg_index) OVER (PARTITION BY segment ORDER BY year)) * 100,
2
) AS yoy_growth_pct
FROM AnnualIndex
ORDER BY segment, year DESC;
-- 5. POST-2015 CUMULATIVE INFLATION BY REGION
WITH YearlySummary AS (
SELECT
SUBSTR(Month, 1, 4) AS year,
"Type of Residential Property" AS region_type,
ROUND(AVG(CAST(VALUE AS REAL)), 2) AS avg_index
FROM housing_data
WHERE "Statistic Label" = 'Residential Property Price Index'
AND VALUE IS NOT NULL AND TRIM(VALUE) != ''
GROUP BY SUBSTR(Month, 1, 4), "Type of Residential Property"
)
SELECT
region_type,
MAX(CASE WHEN year = '2015' THEN avg_index END) AS index_2015,
MAX(CASE WHEN year = (SELECT MAX(year) FROM YearlySummary) THEN avg_index END) AS latest_year_index,
ROUND(
MAX(CASE WHEN year = (SELECT MAX(year) FROM YearlySummary) THEN avg_index END) - 100,
2
) AS cumulative_gain_since_2015_pct
FROM YearlySummary
GROUP BY region_type
HAVING latest_year_index IS NOT NULL
ORDER BY cumulative_gain_since_2015_pct DESC;
