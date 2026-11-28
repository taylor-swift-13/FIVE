# Crazyflie pidReset

The pinned original function resets error, prevMeasured, integ and deriv. All77 canonical goals are proved: safety/normal-return/nonvacuity4, unconditional all-successor termination1, and every actual traditional-CBMC ID72. [Actual status/ledger gates](rocq/report/evidence/actual-status-validation.json), [proof report](rocq/report/report.md), [full ledger](rocq/spec-recheck.json).

## Model configuration

Pinned revision d794c5ca081d19aa1e1bbcb6fd4a3711784fb8b1. [Prepared original C](prepare/source/pidReset.c) SHA256 5b9d79ea927ae7f2ca8e5eec4f5736adb178fd2bf94d31db0a8b3d1bf89f355e. The96-byte layout,23floats,flag92/filter64..91 exactly match original headers. Original entry/body retained; reset has no libm dependency. [Source audit](align/model/source-audit.json), [bindings](prepare/source/bindings.json), [manifest](align/model/compcert-manifest.json).

CompCert3.17 x86-64/Linux/standard ABI, little-endian IEEE754 binary32, round-to-nearest ties-to-even. The exported Csyntax/Csem/Cexec is unrestricted; proof preconditions do not trim the AST. Safety requires only aligned/nonwrapping96-byte Writable memory in [Contract.ResetMemory](rocq/support/Contract.v). Old bytes and actual float are unrestricted. Termination has no precondition. CBMC uses a legal initialized112-byte wrapper and arbitrary uint32 actual bits with bit-copy observations. GCC/ARM binary equivalence is not asserted.

[Runtime metadata](prepare/report/evidence/runtime-config.json) confirms requested/actual GPT-6.1 Sol Ultra. Four actual boundaries began before work: [prepare](prepare/report/report.md), [CBMC](cbmc/report/report.md), [align](align/report/report.md), [Rocq](rocq/report/report.md). Each has measured timing/token/tool-RSS, reports/handoffs and actual failures retained. Cache/reasoning are subsets, shared/overlapping actor events are not summed.

The separate [reset/history relation](../../relations/pid_reset_filter_history/problem/Spec.v) composes this reset ge with original immutable filtered PID ge through byte/typed representation. That separate relation now has all470 exact targets proved, including actual-call existence/every execution and the bit-exact history counterexample. This model does not claim filter history is erased: the upstream header describes reset of PID error values and separately documents filterReset.
