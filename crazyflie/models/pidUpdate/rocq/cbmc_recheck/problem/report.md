# Full original CBMC property recheck

All 345 authoritative actual IDs are proved individually with exact typed goal certificates and independent kernel checking. The [active attempt report](../attempts/001/report.md) links actual passed commands, per-ID source bindings and receipts. [The ledger](../../spec-recheck.json) passed the canonical checker: 345 proved, 0 refuted, exact set equality with the original output.

The retained goal covers every actual source-prefix arithmetic guard and disabled branch, pointer safety, nine actual-return assertions and both 112-byte harness loops. Explicit Csem-prefix and harness adapters are used; no automatically exported whole-main trace is claimed.

Model configuration and precise precondition: [common configuration](../../../README.md#model-configuration) and [Contract.v](../../support/Contract.v).
