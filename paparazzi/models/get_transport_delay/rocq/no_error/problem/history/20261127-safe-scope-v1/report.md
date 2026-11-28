# get_transport_delay: no_error

The frozen Goal explicitly uses Inputs.safe_precondition, then asks: Every state reachable by any original CompCert Csem execution can step or has returned normally.

The argument is one pointer to a readable TransportDelay. Its delay_samples is 0..20 inclusive, write_index is 0..19, and (write_index=0, delay_samples=20) is explicitly excluded. Each of the 20 buffer slots loads an arbitrary CompCert binary32 value (including NaN and infinity). The pointer extent does not wrap. These are independent, constructible data conditions; no execution safety is assumed. The unmodified getter executes once.

The wider initialization/update domain permits delay_samples=20 and every write_index in 0..19; it does not imply the safe index restriction. OriginalGoal names this wider proposition for clarity, but it is not the frozen proven Goal. The symbolic index arithmetic in Expressions.v checks the exceptional pair; no original-domain Csem invalid-read replay or original-domain safety refutation is claimed. The uniform sufficient delay restriction is 0..19 for every maintained write index. The original-domain safety obligation remains pending at the execution level.

The target is CompCert 3.17, x86-64 Linux, little endian, IEEE binary32 with CompCert Floats/Archi policy. The entry is Callstate (Internal Source.f_get_transport_delay) args Kstop m; the exact global environment comes from frozen Source.prog. No external calls, output-byte equality relation, or independent CBMC property recheck is requested. Native CBMC evidence remains in cbmc/ and is not a Rocq premise.

Specification version 1. The explicit stronger safe precondition is part of the named proposition and must appear in every result. Model/source identity is frozen by upstream prepare/align handoffs and attempt inputs. Authoring is measured once for both questions in runs/20261127T083657-b9e5d9e82c/five-problem (repository relative); orientation reads preceded that boundary. Requested actor configuration is gpt-6.1-sol, ultra; actual runtime evidence is retained separately. Later attempts update only status and active_attempt in status.json.
