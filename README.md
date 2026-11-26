# FIVE

**Multi-level, bit-precise verification of floating-point C programs.**

FIVE combines traditional CBMC bounded model checking with CompCert's C semantics and Rocq proofs. The prepare, CBMC and align skills supply the C source, bounded-check results and CompCert model. The workflow separates the question from its solution. An authoring skill freezes the problem. One verification skill records each attempt to solve it.

![FIVE prepares the C entry, checks it with CBMC, exports its CompCert model, freezes the question and records each proof attempt](docs/workflow.svg)

The diagram's editable source is [workflow.dot](docs/workflow.dot).

## Workflow

| Skill | Input | Output |
| --- | --- | --- |
| [five-prepare](.agents/skills/five-prepare/SKILL.md) | C entry, dependencies and target settings. | Prepared source and external-call bindings. |
| [five-cbmc](.agents/skills/five-cbmc/SKILL.md) | Prepared C and the requested checks and bounds. | Original CBMC properties, results and counterexamples. |
| [five-align](.agents/skills/five-align/SKILL.md) | The prepared C and CBMC handoffs. | CompCert execution model, generated obligations and property mapping. |
| [five-problem](.agents/skills/five-problem/SKILL.md) | Target function, optional relation, and goals to generate. | A frozen `problem/` with the specification, readable question, pending goals and authoring cost. |
| [five-verify](.agents/skills/five-verify/SKILL.md) | Target function and goals to prove, or a frozen problem identifying them. | Numbered `attempts/<number>/` with outcomes, reports, evidence and measured costs. |
| [five-e2e](.agents/skills/five-e2e/SKILL.md) | A target function, an optional relation, and separate choices for which questions to generate and which to solve. | Coordinates all five steps, reuses matching handoffs and reports outcomes and costs. |

For a C case, the author consumes the prepare, CBMC and align handoffs. The verifier uses those same handoffs and the frozen question. Each skill can be called directly.

For an end-to-end request, identify the function by its frozen case or its C file and entry symbol. Add a relation only if you have one. The optional lists `generate` and `prove` independently select the questions and attempts.

| End-to-end input | Generate by default | Prove by default |
| --- | --- | --- |
| Function alone | No error, termination, CBMC recheck question | No error and termination |
| Function and a relation | The same three questions plus the named relation | No error, termination and that relation |

An explicit list takes precedence, including an empty list. For example, `{"function":"sum3","prove":[]}` requests authoring only. Use `{"function":"sum3","generate":[],"prove":["cbmc_recheck"],"property_ids":["main.assertion.1"]}` to request verification of that ID from a compatible frozen question. A missing prerequisite is reported. The verifier never selects a recheck merely because the question or a CBMC result exists. Traditional CBMC results remain available for their original bounded checks.

Preview the scope of a structured request using `python3 scripts/plan-e2e.py --request request.json`. The command prints the normalized goal lists and identifies any goals requiring an existing question. The same selection rules apply to a natural-language request.

For example, for any three binary32 inputs `a`, `b` and `c`, first call `sum2(a,b)` and use its returned value as the first argument of a second call to `sum2` with `c`. If those two calls and `sum3(a,b,c)` return normally, the final return values must have identical 32-bit encodings. This is the [existing sum2/sum3 specification](examples/relations/sum2_sum3/problem/Spec.v).

The author selects a suitable representation for the question and records the target, input domain, observation and required scope. The CBMC stage records its bounded checks. The verifier proves the selected frozen goals over the CompCert model in Rocq. A user can explicitly request a particular kind of evidence, such as an independent confirmation of an original CBMC property. A bounded result retains its execution bound.

The question remains frozen across attempts. An attempt that reveals a missing precondition records that finding. A revised question receives its own version. Source preparation, model export and tool-specific evidence remain in the existing case directories. Historic gold references retain the skill names and file layout of their recorded runs.

## Walkthrough with `sum3`

Two gold references share the frozen sum3 case. The [model proof reference](examples/reference/model/README.md) covers no error and all-successor termination. The [CBMC recheck reference](examples/reference/cbmc-recheck/README.md) covers all ten original property IDs. The [examples index](examples/README.md) describes the case layout. The recheck observes the four copied bytes and the Csem assertion result. The sum2/sum3 relation proves its stated conditional normal-return equality.

The [sum3 case](examples/models/sum3/README.md) indexes all four stage handoffs, reports and costs; [the proof summary](examples/models/sum3/rocq/report/report.md) distinguishes current completed proofs from preserved historical attempts. Future artifacts follow the [examples standard](examples/README.md).

## Semantic scope

The current target is **CompCert 3.17, x86-64, Linux, little-endian, binary32, round-to-nearest ties-to-even**, including CompCert's NaN policy.

- Csyntax is generated by `clightgen -csyntax`; execution uses the installed, original `Csem`/`Cexec` definitions.
- Model entries retain arbitrary machine arguments and CompCert memory states. Proof preconditions do not restrict the execution model.
- Observations include result bit patterns, memory bytes, permissions and relevant traces. Reassociation or a different rounding sequence requires a separate equivalence argument.
- A function-level error is a state that is **not a normal return and has no legal Csem successor**. NaN, infinity and floating-point overflow are not automatically errors. Fuel exhaustion is not a proof of termination or an error diagnosis.
- External calls need explicit environment contracts. An unavailable callback is not evidence of C undefined behavior.

