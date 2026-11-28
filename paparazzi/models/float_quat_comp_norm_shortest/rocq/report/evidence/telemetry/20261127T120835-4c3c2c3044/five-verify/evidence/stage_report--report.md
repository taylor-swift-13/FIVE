# float_quat_comp_norm_shortest verification

NoError and AllSuccessorsTerminate are proved over original Csem. NoError permits exact and partial alias among three initialized writable quaternion ranges and arbitrary IEEE values. Termination is unconditional on arguments/memory. The input domain is formally inhabited even with all three pointers identical.

[NoError attempt](../no_error/attempts/001/report.md) · [Termination attempt](../termination/attempts/001/report.md) · [Execution contract](../execution-contract.json) · [Source/assumptions audit](evidence/source-and-assumptions-audit.json) · [Recorded costs](costs.json).

Fresh full 59-module compilation, exact typed goal binding and independent kernel checks passed. Eight unrestricted-domain execution-correspondence obligations are proved. CBMC separately passed 318 original properties under its recorded four-slot alias harness; this is not per-ID Rocq rechecking. No recheck problem, attempt or spec-recheck.json was generated.

Original selected C definitions/linkage/arithmetic and the concrete software sqrt bytes are unchanged. Original libm equivalence, numerical unit-norm and quaternion-composition accuracy were not requested or proved. The current runtime is gpt-6.1-sol/high; its difference from the reference medium profile is explicitly retained.
