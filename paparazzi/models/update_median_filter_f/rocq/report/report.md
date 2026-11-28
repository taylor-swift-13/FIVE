# update_median_filter_f: current verified scope

The exact current CompCert Csem no-error and all-successor termination questions are proved. The original traditional CBMC run has144/144 SUCCESS. Independent Rocq recheck records were removed at the user's request; the current recheck mode is none.

| Claim | Current result | Canonical evidence |
|---|---|---|
| Every reachable original Csem state can continue or is a normal return | proved | ../no_error_v2/attempts/001/ |
| Accessibility of every original Csem successor, including both loops and the complete call | proved | ../termination_v2/attempts/001/ |
| Original traditional symbolic BMC checks at unwind 15 with unwinding assertions |144/144 SUCCESS | ../../cbmc/properties.json |
| Independent original-ID recheck | Disabled at user request | No active case-local recheck records |

The source is pinned Paparazzi abfee3dd56eeab12c528635504a429db3daf409a. The original update body, getter, round-robin store, modulo update, dynamic memcpy and insertion-sort loop bodies are preserved. Only the standalone entry's static-inline linkage qualifiers were removed for export. Generated Csyntax remains unmodified.

The theorem domain is every incoming binary32 sample and every legal symbolic size/index: size 1..13, index<size, a writable aligned nonwrapping108-byte object, valid metadata byte loads, and defined raw float cells only in the active window except the cell overwritten by the first ring store. Scratch, inactive raw cells and padding have no initialization/value condition. NaN, infinity and signed-zero values are unrestricted. Even sizes are included. No sortedness or functional median relation is assumed or proved. The old stronger initialization questions and their historical attempts remain unchanged under no_error/ and termination/; v2 identifies the current exact memory domain.

The proof builds an all-successor certificate for the actual original Csem entry, including actual local allocation/binding/free, the ring store/modulo, exact byte-copy memory/frame semantics, both source loops with well-founded variants, all floating comparison outcomes, and both getter branches. Pure-expression and call certificates cover every Csem evaluation order. Each active attempt binds the exact frozen goal with a deterministic GoalBinding compilation, printed inherited assumptions and an independent kernel check. Successful model generation, bounded CBMC and compiled declarations are not substituted for these proofs.

Target/trust boundary: CompCert 3.17, x86-64 Linux standard ABI, little endian, binary32 nearest ties to even with manifest-pinned NaN semantics. The explicit Library.environment premise fixes standard memcpy's external semantics. This is not a native libc/GCC/hardware equivalence theorem. The generated optional Cexec executable adapter's whole-execution coverage and the original CBMC site/trace mapping are not claimed closed.

All formal actors were actual GPT-6.1 Sol with requested and observed ultra effort, as recorded in their runtime receipts. Current per-stage and proof-actor metrics are retained in costs.json and each attempt. Shared model-token boundaries are counted once; per-attempt allocation stays null where shared. Historical failures/retries and the metadata-finalizer recovery remain visible. Root-chat coordination outside these measured formal actor sessions is unallocated; no token estimate is substituted.

One helper normalization timeout ended before GNU time wrote its CPU receipt: helper tool CPU total is null, with a recorded 238.72-second subtotal. Its model tokens, wall time and sampled peak RSS remain recorded. The Csem actor's raw cost audit also remains incomplete because its tool-only replay has no separate model-session boundary and metadata recovery overlaps the replay's extended wrapper window. The actual parent model events and all proof/compiler/kernel tool receipts remain available; no child model boundary is fabricated. Concurrent actor process trees have no measured joint peak, so an overall peak is null. Sampled RSS excludes model-server/desktop memory, may miss brief peaks and may count shared pages twice. The end-to-end wrapper is runs/20261127T051429-e9afb43f09/five-e2e; its finalized metrics/event union supply the directly measured current elapsed window. The earliest Csem actor began about 7 seconds before that wrapper; wall times are not summed across parallel actors. Raw audit completeness is separate from semantic proof success.

## Current recorded measurement windows

Wall values below are separate real run windows and are not added as an end-to-end duration. Input/output/cache/reasoning counts and individual command receipts remain in the linked ledgers; null denotes unavailable audited data.

| Run scope | Wall seconds | Input / output tokens | Audited tool CPU seconds | Recorded sampled tool RSS bytes |
|---|---:|---:|---:|---:|
| Prepare provenance audit | 198.284 | 1,074,585 / 5,732 | 0.05 | 17215488 |
| Original CBMC evidence audit | 41.259 | 225,848 / 1,232 | 0.04 | 30326784 |
| CompCert reconstruction audit | 32.349 | 231,961 / 683 | 0.2 | 56541184 |
| Version-2 question authoring | 157.332 | 833,638 / 4,959 | 0.22 | 35217408 |
| Call/increment/getter support | 2345.810 | 23,186,966 / 68,941 | null | 1403781120 |
| Csem loops and exact goal validation | 3539.049 | 38,431,858 / 105,049 | null | 1410592768 |
| Source entry/prefix and shared proof support | 3157.258 | 27,669,205 / 92,432 | 300.89 | 1585209344 |

The direct end-to-end metrics and unique token-event union are finalized in the wrapper run. Overall concurrent joint RSS and audited full tool CPU are null. See evidence/current-run-index.json for exact metrics hashes, observed effort and scope; all formal actors were GPT-6.1 Sol / ultra.

The user requested deletion of case-local independent recheck problems, attempts, outcomes and recheck-only helper/anchor artifacts. Primary proofs, earlier primary histories and shared cost records remain intact. Historical prepare/align requests and raw repository runtime receipts are preserved unchanged; some raw receipts are shared with the primary proof effort. The legacy align/spec-map.json file remains solely as an input referenced by earlier primary histories and is excluded from active handoffs.
