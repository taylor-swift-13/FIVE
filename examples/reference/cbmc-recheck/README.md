# CBMC recheck reference

Use `five-verify` with an explicitly requested CBMC recheck when a request calls for an independent Rocq proof or refutation of named CBMC properties. The [reference manifest](reference.json) selects all ten original `sum3` property IDs. A new `selected` request uses its own list of IDs and the same evidence format.

| Artifact | What to inspect |
| --- | --- |
| [C harness](../../models/sum3/cbmc/harness.c) and [original CBMC results](../../models/sum3/cbmc/properties.json) | The first call takes arbitrary binary32 arguments. The second uses three fixed arguments. The assertion checks the result through a four-byte copy. |
| [CompCert model](../../models/sum3/align/model/compcert-manifest.json) and [mapping](../../models/sum3/align/spec-map.json) | Each original ID is attached to its operation, input domain and observable result. |
| [Rocq problem](../../models/sum3/rocq/cbmc_recheck/problem/Spec.v) and [status](../../models/sum3/rocq/cbmc_recheck/problem/status.json) | The ten original IDs have thirteen requested Rocq goals, including goals about the execution prefix and its memory observations. |
| [Accepted proof](../../models/sum3/rocq/cbmc_recheck/attempts/002/Proof.v), [report](../../models/sum3/rocq/cbmc_recheck/attempts/002/report.md) and [outcomes by ID](../../models/sum3/rocq/spec-recheck.json) | Attempt 002 establishes all ten checks. Its [inputs](../../models/sum3/rocq/cbmc_recheck/attempts/002/inputs.json) bind the exact dependencies, including the termination proof it imports. |
| [Attempt 001 costs](../../models/sum3/rocq/cbmc_recheck/attempts/001/costs.json) and [attempt 002 costs](../../models/sum3/rocq/cbmc_recheck/attempts/002/costs.json) | Attempt 001 proved the returned bits only. Keep both attempts when reporting cumulative cost. The historical runs retain their original skill name. |

Run the metadata and receipt check from the repository root.

```sh
python3 scripts/check-example-artifacts.py --reference cbmc-recheck
```

Future rechecks publish their question under `rocq/cbmc_recheck/problem/`, each proof and cost report under `attempts/<number>/` within that problem family, and the accepted outcomes in `rocq/spec-recheck.json`. These files share the existing case and its generated model.
