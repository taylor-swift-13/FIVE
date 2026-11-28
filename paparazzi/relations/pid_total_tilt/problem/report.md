# PID component limits and total attitude-setpoint tilt

The question is whether separately limited horizontal PID commands ensure that the downstream attitude setpoint has total tilt at most 45 degrees. The 45-degree limit is an explicit reference requirement for this experiment. It is not inferred as an original system requirement from a variable name. The result concerns commanded attitude, not the aircraft's subsequent physical motion.

## Actual execution path

`guidance_pid_h_run_pos` returns an integer LTP stabilization setpoint. The integer Euler attitude-controller configuration passes this to `stab_sp_to_eulers_i`. Both entries use generated, unchanged CompCert Csyntax and original Csem semantics. The downstream model retains every source branch and the original sine-table implementation. Cold-cache, quaternion and floating branches retain their real external-call boundaries; this experiment uses the warm integer Euler path and must prove that it makes no external call.

Target: CompCert 3.17, x86-64 Linux standard ABI, little endian, binary32, nearest-ties-to-even, target-defined NaN policy. Struct returns are lowered with the actual `--struct-passing` frontend option. Angle codes represent radians multiplied by 4096. The statement is about these C semantics, not an independently established equivalence to arbitrary GCC binaries.

## Relation and counterexample

For ZYX Euler setpoints, define

\[T(\phi,\theta)=\arccos(\cos\phi\cos\theta).\]

A source-level component bound does not imply a bound on `T`. The proof constructs consecutive original PID calls from zero integrators; it does not assume saturated integrators initially. Fix proportional gain 64, integral gain 1, derivative/velocity/acceleration gains zero, position-error codes 2048 in both axes, zero measured yaw, in-flight true and thrust correction disabled. Retain the same inputs over the sequence.

The symbolic recurrence is proved for every natural horizon, with integer parameters `0 <= r <=4096`, `0 <= kp <=100`, `0 <= ki <=100`:

\[I_n=\min(n k_i\lfloor k_p r/64\rfloor,93650944),\qquad
C_n=\operatorname{clip}_{3216}(\operatorname{clip}_{1429}(\lfloor k_p r/64\rfloor)+\lfloor I_n/65536\rfloor).\]

After 45,728 calls, both integrators equal 93,650,944 and both command codes equal 2858. This is an induction over actual Csem calls, not enumeration of 45,728 execution paths.

The actual plain sine lookup gives `sin(0)=0` and `cos(0)=16383`. In particular, cosine is not replaced by an ideal fixed-point value 16384. The downstream source uses

\[\Phi=(16383\,C_y)\mathbin{\gg}14,\qquad
\Theta=(-16383\,C_x)\mathbin{\gg}14.\]

Negation precedes the signed right shift in the second expression. Consequently `(2858,2858)` produces the actual Euler codes `(2857,-2858,0)`, including their returned memory bytes. Their total tilt is strictly greater than `PI/4` (approximately 54 degrees). Successful C execution with this result is a violation of the selected geometric reference property; it is not a crash or C undefined behavior.

The final relation must join the observed PID output and retained orientation-cache fields to the downstream model's actual input representation, then prove the downstream Csem return. The numeric geometry theorem alone is insufficient.

## Symbolic safety condition and reference limiter

For every `alpha` between zero and `PI`, the exact condition is

\[T(\phi,\theta)\le\alpha\iff\cos\alpha\le\cos\phi\cos\theta.\]

A conservative sufficient condition is `abs(phi)+abs(theta) <= alpha`. An executable integer reference policy, applied **after Euler conversion**, sets

\[d=\max(3216,|x|+|y|),\quad
(x',y')=(\operatorname{quot}(3216x,d),\operatorname{quot}(3216y,d)).\]

Here `quot` truncates toward zero. For every integer pair, the resulting L1 code sum is at most 3216 and the interpreted total tilt is at most 45 degrees. The policy preserves inputs already in its L1 envelope, preserves signs and never increases either component's magnitude. The actual witness maps to `(1607,-1608)`. This is a pure Rocq reference policy; it is not a verified replacement C implementation, nor a claim about placing the limiter before yaw rotation.

## Evidence status

The symbolic PID recurrence/reachability and real-angle geometry/reference-limiter proofs have independent kernel evidence. All 160 properties emitted by traditional CBMC for the original warm integer conversion passed, with symbolic components in `[-2858,2858]`. The full original property ledger and scope are retained under the downstream model's `cbmc/` directory. Those CBMC successes do not automatically prove their Rocq translations or full cold/open-component safety.

All three requested goals are now proved and accepted. The final checker freshly compiled159 local dependency sources, independently checked the actual proof, compiled an exact theorem-to-goal certificate with Print Assumptions, independently checked that certificate, and passed strict current-source validation. The top counterexample includes actual PID calls, actual initialized downstream memory, seven equal-bit interface fields, original downstream Csem return, all12 output bytes and the tilt computed from the actual loaded Euler bits. Generated full-component no-error/termination obligations remain separate and parameterized; complete160-ID symbolic CBMC replay and cold/open external coverage are outside this relation-only result.

## Model identities

- `paparazzi/models/guidance_pid_h_run_pos`: Source SHA-256 `f33d6cd38506ff1e080cda6d2261f873a6f269ccb8be1b924ca56c2fa8c4e26f`; Execution SHA-256 `92b467146447e6b549f6224440049979e58911b55b9418defd3b28c10cf8fea1`; manifest SHA-256 `919938b14bdbae49e4d8354110e7c20446fc3625bc450eb85ea0ae038a4329b3`.
- `paparazzi/models/stab_sp_to_eulers_i`: Source SHA-256 `5250824ad3d397da8f1b541c6a5e656bc98d15e6a49441336e54229386e36d31`; Execution SHA-256 `8ba13949d16a50599c792bb43f2ef67ffe1d132161f05db6e5f491b9ee5f5582`; manifest SHA-256 `62a777be2a60edf08d5e4be9fdbdce5ae917c0b7c07724d350f683b31af6372e`.


## Read the artifacts

- [Spec.v](Spec.v) defines the three requested propositions.
- [Proof.v](../attempts/001/Proof.v) contains their actual proofs; supporting original-C execution proofs are in `../support/`.
- [Attempt report](../attempts/001/report.md) explains the result and retained unsuccessful iterations.
- [Costs](../attempts/001/costs.json) record time, tokens and tool memory with actual provider/run evidence.

The state handoff is an explicit representation relation between two separately allocated component memories. It compares the relevant input fields and orientation-cache bits; it does not identify padding or unrelated global blocks. The proof concerns this component composition and the commanded setpoint.
