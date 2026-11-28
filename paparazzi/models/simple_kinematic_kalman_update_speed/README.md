# simple_kinematic_kalman_update_speed

**Current round: limited by original VLA/external semantics.** No-error and all-successor termination remain pending; independent Rocq recheck 0/551 closed. Fresh original CBMC replay matches 549 SUCCESS and two numerical FAILURE results; no program-correctness claim. Source provenance and independent kernel checks of two symbolic statement definitions pass; definitions are not proofs.

[Current proof report and costs](rocq/report/report.md) · [exact symbolic request](prepare/symbolic-verification-request.json) · [original concrete request](prepare/verification-request.json) · [binding limitation and original diagnostics](align/report/evidence/ultra-binding-audit.json) · [all original ID mapping gaps](align/spec-map.json) · [pending recheck ledger](rocq/spec-recheck.json).

The fixed literal inverse dimension is 3. A separate fixed-3 export feasibility artifact is retained in the current align run; it does not replace original C or establish a formal VLA-to-CompCert correspondence. Actual fabsf remains an unbound EF_external. All current formal work uses observed gpt-6.1-sol / ultra in one session; unavailable historical runtime remains null. No functional relation is requested and no commit/push is made.
