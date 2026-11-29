# float_mat_invert: numerical counterexample found

**Refuted:** finite nonsingular input does not guarantee a finite or correct inverse. CBMC 6.11.0 checked the unchanged original C body and emitted 143 properties: 139 SUCCESS, 4 FAILURE. The expected verifier exit code is 10. This is a confirmed numerical algorithm defect on ordinary valid inputs, not a discovered pointer/bounds error.

[Request](../request.json), [harness](../harness.c), [all original properties](../properties.json), [results and actual command](../results.json), [counterexamples and full-trace pointers](../counterexamples.json), [selected CBMC witness](../cbmc-witness.json), [native replay](../native-replay.json), [replay source](../replay.c), [checker](../check.py), [costs](costs.json).

## Actual failures

| Original property ID | Result |
| --- | --- |
| float_mat_invert.float-division-by-zero.1 | Floating division by zero at a[i][j] / t |
| float_mat_invert.NaN.1 | NaN generation on the same division |
| main.assertion.6 | Returned inverse entry is not finite |
| main.assertion.7 | Returned inverse does not match the exact dyadic reference (signed zeros explicitly equivalent) |

All other emitted checks, including input-byte preservation, four canaries, memory/pointer/bounds and integer/shift checks, are SUCCESS within this harness scope. Failure IDs are source properties, not counts of distinct inputs or of individual matrix cells.

## Input and root cause

The selected completed-return CBMC trace uses n=2, A=[[0,-1],[1,-1]], determinant 1. Its exact inverse is [[-1,1],[-1,0]]. All source input floats are -1,0 or 1, and input/output row arrays are distinct valid objects.

The original code takes t=a[i][i] directly (upstream line 964), then divides by t (line 967), without swapping rows or checking a zero pivot. At i=0 the pivot is zero, although the matrix is nonsingular. The simpler witness A=[[0,1],[1,0]], determinant -1, has A^-1=A and fails for the same reason.

Both witnesses were replayed with the exact original body at GCC -O0 and -O2, with fast math disabled, rounding semantics enabled and FP contraction disabled. Each returned four NaNs, raised FE_INVALID and FE_DIVBYZERO, and preserved input bytes and canaries. Observed native output bits were ffc00000 for all four cells; no claim is made that all backends choose that NaN payload/sign.

Independent native enumeration at both optimization levels found 12 numerical failures among all 48 nonsingular 2x2 matrices over {-1,0,1}, with 0 frame failures. This finite family is not a proof about every nonsingular matrix.

## Scope and reproduction

Traditional CBMC uses --64 --little-endian --c99, bounds/pointer/signed-overflow/integer-div-zero/float-div-zero/NaN/undefined-shift checks, --unwind 17 --unwinding-assertions --json-ui --trace. The longest harness loop has 16 iterations; original inverse loops have at most 4 for n=2. No unwinding property was emitted by this run; all retained numerical traces reach the actual checked operation or post-return assertion.

Output comparison observes all 32 bits per float and explicitly allows the two signed-zero encodings to denote the same numerical inverse entry. The expected values are exact dyadic binary32 numbers because determinants in this family are +/-1 or +/-2. Sixteen input bytes and four guard words are checked separately.

Run `python3 paparazzi/models/float_mat_invert/cbmc/check.py` to reproduce CBMC and native checks, or add --native-only / --metadata-only. A fresh telemetry run should be used when recording new resource receipts. The checker expects the known refutation rather than treating a verifier failure as program correctness.

Original source/license/provenance and all actual trace JSON are retained. No function replacement, pivot fix, VLA specialization or external numerical stub was used. CompCert rejected the unchanged runtime-sized array; no CompCert model or Rocq proof is claimed, and no recheck artifact is generated.
