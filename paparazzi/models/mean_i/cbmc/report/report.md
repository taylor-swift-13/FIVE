# mean_i traditional CBMC

The primary symbolic n<=256 run timed out during SSA conversion after 150.01 seconds. Every primary property remains unestablished by CBMC. Its raw partial JSON, command and sampled 2,206,167,040-byte process-tree peak are preserved. The group termination prevented GNU time from flushing CPU/max-process data; those values are null for that run.

Separate smaller bounded checks passed every actual property: n<=32, n<=4, and n=0 each 27/27 SUCCESS, including both unwinding assertions. The n<=32 check used 37.65s wall / 37.56s tool CPU and 184,619,008-byte GNU maximum process RSS. These results apply only to their explicit bounds.

Each initialized signed sample is independently symbolic in [-32768,32768]. n is symbolic; for n=0 the callee receives an unconstrained typed pointer, and the zero return assertion passes without an array load. The empty-only harness has a zero-length auxiliary CBMC array, never accessed. The nonempty memory is the harness-owned initialized array; the Rocq question separately allows arbitrary surrounding memory.

All original emitted IDs, source locations, checks, source/harness hashes, exact commands and original JSON logs are indexed in properties.json/commands.json. Failed/timeout execution is retained. No contracts replace the function or its loop. No counterexample was produced in the successful bounded scopes; no independent Rocq CBMC recheck is requested.
