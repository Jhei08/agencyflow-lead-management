# Screenshot guide

Prepare three clear screenshots for a future repository. Capture only a local, isolated test environment using synthetic data. Do not expose sheet IDs, account names, email addresses other than reserved example addresses, webhook URLs, browser tabs, execution metadata, tokens or credential details. Crop or redact before sharing; inspect the final images at full size. Keep the images outside the public package until reviewed.

1. **Workflow overview:** Fit the complete n8n canvas on screen with node names legible. Show the validation, scoring, lookup, storage and response paths. Close side panels that reveal configuration.
2. **Successful result:** Show a synthetic request and its 201 response, including score and priority, alongside the corresponding synthetic row if legible. Mask generated IDs and all environment identifiers. Label it as a local demonstration.
3. **Concurrency limitation:** Show a clearly labelled synthetic test result and corresponding rows illustrating duplicate creation, or present the historical result from [TEST_REPORT.md](TEST_REPORT.md) as a simple visual. Make clear that concurrent uniqueness failed; do not imply a successful concurrency test.

Use consistent zoom, neutral backgrounds and readable text. Avoid decorative metrics or claims. If generating fresh captures, follow [installation](INSTALLATION.md); the test runner writes rows and deliberately creates duplicates. Do not activate or publish a workflow without authorization.

[Back to README](README.md)
