# PID Rocq proof stage

All requested goals are proved for the frozen automatically exported execution model. The common [model configuration](../../README.md#model-configuration) gives the exact target, hashes, concrete binding, finite call domain and requested/observed gpt-6.1-sol Ultra runtime.

| Claim | Canonical question | Current evidence |
|---|---|---|
| Csem no-error, normal-call existence and every-return summary | [safety](../no_error/problem/Spec.v) | [report](../no_error/attempts/001/report.md) |
| All-successor termination for arbitrary arguments and memories | [termination](../termination/problem/Spec.v) | [report](../termination/attempts/001/report.md) |
| Every original CBMC property ID, including prefix numerical guards and harness observations | [345-ID question](../cbmc_recheck/problem/Spec.v) | [report](../cbmc_recheck/attempts/001/report.md), [ledger](../spec-recheck.json) |
| Arbitrary-cycle actual Csem Driver existence, every-execution error envelope and nonvacuity | [independent real reference](../../../../relations/pid_real_roundoff/problem/Spec.v) | [report](../../../../relations/pid_real_roundoff/attempts/001/report.md) |

The model preserves all yaw/filter/NaN/zero-limit branches. Safety and roundoff use the stated bounded finite domain; unconditional termination has no numerical or memory precondition. Actual entry allocation, source stores, internal bits/min/max/constrain calls, all legal evaluation orders and every return are proved. Generated no_error_goal and termination_goal are explicitly instantiated and independently checked in the safety proof.

The real theorem uses the same discrete clamped algorithm, differentiates measurement, and interprets inputs/stored coefficients exactly as reals. For n completed calls the integral discrepancy is at most min(128,n/131072). At output index k it is at most min(512,abs(real32(s 6))*min(128,(k+1)/131072)+1/16). These constants follow from actual Float32 source operations. Driver performs real desired-field Mem.store and original Csem calls for arbitrary n; a real allocated/initialized object and bounded input family witness nonvacuity.

All 345 IDs retain original locations, descriptions, input hashes and BMC scope. Actual source-prefix results satisfy finite arithmetic guards; disabled yaw/filter/NaN-reset bodies and active LP calls are unreachable. Both 112-byte harness loops and nine assertions have explicit adapters. No automatically exported whole-main Csyntax proof is claimed.

Every canonical goal has exact typed bindings, Print Assumptions and independent kernel receipts. No new axiom or Admitted is used. Inherited CompCert/library assumptions are ClassicalDedekindReals.sig_not_dec, sig_forall_dec, functional_extensionality_dep, classic, Events.external_functions_sem and Events.inline_assembly_sem. No reachable ordinary external call is assumed. Results concern the chosen C/CompCert configuration; native ARM/newlib NaN-payload equivalence is outside scope.

[Stage costs](costs.json) record the outer authoring/coordination interval and the collector's linked child runs. Wrapper wall is elapsed time, tokens use actor/event union, and available tool CPU is aggregated from actual commands. Individual construction/current-check resource receipts are also available in each attempt. Historical safety command142 and recheck command086 lack GNU CPU receipts after timeout; wall time, actor events and sampled RSS remain. Fresh strict checks have separate complete receipts and do not replace missing old values. Parent/attempt actor events and elapsed intervals overlap and must not be added; cache/reasoning are subsets. The combined sampled peak is unknown because linked child intervals overlap; observed child/individual maxima are retained separately without inventing a simultaneous peak. The first short direct CBMC tool replay has a real zero-event boundary and retains its audit finding; the final separately started direct replay has complete audit. RSS describes launched tools, not model-server memory. Post-finish deterministic cost/handoff serialization and delivery administration lie outside the closed outer interval.

There are no remaining requested proof goals. No paper, older model or generic script was changed; no commit or push was performed.
