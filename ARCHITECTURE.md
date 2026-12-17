# Architecture

```mermaid
flowchart TD
    A[POST webhook] --> B[Request UUID v4]
    B --> C[Validate and normalize]
    C -->|invalid| X[400 response]
    C -->|valid| D[Lead UUID and scoring]
    D --> E[Canonical payload and SHA-256]
    E --> F[Read test-sheet rows]
    F -->|lookup error| Q[500 LOOKUP_ERROR]
    F --> G[Idempotency key first]
    G -->|same key and hash| H[200 replay original lead]
    G -->|same key different hash| I[409 idempotency conflict]
    G -->|no match| J[Email and service duplicate check]
    J -->|duplicate| K[409 duplicate lead]
    J -->|new| L[RAW append to Google Sheets]
    L -->|success| M[201 created]
    L -->|error or uncertain result| N[500 STORAGE_ERROR]
```

The diagram is a logical view. The actual workflow reads the sheet once, then resolves both checks in order. Read-then-append is not atomic: simultaneous requests may both pass the checks.

[README / Inicio](README.md) ? [Inventory / Inventario](INVENTORY.md)
