# Home Renovation Pipeline — Plan

## Overview

A complete home renovation management system from initial scoping through final walkthrough. Designed for homeowners managing kitchen/bath/whole-home renovations — handles contractor vetting, permit tracking, budget management, construction oversight, inspections, and punch list closeout.

**Key distinction from construction-tracker:** This is homeowner-facing (consumer), covering the full lifecycle from "I want to renovate my kitchen" through certificate of completion. It includes design ideation, contractor comparison/selection, permit applications, and homeowner approval gates — not just construction monitoring.

**Project context:** The Andersons' kitchen + master bath renovation in Austin, TX. Budget: $85K. Timeline: 12 weeks.

---

## Agents

| Agent ID | Model | Role |
|---|---|---|
| `design-advisor` | claude-sonnet-4-6 | Generates design concepts, material selections, and scope documents based on homeowner preferences |
| `contractor-evaluator` | claude-opus-4-6 | Vets contractors — analyzes bids, checks references/licenses, produces comparison matrix with hire/negotiate/reject verdicts |
| `permit-specialist` | claude-haiku-4-5 | Prepares permit applications, tracks submission status, monitors inspection scheduling |
| `project-manager` | claude-sonnet-4-6 | Manages construction schedule, tracks progress against milestones, monitors budget burn, coordinates trades |
| `inspector` | claude-opus-4-6 | Evaluates inspection results — pass/fix/fail verdicts, generates punch lists from inspection findings |
| `closeout-coordinator` | claude-haiku-4-5 | Manages punch list resolution, warranty documentation, final walkthrough prep, project closeout |

---

## Phase Pipeline

### Phase 1: `scope-project` (agent: design-advisor)
- Read homeowner preferences from `config/project-brief.yaml`
- Generate renovation scope document with room-by-room breakdown
- Produce material selections with cost estimates (3 tiers: budget/mid/premium)
- Write `data/scope-document.json` and `data/material-selections.json`

### Phase 2: `approve-scope` (manual)
- Homeowner reviews scope document and material selections
- Approves, requests changes, or adjusts budget
- Verdicts: approve / revise (→ back to scope-project)

### Phase 3: `evaluate-contractors` (agent: contractor-evaluator, decision)
- Read `data/scope-document.json` for project requirements
- Read `data/contractor-bids/` directory for submitted bids (JSON files)
- Read `config/contractor-requirements.yaml` for minimum qualifications
- Use sequential-thinking for multi-factor comparison:
  - License & insurance verification
  - Bid analysis (line-item comparison, markup analysis, allowance review)
  - Reference scoring (timeline adherence, quality, communication, budget accuracy)
  - Availability alignment with homeowner timeline
- Write `data/contractor-comparison.json` (structured comparison matrix)
- Decision: hire / negotiate / reject for each, with top recommendation
- Verdicts: select (proceed with top contractor) / negotiate (need better terms) / rebid (all bids inadequate)

### Phase 4: `approve-contractor` (manual)
- Homeowner reviews contractor comparison matrix
- Approves contractor selection or requests re-evaluation
- Verdicts: approve / reject (→ back to evaluate-contractors)

### Phase 5: `prepare-permits` (agent: permit-specialist)
- Read `data/scope-document.json` for work description
- Read `config/permit-requirements.yaml` for local jurisdiction rules
- Read `data/contractor-comparison.json` for selected contractor's license info
- Generate permit application documents:
  - Building permit application
  - Trade-specific permits (electrical, plumbing, mechanical)
  - HOA approval request (if applicable)
- Write `data/permit-applications/` directory with all application documents
- Write `data/permit-tracker.json` with status tracking

### Phase 6: `track-permits` (agent: permit-specialist)
- Read `data/permit-tracker.json` for current permit status
- Read `data/incoming/permit-updates/` for status changes
- Update permit status: submitted → under-review → approved / corrections-needed
- If corrections needed, generate correction responses
- Write updated `data/permit-tracker.json`
- Decision: permits-ready (all approved) / pending (still waiting) / corrections (need fixes)

### Phase 7: `manage-construction` (agent: project-manager)
- Read `config/construction-schedule.yaml` for planned schedule
- Read `data/daily-logs/` for contractor daily reports
- Read `data/permit-tracker.json` for inspection scheduling
- Track progress: task completion %, days ahead/behind, budget spent vs planned
- Monitor budget: compare actual costs to bid line items, flag overruns > 10%
- Coordinate trade scheduling (demo → rough-in → inspection → finish)
- Write `data/progress-report.json` with schedule status, budget status, issues
- Write `reports/weekly-update-{date}.md` for homeowner

### Phase 8: `conduct-inspection` (agent: inspector, decision)
- Read `data/progress-report.json` for current construction state
- Read `data/incoming/inspection-results/` for inspection reports
- Read `config/building-codes.yaml` for applicable codes
- Use sequential-thinking to evaluate each inspection item:
  - Code compliance check
  - Workmanship quality assessment
  - Safety verification
- Generate punch list items for any deficiencies
- Write `data/inspection-results.json`
- Write `data/punch-list.json` (new items merged with existing)
- Decision: pass / fix (→ back to manage-construction for corrections) / fail (→ back to manage-construction with stop-work)

