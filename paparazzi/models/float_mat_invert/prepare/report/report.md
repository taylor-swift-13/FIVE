# float_mat_invert preparation

Prepared the exact original function definition from pinned Paparazzi abfee3dd56eeab12c528635504a429db3daf409a, sw/airborne/math/pprz_algebra_float.c:943-986. No function-body transformation, specialization, fixed-size replacement, external call or numerical stub. The original runtime-sized array and every loop are retained. Only unrelated functions/includes were omitted; this function uses builtin float/int types without a callee or header dependency.

[Source](../source/float_mat_invert.c), [bindings](../source/bindings.json), [extraction](../extraction.json), [manifest](manifest.json), [costs](costs.json). Original file and GPL license snapshots are retained under evidence/upstream.

Native C99 syntax passed. Original CompCert feasibility failed with actual diagnostics: size of array is not a compile-time constant (both VLA dimensions). This is a frontend limitation, not a CBMC verdict. No generated CompCert model, substituted fixed-size body, Rocq question or proof is claimed.

Requested numerical bug search fixes n=2 in the harness, with distinct valid input/output rows and finite nonsingular small entries. It will check the original function with traditional CBMC and replay witnesses natively. Any NaN/Inf or floating division by zero will be reported as a numerical-property failure, separately from C memory safety.

Cost evidence: one 2.9ms native ABI-probe invocation finished before the 10ms process-tree RSS sampler observed it. Its GNU time evidence remains; missing sampled memory is not replaced by zero or a later run. The closed raw run and incomplete cost audit are preserved. Other measured figures remain available.
