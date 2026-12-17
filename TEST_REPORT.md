# Test report — v0.3

Synthetic data, real local HTTP requests and real Google Sheets reads. Original evaluation: **16 passed, 2 failed, 2 partial** across 20 named checks. These are technical observations, not business performance or production guarantees.

| ID | Check | Observed result | Status |
|---|---|---|---|
| D01 | New lead | 201 and one row | Pass |
| D02 | Same email/service, different key | 409 DUPLICATE_LEAD | Pass |
| D03 | Same email, different service | 201 | Pass |
| D04 | Equivalent normalized email | 409 | Pass |
| D05 | Same key and content | 200, original lead and original request ID | Pass |
| D06 | Same key, different content | 409 IDEMPOTENCY_CONFLICT | Pass |
| D07 | No idempotency key | 201; no replay guarantee | Pass |
| D08 | Invalid key | 400 | Pass |
| D09 | Invalid input | 400; no row | Pass |
| D10 | Malformed JSON | 422 from n8n; no row | Pass |
| D11 | UUID format and observed uniqueness | 14 created lead/request pairs had UUID v4 format and distinct IDs | Pass |
| D12 | Missing and zero budget | null/blank and numeric zero remained distinct | Pass |
| D13 | Formula-like input | Four tested cells were strings, not formula values | Pass |
| D14 | Response-to-row correspondence | 12 of 14 acknowledged creates had surviving rows; the two missing rows came from the initial concurrent round. After native append, 4 of 4 new concurrent responses had rows | Partial |
| D15 | Same key concurrently | 201/201; after native append, two rows with the same key | Fail |
| D16 | Same business key concurrently | 201/201; after native append, two rows with the same business key | Fail |
| D17 | Duplicate lookup failure | Isolated missing-tab lookup returned 500 and did not reach the write node | Pass for tested failure |
| D18 | Storage failure | Isolated missing-tab storage node returned a safe 500; no proof an append had been submitted and rejected, or that an acknowledgment was lost | Partial |
| D19 | Replay after confirmed first write | 200 with original lead | Pass |
| D20 | Equivalent JSON with different field order | 200 with original lead | Pass |

Twelve synthetic rows remained after all v0.3 tests. The initial concurrent write mode could overwrite rows; native append was subsequently enabled and a second concurrent round retained its four acknowledged rows while still permitting duplicates. No exactly-once or concurrent uniqueness claim is supported. All source test workflows were unpublished after testing.

For earlier versions, v0.1 recorded 422 for malformed JSON against an initial 400 expectation, later accepted in a contract revision. v0.2 verified real Sheets writes, literal formula-like values and a safe 500 for missing-tab resolution; lost write acknowledgment remains untested.

The public JSON is a sanitized, unconfigured derivative. Its import and behavior have not been retested after sanitization.

[README / Inicio](README.md) ? [Inventory / Inventario](INVENTORY.md)
