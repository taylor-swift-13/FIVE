# Preparation: passed

Exact original float_rmat_integrate_fi, float_rmat_comp, FloatRates and FloatRMat frozen from Paparazzi abfee3dd56eeab12c528635504a429db3daf409a. Initializers, arithmetic association and call/store order unchanged. Source snapshots, definition hashes and license retained. C99/LP64/CompCert checks passed.

The initial frontend probe retained libc memcpy as an unsupported external call. Before CBMC/align, that call was explicitly bound to the case-authored five_memcpy36 helper. The helper uses actual C struct assignment, giving a CompCert By_copy of 36 memval bytes. Both backends consume the same prepared C/helper. Its scope is aligned nonoverlapping 36-byte matrix objects; size is not used to select a general memcpy length. The original call always has size 36. The proof stage must establish exact copy for this call. Native libc/full-firmware equivalence is not assumed.

[Source](../source/float_rmat_integrate_fi.c), [binding](../source/five_memcpy36.c), [bindings](../source/bindings.json), [extraction](../extraction.json), [manifest](manifest.json), [costs](costs.json).
