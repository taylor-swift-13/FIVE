# PID CompCert alignment

Full unchanged prepared C was exported with compcert-align.py export to original Csyntax/Csem/Cexec, namespace FiveCrazyfliePID. Source.v, Execution.v, preprocessed input, manifest and parameterized no-error/termination obligations compiled. Fresh source audit 002 passed. No numeric proof assumptions cut the model: all machine args/memories, yaw/filter/NaN/limit branches remain.

Actual function closure: pidUpdate, lpf2pApply, constrain, musl fminf/fmaxf and __FLOAT_BITS. There are no reachable ordinary external calls; compiler-provided runtime/builtin declarations remain as generated. The exact actual libm binding is recorded in prepare.

Actual issue ledger: 1 discovered, 1 resolved, 0 unresolved generation issues. Initial generic musl header contained unsupported long double alternatives even though unused. Failed export, original header/preprocessed input and costs remain in the first align run. A separately measured prepare correction retains exact float macro branches; the full program was rechecked by CBMC (345/345 current IDs) and re-exported/audited.

All 345 current IDs, original locations/scopes/statuses and input hashes are indexed in spec-map.json. At generation these adapters were explicitly mapping-gap. Current status is mapped/proved, backed by the [independent all-ID ledger](../../rocq/spec-recheck.json); no proof is inferred merely from CBMC. Earlier 357-ID logs remain historical, with the first library-generation ERROR rejected.

Requested/actual worker gpt-6.1-sol ultra (prepare runtime receipt). Stage costs retain both the real failure and successful generation/audit; nested exporter tool runs are subsets of the outer measured tool commands and are not added again.

Frozen model/proof templates retain generation-time PENDING comments. Current [safety Proof.v](../../rocq/no_error/attempts/001/Proof.v) explicitly binds generated no_error_goal and termination_goal to Contract.Precondition and is independently kernel checked.
