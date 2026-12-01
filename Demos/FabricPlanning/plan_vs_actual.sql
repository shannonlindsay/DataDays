-- Run in the writeback database contoso_planning_db AFTER the first writeback (Act 4).
-- The writeback table name is whatever you typed in Writeback > Add destination.
-- The kit assumes: dbo.contoso_plan_fy27.
--
-- The writeback table is in LONG format: one row per cell of the planning sheet.
--   Region, Category, Year, Quarter, Month_num   the row and column members of that cell
--   ValueColumnName                              the sheet column it came from (Actuals, Forecast,
--                                                your simulation's title, ...)
--   Value                                        the number
-- Subtotals are written too: their level columns hold 'All'. Summing without filtering them out
-- counts every number several times (once per hierarchy level).
-- Tested on Dec 1, 2026 against a real writeback of this kit (Fabric trial capacity).

-- 1. What did the plan write? (one row per cell, subtotals included)
SELECT TOP 20 * FROM dbo.contoso_plan_fy27;

-- 2. Which sheet columns are in there?
SELECT ValueColumnName, COUNT(*) AS cells
FROM dbo.contoso_plan_fy27
GROUP BY ValueColumnName
ORDER BY ValueColumnName;

-- 3. Plan by region for FY27, leaf cells only (no 'All' on any level).
--    Replace 'Forecast' with your simulation's title (query 2 lists them) to see the scenario the chat picked.
SELECT Region, SUM(Value) AS plan_fy27
FROM dbo.contoso_plan_fy27
WHERE ValueColumnName = 'Forecast' AND [Year] = '2027'
AND Region <> 'All' AND Category <> 'All' AND Quarter <> 'All' AND Month_num <> 'All'
GROUP BY Region
ORDER BY plan_fy27 DESC;
-- Our test, 'Forecast': North America 7,740,874.79 · Europe 5,944,942.55 · Asia Pacific 4,868,790.26 ·
-- Latin America 3,420,523.76, the same totals the grid shows. With the simulation column of scenario B
-- (Europe -15%) instead, Europe drops to 5,053,201.19 and the other regions stay the same.

-- 4. Shortcut without the leaf filters: the subtotal rows already hold the sums. They are stored rounded,
--    so they can differ from query 3 by a cent or two.
SELECT Region, Value AS plan_fy27
FROM dbo.contoso_plan_fy27
WHERE ValueColumnName = 'Forecast' AND [Year] = '2027'
AND Region <> 'All' AND Category = 'All' AND Quarter = 'All' AND Month_num = 'All'
ORDER BY plan_fy27 DESC;
