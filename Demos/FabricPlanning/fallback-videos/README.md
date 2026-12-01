# Fallback videos · Planning in Fabric

If a live act stalls (capacity, planner session, writeback), play the matching clip and talk over it. All clips show this kit (Contoso Outdoor) step by step as in `RUNBOOK.md`, recorded on Dec 1, 2026 on a Fabric trial capacity. No audio: the presenter narrates.

| Clip | Length | Act | What it shows | Check value |
|---|---|---|---|---|
| [act1-connect.mp4](act1-connect.mp4) | 2:22 | 1 Connect | Plan item, planning sheet, connect the `Contoso Planning` model, rows/columns/values, Europe / Tents | Europe / Tents about -14.5% vs budget (Jan to Oct) |
| [act2-forecast.mp4](act2-forecast.mp4) | 2:23 | 2 Forecast | Forecast linked to Actuals, close periods up to Oct 2026, Predict from 24 months, horizon to Dec 2027 | Forecast 2027 total 21.98M |
| [act3-a.mp4](act3-a.mp4) | 1:16 | Poll A | Preparation: a COGS forecast (6x speed, labeled), then simulation "A · Supplier shock", Tents COGS +12% in all regions | COGS 2027: 11,591.43 to 11,909.05 thousand |
| [act3-b.mp4](act3-b.mp4) | 0:35 | Poll B | Simulation "B · Europe slows", Europe -15% | 21.98M to 21.08M |
| [act3-c.mp4](act3-c.mp4) | 0:56 | Poll C | Simulation "C · Lighting double down", Lighting +25% in all regions | 21.98M to 22.91M |
| [act3-d.mp4](act3-d.mp4) | 0:36 | Poll D | Simulation "D · Price +5%" on the total | 21.98M to 23.07M |
| [act4-commit.mp4](act4-commit.mp4) | 2:12 | 4 Commit | Writeback to `contoso_planning_db.dbo.contoso_plan_fy27`, first writeback, table added to the model with relationships to `dim_region` and `dim_category` | Review page: no conflicts, 2 relationships |
| [act4-sql.mp4](act4-sql.mp4) | 0:28 | 4 Commit | SQL query on the writeback table, plan by region | Europe 5,053,201.19 = 5.05M in the grid |

Act 4 commits scenario B, the last one recorded. If the chat picks another scenario, say so: "we committed scenario B in the recording".

## How the clips are cut

- Only waits are sped up (the screen doesn't change for 4 seconds or more, found with ffmpeg `freezedetect`, not picked by hand). Every sped-up part shows a badge top right with its factor and its real length.
- The moment a result appears plays in real time. At each decision or result the picture zooms in and frames it; the rest is slightly dimmed.
- Each step's title is shown as a caption for its first seconds, so a clip can be followed without narration.
- No pixel of the screen content is changed. 1920x1080, 60 fps, H.264.

`*-poster.png` is a still of each clip's result, for example as the poster frame of a video embedded in PowerPoint (Insert > Video > This Device, then Poster Frame > Image from File). Tip: put each clip on a hidden slide right after its live slide; in the slide show, type the slide number and press Enter to jump there.

The setup steps the recording needed beyond the current README and RUNBOOK are in the pull request "FabricPlanning kit: fix setup and runbook so all four acts run end to end".
