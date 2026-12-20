Irish Residential Property Price Index (RPPI) Analysis — SQL & Power BI

Author: Saafiya Mudanaldesai | LinkedIn | Location: Ireland (Stamp 1G)
Data Source: Central Statistics Office (CSO) Ireland — Dataset HPM09 (Base 2015 = 100)

Project Overview

An end-to-end SQL and Power BI analytics project examining residential property price trends across Ireland from 2005 to 2026. Using official CSO Ireland (HPM09) records, this analysis compares national price recovery, Dublin vs. non-Dublin regional inflation, and house vs. apartment market dynamics.

Key Business Insights

• Regional Surge Outpaces Dublin: Post-2015 cumulative property price growth in regional markets—led by Midland houses (+182.1%), West houses (+171.1%), Border houses (+160.9%), and Mid-West / Limerick houses (+147.2%)—nearly doubled the cumulative percentage growth of Dublin residential properties (+77.8%).
• National Index Milestone: The overall Residential Property Price Index reached 217.50 (+117.5% above the 2015 baseline), highlighting sustained multi-year housing demand across Irish counties.
• Houses vs. Apartments Divergence: Regional houses experienced substantially steeper index gains than Dublin apartments, underscoring localized supply constraints outside the capital.

Power BI Dashboard & DAX Modeling


DAX Measures & Data Model

dax
Latest Price Index = 
CALCULATE(
    AVERAGE('hpm09'[VALUE]),
    'hpm09'[Year] = 2026,
    'hpm09'[Statistic Label] = "Residential Property Price Index"
)

Gain Since 2015 % = ([Latest Price Index] - 100) / 100

Mid-West House Index = 
CALCULATE(
    [Latest Price Index],
    'hpm09'[Type of Residential Property] = "Mid-West - houses"
)
Use code with caution.

SQL Analysis (housing_market_analysis.sql)

The SQL script performs:
1. Data Quality & Completeness Audit: Validates row counts, missing values, and date coverage (2005M01–2026M10).
2. Regional Ranking (RANK() Window Function): Ranks all Irish property segments by latest RPPI score and cumulative post-2015 percentage gain.
3. Dublin vs. Mid-West & Non-Dublin Comparison: Aggregates annual average indices across key regional benchmarks.
4. Year-over-Year Inflation (LAG() Window Function): Computes annual index changes and YoY percentage growth rates.

Tech Stack

• SQL & Data Auditing: SQLite (DB Browser for SQLite) — CTEs, Window Functions (RANK(), LAG()), Conditional Aggregation
• BI & Data Modeling: Power BI Desktop, Power Query (ETL), DAX Measures, Interactive Filtering
