# Incoming Data Directory

This directory holds raw input files that agents process during workflow runs.

## Subdirectories

### permit-updates/
Place permit status update files here as received from Austin DSD.

**File naming:** `permit-update-{type}-{YYYY-MM-DD}.json`

**Format:**
```json
{
  "permit_type": "building",
  "application_number": "2026-BP-044921",
  "new_status": "corrections_needed",
  "review_comments": ["Comment 1", "Comment 2"],
  "date": "2026-05-02"
}
```

Statuses: `under_review` | `corrections_needed` | `approved` | `denied`

### inspection-results/
Place inspection result files here as received from city inspector or third-party inspector.

**File naming:** `inspection-{type}-{YYYY-MM-DD}.json`

**Format:**
```json
{
  "inspection_type": "rough_in",
  "inspection_date": "2026-05-27",
  "inspector_name": "Carlos Rivera, City of Austin",
  "permit_number": "2026-BP-044921",
  "items": [
    {
      "item": "Kitchen electrical rough-in",
      "result": "pass",
      "notes": ""
    },
    {
      "item": "Kitchen plumbing rough-in",
      "result": "fail",
      "notes": "Missing cleanout on kitchen drain line per IPC 708.1"
    }
  ],
  "overall_result": "fail",
  "reinspection_required": true
}
```
