# Preparation: passed

Exact original inv_comp -> wrap_shortest -> normalize -> norm call closure frozen from Paparazzi abfee3dd56eeab12c528635504a429db3daf409a. Struct, macros, all original signs/arithmetic association, sequential stores, sign/norm threshold branches and linkage retained. Software sqrt is explicitly the same existing frozen five_sqrtf C fixture for both backends. No native-libm/correct-rounding theorem. Target syntax/layout and CompCert O0 compilation passed.

[Source](../source/float_quat_inv_comp_norm_shortest.c), [bindings](../source/bindings.json), [extraction](../extraction.json), [manifest](manifest.json), [costs](costs.json).
