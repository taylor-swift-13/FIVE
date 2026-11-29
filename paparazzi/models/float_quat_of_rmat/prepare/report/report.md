# Preparation: passed

The exact original float_quat_of_rmat definition, FloatQuat/FloatRMat types and three used matrix macros are frozen from upstream pin abfee3dd56eeab12c528635504a429db3daf409a. Original bodies, branches, mixed precision and sequential read/write order are unchanged. Original snapshots/license and extraction hashes are retained.

The explicitly selected sqrtf binding is the existing concrete five_sqrtf C implementation, shared unchanged by CBMC/CompCert. No native-libm equivalence or numerical correct-rounding claim. GCC syntax, x86-64 layout and CompCert compilation passed. Proof domains do not restrict the execution model.

[Source](../source/float_quat_of_rmat.c), [bindings](../source/bindings.json), [extraction](../extraction.json), [manifest](manifest.json), [costs](costs.json).

Before downstream consumption, inherited singleton binding source/signature/hash fields were corrected. Exact C bytes and successful compilation were unchanged; both prepare runs and their actual costs remain archived.
