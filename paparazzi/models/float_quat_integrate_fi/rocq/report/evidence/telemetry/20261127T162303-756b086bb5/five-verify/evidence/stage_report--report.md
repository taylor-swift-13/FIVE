# float_quat_integrate_fi verification

NoError and AllSuccessorsTerminate are proved over original CompCert Csem. Safety requires initialized writable quaternion memory, initialized readable rates, and arbitrary binary32 dt; exact/partial alias is allowed. Termination is unconditional over machine arguments/memory. The safety domain is formally inhabited.

[NoError attempt](../no_error/attempts/001/report.md), [termination attempt](../termination/attempts/001/report.md), [execution contract](../execution-contract.json), [source/assumptions audit](evidence/source-and-assumptions-audit.json), [recorded costs](costs.json).

Fresh full 40-module compilation, exact goal bindings and independent kernel checks passed. Eight full-domain execution-correspondence obligations are proved. CBMC separately passed 238 final properties including exact outside-output byte frame and three concrete signed-zero/exceptional-value witnesses. Zero dt/zero rates are not universal bitwise identity assumptions.

No recheck question, attempt or result was generated. Actual runtime is gpt-6.1-sol/high, preserved rather than relabeled to the reference medium profile.
