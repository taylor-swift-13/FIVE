# variance_f bounded check and native replay

Traditional CBMC on the unchanged source at n=65536, unwind 16, is inconclusive: only loop-unwinding assertions fail. The actual loop cannot finish within the chosen bound; post-return numerical assertions are not covered. This is not a passing verification or an intrinsic limitation of CBMC with larger bounds.

[Harness](../harness.c), [request](../request.json), [all actual properties and traces](../properties.json), [results and complete command](../results.json), [native replay](../native-replay.json), [costs](costs.json).

Native GCC O0/O2 with fast math disabled both return NaN for 65536 positive-zero samples, and positive zero for lengths 0,1,65535,65537. All input bytes/canaries remain unchanged. The native FE_INVALID observation differs at O2; floating-environment flags are not a formal proof target.

The original uint32 multiplication wraps 65536*65536 to zero before float conversion. Full original-source Csem proof is the next selected stage; no CBMC outcome is used as an axiom, and no independent CBMC recheck question is requested.
