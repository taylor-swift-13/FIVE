# update_median_filter_f — all-successor termination, attempt 001

**Proved:** `FivePaparazziUpdateMedianFilterFTerminationAttempt001.Proof.generated_termination_goal` has the exact frozen type `FivePaparazziUpdateMedianFilterFTerminationV2.Spec.Goal`.
The [frozen question](../../problem/Spec.v) is unchanged. The proof concerns the
original generated CompCert 3.17 Csyntax/Csem, x86-64 Linux standard ABI,
little-endian binary32 with the frozen CompCert rounding/NaN policy.

The caller owns an aligned, non-wrapping writable 108-byte filter; size is symbolic
from 1 through 13 and the write index is below size. Only active raw cells other
than the cell overwritten first require initialized `Vsingle` loads. Scratch and
inactive raw cells remain unrestricted. Every new sample and initialized raw
sample may be any CompCert binary32 value, including NaN and infinity. No
sortedness or numerical relation is assumed. `Library.environment` is the explicit
exact standard byte-copy external contract already frozen in the question.

The proof constructs `Certified.total` from ordinary memory facts. Its constructors
require an actual successor and a proof for **every** original Csem successor;
its checked soundness gives both all-reachable-state safety and accessibility of
the full successor relation. Source-specific proofs cover allocation/binding,
the ring write and index update, the actual memcpy call, both unchanged insertion
loops, the getter's odd/even branches, and actual local-memory freeing. The outer
variant is `size-i`; the inner variant is `j+1`. Short-circuit evaluation prevents
the right-hand array load when `j<0`. IEEE comparisons remain total on arbitrary
binary32 values. A separate `DomainWitness` theorem proves the caller domain is
inhabited for every new-sample value with scratch memory initially undefined.

The [proof](Proof.v), [reproducible clean checker](check.py),
[exact goal binding](evidence/goal-validation.json),
[proof kernel receipt](evidence/proof-kernel-evidence.json), and
[certificate kernel receipt](evidence/certificate-kernel-evidence.json) bind the
actual compiled snapshots and source/model/spec hashes. The clean replay compiled
every consumed source with canonical `rocq compile`, printed inherited assumptions,
and independently ran `rocq check` on each theorem and deterministic GoalBinding.
No new unproved axiom or admitted proof is used. The trust boundary remains the
recorded CompCert frontend/semantic libraries and explicit external environment;
no native-hardware or cross-tool NaN-payload equivalence is claimed.

Actual worker runtime was GPT-6.1 Sol / ultra, as recorded in the
[runtime receipt](evidence/runtime-metadata.json). All failed support revisions
and compiler retries remain in the [shared measured run](../../../../../../../runs/20261127T051422-e0c969035e/five-verify/run.json)
and its input snapshots/logs. All proof/kernel tools in the final replay passed;
a subsequent telemetry reporter exception was repaired without repeating those
successful tools. Its original failed metadata/checker and error are retained in
[the reporter-failure record](../../../report/evidence/proof-replay-20261127T060421397514/reporter-failure/failure.json).

[Costs](costs.json) link the shared actual authoring run once and the tool-only
clean replay as a subset. Per-goal allocation is null because it was not separately
observed. This attempt proves only its frozen model goal; it does not claim
independent rechecking of any original CBMC property ID.

The strict shared cost audit is **incomplete**: its child-stage rules treat the
tool-only replay as lacking a model boundary and flag the reporter recovery
against the replay wrapper wall. Actual parent-session token events and all tool
GNU-time/RSS receipts are retained. Audited aggregate tool CPU is null; the raw
recorded sum is separate. This accounting limitation does not affect the passed
proof, kernel or exact-goal validations.
