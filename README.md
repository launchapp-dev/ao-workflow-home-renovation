# Home Renovation Pipeline

AO-powered home renovation project manager — handles the full lifecycle from initial design scoping through final project closeout, with contractor vetting, permit tracking, construction monitoring, and inspection management.

---

## The Pipeline

```
                     ┌─────────────────────────────────────────────────────┐
                     │           renovation-pipeline (full lifecycle)       │
                     └─────────────────────────────────────────────────────┘

  [scope-project] ──► [approve-scope] ──► [evaluate-contractors] ──► [approve-contractor]
   design-advisor     MANUAL GATE          contractor-evaluator      MANUAL GATE
                          │ revise ◄──────────── │ negotiate/rebid            │ reject
                          └──────────────────────┘                            │
                                                                               ▼
  [prepare-permits] ◄──────────────────────────────────────────── [evaluate-contractors]
   permit-specialist
        │
        ▼
  [track-permits] ──── corrections ──► [prepare-permits]
   permit-specialist      │
        │ permits-ready   │ pending (retry, max 5)
        ▼                 └──────────────┘
  [manage-construction]
   project-manager
        │                    ┌────────────────────┐
        ▼                    │                    │
  [conduct-inspection] ──── fix / fail ──────────►│
   inspector                                      │ (loop back, max 3)
        │ pass                                    │
        ▼                                         │
  [manage-closeout] ◄───────────────────────────── ┘
   closeout-coordinator
        │
        ▼
     DONE ✓

  ─────────────────────────────────────────────────────────────────────────
  Scheduled workflows:
  • Every Friday 5 PM:   construction-cycle (manage-construction → inspect → closeout)
  • Mon + Thu 9 AM:      permit-check (track-permits with correction loop)
```

---

## Project Context

The example is configured for the **Andersons' kitchen + master bath renovation** in Austin, TX:
- **Budget:** $85,000 (12% contingency included)
- **Rooms:** Full kitchen gut with wall removal + master bath gut renovation
- **Timeline:** 12 weeks (April 15 – July 15, 2026)
- **Complexity:** Structural wall removal, permit-required work in all trades, 1978 construction

---

## Agents

| Agent | Model | Role |
|---|---|---|
| `design-advisor` | claude-sonnet-4-6 | Generates renovation scope, material selections at 3 budget tiers |
| `contractor-evaluator` | claude-opus-4-6 | Multi-factor contractor vetting — licenses, bids, references, availability |
| `permit-specialist` | claude-haiku-4-5 | Prepares Austin TX permit applications, tracks status, resolves corrections |
| `project-manager` | claude-sonnet-4-6 | Monitors construction progress vs schedule, tracks budget burn, coordinates trades |
| `inspector` | claude-opus-4-6 | Evaluates inspection results against IRC 2021, generates punch lists, pass/fix/fail verdicts |
| `closeout-coordinator` | claude-haiku-4-5 | Punch list tracking, warranty docs, final walkthrough prep, project closeout |

---

## AO Features Demonstrated

| Feature | Where |
|---|---|
| **Multi-agent pipeline** | 6 specialized agents across design, legal, construction, and closeout domains |
| **Manual approval gates** | Homeowner approves scope (`approve-scope`) and contractor selection (`approve-contractor`) |
| **Decision contracts** | Contractor evaluation (select/negotiate/rebid), inspection (pass/fix/fail), permits (ready/pending/corrections) |
| **Phase routing with rework** | Inspection fail → back to construction; permit corrections → back to preparation |
| **Rework attempt limits** | `max_rework_attempts` prevents infinite loops on bad bids or persistent permit issues |
| **Scheduled workflows** | Weekly construction cycle (Friday 5PM), bi-weekly permit checks (Mon/Thu 9AM) |
| **Mixed agent models** | Opus for high-stakes decisions; Sonnet for complex work; Haiku for process tasks |
| **Output file contracts** | Structured JSON outputs (scope-document, contractor-comparison, progress-report, closeout-package) |
| **Command + agent mix** | Scripts (`ingest-daily-logs.sh`) feed data for agent processing |

---

## Quick Start

```bash
cd workflows/home-renovation

# Start the AO daemon
ao daemon start

# Run the full renovation pipeline
ao queue enqueue \
  --title "anderson-kitchen-bath" \
  --description "Kitchen + master bath renovation, $85K budget, 12 weeks" \
  --workflow-ref renovation-pipeline

# Monitor progress
ao daemon stream --pretty
ao task list

# During construction — run the weekly cycle manually
ao workflow run construction-cycle

# Check permit status
ao workflow run permit-check

# Ingest contractor daily logs
./scripts/ingest-daily-logs.sh ~/Downloads/daily-logs

# Ingest inspection results
./scripts/ingest-inspections.sh ~/Downloads/inspections
```

---

## Requirements

### No API Keys Required (core pipeline)
The core pipeline uses only filesystem and sequential-thinking MCP servers — no external API keys needed.

### MCP Servers (auto-installed via npx)
| Package | Purpose |
|---|---|
| `@modelcontextprotocol/server-filesystem` | Read/write all project files |
| `@modelcontextprotocol/server-sequential-thinking` | Structured multi-step analysis (contractor eval, inspections) |

### Optional Enhancements
To add web research (contractor reviews, material pricing, permit status):
- Add `@modelcontextprotocol/server-fetch` to `mcp-servers.yaml` and agent definitions

---

## Directory Structure

```
home-renovation/
├── .ao/workflows/
│   ├── agents.yaml            # 6 agent profiles
│   ├── phases.yaml            # 9 phases
│   ├── workflows.yaml         # 4 workflows (full pipeline + 3 sub-workflows)
│   ├── mcp-servers.yaml       # filesystem + sequential-thinking
│   └── schedules.yaml         # weekly + bi-weekly schedules
│
├── config/
│   ├── project-brief.yaml     # Homeowner preferences, budget, timeline
│   ├── contractor-requirements.yaml  # Minimum qualifications
│   ├── permit-requirements.yaml      # Austin TX DSD permit rules
│   ├── construction-schedule.yaml    # Master 12-week schedule
│   ├── building-codes.yaml    # IRC 2021 + Austin amendments
│   └── budget.yaml            # Detailed budget by category
│
├── data/
│   ├── contractor-bids/       # Sample contractor bids (3 included)
│   ├── permit-tracker.json    # Permit application status
│   ├── punch-list.json        # Active punch list
│   └── incoming/              # Drop zone for permit updates + inspection results
│       └── README.md          # File format documentation
│
├── reports/                   # Generated reports (weekly updates, final summary)
├── scripts/
│   ├── ingest-daily-logs.sh   # Import contractor daily logs
│   └── ingest-inspections.sh  # Import inspection result files
│
└── README.md
```

---

## Customizing for Your Project

1. **Update `config/project-brief.yaml`** — Change address, rooms, budget, style preferences
2. **Update `config/budget.yaml`** — Adjust line items to match your project scope
3. **Update `config/construction-schedule.yaml`** — Adjust phases and timelines
4. **Update `config/permit-requirements.yaml`** — Replace Austin TX rules with your jurisdiction
5. **Update `config/building-codes.yaml`** — Update to your local code adoption
6. **Update `mcp-servers.yaml` filesystem path** — Change to your actual project directory path
7. **Add contractor bids** — Drop JSON files in `data/contractor-bids/` matching the sample format

The pipeline is designed for kitchen/bath renovations but adapts easily to whole-home remodels,
additions, or commercial light renovation by adjusting the scope document and agent directives.
