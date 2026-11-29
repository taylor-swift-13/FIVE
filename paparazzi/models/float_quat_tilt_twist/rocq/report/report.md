# float_quat_tilt_twist verification

NoError and AllSuccessorsTerminate are proved. Safety uses three initialized writable nonwrapping quaternions, allowing exact/aligned partial overlaps and all binary32 values. Read-only input and uninitialized caller outputs are outside this explicit frozen safety domain. The domain is formally inhabited. Termination covers every raw argument list and memory.

[NoError](../no_error/attempts/001/report.md), [termination](../termination/attempts/001/report.md), [execution contract](../execution-contract.json), [source/assumptions audit](evidence/source-and-assumptions-audit.json), [costs](costs.json).

Fresh 74-module cold compilation, exact typed goal bindings and independent kernel checks passed. Eight unrestricted execution-correspondence obligations are proved. Traditional CBMC independently passed 640/640 original checks under its recorded layouts; no CBMC result is a Rocq premise.

Original C/types/macros and call order remain unchanged. Initially uninitialized qinv and z_rot are proved initialized by their actual calls before reads. Later calls read current overlapping memory. Numerical tilt/twist decomposition accuracy and original libm equivalence are outside scope. No recheck artifacts were generated.

Actual actor gpt-6.1-sol/high is evidenced by current runtime metadata. No secondary proof worker or configuration relabeling. Reference default medium differs where recorded.
