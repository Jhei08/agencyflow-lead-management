# Limitations and production recommendations

## Observed limitations

- Sequential idempotency and email/service deduplication are not atomic. Two concurrent requests with the same key or business key both returned 201 in testing. They can create duplicates.
- The initial write configuration returned two 201 responses whose rows were overwritten by concurrent writes. Native append was enabled afterward; four simultaneous responses in the repeat test each had a corresponding row, but duplicates remained. This limited observation does not establish a guarantee.
- A missing spreadsheet tab produced safe HTTP 500 responses in isolated workflows. The tests did not prove behavior after Google accepts a write but the acknowledgment is lost.
- An idempotency key is optional; requests without one do not have equivalent replay protection. A repeated key after a concurrency race may match more than one row.
- The workflow reads the whole demonstration tab for each request. Performance, availability, volume limits and behavior under load were not benchmarked.
- Unknown budget is `null` in the response and a blank cell; explicit 0 is stored as numeric zero. A malformed JSON request may be rejected by n8n before a request UUID exists.
- The export is sanitized and was not re-imported or retested in its public form. It is deliberately unconfigured. OAuth2 and Sheets access were tested in the original private environment, not with this placeholder configuration.

## Before production

Use a transactional system with database-enforced unique constraints for idempotency and business keys, transactions or a well-defined locking strategy, and recovery for uncertain commits. Add authentication and authorization, secret management, transport security, monitoring, retention policies, backups, structured audit logs, data protection controls, load and failure tests, and a client-specific duplicate policy. Select deployment and access controls with the operator; do not expose a development webhook publicly.

If the outcome of a Sheets write is uncertain, inspect the recorded key, hash and rows before any retry. Multiple matching rows require manual reconciliation. There is no exactly-once guarantee.

See [TEST_REPORT.md](TEST_REPORT.md).

[README / Inicio](README.md) ? [Inventory / Inventario](INVENTORY.md)
