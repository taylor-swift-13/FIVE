# Termination attempt 001

Status: **proved** for the exact generated all-successor termination goal.
Fresh full source compilation and independent kernel checks passed. Exact-goal
validation: **passed**. Cost audit exit: **0**.

`Proof.generated_termination_goal` proves `Spec.Goal`, definitionally the
unchanged generated `PidTiltAttitude.proof.Obligations.termination_goal`
instantiated with `StabNoErrorProblem.Precondition.precondition`. The GoalBinding
certificate explicitly instantiates that original generated type.

The common precondition covers every original symbolic x,y in [-2858,2858],
with warm LTP integer tag 2, format 0, heading 0, Euler status 2 and yaw 0,
valid separated objects, original trig contents and proper memory permissions.
WarmMemory proves inhabitance for every such x,y. No Source/model/domain or
original CBMC harness was changed or restricted to one sample.

The proof builds a finite total tree over every original Csem successor.
CallPrefix uses a strict structural rank for every pure callee/argument order.
RotationCalls exhaustively checks complete Cexec successor lists; its imported
correspondence theorem retains every original Csem successor. Getter, sine and
cosine continuations quantify over every returned memory satisfying their proved
frame. Pure/flat evaluation covers every assignment order. The symbolic result
stores exactly 12 CompCert memvals, with phi=(16383*y)>>14 and
theta=(-(16383*x))>>14, then zero yaw. Negation precedes arithmetic shift.
The proof frees actual stack allocations and preserves old blocks outside the
output. Total.total_termination yields accessibility (`Acc`) for all successors;
there is no execution-fuel, BMC or selected-path substitution.

Model: unchanged CompCert Csyntax/Csem/Cexec, x86-64 Linux standard ABI,
little endian; source SHA-256
`5250824ad3d397da8f1b541c6a5e656bc98d15e6a49441336e54229386e36d31`,
Execution.v SHA-256
`8ba13949d16a50599c792bb43f2ef67ffe1d132161f05db6e5f491b9ee5f5582`.
The source/frontend translation and inherited CompCert external semantics remain
the recorded trust boundary. The warm proof reaches no cold/float/quaternion
external branch. Print Assumptions retains the inherited classical, real-number,
functional-extensionality and CompCert external-semantics assumptions. No new
axiom, admitted goal or altered validator was used.

Reproduce: `source scripts/env.sh && python3
paparazzi/models/stab_sp_to_eulers_i/rocq/termination/attempts/001/check.py`.
The checker verifies frozen hashes, copies all 43 local sources
into a fresh tree, fully recompiles each source and independently kernel-checks
Proof plus GoalBinding. [Validation](evidence/goal-validation.json),
[kernel receipt](evidence/proof-kernel-evidence.json),
[runtime](evidence/runtime-config.json), [costs](costs.json).
The proof run is `_build/stab-termination-ultra/20261122T162627-62f0107bac/five-rocq`. Its shared safety check costs are referenced
once and must not be added again as a second copy of this run.

Actual author session: `01a20413-53d1-7582-bceb-67a90d580874`, observed model
`gpt-6.1-sol`, requested and observed reasoning effort `ultra`.
Measured stage wall: 2838.632 s; metered tool CPU:
692.730 s; sampled process-tree peak:
1687891968 bytes. Model tokens: input
24660017, output 77641, total 24737658,
cached input 24465920, reasoning-output 29690.
Raw telemetry is preserved. CPU/RSS cover metered proof commands; lightweight
shell read/edit/setup commands were not separately CPU-metered. Model-serving
memory is unavailable. No estimated or fabricated zero was substituted.

This closes the termination problem. The no-error and all160 original CBMC
property rechecks have their own canonical problems and receipts.
