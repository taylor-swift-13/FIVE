# get_transport_delay

The original getter has exact Rocq safety and termination proofs on the explicit safe subdomain: readable initialized TransportDelay; write_index in 0..19; delay_samples in 0..20; exclude write_index=0 with delay_samples=20. A uniform sufficient delay bound is 0..19 for all maintained write indices. The original initialized domain permits the exceptional pair. Checked symbolic C arithmetic returns read_index=255 there; no original-domain Csem execution refutation is claimed.

The traditional original-body CBMC results and caller/domain checks are retained separately in cbmc/. No independent Rocq CBMC recheck was selected, and no recheck artifacts were generated in this scope.

See [Rocq report](rocq/report/report.md), [current handoff](rocq/handoff.json), [shared actual costs](rocq/report/costs.json), [safe safety proof](rocq/no_error/attempts/001/Proof.v) and [safe termination proof](rocq/termination/attempts/001/Proof.v). The primary Goal propositions are safe-domain statements; OriginalGoal remains unproved context. Whole initialized-domain execution safety remains pending.

Reproduce both safe proofs from the repository root: source scripts/env.sh, then python3 paparazzi/models/get_transport_delay/rocq/support/check_delay.py. The checker clean rebuilds all imported sources and independently kernel-checks the exact GoalBinding certificates. The 26-source proof closure excludes additional uncertified replay work.
