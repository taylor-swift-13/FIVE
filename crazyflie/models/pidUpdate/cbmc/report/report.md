# PID traditional CBMC

The final canonical result is 345/345 SUCCESS from 001-traditional-bmc-direct-canonical-replay in evidence/20261124T122008-b8e6f3e096/five-cbmc, bound by properties.json and handoff.json. The earlier float-specialized run emitted the same 345 IDs. The earlier 357-property header run used 002-traditional-bmc-no-library: no library substitution, bounds/pointer/overflow/NaN/division guards and unwind assertions enabled, unwind 128 for the two complete 112-byte loops.

Domain: arbitrary binary32 desired/measured/previous measurement in [-16,16], four gains in [-16,16], initial integral in [-64,64], dt=1/128, iLimit=64, outputLimit=256, enableDFilter=false, isYawAngle=false. The whole allocated object is initialized; finite intermediate/output, error/derivative bounds, both clamps, previous-measurement exact bits and every frame byte outside the eight float fields actually written are checked.

Path coverage command 003 independently confirms call return and postcall assertion locations are reachable. It covers 153/312 full-source basic blocks; yaw/filter are intentionally outside this harness domain but remain in the full model. These coverage goals are diagnostic, not assertion-property replacements.

Historical command 001 emitted 357 SUCCESS after a CPROVER __fpclassifyl library-generation ERROR; that result is rejected and retained. Command 002 removes external library injection and emits no error. No counterexample applies to the accepted run. This is bounded CBMC evidence, never a Rocq axiom.

Actual worker gpt-6.1-sol ultra, selected runtime receipt inherited from prepare/evidence/runtime.json. Recorded costs in costs.json include all attempts and coverage diagnostics.

Historical float-specialized rerun: 001-traditional-bmc-float-specialized in evidence/20261124T051515-6adf5a7aca/five-cbmc. 345/345 SUCCESS after removal of dead non-float generic macro branches; source bodies and harness remain unchanged. properties.json and handoff bind this exact run.

Final strict ledger replay: 001-traditional-bmc-direct-canonical-replay in evidence/20261124T122008-b8e6f3e096/five-cbmc. Direct CBMC argv with unchanged original inputs/options and exact same 345 IDs; 345/345 SUCCESS, GNU timing/RSS and cost audit complete. Earlier shell-wrapped evidence and first direct tool-only receipt are retained. The first direct replay has zero actor events within its real boundary and a tool-workflow audit finding; the new separately started scope has actual actor events. Its default invocation kind was explicitly corrected before execution, with original kind/reason retained.

All current 345 IDs now also have independent Rocq reproofs in the [final ledger](../../rocq/spec-recheck.json).
