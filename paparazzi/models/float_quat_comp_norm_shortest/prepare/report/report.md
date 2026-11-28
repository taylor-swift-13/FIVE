# float_quat_comp_norm_shortest preparation

Passed: GCC C99 strict syntax, x86-64 LP64 layout assertions, CompCert compilation and exact original definition preservation. The selected closure is entry -> comp, wrap_shortest, normalize -> norm -> software sqrt. Original selected definitions and linkage are unchanged. Source/header/macro provenance is frozen in the manifest and extraction index.

The existing explicit five_sqrtf implementation and fixed target headers are copied unchanged. No equivalence to original firmware libm or numerical unit-norm accuracy is claimed. No input clipping, alias restriction, temporary input snapshot, or arithmetic reassociation was introduced. The output may alias either input; the original sequential writes remain observable.

[Bindings](../source/bindings.json) · [Extraction](../extraction.json) · [Manifest](manifest.json) · [Recorded costs](costs.json). Source semantics: CompCert 3.17 x86-64 Linux little-endian; all normal and exceptional floating values retained. CBMC and CompCert consume this exact same prepared input.

Historical measurement finding: the initial 17ms GCC layout command has no sampled process-tree RSS value. That original null and incomplete audit are retained. A separate supervised preparation follow-up repeated all checks and has a complete audit; it does not retroactively fill the missing sample. The e2e cumulative audit must retain this historical cost gap.
