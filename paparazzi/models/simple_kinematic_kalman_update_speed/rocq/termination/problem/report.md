# termination

Accessibility (Acc) of the full Csem successor relation from every typed entry; every possible branch/trace terminates.

The statement uses the unchanged generated FiveKalmanSpeed Csyntax/Csem model and CompCert 3.17 x86-64 little-endian binary32 nearest-even semantics, with its recorded target NaN policy. Arguments are a Kalman pointer, a by-value FloatVect3 source pointer and any uint8 (0..255). The precondition gives distinct caller blocks, nonwrapping ranges, writable initialized 608-byte Kalman storage and readable initialized 12-byte measurement storage. All 152 Kalman floats and three measurement floats are arbitrary binary32, including NaN/Inf; no finite, positivity, nonsingularity or early-return restriction is added. Standard aligned allocated objects filled with any float32 bit patterns construct this caller condition; it is independent of the result. Proof conditions do not trim the generated model.

Current full original-call coverage is missing: original float_mat_invert uses unsupported C99 VLA; its sole reachable dimension is 3, but the separately exported fixed-3 candidate lacks a formal original semantics correspondence. Actual fabsf is EF_external and lacks a case-bound exact adapter/trace/frame coverage proof. Therefore this is a precise pending proposition about the open generated TU; no theorem about the complete original C call is claimed. The original concrete CBMC harness retains its own conditions and bounds. No functional relation is requested.

[Live authoring receipt](../../../../../../runs/20261126T160103-88eec20e4a/five-problem/run.json). Actual runtime is GPT-6.1 Sol / ultra; prior unavailable historical runtime remains null.
