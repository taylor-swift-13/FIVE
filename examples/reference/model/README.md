# Model proof reference

Use this reference with `five-verify` for a CompCert model's safety and termination proofs. The [reference manifest](reference.json) selects the two `sum3` problems. The input consists of three arbitrary binary32 arguments and caller memory under the calling convention in the specifications. The target is CompCert 3.17, x86-64 Linux, little-endian, round-to-nearest ties-to-even. [Frozen source and bindings](../../models/sum3/prepare/source/bindings.json) · [CompCert manifest](../../models/sum3/align/model/compcert-manifest.json) · [execution model](../../models/sum3/align/model/Execution.v)

| Problem | Specification | Accepted proof | Attempt report and costs |
| --- | --- | --- | --- |
| Every reachable state can take a step or is a normal return. | [No error](../../models/sum3/rocq/no_error/problem/Spec.v) | [Attempt 001](../../models/sum3/rocq/no_error/attempts/001/Proof.v) | [Report](../../models/sum3/rocq/no_error/attempts/001/report.md) · [Costs](../../models/sum3/rocq/no_error/attempts/001/costs.json) |
| Every sequence of steps terminates. The proof covers all possible successors. | [Termination](../../models/sum3/rocq/termination/problem/Spec.v) | [Attempt 001](../../models/sum3/rocq/termination/attempts/001/Proof.v) | [Report](../../models/sum3/rocq/termination/attempts/001/report.md) · [Costs](../../models/sum3/rocq/termination/attempts/001/costs.json) |

The two attempts share an authoring run. Count the common run once when aggregating time, tokens and peak memory. Each attempt records its own measurement scope. [Stage cost records](../../models/sum3/rocq/report/costs.json)

Run the metadata and receipt check from the repository root.

```sh
python3 scripts/check-example-artifacts.py --reference model
```

For a functional relation involving multiple calls, `five-verify` uses the same problem and attempt convention under `relations/<name>/`. The archived [sum2/sum3 relation](../../relations/sum2_sum3/problem/report.md) illustrates that separate task.
