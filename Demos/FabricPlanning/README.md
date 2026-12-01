# Planning in Fabric demo kit
**AI @Work · Let's Build Something · Stop Reporting the Plan. Start Planning in Fabric.**

Everything a presenter needs to run the live demo in their own tenant. Start here, then use RUNBOOK.md on the day.

## The story in one breath
Contoso Outdoor sells tents, backpacks, footwear, lighting and sleeping bags in four regions. The monthly report says the company is **+1.3% vs budget**, so everyone relaxes. Look underneath and **Tents in Europe are -14.5%** (a supplier delay since July, and tent costs went up in August), while **Lighting is +15% to +19% everywhere**. Reporting the plan tells you you're fine. Planning tells you what to do about it. In 38 minutes we connect a plan to the actuals, build a rolling forecast, let the chat pick a what-if scenario, then write the decision back so Power BI and agents can use it.

## What's in the kit

| File | What it is |
|---|---|
| `sales_actuals.csv` | 480 rows: 24 months of actuals (Nov 2024 to Oct 2026) by month, region and category. Units, revenue, COGS. |
| `budget_2026.csv` | 240 rows: the FY2026 budget, set last year. This is "the plan we keep reporting". |
| `dim_region.csv`, `dim_category.csv` | 4 regions, 5 categories. |
| `Planning in Fabric - setup.ipynb` | Loads the CSVs as Delta tables, adds a month calendar to Dec 2027, and prints the variance check. |
| `measures.dax` | The measures and relationships for the semantic model. |
| `plan_vs_actual.sql` | Queries for the writeback table in Act 4. |
| `RUNBOOK.md` | Click by click for each act, what to say, what you should see, and what to do when it breaks. |

All data is fictional. Contoso and Fabrikam are Microsoft's fictional company names.

## What you need (check these a week out)

- A workspace on **Fabric capacity F2 or higher, or a Fabric trial**.
- Your role on that workspace is **Member or Admin**. Contributor isn't enough: planning needs to create connections and embed tokens.
- Tenant settings (ask your Fabric admin): **Integration settings > Allow XMLA Endpoints and Analyze in Excel with on-premises semantic models**, and **Developer settings > Service principals can call Fabric public APIs**. Capacity setting **XMLA Endpoint = Read Only or Read Write**.
- **Microsoft Edge or Google Chrome.** Safari isn't supported for planning.
- Not supported: B2B guest accounts and workspaces that use private links. Present from a normal member account.

Source: Microsoft Learn, *Fabric planning tutorial part 0: Introduction and environment setup*. Check it the week you present; this product moves fast.

## Set up (about 30 minutes, do it the day before)

1. **New item > Lakehouse**, name it `contoso_planning_lh`.
2. In **Files**, create a folder `raw` and upload the four CSVs from this folder.
3. **Import > Notebook > From this computer** and import `Planning in Fabric - setup.ipynb`. Attach `contoso_planning_lh`, then **Run all**. The last cell should show Europe / Tents at about -14.5%.
4. In the lakehouse itself (not its SQL analytics endpoint), select **New semantic model**. Name it `Contoso Planning` and add `fact_sales`, `fact_budget_2026`, `dim_month`, `dim_region` and `dim_category`. Created this way, the model uses **Direct Lake on OneLake**. Act 4 needs that: *Add table to semantic model* adds a SQL database table, and a Direct Lake on SQL model refuses it with "Composite model does not support Direct Lake on SQL mode". If you create the model from the SQL analytics endpoint instead, pick **Direct Lake on OneLake** in the dialog.
5. Open the model, create the six relationships and the measures in `measures.dax`. Hide the ID columns.
6. **New item > Plan**, name it `Contoso Plan FY27`. A Fabric SQL database is created alongside it automatically (it stores the plan's metadata).
7. **New item > SQL database**, name it `contoso_planning_db`. This is the writeback destination for Act 4. The plan's own metadata database can't be used: the writeback dialog refuses it as an application database.
8. Do a **full dry run of all four acts** (RUNBOOK.md) in a second plan item named `Contoso Plan FY27 - backup`. Keep it. It's your safety net on the day.

**If the plan won't connect to the new semantic model** in your dry run, don't fight it the day before. Use Microsoft's own sample instead: download `Northwind_FMCG.pbix` from the Fabric Samples GitHub repository, **Import > Report, Paginated Report or Workbook**, and follow the same acts with its Sales Transactions table. A "missing data source credentials" refresh warning on that file can be ignored (Microsoft Learn says so too).

## Expected numbers (so you know the demo is behaving)

| Check | Expected |
|---|---|
| FY2026 actuals Jan to Oct | about $17.9M revenue |
| FY2026 budget Jan to Oct | about $17.7M (so +1.3%) |
| Europe / Tents vs budget, YTD | about -14.5% (the worst cell), with `Variance % to date`. The sheet's 2026 year column shows about -25% instead, because the budget there includes Nov and Dec. |
| Lighting vs budget, YTD | +15% to +19% in every region |
| Gross margin, Jan to Oct 2026 | about 47.7% |
| FY2025 revenue | about $18.5M |

## Reset between sessions

- Delete the writeback rows (or the whole writeback table `dbo.contoso_plan_fy27`) in `contoso_planning_db`.
- Delete the live plan item if you want a truly clean start, and recreate it (step 6). The backup plan stays untouched.
- The lakehouse tables don't change during the demo, so there's nothing to reset there.

## Sources
Microsoft Learn: *What is planning in Fabric?*, *Get started with planning sheets*, *Fabric planning tutorial* (parts 0, 3 and 11), *Write back planning data to semantic models*. FabCon and SQLCon Recap session "From Insight to What If?" (Nov 2026) for feature status.
