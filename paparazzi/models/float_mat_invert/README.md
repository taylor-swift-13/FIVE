# float_mat_invert: confirmed numerical defect

CBMC found a counterexample in the unchanged Paparazzi general matrix inverse. GCC -O0 and -O2 native replay reproduced it. The original implementation has not been fixed or replaced.

| Check | Observed result | Evidence |
| --- | --- | --- |
| Source preparation | Exact original function body retained; native C99/LP64 checked | [source](prepare/source/float_mat_invert.c), [bindings](prepare/source/bindings.json), [extraction](prepare/extraction.json), [report](prepare/report/report.md) |
| Traditional CBMC 6.11.0 | 143 original properties: 139 SUCCESS, 4 FAILURE | [harness](cbmc/harness.c), [request](cbmc/request.json), [full property ledger](cbmc/properties.json), [results/command](cbmc/results.json) |
| Counterexample | Finite nonsingular 2x2 input produces division by zero and NaNs | [all trace references](cbmc/counterexamples.json), [selected actual CBMC witness](cbmc/cbmc-witness.json) |
| Native replay | Same numerical failure at GCC -O0 and -O2; input bytes and canaries intact | [results](cbmc/native-replay.json), [replay C](cbmc/replay.c) |
| Finite native enumeration | 12 numerical failures among all 48 nonsingular matrices over {-1,0,1}, at both optimization levels | [replay and enumeration results](cbmc/native-replay.json) |
| CompCert / Rocq | Original CompCert frontend rejected the VLA; no model or formal proof claimed | [actual diagnostic and preparation scope](prepare/report/report.md) |

CBMC's selected completed-return witness is:

```text
A = [ 0 -1 ]       det(A) = 1
    [ 1 -1 ]

expected inverse = [ -1  1 ]
                   [ -1  0 ]
observed native result = [ NaN NaN ]
                         [ NaN NaN ]
```

The simpler permutation matrix A=[[0,1],[1,0]], with determinant -1 and A^-1=A, was independently replayed and also returned four NaNs. Both witnesses use ordinary finite values and valid, distinct input/output arrays. They do not rely on overflow-sized inputs, invalid pointers or output/input aliasing.

Root cause: upstream pprz_algebra_float.c:964 takes t=a[i][i] without pivot selection or a zero-pivot guard; line 967 immediately divides by t. The first pivot is zero even though the matrix is invertible. Native replay observes FE_INVALID and FE_DIVBYZERO. Its four observed NaN encodings are ffc00000; the report does not assert cross-backend equality of NaN payloads/signs.

The four failing original IDs are float_mat_invert.float-division-by-zero.1, float_mat_invert.NaN.1, main.assertion.6 (finite result) and main.assertion.7 (correct inverse). All other actually emitted properties pass within the harness scope, including input-byte preservation, four canaries, pointer/bounds and integer/shift checks. These are numerical-property failures; no memory error was found in this bounded domain.

The harness fixes n=2, restricts entries to {-1,0,1}, and requires the exact integer determinant to be nonzero. Reference inverse entries are exactly representable dyadic binary32 values. All 32 output bits are observed; signed-zero equivalence is explicit. CBMC runs the original functions and loops with --unwind 17 --unwinding-assertions, --float-div-by-zero-check and --nan-check. No unwinding property was emitted; the bound exceeds all loop trip counts in this harness (maximum 16). Full actual traces and every property ID are preserved.

Upstream Paparazzi pin: abfee3dd56eeab12c528635504a429db3daf409a. Prepared C SHA-256: 4382b4232476253d4e971623f2fe4303b99cdfced1090cbb74b45081a9649cf4. The original source and license snapshots are retained. No fixed-size VLA substitution, numerical stub, source fix, Rocq question or recheck artifact was generated. The selected scope is source preparation, CBMC numerical bug finding and native replay, as recorded in [workflow request](workflow-request.json).

Reproduce from WSL:

```sh
python3 paparazzi/models/float_mat_invert/cbmc/check.py
python3 paparazzi/models/float_mat_invert/cbmc/check.py --native-only
python3 paparazzi/models/float_mat_invert/cbmc/check.py --metadata-only
```

The default checker expects and validates the known four-property refutation. It does not reinterpret CBMC exit 10 as program correctness. Use a fresh measured run when recording new resource receipts.

| Stage | Wall seconds | Tool CPU seconds | Total tokens | Sampled tool RSS bytes | Cost audit |
| --- | ---: | ---: | ---: | ---: | --- |
| five-prepare | 114.405 | 0.080 | 450382 | 20418560 | incomplete |
| five-cbmc | 305.660 | 1.010 | 2913451 | 83247104 | complete |

[Preparation costs](prepare/report/costs.json), [CBMC costs](cbmc/report/costs.json). The CBMC cost audit is complete. Preparation retains one explicit gap: a 2.9ms ABI-probe command exited before the 10ms tool-tree RSS sampler observed it. Its GNU time log remains, and no sampled memory value was invented or borrowed from a later run. The historical incomplete cost audit is preserved. Sampled tool RSS may miss short-lived processes/peaks and double-count shared pages; model-service/desktop memory is unobserved. Closed raw runs remain immutable; final archive/index/Git changes are outside the finished stage boundaries.

This new case is staged in Git. No commit or push is part of this task.
