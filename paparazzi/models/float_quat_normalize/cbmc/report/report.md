# float_quat_normalize traditional CBMC

Passed: 77/77 actual emitted properties. Input: four arbitrary binary32 values in a writable initialized quaternion with two caller frame words. No finite-input restriction.

The retained original body and software sqrt are executed. Automatic memory/arithmetic checks and both frame assertions succeeded. All macro iterations are statically unrolled; --unwind 1 with unwinding assertions was enabled. Floating overflow/NaN are not treated as C errors.

This is traditional bounded model checking, not a Rocq proof or a normalization-accuracy theorem. Original property IDs, locations and raw results are retained. No independent recheck question or proof was requested. Counterexample: not_applicable.

Actual measurements and failures are retained in costs.json and the archived run.
