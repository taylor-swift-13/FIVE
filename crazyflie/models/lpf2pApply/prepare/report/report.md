# lpf2pApply preparation

Prepared the pinned original second-order filter entry and actual classification callee. Firmware revision d794c5ca081d19aa1e1bbcb6fd4a3711784fb8b1, src/utils/src/filter.c; the exact lpf2pApply function body and seven-float struct layout are retained verbatim. Unrelated init/reset/IIR functions are outside this entry closure. Original snapshots and their licenses are shared by hash-bound references to the completed PID preparation.

The concrete binary32 __FLOAT_BITS and isfinite branch match the prior musl v1.2.5 binding (0784374d561435f7c787a555aeab8ede699ed298). Their ordinary C body is included; no assumed external libm call is used. All machine inputs and the original nonfinite fallback branch remain. Original ARM/newlib and native initialization equivalence are outside scope.

Target: CompCert 3.17 Csem/Cexec, x86-64 Linux standard ABI, little endian, IEEE binary32 nearest ties to even. GCC C11 syntax/provenance checks passed; these are preparation checks, not semantic proofs. Numerical constraints belong to subsequent harness/specifications and never trim the execution model.

Requested and observed worker gpt-6.1-sol Ultra; own selected runtime metadata is in evidence/runtime-config.json. Costs include this actual authoring boundary and syntax command; cache/reasoning are subsets. No previous completed model or generic script changed.