### Phase 9: `manage-closeout` (agent: closeout-coordinator)
- Read `data/punch-list.json` for outstanding items
- Read `data/progress-report.json` for final status
- Track punch list resolution: open → in-progress → complete → verified
- Prepare final walkthrough checklist
- Compile warranty documentation from all trades
- Generate final project summary with:
  - Total cost vs budget (with variance breakdown)
  - Timeline actual vs planned
  - All permits closed out
  - Warranty information by trade
  - Maintenance recommendations
- Write `data/closeout-package.json`
- Write `reports/final-summary.md`

---

## Workflow Definitions

### `renovation-pipeline` (default — full lifecycle)
```
scope-project → approve-scope → evaluate-contractors → approve-contractor →
prepare-permits → track-permits → manage-construction → conduct-inspection →
manage-closeout
```
- `approve-scope` on_verdict revise → scope-project (max 3 rework)
- `evaluate-contractors` on_verdict rebid → evaluate-contractors (max 2 rework)
- `approve-contractor` on_verdict reject → evaluate-contractors
- `track-permits` on_verdict corrections → prepare-permits (max 3 rework), pending → track-permits (max 5 rework)
- `conduct-inspection` on_verdict fix → manage-construction (max 3 rework), fail → manage-construction

### `construction-cycle` (daily/weekly during construction)
```
manage-construction → conduct-inspection → manage-closeout
```
- `conduct-inspection` on_verdict fix → manage-construction (max 3 rework)
- Triggered on schedule during active construction

### `punch-list-closeout` (final phase)
```
manage-closeout
```
- Lightweight workflow for tracking punch list resolution after substantial completion

---

## Schedules

| Schedule | Cron | Workflow |
|---|---|---|
| `weekly-progress` | `0 17 * * 5` (Fridays 5 PM) | construction-cycle |
| `permit-check` | `0 9 * * 1,4` (Mon/Thu 9 AM) | track-permits phase only |

---

## MCP Servers

| Server | Purpose |
|---|---|
| `filesystem` | Read/write all project files, config, data, reports |
| `sequential-thinking` | Complex contractor evaluation, inspection analysis, schedule dependency analysis |

---

## Supporting Files

### Config Files
| File | Purpose |
|---|---|
| `config/project-brief.yaml` | Homeowner preferences, budget, timeline, style preferences, room specs |
| `config/contractor-requirements.yaml` | Minimum qualifications (license, insurance, years experience, bonding) |
| `config/permit-requirements.yaml` | Austin TX permit rules — what permits needed for which work types |
| `config/construction-schedule.yaml` | Master schedule with all tasks, dependencies, planned dates |
| `config/building-codes.yaml` | Applicable building codes for residential renovation (IRC references) |
| `config/budget.yaml` | Detailed budget breakdown by category with contingency |

### Data Files (Generated)
| File | Purpose |
|---|---|
| `data/scope-document.json` | Approved renovation scope |
| `data/material-selections.json` | Material choices with costs |
| `data/contractor-bids/*.json` | Individual contractor bid files |
| `data/contractor-comparison.json` | Side-by-side comparison matrix |
| `data/permit-applications/*.md` | Generated permit application documents |
| `data/permit-tracker.json` | Permit status tracking |
| `data/daily-logs/*.json` | Contractor daily progress logs |
| `data/progress-report.json` | Current construction progress |
| `data/incoming/inspection-results/*.json` | Raw inspection reports |
| `data/inspection-results.json` | Processed inspection results |
| `data/punch-list.json` | Active punch list |
| `data/closeout-package.json` | Final closeout documentation |

### Reports (Generated)
| File | Purpose |
|---|---|
| `reports/weekly-update-{date}.md` | Weekly homeowner progress report |
| `reports/final-summary.md` | Complete project closeout summary |

### Scripts
| File | Purpose |
|---|---|
| `scripts/ingest-daily-logs.sh` | Moves raw daily log files into data/daily-logs/ |
| `scripts/ingest-inspections.sh` | Moves raw inspection results into data/incoming/ |

---

## README Outline

1. **What This Is** — AO-powered home renovation project manager
2. **The Pipeline** — Visual flow diagram showing all phases with decision points
3. **Project Context** — The Andersons' kitchen + master bath renovation
4. **Agents** — Table of all 6 agents with roles and models
5. **Decision Points** — Contractor selection criteria, inspection pass/fail, budget gates
6. **Getting Started** — How to configure and run
7. **Sample Output** — Example weekly report, contractor comparison, punch list
8. **Customizing** — How to adapt for your own renovation project

---

## Key AO Features Demonstrated

1. **Multi-agent pipeline** — 6 specialized agents (design, evaluation, permits, PM, inspection, closeout)
2. **Decision contracts** — Contractor evaluation (hire/negotiate/reject), inspection (pass/fix/fail), permit tracking (ready/pending/corrections)
3. **Manual approval gates** — Homeowner approves scope and contractor selection
4. **Phase routing with rework** — Inspection failure loops back to construction, permit corrections loop back to preparation
5. **Scheduled workflows** — Weekly construction monitoring, bi-weekly permit checks
6. **Output contracts** — Structured comparison matrices, progress reports, closeout packages
7. **Model variety** — Opus for high-stakes decisions (contractor eval, inspections), Sonnet for complex work (design, PM), Haiku for process work (permits, closeout)
