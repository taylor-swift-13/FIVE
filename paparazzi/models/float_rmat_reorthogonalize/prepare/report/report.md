# Preparation: passed

Exact original float_rmat_reorthogonalize and static-inline renorm_factor, vector/matrix types and transitive macro closure frozen from Paparazzi abfee3dd56eeab12c528635504a429db3daf409a. Bodies, initializers, threshold branches, mixed precision and sequential writes are unchanged. Upstream snapshots, licenses and definition hashes are retained.

The actual sqrtf binding is explicitly the concrete frozen repository five_sqrtf C implementation, identical for CBMC and CompCert; no native-libm/correct-rounding theorem. Target syntax, vector/matrix layout and CompCert compilation passed.

[Source](../source/float_rmat_reorthogonalize.c), [bindings](../source/bindings.json), [extraction](../extraction.json), [manifest](manifest.json), [costs](costs.json).
