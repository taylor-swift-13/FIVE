# lpf2pApply traditional CBMC

98/98 actual emitted properties SUCCESS, with no error/warning messages. Direct original C plus harness argv, no library/contract replacement, unwind64 and unwinding assertions for all 44-byte loops. Properties comprise lpf2pApply78 and main20: pointer66, NaN9, overflow9, pointer arithmetic6, explicit assertions6 and array bounds2. Every exact ID and source location is retained in properties.json.

The nondegenerate coefficient domain is -a1 in [47/50,189/200], a2 in [83/250,167/500], b0/b2 in [3/32,1/8] and b1 in [3/16,1/4]. Literal float thresholds are ceil(lower)/floor(upper), preserving the rational box for stored binary32 values. Sample absolute value is at most4096; each initial delay at most131072. This is one call, not an all-cycle stability proof. It allows |a1|+|a2|>1; future three-step contraction proof remains independent.

The initialized 44-byte wrapper contains the 28-byte filter at offset8. Assertions check finite/bounded return, finite/bounded new state, exact prior first-delay bits in the second delay and every unchanged byte outside the two actual state stores. Original nonfinite fallback is retained; independent source-prefix finite/branch proofs remain for Rocq. No bounded result becomes a Rocq axiom.

Same target and concrete musl classification binding as preparation. Actual gpt-6.1-sol Ultra metadata is shared from prepare/report/evidence/runtime-config.json. Original Csem model generation and independent 98-ID rechecks follow. Costs include all harness construction and the true direct BMC command. The separate1800-second owned-leaf watchdog leaves GNU time outside; outer telemetry limit2100. It exited normally and stopped its monitor.
