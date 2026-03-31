# Home Renovation Pipeline — Agent Context

## What This Project Is

An AO workflow that manages a residential kitchen + master bathroom renovation from initial scoping
through final closeout. This is the **Anderson** renovation project in Austin, TX ($85K budget, 12 weeks).

## Project State at a Glance

| File | What It Tells You |
|---|---|
| `data/permit-tracker.json` | Current permit status for all 4 permits |
| `data/progress-report.json` | Latest construction status, schedule/budget variance |
| `data/punch-list.json` | Outstanding deficiency items needing resolution |
| `data/contractor-comparison.json` | Contractor evaluation results (after evaluate-contractors runs) |
| `data/closeout-package.json` | Final project summary (after manage-closeout runs) |

## Workflow Phases

The main pipeline `renovation-pipeline` runs in this order:

1. **scope-project** → generates `data/scope-document.json` and `data/material-selections.json`
2. **approve-scope** (manual) → homeowner reviews and approves scope
3. **evaluate-contractors** → analyzes bids in `data/contractor-bids/`, generates `data/contractor-comparison.json`
4. **approve-contractor** (manual) → homeowner selects contractor
5. **prepare-permits** → generates permit applications in `data/permit-applications/`
6. **track-permits** → monitors `data/incoming/permit-updates/` for status changes
7. **manage-construction** → reads `data/daily-logs/` and writes `data/progress-report.json`
8. **conduct-inspection** → reads `data/incoming/inspection-results/`, updates `data/punch-list.json`
9. **manage-closeout** → finalizes `data/closeout-package.json` and `reports/final-summary.md`

## Data Flow

```
config/ (static input) ──► agents ──► data/ (generated JSON)
                                          ──► reports/ (generated markdown)
data/incoming/ (operator drops files) ──► agents (process and update data/)
```

## Key Business Rules

- **Construction cannot start** until all required permits are approved (`permit-tracker.json: construction_cleared_to_start: true`)
- **Rough-in must be inspected** before walls can be closed (check `construction-schedule.yaml` dependencies)
- **Budget overruns > 10%** on any line item should be flagged immediately to homeowner
- **Punch list critical items** must be resolved before final homeowner acceptance
- **Payment schedule** is defined in `config/budget.yaml` — never release final 5% until punch list verified

## Austin TX Context

- **Permit authority:** City of Austin Development Services Department (DSD)
- **Permit portal:** Austin Build + Connect (abc.austintexas.gov)
- **Inspection scheduling:** (512) 978-4000 or online portal, 24-hour notice
- **Applicable codes:** IRC 2021, NEC 2020, IPC 2021, IMC 2021
- **1978 construction risk:** Asbestos in floor tiles, drywall compound, pipe insulation — testing required before demo

## Models Used and Why

- **claude-opus-4-6** for `contractor-evaluator` and `inspector` — these are high-stakes decisions where quality of analysis directly affects homeowner financial outcomes and safety
- **claude-sonnet-4-6** for `design-advisor` and `project-manager` — complex work requiring creativity and multi-factor tracking, not maximum quality
- **claude-haiku-4-5** for `permit-specialist` and `closeout-coordinator` — structured, repeatable process work where speed matters more than depth

## Adding Input Data

**Daily logs:** Drop JSON files in `data/daily-logs/` named `daily-log-{YYYY-MM-DD}.json`
or use `./scripts/ingest-daily-logs.sh ~/path/to/logs`

**Permit updates:** Drop JSON files in `data/incoming/permit-updates/` named `permit-update-{type}-{YYYY-MM-DD}.json`

**Inspection results:** Drop JSON files in `data/incoming/inspection-results/` named `inspection-{type}-{YYYY-MM-DD}.json`

See `data/incoming/README.md` for exact file formats.
