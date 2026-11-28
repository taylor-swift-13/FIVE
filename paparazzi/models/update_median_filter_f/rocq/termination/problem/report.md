# Median termination

Acc over all original Csem successors, including all evaluation orders and traces. The selected entry is FivePaparazziUpdateMedianFilterF.Source.f_update_median_filter_f. CompCert3.17 Csem/Cexec, x86-64 Linux standard ABI, little endian, binary32 nearest-even and the manifest-pinned NaN policy apply. Entry linkage is explicitly normalized; the original body/getter are unchanged.

Caller proof conditions: writable initialized108-byte MedianFilterFloat storage at a nonwrapping aligned offset; all26 stored float32 values and incoming sample arbitrary, including NaN/Inf/signed zero; actual byte dataIndex at104 and size at105 with1<=size<=13 and0<=index<size. Two padding bytes are not required to hold numeric values. No sortedness, functional result, finite-value or other numeric assumption. A standard allocated object with any float32 arrays and valid index/size constructs this independent precondition.

The existing Library.environment condition binds the actual EF_external memcpy signature to the checked official byte-copy adapter, including raw memval bytes, nonoverlap, destination return, silent trace and frame. It is an explicit semantic environment assumption; no native libc/GCC equivalence is inferred. The generated model retains all machine inputs/memories. The nested insertion-sort invariant, loop variant, actual range/frame preservation, Cexec/Csem all-execution coverage and original guard mappings must still be proved. Definition/kernel checks alone do not close this question. No functional relation is requested.

[Measured current authoring receipt](../../../../../../runs/20261126T162508-84a7f80676/five-problem/run.json), actual gpt-6.1-sol / ultra.
