# float_quat_comp_inv_norm_shortest verification

NoError and AllSuccessorsTerminate are proved. Safety uses three initialized writable nonwrapping quaternions, including exact/aligned partial overlaps and arbitrary binary32 values. This sufficient condition requires writable inputs; read-only input objects are outside the frozen safety domain. The input domain is formally inhabited. Termination covers every raw argument list and memory.

[NoError](../no_error/attempts/001/report.md), [termination](../termination/attempts/001/report.md), [execution contract](../execution-contract.json), [source/assumptions audit](evidence/source-and-assumptions-audit.json), [costs](costs.json).

Fresh 59-module cold compilation, exact typed goal bindings and independent kernel checks passed. Eight unrestricted execution-correspondence obligations are proved. Traditional CBMC separately passed 472 original safety/byte-frame checks under its recorded three-quaternion layouts. No CBMC outcome is a Rocq premise; no independent per-ID recheck selected.

Original inverse signs, sign wrapping, normalization threshold and concrete software sqrt are retained. Numerical quaternion/libm accuracy is outside scope. Actual actor gpt-6.1-sol/ultra retained; reference medium differs. Current metadata/receipt validation uses the observed configuration.
