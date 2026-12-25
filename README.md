# Lead Management Automation — Technical Demonstration

An independent portfolio project that receives a synthetic sales lead through an n8n webhook, validates and normalizes the payload, applies deterministic lead scoring, and stores it in Google Sheets.

**Status:** demonstration only. Sequential duplicate detection and idempotent replay were verified. Concurrent requests produced duplicates, and two rows were overwritten during the initial concurrent test. Native append retained all four rows in a later concurrent round but did not enforce uniqueness. This is not a production-ready concurrent system.

[Watch the Spanish explainer](https://youtu.be/o1-6I7-BwiA) or [try the interactive simulation](https://jhei08.github.io/agencyflow-interactive-demo/). The simulation uses synthetic data and runs separately from this n8n workflow. AI narration by Supertonic 3.

## Business problem

B2B teams receiving inquiries from multiple channels need consistent contact information and a clear way to prioritize follow-up. Invalid data and repeated submissions make review and handoff harder. This demonstration explores a repeatable intake process using synthetic leads.

## What it demonstrates

- REST-style webhook with structured 201, 200, 400, 409 and 500 workflow responses; malformed JSON was rejected by n8n with 422.
- Deterministic validation, normalization and scoring; UUID v4 request and lead IDs.
- SHA-256 fingerprint of normalized fields; sequential idempotency lookup before email/service duplicate detection.
- Google Sheets OAuth2 integration, explicit column mapping and RAW writes; formula-like sample inputs were verified as literal strings.
- Fail-closed lookup errors and generic storage errors; no automatic write retries.

Independent synthetic project. No client engagement, commercial outcome, savings figure or testimonial is claimed.

## Architecture

```mermaid
flowchart LR
    A[POST lead] --> B[Validate and normalize]
    B --> C[Score and fingerprint]
    C --> D[Check existing rows]
    D -->|new| E[Append to Google Sheets]
    D -->|replay or conflict| F[HTTP response]
    E --> F
    B -->|invalid| F
```

The lookup and append are separate operations; see the [detailed architecture](ARCHITECTURE.md).

## Evidence

Twenty v0.3 test cases were assessed: **16 passed, 2 failed and 2 were partial**. Twelve synthetic rows remained after testing. Two 201 responses in the initial concurrent round did not have surviving rows. See [TEST_REPORT.md](TEST_REPORT.md) for the full breakdown and [LIMITATIONS.md](LIMITATIONS.md) for production requirements.

### Synthetic portfolio demonstration

A separate local workflow processed five synthetic leads sequentially: **five HTTP 201 responses and five matching stored rows**. Three scored 100/high, one 50/medium and one 20/low. This independent demonstration is not a client engagement. The [synthetic inputs](portfolio_demo_inputs.json) and a [sanitized real HTTP response](portfolio_demo_response_sanitized.json) are available for review. These sequential results do not address the concurrency failures above.

### Screenshots

**Workflow overview**

![Lead management workflow overview](screenshots/01-workflow.png)

**Successful synthetic execution**

![Synthetic execution result](screenshots/02-execution.png)

**Stored synthetic leads**

![Synthetic leads and priorities](screenshots/03-results.png)

## Limitations

Concurrent requests can both pass the lookup and create duplicate rows. The initial concurrent write mode also lost two acknowledged rows; the later append test did not establish an atomicity or exactly-once guarantee. The sanitized export has not been re-imported or retested. Production use requires transactional uniqueness and additional controls; see [limitations](LIMITATIONS.md).

## Documentation

- [Architecture](ARCHITECTURE.md) and [setup](INSTALLATION.md)
- [Sanitized workflow JSON](workflow.sanitized.json): destination and credentials require configuration.
- [Synthetic API examples](examples.json)
- [HTTP fixtures](lead_management_v0.3_test_cases.json) and [local test script](test_lead_management_v0.3.ps1)
- [Case study](CASE_STUDY_EN.md) · [Versión en español](README_ES.md)

The test script sends synthetic requests to a local production webhook and writes rows. It does not publish or unpublish the workflow. Run it only in an isolated test environment after explicit authorization; some cases require additional independent inspection.
