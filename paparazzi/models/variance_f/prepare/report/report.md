# variance_f preparation

Exact original variance_f and covariance_f bodies frozen from pinned Paparazzi abfee3dd56eeab12c528635504a429db3daf409a. Original loop, uint32_t types, floating operations, and integer n_elements*n_elements before floating conversion are unchanged. No VLA, external numerical binding or function replacement.

[Source](../source/variance_f.c), [bindings](../source/bindings.json), [extraction](../extraction.json), [manifest](manifest.json), [costs](costs.json). Original source/header/license snapshots and exact selected definition hashes are retained.

Target is CompCert 3.17 x86-64 Linux LP64 little-endian. The intended formal domain is a valid initialized all-positive-zero binary32 array of length n=65536*k, 1<=k<=65535, with a nonwrapping pointer range. Concrete native and bounded-CBMC probes use k=1. Safety and all-successor termination will be stated explicitly under this same domain; the functional goal proves actual NaN return and refutes zero variance. No recheck is selected.
