# Installation and configuration

This sanitized export is a reproducibility aid, not a turnkey production system. It has not been re-imported or revalidated after sanitization.

1. Use a compatible n8n instance in an isolated environment. The source project was developed with n8n 3.6.4, using native Webhook 2.3, Code 2, Crypto 2, Google Sheets 4.7, If 2.4 and Respond to Webhook 1.5 nodes.
2. Create a **separate test spreadsheet** and a tab named `Leads_v03`. Set its first row to these exact headers, in order:

   `lead_id, created_at, name, email, company, country, service, budget, source, message, score, priority, request_id, idempotency_key, payload_hash, dedup_key`

3. Import [workflow.sanitized.json](workflow.sanitized.json) into n8n. In both **Read Leads** and **Store Lead**, replace `REPLACE_WITH_YOUR_SPREADSHEET_ID` with the ID of your own test spreadsheet. Select your own Google Sheets OAuth2 credential in both nodes and authorize access to that sheet. No credential material is included.
4. Confirm the tab name, all column mappings, `RAW`, native append, and no automatic retry. Inspect the workflow and validate it in your own environment. Check that the chosen webhook path has no conflict and that the instance is restricted to local access.
5. With permission, enable the local production webhook temporarily to use the script. From this folder, run `powershell -NoProfile -File .\test_lead_management_v0.3.ps1`. It defaults to `http://127.0.0.1:5678/webhook/agencyflow/v3/leads`; it sends synthetic records, deliberately runs concurrent tests, and creates duplicate rows. The script generates a unique suffix by default. It does not publish or unpublish.
6. Inspect the JSON output and read the actual rows and cell types from your own test sheet. D11, D14, D17 and D18 need additional checks; the script alone is not evidence of persistence or of safe error handling. Unpublish promptly after testing.

No real customer data, secrets, or production integrations should be used in this demonstration. See [LIMITATIONS.md](LIMITATIONS.md).

[README / Inicio](README.md) ? [Inventory / Inventario](INVENTORY.md)
