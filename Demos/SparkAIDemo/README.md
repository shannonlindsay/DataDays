# Spark in Fabric demo kit
**AI @Work · Let's Build Something · From Raw Data to AI-Ready: Spark in Fabric**

Everything you need to repeat the live demo in any tenant, in EN, PT or ES. The data, code, table and column names stay in English for every language version. Translate the talk track, the chat questions and the `generate_response` prompts.

This is what you'll need to recreate what the presenters demonstrated in their session!

## What changed (December 2026)

If you set up an earlier version of this kit, here's what's different.

| Change | Why |
|---|---|
| **Preflight pins the AI model:** `gpt-5-mini`, low reasoning effort, default temperature | Without it, some workspaces got a `404` "Deployment endpoint is unavailable" from every AI Function. |
| **Tables live in schemas:** `live.*` for the live notebook, `backup.*` for the backup notebook (they used to be `backup_*` tables) | So the tables can be a data agent source. In testing, the data agent didn't list tables in the default `dbo` schema. Create the lakehouse with **Lakehouse schemas** on. |
| **`.localCheckpoint()` is commented out** | It caused errors across cells. Without it, each display or save in Acts 3 and 4 re-runs the AI calls on the 50-row sample. |
| **The `ai.stats` cell is gone** | It didn't show anything in testing. |

## What's in the kit

| File | What it is |
|---|---|
| `reviews.csv` | 42 rows of fictional customer reviews for "Contoso Outdoor" (tents, backpacks, boots…). Messy on purpose. |
| `reviews.json` | 28 more reviews, one per line, from the "mobile app". Has an extra `app_version` column and no `channel` column. |
| `Spark in Fabric - live demo.ipynb` | The notebook you run live: Preflight, Reset, then one cell per step for Acts 1–4. Writes to the `live` schema. Same cells as the deck's speaker notes. |
| `Spark in Fabric - backup.ipynb` | Runs every act end to end, including all four poll options, into its own `backup` schema. Run it once before the session and keep it open. |
| `README.md` | This guide. |

The data is entirely fictional. "Fabrikam" and "Contoso" are Microsoft's fictional company names.

## The mess, on purpose

| Problem | Where | Fixed in |
|---|---|---|
| 9 duplicate rows (5 inside the CSV, 4 repeated in the JSON) | both files | Act 2, `dropDuplicates` |
| 3 reviews with no text (empty or just spaces) | CSV | Act 2, `filter` |
| Two date formats (`2026-10-03` and `10/03/2026`), plus one `N/A` | CSV | Act 2, `try_to_timestamp` |
| Ratings written as `4.0`, `3 stars`, `5/5`, `five`, or left blank | CSV and JSON | Act 2, `regexp_extract` + `try_cast` |
| Cities as `SEATTLE`, ` seattle `, `seattle` | both files | Act 2, `initcap` + `trim` |
| Different columns in each file | CSV vs JSON | Act 1, `unionByName(allowMissingColumns=True)` |
| Reviews in English, Spanish and Portuguese | both files | Act 3: AI Functions handle all three |

## Set up (about 10 minutes, do it the day before)

