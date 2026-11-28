# CompCert generation and source audit

The unchanged entry translation unit is automatically exported by CompCert3.17 with `-fstruct-passing`, namespace `FiveKalmanSpeed`, entry `f_simple_kinematic_kalman_update_speed`. Source.v, Execution.v, and generated parameterized no-error/termination obligations are typechecked. A fresh independent preprocess/export audit passes. Arguments and memory remain unrestricted.

## Import limitation

Importing the unchanged `matrix_inverse.c` fails at `float a[n][2*n]`: size of array is not a compile-time constant. Actual command003 records both diagnostics. The native/CBMC run includes this body; the generated CompCert entry keeps its original external declaration. No whole-call external semantics, no-error, termination or full CBMC recheck is claimed. `spec-map.json` retains all551 actual IDs and records this gap.

The requested closed Rocq target observes the wrong innovation covariance before the first external callback. Generated unrelated safety/termination templates remain parameterized declarations, separate from the requested relation proof.

## Current symbolic / all-ID request

A fresh original-manifest source audit passes under actual GPT-6.1 Sol ultra. Reimporting the original VLA inverse again fails with two array-constant diagnostics; the actual failed command and costs are retained. The only reachable inverse call has literal n=3. A separate fixed-3 backing-array feasibility candidate exports successfully, but it is evidence only and is never installed as the prepared program or execution model. No original-VLA-to-specialized-model semantic correspondence theorem exists; native/CBMC results cannot supply that Rocq theorem. `fabsf` is also an actual EF_external, distinct from the declared but unused builtin fabsf; no exact case-bound adapter/coverage proof was found. Thus current full-call alignment is `blocked` by inverse semantics and external environment gaps. The original unrestricted Source.v / Execution.v / request / manifest are unchanged. All 551 original CBMC IDs are retained; their independent CompCert mapping/recheck stays pending, including harness byte-copy and assertion semantics.

Current genuine issue count: 2 discovered (missing original inverse semantics; unbound fabsf environment), 0 resolved, 2 unresolved. Feasible specialization does not resolve the issue without its checked correspondence. Source provenance generation status remains passed; current full-call coverage is distinct.
