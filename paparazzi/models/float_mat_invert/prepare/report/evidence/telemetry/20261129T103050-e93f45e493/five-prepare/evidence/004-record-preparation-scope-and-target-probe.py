from pathlib import Path
import json
c=Path.cwd()/'paparazzi/models/float_mat_invert'
(c/'prepare/report/evidence/layout.c').write_text('#include <stdio.h>\n#include <float.h>\nint main(void){printf("int=%zu float=%zu pointer=%zu radix=%d mantissa=%d\\n",sizeof(int),sizeof(float),sizeof(void*),FLT_RADIX,FLT_MANT_DIG);return !(sizeof(int)==4 && sizeof(float)==4 && sizeof(void*)==8 && FLT_RADIX==2 && FLT_MANT_DIG==24);}\n')
(c/'prepare/report/report.md').write_text("""# float_mat_invert preparation

Prepared the exact original function definition from pinned Paparazzi abfee3dd56eeab12c528635504a429db3daf409a, sw/airborne/math/pprz_algebra_float.c:943-986. No function-body transformation, specialization, fixed-size replacement, external call or numerical stub. The original runtime-sized array and every loop are retained. Only unrelated functions/includes were omitted; this function uses builtin float/int types without a callee or header dependency.

[Source](../source/float_mat_invert.c), [bindings](../source/bindings.json), [extraction](../extraction.json), [manifest](manifest.json), [costs](costs.json). Original file and GPL license snapshots are retained under evidence/upstream.

Native C99 syntax passed. Original CompCert feasibility failed with actual diagnostics: size of array is not a compile-time constant (both VLA dimensions). This is a frontend limitation, not a CBMC verdict. No generated CompCert model, substituted fixed-size body, Rocq question or proof is claimed.

Requested numerical bug search fixes n=2 in the harness, with distinct valid input/output rows and finite nonsingular small entries. It will check the original function with traditional CBMC and replay witnesses natively. Any NaN/Inf or floating division by zero will be reported as a numerical-property failure, separately from C memory safety.
""")
print('Preparation scope and actual VLA diagnostics recorded.')
