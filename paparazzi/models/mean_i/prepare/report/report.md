# mean_i preparation

Frozen upstream abfee3dd56eeab12c528635504a429db3daf409a, sw/airborne/math/pprz_stat.c. The selected function body is byte-identical. Its only dependencies are fixed-width integer types; <stdint.h> replaces the unrelated umbrella header. No external calls or global variables.

The execution model retains every machine input and memory. Proof conditions are stated separately: n<=256, initialized readable signed samples in [-32768,32768], with no array-memory condition for n=0. No independent Rocq CBMC recheck or functional relation was requested.

Target and source/dependency hashes are in bindings.json. Source extraction does not establish whole-firmware, GCC or hardware equivalence.
