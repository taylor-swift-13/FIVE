# lpf2pApply automatic CompCert alignment

Original prepared C exported by compcert-align.py export, namespace FiveCrazyflieLPF2P. Source.v, original Csem/Cexec wrapper, preprocessed source, manifest and generated parameterized safety/termination templates compiled and their declarations were independently checked. Fresh source audit command004 passed. All machine arguments/memories and the nonfinite fallback branch remain; no proof-domain trimming or manual AST translation occurred.

Call closure is lpf2pApply plus actual ordinary __FLOAT_BITS. There are no reachable ordinary external calls. The explicit musl binary32 classification binding remains real C. All98 current actual CBMC IDs, positions, scopes and raw input hashes are mapped as pending proof; generation is not correctness evidence.

Actual invocation issues:2 found,2 resolved,0 unresolved. First invocation used the C name instead of required exported f_NAME; second request had a semantically equivalent but nonidentical trust-boundary description rejected by the tool target contract. Both failures and the initial request snapshot remain. Corrected invocation uses the exact installed target metadata; no source or runtime branch changed. These are interface corrections, not proof counterexamples.

Requested/observed gpt-6.1-sol Ultra; shared receipt in prepare/report/evidence/runtime-config.json. Outer align costs include real failures/export/audit; nested exporter receipts are tool-workflow subsets and must not be added twice. Remaining obligations are all requested safety/termination/per-ID and arbitrary-cycle numerical proofs, handled in rocq and relations.