1. **Workspace** on paid Fabric capacity (F2 or higher, or a P edition). Your admin must have the tenant switch for *Copilot and other features powered by Azure OpenAI* on (and cross-geo processing, if your region needs it).
2. **New item > Lakehouse**, name it `reviews_lh`, and keep **Lakehouse schemas** checked (it's on by default). The notebooks create two schemas in it: `live` and `backup`.
3. In the lakehouse, under **Files**, create a folder `raw` and upload `reviews.csv` and `reviews.json`.
4. In the workspace: **Import > Notebook > From this computer**, and import both `.ipynb` files.
5. Open each notebook, and in the **Explorer** pane add `reviews_lh` as the lakehouse.
6. Check the notebook uses **Runtime 1.3 or later** (workspace settings > Data Engineering/Science > Spark settings). AI Functions need it.
7. Open the **backup** notebook and select **Run all**. Save it. This is your full dry run too: if it finishes, the live notebook will work.
8. *Optional, for Act 4:* to show a **data agent**, add `reviews_lh` as its data source and select the tables in the `live` or `backup` schema.

## On the day

1. 10 min before: open the live notebook, run **Preflight** (starts Spark, checks the files, pins the AI model and creates the `live` schema), then **Reset**.
2. Have the backup notebook open in a second tab.
3. Run the cells in order, following the deck's speaker notes.
4. Expect Act 3's later cells and Act 4's save to take about as long as the first AI cell: with no caching, each one re-runs the AI calls.

## What you should see (expected results)

| Step | Expected result |
|---|---|
| Preflight | `found: reviews.csv` and `found: reviews.json`, then `AI Functions ready: gpt-5-mini` and `Schema ready: live` |
| Act 1, cell 2 | Every column is `string`. `42 CSV rows + 28 JSON rows = 70 rows`. |
| Act 1, cell 3 | New table `live.bronze_reviews` (refresh **Tables** and open the `live` schema to see it) |
| Act 2, cell 1 | `rows: 70 \| unique reviews: 61` |
| Act 2, cell 2 | `58 clean reviews`. Dates are real dates, ratings are 1 to 5, cities are tidy. One review keeps an empty date (it was `N/A`) and one an empty rating (it was `five`). |
| Act 3, cell 2 | 50 rows with a new AI column. Usually under a minute. |
| Act 4 | `live.gold_reviews_enriched` (50 rows) and `live.gold_review_insights` (one row per topic + mood) |

Talking point in Act 2: `initcap` turns `ciudad de méxico` into `Ciudad De México`. Spark did exactly what we asked, not what we meant. Always check the output.

## Rows worth spot-checking live (Act 3, myth: "If the AI wrote it, it must be right")

| Review | Why it's interesting |
|---|---|
| R1014 *"Oh great, another tent that leaks. Just what I wanted for my birthday."* | Sarcasm: positive words, negative meaning |
| R1045 *"…is great but delivery was a disaster and support ignored me."* | Mixed: product, delivery *and* service. Which one topic wins? |
| R1033 *"Honestly the Fabrikam version is better, but … is cheaper."* | Mentions a competitor: perfect for the chat's own question |
| R1037 *"Five stars for the …, zero stars for the courier…"* | Mixed, and the word "Five" isn't the rating |
| R1023 *"It's fine. Does the job. Nothing special…"* | Neutral |

## If something goes wrong

| Symptom | Fix |
|---|---|
| `Path does not exist: Files/raw/...` | The lakehouse isn't attached, or the files aren't in a `raw` folder. Check the Explorer pane. |
| `No module named synapse.ml.spark` or `.ai` not found | The notebook is on an old runtime. Switch to Runtime 1.3 or later. |
| AI Functions return `404` "Deployment endpoint is unavailable" | The AI model isn't pinned in this session. Run **Preflight** again (it sets `gpt-5-mini`). If it still fails, change the model to `gpt-5.1` in Preflight and rerun it. |
| AI Functions error about capacity or the tenant | The workspace isn't on F2+/P, or the Azure OpenAI tenant switch is off. Switch to the backup notebook and keep narrating. |
| Preflight fails on `CREATE SCHEMA`, or a save says the schema doesn't exist | The lakehouse was created without **Lakehouse schemas**. Create a new lakehouse with the box checked (or enable schemas on this one), attach it and rerun Preflight. |
| Session won't start | Starter pools usually start in 5 to 10 seconds but it's not guaranteed. Open the backup notebook; its outputs are saved. |
| Anything else live | Switch to the backup notebook. Its tables (`backup.gold_review_insights`, etc.) also work in the SQL analytics endpoint. Write the schema as `[backup]` there: `backup` is a reserved word in T-SQL. |

## Reset between sessions

Run the **Reset** cell in the live notebook. It drops `live.bronze_reviews`, `live.silver_reviews`, `live.gold_reviews_enriched` and `live.gold_review_insights`. It doesn't touch `Files/raw` or the `backup` schema.

## Sources

Microsoft Learn: *AI Functions overview*, *Customize AI Functions with PySpark*, *ai.extract with PySpark*, *ai.generate_response with PySpark*, *Lakehouse schemas*, *Overview of Apache Spark compute in Microsoft Fabric*, *Implement medallion lakehouse architecture in Fabric*.
