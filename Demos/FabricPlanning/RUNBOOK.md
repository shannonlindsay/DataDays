# Runbook · Stop Reporting the Plan. Start Planning in Fabric.

38 of 60 minutes are live. Four acts, one plan item, one story. Menu names below follow Microsoft Learn as of November 2026. If a button has moved, say so out loud: it's a live product and the audience will relate.

## 10 minutes before
- Open in separate tabs: the `Contoso Planning` semantic model, the live plan `Contoso Plan FY27`, the backup plan, and the Power BI report (if you built one).
- Zoom the browser to 125% so the grid is readable on stream.
- Have the four scenario cards below ready.

---

## Act 1 · Connect it (10 min): the plan sits on the actuals you already trust
**Say:** "Every month we export actuals from Power BI and paste them into a budget file. Today we skip the paste."

1. Open `Contoso Plan FY27`. Select **Planning**, name the sheet `Revenue plan FY27`, **Create**.
2. **Data pane > Add.** Pick the `Contoso Planning` semantic model, **Add**, then **Connect**. (No shared cloud connection needed; it uses your signed-in identity.)
3. Rows: `dim_region[region]`, then `dim_category[category]`. Columns: `dim_month[year]`, `dim_month[quarter]` and `dim_month[month_num]`. Values: `Actuals`, `Budget`, `Actual COGS`.
   - `month_num` is needed for Act 2: forecasting and Close Period work on months, and the sheet only recognizes the time axis with the numeric month column (the text column `month` doesn't work).
   - `Actual COGS` is only needed if the chat picks scenario A (a forecast can only be based on a measure that is already in the sheet).
   - Optional: add `Variance % to date` to show the -14.5% directly.
4. Expand Europe. Point at **Tents**.
   - If the pager at the bottom of the grid shows "1 of 2", North America is on page 2. Zoom the grid out with the zoom control at the bottom right (80% fits all 25 rows at 1920x1080).

**What you should see:** the same numbers as the Power BI report, live from the model. The total is about +1.3% vs budget; Europe / Tents is about -14.5% for Jan to Oct.
**Careful at year level:** the 2026 Budget column holds all 12 months, Actuals only Jan to Oct. Compared there, Europe / Tents looks like about -25%. Say "Jan to Oct" and use `Variance % to date`, or expand 2026 to the months.
**Watch for:** no export, no copy. Row-level security applies to whoever opens the sheet.
**Line:** "The report says we're fine. The report is reporting the plan. Let's start planning."

## Act 2 · Forecast it (10 min): where are we actually heading?
**Say:** "A budget is a promise from last year. A forecast is our best guess from today."

1. **Model > Forecast.** Insert a forecast measure; for closed periods choose **Link to measure** with source `Actuals`. Set the forecast period to end in **Dec 2027**.
2. **Model > Period > Close Period.** Under **Close Period till** choose **Custom** and set **Oct 2026**, then **Preview > Save**. The default is relative ("Previous Month" or "Previous Half Year", depending on today's date), so without Custom you close the wrong months. This is how "closing" works: actuals replace the forecast for every closed month.
3. **Model > Predict.** Historic range: the 24 closed months (Nov 2024 to Oct 2026). Forecast range: Nov 2026 to Dec 2027. **Save Forecast.**
(Microsoft Learn: *Fabric planning tutorial part 3*, which generates a statistical forecast from 24 months of actuals with Trend Decomposition with MSTL, closes a month as actuals arrive, and extends the horizon.)

**What you should see:** a seasonal curve (summer peaks for most categories, winter peak for Lighting). Europe / Tents keeps trending below last year. The 2027 forecast total came out at about $22.0M in our test run (Dec 1, 2026); the exact value can differ slightly.
**Watch for:** the forecast is a starting point, not an answer. People adjust it.
**Line:** "Rolling forecast: twelve months ahead, every month, without rebuilding the spreadsheet."

## Poll (2 min): the chat picks the what-if
Show the poll slide. A, B, C or D. Use the winner in Act 3. If the vote is close, do two.

| Option | Scenario | What to change in the simulation |
|---|---|---|
| **A** Supplier shock | Tent costs up again | COGS for Tents +12% (all regions). Needs a `COGS Forecast` (Act 2 steps 1 to 3 on `Actual COGS`); build it before the session. |
| **B** Europe slows | Demand drop | Revenue for Europe -15% |
| **C** Double down | Lighting keeps winning | Revenue for Lighting +25% |
| **D** Raise prices | Price up, volume dips | Revenue +5% all categories (and talk through a 3% volume dip) |

## Act 3 · What-if it (10 min): test the decision before you make it
**Say:** "This is the part a report can't do. We change the future and watch the numbers move."

1. Select the **Forecast** column header (scenario A: **COGS Forecast**). **Planning tab > Insert Column > Simulate.** Keep "Simulation based on" set to that column. Set **Value Range** to 25. **Create.**
2. A `(Simulation)` column appears. Apply the winning scenario with the slider or by typing a % in the cell (e.g. `-15%` on Europe). If the column shows "…" instead of the total, drag its header edge wider.
3. Show the totals move. Compare the simulation to the forecast side by side. (The sheet has no margin measure, so gross margin doesn't move on screen; for scenario A talk through the cost effect in the COGS columns.)
4. If time allows, create a second scenario (e.g. **Best case**) and compare both.

**What you should see:** totals recalculate instantly up the hierarchy.
**Watch for:** the simulation is a copy. The real plan isn't touched until you commit.
**Line:** "Multi-driver what-ifs used to be a weekend in Excel. That took ninety seconds."
(Microsoft Learn: *Fabric planning tutorial part 11* walks through Insert Column > Simulate with the same steps.)

## Act 4 · Commit it (8 min): write it back, so the plan shows up everywhere
**Say:** "A plan nobody can see is just an opinion. Let's publish it."

1. **Writeback ribbon > Add destination.** Pick your SQL connection and the database `contoso_planning_db` (README setup step 7), schema `dbo`, table `contoso_plan_fy27`, **Add**. Trigger the first writeback.
2. **Add table to semantic model.** **Next.** **+ New relationship**: `Region` to `dim_region[region]` and `Category` to `dim_category[category]` (writeback table many-to-one). **Review > Apply to model.**
3. Refresh the Data pane: the table appears with a `Plan` prefix in the semantic model.
4. Open `contoso_planning_db` and run `plan_vs_actual.sql`. The writeback table is in long format: one row per sheet cell, with the sheet column in `ValueColumnName`.
5. Optional tour: open Power BI on the same model and put Actuals, Budget and the new plan side by side. Or ask a data agent / Copilot "Which region misses its FY27 plan in Q1?". Learn notes the writeback table is added to the model's ontology automatically, so agents can answer questions about the plan.

**What you should see:** the plan as rows in SQL and as a table in the model, joined to the same dimensions as actuals.
**Watch for:** you can't write back to composite semantic models; the kit's model isn't one.
**Line:** "Actuals, forecast, decision, action. One model, no copy-paste."

---

## If something goes wrong

| Symptom | Fix |
|---|---|
| Can't create a Plan item, or it errors on create | You're Contributor, or planning isn't enabled. Switch to the backup plan and narrate. |
| Semantic model won't connect | Check the XMLA tenant and capacity settings. On the day: switch to the backup plan. |
| You're on Safari | Planning doesn't support Safari. Use Edge or Chrome. |
| Simulation column won't insert | Save the sheet first (it may prompt you), then try again. |
| Writeback fails | Check the SQL database connection exists for the plan. Show the backup plan's writeback table instead. |
| Writeback refuses the database as an "application database" | That's the plan's own metadata database. Use `contoso_planning_db` (README setup step 7). |
| "Composite model does not support Direct Lake on SQL mode" on Add table to semantic model | The model was created as Direct Lake on SQL. Recreate it from the lakehouse with **New semantic model** (Direct Lake on OneLake), README setup step 4. |
| Forecast or Close Period doesn't recognize the months | Put the numeric `dim_month[month_num]` in the columns, not the text column `month` (Act 1 step 3). |
| Writeback to model is refused | Composite models aren't supported. Use the kit's model as built. |
| Anything else, live | Switch to `Contoso Plan FY27 - backup`. It has every act done. |
