# float_quat_integrate_fi preparation

Original function definition, linkage, seven cached scalar locals, FloatQuat/FloatRates type definitions and arithmetic are preserved exactly. Original 0.5 double constants and all binary64/binary32 conversions are retained. Closure is one function with no external dependency, software replacement, loop, recursion, volatile or global state.

Strict GCC syntax, LP64 sizes/alignment/offset assertions and actual CompCert compilation passed. [Source](../source/float_quat_integrate_fi.c), [bindings](../source/bindings.json), [extraction](../extraction.json), [manifest](manifest.json), [recorded costs](costs.json). No finite-only or alias constraint clips the prepared input. No continuous-time integration accuracy or native hardware equivalence claim.
