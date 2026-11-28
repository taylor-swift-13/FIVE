# PID preparation

Prepared the original `pidUpdate` body and true reachable callees for CONFIG_CONTROLLER_PID_FILTER_ALL=0. Original Bitcraze commit: d794c5ca081d19aa1e1bbcb6fd4a3711784fb8b1. All yaw/filter/runtime branches remain. GCC C11 syntax check passed.

`constrain` retains its real fminf/fmaxf calls. Their explicit actual binding is unchanged musl v1.2.5 C source, commit 0784374d561435f7c787a555aeab8ede699ed298, with exact extracted classification macros and bit helpers. Original firmware ARM/newlib binding was not recovered and equivalence is not claimed. Results are scoped to this prepared program under CompCert x86-64 little-endian binary32 RN-even. Original and musl snapshots/licenses are retained outside compilation inputs.

Extraction removed unrelated API functions and unused header declarations, never proof-condition branches. GNU/Linux syntax checking is preparation evidence, not semantic equivalence. Raw failed fetches (wrong LICENSE filename and one shell-quoting error) remain in telemetry.

Requested gpt-6.1-sol ultra; observed runtime fields are in evidence/runtime.json. Costs are recorded in costs.json with token/cache/reasoning subsets, direct wall time, GNU time and sampled tool-process RSS.

Correction run: CompCert rejected dead long-double arms in generic musl macros. Every actual use is float, so only the exact float arms and __FLOAT_BITS remain. No source function body or machine float domain changed. The failed export and its original preprocessed/header snapshot remain in align evidence.
