# Attempt 001: accepted original-C PID/attitude relation

The separately limited PID components do not guarantee a total Euler attitude-setpoint tilt at most45 degrees. The proof constructs a source-level counterexample from zero stored integrators, rather than assuming saturation.

| Requested proposition | Proved result |
|---|---|
| `ActualPipelineCounterexample` | 45,728 original PID calls reach command codes2858/2858. The seven-field same-bit handoff supplies the original attitude entry, which returns codes2857/-2858/0 and their exact12bytes. The tilt of those actual loaded bits is strictly greater than `PI/4`. |
| `SymbolicSufficientTiltCondition` | Exact cosine characterization and symbolic L1/per-axis sufficient conditions for every real angle tuple in the stated domain. |
| `PostEulerReferenceLimiterSafety` | The post-Euler unbounded-integer L1 reference policy is safe for every integer pair, preserves its envelope, signs and component magnitude bounds, and maps the actual witness to1607/-1608. |

The45-degree limit is the experiment's explicit reference requirement. The original C execution returns normally; this result identifies a gap between component limits and that global reference requirement. It is not a crash finding. The observation is the commanded attitude setpoint.

## Which files are problems and proofs?

`../../problem/Spec.v` contains definitions of the three propositions, including a typed representation handoff and actual Csem executions. `Proof.v` contains the three named `proved_*` theorems. `../../support/PID*.v` proves symbolic PID recurrence and source-call reachability; `AttitudeInitialMemory.v`, `AttitudeTrig.v`, `AttitudeGetter.v`, `AttitudeRotate.v` and `AttitudeEntry.v` prove real initialization and nested original-C execution; `TotalTiltGeometry.v` and `ReferenceLimiter.v` prove the high-level geometry/reference policy. Supporting modules are proofs, not replacement execution models. The execution models remain the generated CompCert Source/Execution files.

The top proof uses `reachable_joint_saturation`, constructs actual initialized downstream memory, proves all seven same-int-bit handoff fields, applies the closed `actual_entry_csem` theorem and derives the geometric violation from the returned Mint32 values. No callee contract remains an unproved premise.

## Validation

159 actual local dependency sources were freshly compiled in one consistent checking run. Both the requested theorem module and exact typed-goal certificate passed independent kernel checks. `evidence/goal-validation.json` binds the current source hashes, compiled snapshots, actual commands and the exact requested theorem types; the strict current-source validator passed. `provenance.json` pins the original C/model artifacts and external semantic-library hashes. Standard Rocq/CompCert foundational assumptions and external-semantic parameters are shown by the actual Print Assumptions outputs; no project Axiom, Admitted or target-callee assumption was introduced.

All new mathematical authors ran actual GPT-6.1 Sol with Ultra reasoning. Runtime and provider usage receipts are recorded with the costs. The coordinator/checking actor is identified separately and is not relabelled as a Sol proof author.

## Retained unsuccessful iterations

The initial direct normalization of the complete initialized memory timed out. Later eager normalization of structural-layout/projection terms also caused large memory use. Those source snapshots, commands and measurements are retained in their original runs. The accepted proof uses structural initialization/layout theorems and explicit memory framing. Stale local compiled-module digests were resolved by a consistent cold source rebuild. The abandoned QuietReplay/AttitudeWitness experiment is archived under the original attitude run's `evidence/abandoned-source/`, rather than mixed with the accepted proof.

Some original timeout group-kills prevented GNU time from flushing final CPU/RSS receipts. Actual wall time, provider tokens and observed process-tree RSS samples remain recorded. The affected total CPU values stay null; the lost command IDs and raw audit findings remain available. No rerun or estimate replaces historical consumption.

## Scope and remaining generated obligations

The component memories are connected by explicit tag/format/vector/heading and orientation-cache bit relations. The original downstream source retains its cold, quaternion and floating branches and genuine external declarations. This proof takes the warm integer path and supplies its actual source execution. Full cold/open-component correspondence, general no-error/all-successor termination, and complete replay of all160 original symbolic CBMC properties remain outside these three requested goals. Traditional CBMC passed all160 original scoped properties; its successes are not presented as full Rocq harness replays.

The L1 reference policy is applied after Euler conversion and uses mathematical integers. A new machine-width C implementation of that policy is not part of this result.

## Model configuration

```json
{
  "semantics": "CompCert3.17 Csyntax/Csem/Cexec",
  "arch": "x86-64",
  "abi": "Linux standard ABI; downstream export uses --struct-passing",
  "endianness": "little",
  "binary32": "IEEE754 round-to-nearest ties-to-even; exact NaN/target policy pinned by manifests",
  "angle_encoding": "Q12 radians, code/4096",
  "attitude_configuration": "original integer Euler attitude controller, warm EULER_I cache, measured yaw zero",
  "pid_configuration": "trajectory component limit1429, stored integral scale65536, outer component limit3216; witness kp64 ki1 kd/kv/ka0, errors2048 in both axes, in-flight true, thrust correction disabled",
  "models": [
    {
      "entry": "guidance_pid_h_run_pos",
      "case": "paparazzi/models/guidance_pid_h_run_pos",
      "namespace": "PidPositionRunPos",
      "manifest": "paparazzi/models/guidance_pid_h_run_pos/align/model/compcert-manifest.json",
      "manifest_sha256": "919938b14bdbae49e4d8354110e7c20446fc3625bc450eb85ea0ae038a4329b3",
      "source_sha256": "f33d6cd38506ff1e080cda6d2261f873a6f269ccb8be1b924ca56c2fa8c4e26f",
      "execution_sha256": "92b467146447e6b549f6224440049979e58911b55b9418defd3b28c10cf8fea1"
    },
    {
      "entry": "stab_sp_to_eulers_i",
      "case": "paparazzi/models/stab_sp_to_eulers_i",
      "namespace": "PidTiltAttitude",
      "manifest": "paparazzi/models/stab_sp_to_eulers_i/align/model/compcert-manifest.json",
      "manifest_sha256": "62a777be2a60edf08d5e4be9fdbdce5ae917c0b7c07724d350f683b31af6372e",
      "source_sha256": "5250824ad3d397da8f1b541c6a5e656bc98d15e6a49441336e54229386e36d31",
      "execution_sha256": "8ba13949d16a50599c792bb43f2ef67ffe1d132161f05db6e5f491b9ee5f5582"
    }
  ]
}
```

[Actual time/token/memory costs](costs.json); [exact goal bindings](evidence/goal-bindings.json); [current validation](evidence/goal-validation.json).
