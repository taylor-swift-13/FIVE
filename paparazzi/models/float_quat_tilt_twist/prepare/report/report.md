# Preparation: passed

Original tilt/twist entry, invert, vector multiplication, inverse-composition/wrap/normalize/norm, two structs and full macro closure frozen from Paparazzi abfee3dd56eeab12c528635504a429db3daf409a. Initializers, binary64 constants, all arithmetic signs/association, linkage and sequential stores/calls unchanged. Existing concrete software sqrt is identical for both backends; no native-libm/accuracy theorem. No runtime external calls. C99, LP64 layout and CompCert compilation passed.

[Source](../source/float_quat_tilt_twist.c), [bindings](../source/bindings.json), [extraction](../extraction.json), [manifest](manifest.json), [costs](costs.json).
