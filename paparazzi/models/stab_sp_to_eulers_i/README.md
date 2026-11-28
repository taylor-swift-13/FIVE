# stab_sp_to_eulers_i

Original Paparazzi integer Euler setpoint conversion, used by the [PID total-tilt relation](../../relations/pid_total_tilt/problem/report.md).

| Stage | Artifacts | Accepted result |
|---|---|---|
| prepare | `source/stab_sp_to_eulers_i.c`, real dependencies, `bindings.json` | Original complete entry and all branches retained. |
| cbmc | Original `harness.c`, `properties.json`, raw `results.json`, explicit scope | All 160 original traditional bounded-model-checking properties passed. |
| align | Original `model/Source.v`, `Execution.v`, manifest, automatic obligations; exact harness-expression observer | Source/model provenance retained; every original property mapped. |
| rocq | Three named problems and independent proof attempts below | All-reachable no-error, all-successor termination, and all 160 original CBMC properties independently proved. |

## Exact scope

The model keeps its complete machine-input domain. The proofs specialize an explicit, inhabited warm integer-call precondition: independent symbolic x,y in [-2858,2858], LTP tag2, integer format0, heading0, warm Euler-I cache status2 and measured yaw0, valid separated objects, original trig table and stated permissions. This covers every symbolic input of the original harness. The original model, prepared C and harness are unchanged.

The hidden result object contains 12 bytes; the Csem return value is `Vundef` under the recorded struct-return ABI. The symbolic output fields are `(16383*y)>>14`, `(-(16383*x))>>14`, and zero. Negation precedes the arithmetic shift. Output observations use actual `Mem.loadbytes`, copies and unsigned word loads; memory frames remain explicit.

## Problems and proofs

| Problem | Question and precondition | Active checked proof and explanation |
|---|---|---|
| No error | [Spec](rocq/no_error/problem/Spec.v), [precondition](rocq/no_error/problem/Precondition.v) | [Proof](rocq/no_error/attempts/001/Proof.v), [report](rocq/no_error/attempts/001/report.md) |
| Termination | [Spec](rocq/termination/problem/Spec.v) | [Proof](rocq/termination/attempts/001/Proof.v), [report](rocq/termination/attempts/001/report.md) |
| Full CBMC recheck | [Spec](rocq/cbmc_recheck/problem/Spec.v), [ledger](rocq/spec-recheck.json) | [Proof](rocq/cbmc_recheck/attempts/001/Proof.v), [report](rocq/cbmc_recheck/attempts/001/report.md) |

The first two claims quantify over every original Csem successor and reachable state, with no execution bound. Rechecking binds each original property ID and guard/assertion site to a checked proposition, including the original two component calls, exact assertion expressions, nominal object extents, intermediate arithmetic guards, copies and bytes. The observer is a declaration-only export of the unchanged harness; it supports typed fragment adapters in the production environment, rather than claiming whole-main execution through nondet/assume/assert declarations.

The 160 original IDs use 150 distinct guard theorems: ten deallocated-object checks reuse stronger typed-readable-permission proofs at the same source site. `Mem.valid_block` alone establishes allocation identity and remains true after a free; those allocation-identity facts are auxiliary. The 162 certificate entries check the retained Rocq facts, their conjunction and full symbolic nonvacuity; the ledger identifies the actual stronger proof used for each C guard.

Mathematical proof authors use actual GPT-6.1 Sol with Ultra reasoning; runtime receipts are retained with attempts. Each stage and attempt has `costs.json`. [Stage report](rocq/report/report.md) and [cost ledger](rocq/report/costs.json) retain timings, token receipts, sampled tool memory, failed work and measurement limitations. Shared and overlapping runs are not added twice.

The generated model still contains cold, floating and quaternion branches with original open externals. Their all-domain external-execution support is a separate recorded limitation; these warm preconditions reach none of those calls. No source replacement, new target axiom or validator weakening was used. No commit or push is part of this completion request.
