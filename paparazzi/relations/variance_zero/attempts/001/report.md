# zero_variance_refutation: attempt 001

Proved. There exists an original Csem normal-return trace; every normal return is exactly Vsingle ActualResult, whose Flocq NaN classifier is true and which differs from Float32.zero. Thus the mathematical zero-variance claim is refuted.

The shared frozen domain is exactly 65536 initialized Readable positive-zero binary32 samples with a nonwrapping pointer range. Read-only input is allowed; the two covariance inputs deliberately alias the same array. No fresh callee-local object is assumed initialized. A finite allocation/store induction proves the domain inhabited without unfolding 65536 evaluations. Larger length families and arbitrary-array variance accuracy are outside the selected question.

[Frozen question](../../problem/Spec.v), [proof](Proof.v), [checker](check.py), [exact typed binding](evidence/goal-validation.json), [independent kernel](evidence/kernel-evidence.json), [provenance](provenance.json), [costs](costs.json), [actors](evidence/runtime-metadata.json).

The original loop invariant keeps i between 0 and 65536, both parameter pointers and n initialized, and sumX/sumY/sumXY exactly positive zero. Each actual read uses index i<n. Three sequential Eassignop stores preserve the invariant, and the actual Epostincr is checked through its original comma expansion. The natural measure 65536-i strictly decreases before each new test. The original Sfor and all possible expression-reduction orders remain in the execution model.

The source-exact final expression performs uint32 n*n before conversion to float. At 65536 its value wraps to zero, so the all-zero second quotient is 0.f/0.f and the actual result is NaN. The outer variance_f call and return are proved against the exported wrapper; normal-return existence is established from the all-successor proof. Typed frames preserve old blocks, permissions, loads and bytes through fresh local allocation, stores and cleanup.

All 43 local modules were freshly cold-compiled. Deterministic GoalBinding binds all three exact frozen types; independent rocq check checks proofs, certificates and full execution correspondence. Current source/spec/dependency hashes match the compiled snapshots. Print Assumptions retains inherited CompCert/Flocq/Stdlib assumptions verbatim. No new axiom, admitted theorem, source-specific unproved premise, CBMC premise or native-replay premise was added.

Target: CompCert 3.17 x86-64 Linux LP64 little-endian. Eight execution-correspondence obligations cover unrestricted raw machine arguments/memory; the selected proof premise does not restrict that model. Floating invalid flags and native/model NaN payload equivalence are outside scope. The original native O0/O2 NaN replay remains empirical evidence. Original CBMC remains inconclusive at unwind 16: its unwinding failure is not a completed numerical counterexample. No recheck artifacts were generated.

Primary actor gpt-6.1-sol/ultra; helper jobs used actual gpt-6.1-sol/medium and are listed in runtime receipts. Reference medium differs for the primary actor and is not relabeled. All failures/retries remain. The shared primary invocation is counted once across goals; helper jobs are separate records. Historical unclosed runs, an outer timeout without a GNU CPU receipt, and helper metering/classification defects remain explicit. Unknown costs and unobserved combined parallel RSS are null with reasons. No retrospective per-goal allocation is invented.

Relocated unchanged to `paparazzi/relations/variance_zero/` at the user's request. [Relocation history](../../relocation.json) preserves pre-migration metadata and path mapping. Current receipts are refreshed by a full post-migration cold check; original proof source, statement and authorship are unchanged.

Post-relocation: the unchanged statements/proofs were freshly cold-compiled with all 43 dependencies, bound to their exact goal types and independently kernel checked. [Relocation check report](../../report/report.md) and [costs](../../report/costs.json) record this separate checking invocation.
