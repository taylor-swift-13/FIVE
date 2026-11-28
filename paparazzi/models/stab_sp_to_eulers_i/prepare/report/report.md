# Actual integer-Euler setpoint conversion

Prepared entry `stab_sp_to_eulers_i` retains every original source branch, the actual `stab_sp_rotate_i` / `stab_sp_rotate_f` bodies, real cache getters, and plain original integer trigonometry. Functions and setpoint layout are exact pinned source slices. The complete State layout is reused unchanged from the pinned StateShared capture; provenance binds that capture and its source-slice index.

Configuration: the genuine Euler-int attitude controller consumes this conversion at its actual call. The requested witness uses an LTP integer setpoint and a warm Euler-I measured-attitude cache at yaw zero. No proof precondition removes any model branch or machine input.

This is an **open separate-compilation component**, preserving original external names `orientationCalcEulers_i`, `orientationCalcEulers_f`, `int32_eulers_of_quat`, `sinf`, `cosf`. No replacement implementation or getter stub is supplied. Cold-cache/other-format external behavior and full closed-program correspondence remain outside this component. The forthcoming warm witness must prove it executes no external call, so it is independent of those unsupplied bodies.

GCC C11 syntax check passed after correcting the source-extraction script to capture whole multiline macros. That failure and the successful retry are retained in the metered preparation run. This check is preparation evidence, not a semantic-equivalence proof or CBMC result.

Frozen source, dependencies and declared extern boundaries are identical inputs for subsequent CBMC and CompCert export. No source change is permitted after handoff without a new freeze.
