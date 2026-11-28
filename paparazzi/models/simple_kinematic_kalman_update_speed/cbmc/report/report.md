# Traditional CBMC: original Kalman counterexample

The concrete caller uses the original initializer with position variance1, speed variance4, process noise0, measurement variance1 and dt=1/128, then a 3D speed observation (1,0,0). Both original translation units execute, including the unchanged VLA inverse; no contracts replace function or loop bodies.

Native C returns speed2 (bits `40000000`) and speed variance−4 (bits `c0800000`). Standard exact-real scalar correction yields4/5 for both.

CBMC property results: {'SUCCESS': 549, 'FAILURE': 2}. The expected two functional failures are preserved with real traces; witness bit assertions succeed. This bounded concrete execution is not an unrestricted safety theorem. Complete original property IDs are retained in properties.json; only the source-prefix relation is requested for current Rocq proof, so no full independent CBMC recheck is claimed.

## Current GPT-6.1 Sol ultra replay

The original command is freshly replayed without modifying the concrete harness or any body. All 551 IDs and their statuses match exactly (549 SUCCESS, 2 FAILURE). The replay JSON and genuine traces are linked from `report/evidence/ultra-replay.json`; current native compilation reproduces speed 2 and variance -4. Failures `main.assertion.1` and `main.assertion.2` classify false posterior numerical checks under the original bounded concrete input, not CompCert undefined behavior. Their Rocq refutation remains pending because the original inverse body has no CompCert binding. No symbolic-input CBMC claim is inferred from this replay; symbolic safety/termination is a distinct current requested proof scope.
