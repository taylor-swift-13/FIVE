# Preparation: Kalman speed observation

The single entry is `simple_kinematic_kalman_update_speed`. Its common update and small algebra helpers are retained byte for byte from Paparazzi commit `abfee3dd56eeab12c528635504a429db3daf409a`. The original initializer is retained for the reachable witness.

The unchanged generic inverse is retained in `matrix_inverse.c`. Native C and traditional CBMC use its real VLA body. CompCert imports the entry translation unit with its original inverse declaration. A source-level VLA rejection is recorded at align; no fixed-size rewrite or invented callback closes it. The Rocq target is the wrong covariance constructed before inversion. Model machine arguments and memories are unrestricted; the concrete witness is a proof condition.

## Current symbolic verification request (GPT-6.1 Sol ultra)

The original concrete/prefix request is preserved. `symbolic-verification-request.json` selects no-error over every reachable Csem state, Acc termination over every successor, and independent recheck of all 551 original CBMC IDs; no functional relation. The current audit validates every handoff hash and all eleven retained upstream blocks. The first audit command used the wrong trailing-newline convention and failed; its log/cost is retained; the corrected ledger convention passes. The sole inverse call passes literal dimension 3. Original generic VLA source is valid native C99. Full-call CompCert coverage remains open pending an exact inverse binding and a checked specialization correspondence. Historical session path is unavailable, so its actual model/effort is null; this fresh audit has its own runtime receipt and never relabels historical work.
