# float_quat_derivative_lagrange preparation

Original derivative and norm definitions, FloatQuat/FloatRates/SQUARE, linkage, arithmetic association and sequential output writes are preserved. Closure: derivative -> norm -> unchanged concrete software sqrt. The explicit sqrtf binding matches the previously frozen implementation; no original-libm equivalence is asserted.

Strict C99 syntax, LP64 float/double/struct layout and actual CompCert compilation passed. No finite-only or alias restriction was introduced. [Source](../source/float_quat_derivative_lagrange.c), [bindings](../source/bindings.json), [extraction](../extraction.json), [manifest](manifest.json), [recorded costs](costs.json). No mathematical norm-stabilization/derivative-accuracy or native hardware theorem is claimed.