Theorems concern the stated CompCert semantics and their explicit assumptions. They do not automatically establish equivalence with GCC binaries or native hardware. Direct `vm_compute` execution is not required for relational proofs.

## Generated proof obligations

Every new model export creates:

```text
proof/
  Precondition.v   # Interface; the concrete precondition is pending.
  Obligations.v    # Automatically generated safety and termination propositions.
  Proofs.v         # Place for later proofs; no theorem is assumed proved.
```

`no_error_goal pre` quantifies over all reachable Csem states. `termination_goal pre` uses accessibility of the full successor relation, covering every execution branch without a fixed unwinding bound.

By default, the goals are parameterized by an unspecified precondition. The problem author specifies the caller precondition. A subsequent verification attempt supplies the proof. Generation never fills the gap with `True`, `False`, an axiom or `Admitted`; regeneration preserves authored preconditions and proofs. See the [generator guide](scripts/generate-obligations.md).

## Examples and benchmarks

The [reference examples](examples/README.md) use `models/` for single-entry models and `relations/<name>/` for high-level relational problems and their attempts.

[`examples/models/sum3`](examples/models/sum3/README.md) demonstrates the four-stage case and proof-reporting format.

## Repository layout

`examples/models/sum3/` contains the four sequential stage directories `prepare/`, `cbmc/`, `align/`, and `rocq/`. The [example guide](examples/models/sum3/README.md) specifies their handoffs and current state. Shared semantic libraries are in `shared/`, workflow tools in `scripts/`, skills in `.agents/skills/`, and the manuscript in `paper/`.

The [Paparazzi horizontal PID case](paparazzi/models/guidance_pid_h_run_pos/README.md) documents the original entry, its inputs and outputs, and the verified position-translation and ground-integral relations.

## Example file structure

`examples/models/sum3/` contains `prepare/`, `cbmc/`, `align/`, and `rocq/` stage directories. The [sum3 guide](examples/models/sum3/README.md) lists what each stage reads and writes, including the current evidence and pending obligations.

## Working with the project

Use Linux or WSL with Python 3, Rocq 9.2 and CompCert 3.17 configured for the target above. CBMC is needed when running the implementation-checking stage. The toolchains are not bundled with this repository.

The local helper expects an existing opam switch named `five` and optionally tools in `.tools/`:

```sh
source scripts/env.sh
```

Export a model and its pending obligations:

```sh
python3 scripts/compcert-align.py export \
  --source examples/models/sum3/prepare/source/sum3.c --function f_sum3 \
  --namespace Sum3 --output _build/sum3
```

This generates and checks declarations; it does not construct the missing program proofs. For agent-driven stage accounting, attach the actual session with `--session /path/to/session.jsonl` and establish its boundary before authoring. A standalone tool replay does not measure prior model work.

After the model and proofs have been generated, the retained modules can be rebuilt and independently kernel-checked with:

```sh
python3 scripts/check-models.py
```

Use `scripts/compcert-verify.py gate` to check execution correspondence and any requested CBMC rechecks. The [scope contract](.agents/skills/five-verify/references/case-contract.md#cbmc-recheck-scope) defines `none`, `selected` and `all`. The [evidence contract](.agents/skills/five-verify/references/proof-evidence.md) gives the command for each mode.

## Cost accounting

Each actual verification stage records real input/output tokens, wall time, tool CPU time and observed tool memory peaks. Cached input and reasoning output are subsets, not extra tokens. Retries, failures and timeouts are retained. End-to-end usage is deduplicated by event ID.

```sh
python3 scripts/audit-costs.py --run runs/<run-id>/<skill>
```

Missing or inconsistent evidence remains `partial`; it is never replaced with zero or an estimate. RSS sampling has explicit limits and excludes model-server memory. [Archived costs](reports/costs.json) retain their original measurement scopes and are not lifetime totals for each case. Repository maintenance is not a verification stage.

## Manuscript and provenance

The [paper draft](paper/README.md) and [PDF](paper/main.pdf) are retained alongside the unchanged original archive. Third-party notices remain with the source files. The [source-export record](reports/source-validation.json), [recorded module checks](reports/validation.json) and [library-interface inventory](reports/ast-library-audit.json) document their respective scopes.

The 2026-11-03 repository organization standardized the model entry filename as `Execution.v` and retained the four then-current cases. No CBMC or Rocq verification was run for that change. Recorded check logs and theorem output remain unchanged historical evidence, so they may contain former module names or cases. The current sum3 proofs and their evidence are indexed in the [example guide](examples/models/sum3/README.md). Archived cost records retain their original scopes, including earlier cases.

Corresponding artifacts share filenames across cases. Proof files share names when they serve the same role; case-specific lemmas and dependencies keep descriptive names. Missing proofs or licenses are not replaced with empty placeholders. Source renaming leaves C contents and generated ASTs unchanged; historical provenance retains original source paths. No verification was run for these naming changes.

The [executed sum3 comparison](paper/experiments/sum3/README.md) records WP and QCP runs, four kernel-checked arithmetic result-bit theorems, and matching CompCert/GCC native output bits for the two documented inputs. The evidence archive includes commands, source hashes, outputs and actual stage costs.
