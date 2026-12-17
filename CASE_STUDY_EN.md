# Case study: Lead intake and scoring

## Business problem

A B2B team receiving inquiries from different channels needs a consistent way to check contact data and identify leads that may merit follow-up. Unvalidated payloads and repeated submissions can make handoffs harder to review.

## Independent demonstration

This is a self-directed portfolio demonstration built with synthetic data. It is not presented as a paid customer project, and no business savings, client results, testimonials or uptime figures are claimed.

## Design and technologies

An n8n webhook receives JSON, validates types and required fields, normalizes text and email, assigns deterministic scores, and uses native Crypto nodes for UUID v4 and SHA-256. A Google Sheets OAuth2 connection reads test rows and stores new leads with explicit RAW column mapping. Sequential checks apply idempotency before the provisional normalized email/service duplicate rule. Errors return structured responses without credential material.

## Test method and findings

Twenty defined v0.3 checks combined real local HTTP requests, reads of stored rows and cell types, and isolated error-path workflows. **16 passed, 2 failed and 2 were partial.** Testing confirmed literal handling of formula-like inputs, sequential replay, UUID formatting and error responses. A missing-tab test produced a controlled 500, but did not simulate a lost acknowledgment after a successful write.

Both concurrent test pairs returned two 201 responses. In the initial configuration one row per pair survived, so two acknowledgments did not correspond to surviving rows. Native append replaced that write mode; the repeat retained all four rows but still created duplicates. The final test sheet contained twelve synthetic rows. See [TEST_REPORT.md](TEST_REPORT.md).

## Production direction

Use a transactional database with unique constraints on idempotency and business keys, transaction-aware recovery, authentication, monitoring and failure/load testing. A Sheets lookup followed by append cannot provide atomic uniqueness or exactly-once processing. The business duplicate policy should be agreed with each client.

[README / Inicio](README.md) ? [Inventory / Inventario](INVENTORY.md)
