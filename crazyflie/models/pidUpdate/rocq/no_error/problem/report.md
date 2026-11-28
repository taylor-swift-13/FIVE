# Single-call safety and summaries

PROVED by attempts/001: all reachable states are free from errors, a real normal Csem call exists, and every normal return has the exact source-ordered binary32 result, updated object and byte frame. See attempt report, exact goal bindings and independent kernel receipts. Preconditions are the frozen finite PID domain and a writable initialized object, not a future execution or numerical conclusion.

Model configuration and exact numeric/memory precondition: [common configuration](../../../README.md#model-configuration) and [Contract.v](../../support/Contract.v). Current strict replay includes both generated alignment obligations with the concrete precondition; see the active attempt kernel receipt.
