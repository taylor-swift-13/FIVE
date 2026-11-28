# Original-source preparation and current reuse audit

Pinned Paparazzi commit abfee3dd56eeab12c528635504a429db3daf409a supplies the original MedianFilterFloat struct, capacity 13, getter (upstream lines165–173) and update body (lines175–199). The prepared getter/body are byte-exact; only selected-entry static-inline linkage qualifiers were removed so standalone CompCert export retains the entry. Unrelated helpers and umbrella headers were reduced to the actual uint8_t/float/memcpy closure. No body, memory operation, comparison or evaluation order was rewritten. The original standard memcpy call remains.

The frozen bindings/extraction and upstream snapshot identify exact hashes and target: CompCert 3.17 Csem/Cexec, x86-64 Linux standard ABI, little endian, binary32 nearest-even and manifest-pinned NaN policy. This selected-function extraction does not assert native GCC or whole-firmware linking equivalence.

The current review verified the pinned commit, upstream snapshot, exact selected slices and every consumed handoff hash. It reuses the compatible prepared C without edits. The current Csem questions explicitly version the caller domain under rocq/no_error_v2/problem/Spec.v: legal symbolic size/index, writable aligned nonwrapping108-byte object, and only necessary active raw cells initialized. Scratch and overwritten raw cell need no initialization. Preparation itself proves no program property.

Current audit: runs/20261127T051429-3f3a4c06db/five-prepare. Historical preparation/retry costs remain in report/costs.json.
