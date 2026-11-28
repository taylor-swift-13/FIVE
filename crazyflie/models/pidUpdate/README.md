# Crazyflie pidUpdate

This case connects the frozen C implementation to CompCert execution, implementation checks and an arbitrary-cycle exact-real roundoff theorem. Current acceptance is recorded by the linked problem statuses and independent kernel receipts.

| Stage | Inputs and results | Report and costs |
|---|---|---|
| prepare | [C](prepare/source/pidUpdate.c), [concrete bindings](prepare/source/bindings.json), [handoff](prepare/handoff.json) | [report](prepare/report/report.md), [costs](prepare/report/costs.json) |
| traditional CBMC | [harness](cbmc/harness.c), [345 actual IDs](cbmc/properties.json), [handoff](cbmc/handoff.json) | [report](cbmc/report/report.md), [costs](cbmc/report/costs.json) |
| automatic alignment | [Source](align/model/Source.v), [Execution](align/model/Execution.v), [manifest](align/model/compcert-manifest.json), [property map](align/spec-map.json) | [report](align/report/report.md), [costs](align/report/costs.json) |
| Rocq model proofs | [safety](rocq/no_error/problem/Spec.v), [all-successor termination](rocq/termination/problem/Spec.v), [all-ID recheck](rocq/cbmc_recheck/problem/Spec.v) | [summary](rocq/report/report.md), [costs](rocq/report/costs.json) |
| exact-real relation | [independent specification](../../relations/pid_real_roundoff/problem/Spec.v), [attempt 001](../../relations/pid_real_roundoff/attempts/001/report.md) | [costs](../../relations/pid_real_roundoff/attempts/001/costs.json) |

## Model configuration

This section is the common model configuration for all proof reports.

- Firmware revision: Bitcraze crazyflie-firmware `d794c5ca081d19aa1e1bbcb6fd4a3711784fb8b1`. The original `pidUpdate`, `lpf2pApply` and `constrain` bodies are retained verbatim; original snapshots and licenses are in the prepare evidence. `constrain` comes from `src/utils/src/num.c`.
- Prepared C SHA-256: `9e535e6fbdfef924a2d1cbb9794d31ac37b4e24c8a877c1600d4ac5f82b662bf`.
- Automatically exported Source SHA-256: `e428703759c5fb3fcf0abedc44920d27aca6da9a18b499308c97fb50f34a7ef5`; Execution SHA-256: `ff5faf1c33b64ca9a740ce8f836377cde37db136a3a34d99fa0981a6f5f7ce7e`; manifest SHA-256: `b80fef98efb088b187d20d981f9ed913503f7c80683aa541787598b0d4d105ae`.
- CompCert 3.17, x86-64 Linux standard ABI, little endian, IEEE binary32, round to nearest ties to even, frozen CompCert NaN policy; Rocq 9.2 and CBMC 6.11. The execution model is the exporter output, with all yaw/filter/NaN/zero-limit branches retained.
- `CONFIG_CONTROLLER_PID_FILTER_ALL=0`. The concrete ordinary-function binding is musl v1.2.5 (`0784374d561435f7c787a555aeab8ede699ed298`): unchanged `fminf/fmaxf` plus the explicit binary32 union-bit classifications in [math.h](prepare/source/math.h). Six ordinary functions are internal C definitions. Classification, signed-zero handling and actual callee execution are proved without an assumed external libm contract. The boundary is this chosen C/CompCert configuration; it does not assert native ARM/newlib NaN-payload equivalence.
- The precise call precondition is [Contract.Precondition/PidMemory/Domain](rocq/support/Contract.v): a writable initialized 96-byte object with 23 finite float fields and a false flag at offset92; yaw=false; stored `dt=1/128`, `iLimit=64`, `outputLimit=256`; absolute desired, measured and previous measurement at most16; absolute initial integral at most64; each stored gain at most16. Object offsets and permissions are explicit. The chosen timestep is a verification configuration, not a claim to cover the firmware's 100/500Hz configurations. Unconditional termination covers arbitrary arguments and memories separately.
- Requested and observed model: **gpt-6.1-sol Ultra**. The [shared normalized runtime receipt](rocq/report/evidence/runtime-config.json) preserves the SHA of the original own-actor metadata receipt; it contains no conversation or reasoning content.

## Real reference and execution

The reference is the same discrete PID algorithm over exact real interpretations of the stored binary32 inputs, timestep and coefficients. D differentiates the measurement. Integral/output clamps agree with the stated real clamp; initial integral and previous measurement correspond. Coefficient design error is outside runtime roundoff.

`Driver` performs an actual `Mem.store` of desired followed by an original `Csem` call each cycle. `ExecutionExists` and `EveryExecution` quantify every natural cycle count. The nonvacuity proof allocates and initializes a real object, and supplies a family with arbitrary bounded streams and a bounded stored gain parameter.

With n completed cycles and zero-based output index k, the proved bounds are

- `abs(I_C(n)-I_R(n)) <= min(128,n/131072)`;
- `abs(U_C(k)-U_R(k)) <= min(512,abs(Ki)*min(128,(k+1)/131072)+1/16)`.

Here `I_C(n)=real32(actual_state ... n 3)`, `I_R=IReference` and `Ki=real32(s 6)`. The constants are derived from actual source operations and RN error, including the initial zero addition and P,D,I,FF order. Actual output values are tied to every Driver return; the theorem is not only a pure recurrence estimate.

## Evidence and replay

Every canonical goal has an explicit typed certificate, Print Assumptions and independent kernel checking. The original all-branch execution model, numerical-domain call safety, unconditional all-successor termination, actual return summaries and individual CBMC rechecks are distinct claims. The CBMC adapter covers actual source-prefix finite operations and disabled branches, all nine assertions with final memory loads/bit observations/frame, and both112-byte harness loops. It does not claim an automatically exported whole-main harness trace.

Each problem uses `problem/Spec.v` as the question and `attempts/001/Proof.v` as the solution. Support files contain the required semantic, memory and numeric lemmas. Replays use each attempt's `check.py` with a newly started telemetry run and `--kernel` where supported; do not append new work to a closed run. No paper, older model or generic script is changed, and no commit/push is performed.

Costs preserve real failures and timeouts. Historical safety command142 and recheck command086 lack their GNU CPU receipt; elapsed time, actor-token events and sampled process-tree RSS remain recorded. Current fresh verification has separate receipts and does not reconstruct historical CPU. Overlapping actor intervals are deduplicated by actor/event ID, cache/reasoning counts are subsets, elapsed intervals are not added twice, and memory is the observed launched-tool RSS peak rather than model-server memory.
