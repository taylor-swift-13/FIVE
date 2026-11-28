# update_median_filter_f

Exact current no-error and all-successor termination goals are proved for symbolic legal size/index and unrestricted binary32 samples, including NaN. Both original source loops, round-robin update, dynamic memcpy and complete call are covered. [Current result and trust/cost scope](rocq/report/report.md).

Original traditional CBMC: **144/144 SUCCESS**. Independent Rocq recheck records were removed at the user's request; the active recheck mode is **none**. No functional relation was requested. [Original CBMC ledger](cbmc/properties.json).

Current frozen questions: [no error v2](rocq/no_error_v2/problem/Spec.v), [termination v2](rocq/termination_v2/problem/Spec.v). [Source/bindings](prepare/source/bindings.json) and [source audit/model](align/model/compcert-manifest.json) retain the original selected-body provenance. Earlier stronger-domain questions and attempts are historical and unchanged.

The primary safety/termination proofs, their histories, shared support and cost records are retained. Frozen historical requests and raw runtime receipts remain unchanged. The legacy align/spec-map.json input is retained only because earlier primary-attempt input indexes reference it; it is no longer an active handoff output.
