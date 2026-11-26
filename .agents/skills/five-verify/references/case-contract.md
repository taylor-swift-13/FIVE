# FIVE 共享案例目录与阶段交接契约

## Gold-standard authority and layout

Follow the [model and relation proof reference](../../../../examples/reference/model/README.md) for Rocq model proofs and the [CBMC recheck reference](../../../../examples/reference/cbmc-recheck/README.md) for independent rechecks. Both reference the existing [sum3](../../../../examples/models/sum3/README.md) artifacts. The [examples index](../../../../examples/README.md) also links the [sum2](../../../../examples/models/sum2/README.md) and [cross-model](../../../../examples/relations/) examples. Read the reference for the requested deliverable.

[five-e2e](../../five-e2e/SKILL.md) runs the full C workflow in this order: [five-prepare](../../five-prepare/SKILL.md), [five-cbmc](../../five-cbmc/SKILL.md), [five-align](../../five-align/SKILL.md), [five-problem](../../five-problem/SKILL.md), then [five-verify](../SKILL.md). The first three are independent skills. For an existing case, reuse the handoffs whose input hashes, target and scope match. A request limited to a frozen problem consumes its existing inputs; missing prerequisites are reported to the caller. Pure Rocq problems consume their models directly.

The original instructions for the first three stages use the previous names for downstream roles. Read their references to `five-rocq` as [five-problem](../../five-problem/SKILL.md) for freezing questions and [five-verify](../SKILL.md) for solving them. Read their references to `five-verify` as an end-to-end coordinator or final reviewer as [five-e2e](../../five-e2e/SKILL.md). Paths to the shared contracts under `five-verify/references/` still apply.

The outer case location is project-selected. Its internal C workflow has exactly four stage output directories, in dependency order:

```text
<case>/
  prepare/{source/,report/,handoff.json}
  cbmc/{harness.c,report/,handoff.json}   # actual harness/log filenames follow the examples
  align/{model/,report/,handoff.json}   # generated declarations remain model artifacts
  rocq/{support/,report/,handoff.json}
    spec-recheck.json                    # selected or all
    no_error/{problem/,attempts/001/}
    termination/{problem/,attempts/001/}
    cbmc_recheck/problem/                 # third base question
    cbmc_recheck/attempts/001/            # only after a requested verification attempt
<examples-or-project>/relations/<relation>/{problem/,attempts/001/}
```

The two references preserve previously accepted answers. The verifier records its method in each new attempt. Link the method’s evidence from the existing stage handoff and report. Each stage has `report/report.md`, `report/costs.json` and `handoff.json`; the handoff binds input/output roles, paths and SHA-256. Preserve tool manifests where actually produced. Paths below such as `source/`, `model/` and generated `proof/` are relative to their owning stage: prepared source is `prepare/source/`, generated AST is `align/model/Source.v`, and generated obligation scaffolding is `align/model/proof/`. Actual proofs belong under `rocq/<problem>/attempts/`, never in place of the immutable generated model. Shared evidence may live elsewhere if a resolvable hash-bound reference identifies it.

For a complete C workflow, freeze source, dependencies, verification request, requested properties/conditions/bounds and target before checking; preserve every actual emitted property ID in the CBMC handoff before mapping. `prepare/handoff.json` is CBMC input; `cbmc/handoff.json` is align input; `align/handoff.json` is Rocq input. Each next stage verifies status and hashes of all transitive artifacts it consumes. The prepared C and bindings are identical throughout. Missing request/input or changed hashes block dependent work instead of silently substituting inputs. Pure model generation and pure Rocq requests run only the applicable stages; record others `not_run` or `not_applicable`, without fabricating source, CBMC runs or proofs. Standalone align may generate a model without CBMC, recording mapping as not applicable.

Status describes evidence: `not_run`, `not_applicable`, `blocked`, `pending`, `failed`, `proved` or `refuted` as applicable. A generation stage can finish with explicitly pending proofs when generation alone was requested. A real counterexample with checked replay can complete a requested refutation; this is never program correctness. Do not claim whole-task `COMPLETE` while a requested goal, a CBMC property selected for independent Rocq recheck, or a required receipt remains open. Report the actual result and remaining items; unobserved cost figures are `null`, with reasons, and observed figures are `recorded`. Do not label a user-facing result summary `partial`; raw telemetry status is preserved unchanged.

## Request scope

Identify the target `function` by name and source/model, or by a case or frozen problem path that uniquely identifies the entry. For a cross-model `relation`, identify the other participating entries. The caller may give the relation as a property in natural language or name a frozen relation. Natural-language scope instructions and explicit lists have the same meaning.

| Scope | When omitted for a function | When supplied |
|---|---|---|
| `generate` (five-problem) | `no_error`, `termination`, `cbmc_recheck`, plus the relation the caller supplied, if any | Author exactly the listed goals. `[]` skips authoring. |
| `prove` (five-verify) | `no_error`, `termination`, plus the relation the caller supplied, if any | Solve exactly the listed frozen goals. `[]` skips solving. A request naming a specific frozen problem selects that problem. |

[five-e2e](../../five-e2e/SKILL.md) resolves the two lists independently. A relation supplied as context is included only when the corresponding default or explicit list selects it. A missing question can be authored only when it is within the generation scope. Identify any unresolved dependency. Directory contents and prior runs never enlarge either list. Skipped operations create no problem, attempt or operation-specific cost record.

## CBMC recheck scope

Keep the full original CBMC ledger, harness, bounds and counterexamples in `cbmc/`. The optional recheck adds an independent Rocq claim about specified CBMC properties. Use the original CBMC output to identify properties selected for independent proof. The ordinary C check and the align-stage mapping of available original properties keep their existing scope. Carry the same `cbmc_recheck` object in `align/handoff.json` and `rocq/handoff.json`. Match it against the frozen request when the request declares it. Preserve historical frozen requests.

| Request | Value of `cbmc_recheck` | Expected evidence |
|---|---|---|
| New case with no recheck request | `{"mode":"none"}` | Keep the question and its authoring cost if its generation was requested. Omit recheck attempts, recheck results and verification costs. |
| Named properties or counterexamples | `{"mode":"selected","property_ids":["main.assertion.1"]}` | Give a nonempty list of distinct original IDs. Map and independently check every selected ID. Report coverage as selected IDs over all emitted IDs. |
| Explicit full recheck | `{"mode":"all"}` | Map and independently check every original ID. `sum3` illustrates this mode. |

The base CBMC recheck question belongs in `rocq/cbmc_recheck/problem/`. Its presence alone does not request a verification run. When original CBMC properties are available, five-align publishes their model-side mapping at the path bound by its handoff. A selected or full proof consumes the corresponding entries. With no original CBMC input, standalone align records the mapping as not applicable. After verification, five-verify publishes the numbered attempt and its `rocq/spec-recheck.json` index. Missing original inputs or open selected obligations prevent acceptance of that scope. Unselected IDs retain their original CBMC outcomes. Do not count them as Rocq proved, pending or refuted. Preserve prior runs, evidence and costs when a later request chooses a different scope. Existing full-recheck examples retain their full acceptance requirements.

No-error, termination, and requested functional relations have their own obligations and evidence. A CBMC outcome can support a claim under its recorded BMC bounds; using the same property as a premise of a Rocq proof requires an independently established Rocq lemma.

## 固定交接接口

每个阶段读取当前 case 中前序阶段的 handoff 与自身阶段的 `report/report.md`、`report/costs.json`（首次调用时建立），在启动前核对直接输入的路径、hash、目标配置和前一阶段状态；有缺失、内容变化或依赖不可用时停止依赖该输入的步骤，登记原因，不静默替代。执行完成后仅增量更新自己的阶段状态、输入/输出路径与 SHA-256、工具版本/选项和成本引用。路径均以 case 目录为基准，允许指向存在的共享文件。状态只能表示实际证据支持的程度。报告生成/类型检查、证明、成本审核分别记状态。

| skill | 必需输入 | 写入与交给下游 |
|---|---|---|
| five-prepare | 原 C、入口、目标语义、依赖及用户要求；输入可来自案例外 | `prepare/source/<entry>.c`、实际依赖和 `prepare/source/bindings.json`；在报告/handoff 固定准备结果和限制，供 CBMC 与 align 消费 |
| five-cbmc | 已准备的 `prepare/source/`、bindings、入口和用户指定检查性质/界限 | `cbmc/` 的 harness、命令、属性、假设、范围、结果及实际反例，handoff 索引并标明状态；交给 align |
| five-align | 已准备的 `prepare/source/` 和 bindings；若映射 CBMC 规约，还需实际 `cbmc/` 属性与范围 | `align/model/preprocessed.i`、`align/model/Source.v`、`align/model/Execution.v`、生成的三个 `align/model/proof/*.v`、来源审计及适用时由 handoff 的 spec-map 角色绑定的属性映射，供 rocq 使用；未运行 CBMC 不阻塞模型生成 |
| five-problem | 目标函数、可选关系与 `generate` | 只发布指定问题的 `problem/`，冻结目标、前条件、观察量、模型及出题成本 |
| five-verify | 目标函数、可选关系与 `prove`，对应的冻结问题 | 将证据、报告与成本写入 `attempts/<NNN>/`，更新 `problem/status.json` 中的状态和当前尝试 |
| five-e2e | 目标函数、可选关系、独立的 `generate` 与 `prove` | 依次调度五个操作；复用匹配的交接和冻结问题，汇总结果与去重成本 |

`prepare/source/bindings.json` 至少登记：原始源文件与准备后的源文件路径及 SHA-256、实际依赖与版本或 hash、入口、C 方言和目标 ABI/端序/浮点与舍入、预处理和编译选项、外部调用原绑定与实际绑定、重定向实现及其来源/哈希、尚需证明的对应关系。未知或不可恢复字段写 `null` 并说明原因；不得猜测未发生重定向。准备后的程序是两个分支的相同输入；改回原库绑定的性质迁移必须另有对应性证据。

每个实际阶段在 `<stage>/handoff.json` 使用 `schema: "five-stage-handoff/1"`，包含 `case_id`、`stage`、`status`、`target`、`paths_relative_to`、`outputs`、`limitations` 及适用的 `next_stage`。`outputs` 每项含 `role`、case 相对 `path` 和小写 SHA-256 `sha256`，包括供下游使用的传递输入。阶段报告和成本分别为 `<stage>/report/report.md`、`<stage>/report/costs.json`。补充 manifest 仅在实际工具或案例使用时保留并 hash 绑定，不要求案例根目录另建 `report/` 或虚构第五个阶段目录。先读取真实 handoff 的 role/path 再解析文件，不从历史默认文件名猜输入。生成的 CompCert manifest 保持工具原 schema，不能改成 handoff schema。

未知数值为 `null` 和原因，不能用 0 或估算。失败、重试及准备阶段均计入；案例独立边界需在开始前采集，批次共享消耗单列并引用，不能伪造逐案例实测或重复相加。每个实际执行阶段通过 `scripts/audit-costs.py --run RUN_DIR` 核查计量证据；审计完整性与验证结果独立陈述。

`report/costs.json` 使用 `schema: "five-stage-costs/1"`，以 `records` 数组保存本阶段及适用的历史或共享记录。每条记录有 `stage`、`run`、`status`、`evidence` 和三组实测字段：

- `time.wall_seconds`、`time.tool_cpu_seconds`
- `token.input`、`token.output`、`token.total`、`token.cached_input`、`token.reasoning_output`
- `memory.tool_peak_rss_bytes`（采样峰值）

保留计量范围及证据引用；无观测的字段为 `null`。缓存和推理 token 分别是输入和输出的子集。原始 `metrics.json` 保留工具生成的格式。共享成本使用同一份证据，避免重复归属。

工具可能先把 CompCert 产物写入自身输出目录；align 必须保留原始导出/审计证据，再将经核对的预处理输入、原始 AST、执行包装和目标安装到上述案例路径，记录源路径及 hash。不能假定原工具默认输出路径已经符合共享接口。

## Problem and attempt contract

Follow the [sum3 problem](../../../../examples/models/sum3/rocq/no_error/problem/) for each model theorem and the [sum2/sum3 problem](../../../../examples/relations/sum2_sum3/problem/) for a relation. In `problem/`, freeze the named Rocq propositions in `Spec.v` and explain them in `report.md`. State the quantifiers, caller precondition, execution entries, model bindings and observations. For a supplied relation, use ordinary prose to explain what the executions share, what may vary and what must hold for their results. Bind each requested goal to its statement. The existing CBMC stage retains the original C harness, assertion locations, scope and results. A previously frozen C-only question may instead identify these inputs by hash in `Spec.json`.

Without a selected relation the default questions are `no_error`, `termination` and `cbmc_recheck`. An explicit generation list selects the exact questions. For the third question, reference the original IDs and CompCert bindings when available and report missing inputs. The execution scope for rechecking is selected separately.

At authoring, `problem/status.json` uses `five-proof-problem/1`, status `pending`, a null `active_attempt`, the specification filename and the distinct `requested_goals`. Record measured authoring time, tokens and tool peak RSS in the owning stage’s existing `report/costs.json` or link the actual measured authoring record in the question report. Existing standalone `problem/costs.json` records remain valid. Count shared records once. Check the question with `python3 scripts/check-example-artifacts.py --problem-only <problem-dir>`.

For each actual verification attempt, write its evidence in a fresh sibling `attempts/<NNN>/`. Record the active result by updating only `status` and `active_attempt` in the existing `problem/status.json`. The pointer is relative to `problem/`, for example `"../attempts/001"`. Keep the question, its natural-language report, and previous attempts intact. Bind the attempt to the exact specification it checked. A changed proposition requires a new question or explicit version.

Each actual attempt records the method, inputs, frozen-question hash, outcome, `report.md`, `costs.json` and evidence. A bounded CBMC attempt binds the original command, harness, property IDs, checks/bounds and counterexamples; the canonical execution artifacts may already live in `cbmc/`. A Rocq proof or recheck attempt also supplies `Proof.v`, checker and independent kernel evidence. Use the existing proof standards for proofs; keep the methods and scopes visible when both answer a question. Its readable report records:

- exact target, conditions and specification version; what was proved/refuted and what remains pending;
- model identity, source/model/specification hashes, actual imports, entry/ABI/endianness/float and byte-observation semantics, external bindings, tool versions and inherited assumptions;
- actual LLM model, requested and observed reasoning effort, with runtime receipt (unknown observations remain `null`);
- commands and successful independent kernel-check receipts for claimed theorems, dependency/statement snapshots, assumptions output and reproducible checker;
- measured time, tokens and tool memory, measurement boundaries, raw receipts and shared-cost references.

All new reference proof workers use actual `gpt-6.1-sol` with `medium` reasoning effort, evidenced by runtime metadata; do not relabel a differently configured historical run. Keep historical actual attempts, including failures, immutable and visible. A new active attempt does not erase their cost or evidence; a failed superseded attempt does not make a now-proved current goal pending. Add clarification outside the historical attempt when necessary.

`costs.json` uses `five-stage-costs/1` and the `time`, `token`, `memory` groups above. Start a real CLI `--session` skill-session boundary before substantive work, finish that run on every outcome, and retain audit evidence. Count shared event IDs once. Per-attempt unobserved allocation is `null` plus a link to the shared record, never an invented split. Preserve raw telemetry; normalize measured figures in the report with scope, not by rewriting raw statuses.

Safety quantifies all reachable original Csem states; termination covers all possible successors (for example `Acc`), never merely bounded execution or an existing return path. Byte observations must state representation/endian, `Mem.loadbytes`/`memval` interpretation, output/write-prefix and frame scope; unknown bytes stay unknown. Generated models, compiled declarations and matching function names are not proofs. See [proof evidence](proof-evidence.md) for actual CBMC coverage and independent receipt requirements.

Closed active reference attempts additionally retain `evidence/goal-validation.json` (`five-proof-validation/1`). It binds the original input index, all current consumed sources, the exact compiled source snapshots and canonical kernel receipts. Exhaustive `goal_bindings` associate each requested goal with a fully qualified theorem and its expected Rocq type. A deterministic `GoalBinding.v` instantiates those types with the claimed theorems; retain its actual successful compilation, `Print Assumptions` output and independent kernel check. A nonempty goal list or an unrelated successful kernel command is insufficient. Reference full-compilation receipts allow load-path options (`-Q`, `-R`, `-I`), harmless `-q`/`-quiet`/`-time`, and exactly one `.v` source; output/module overrides, quick/skip/help modes and unsupported options fail closed. The validator supports the published unversioned `inputs` (repository-relative), unversioned `artifacts` (attempt-relative), `five-proof-attempt-provenance/1.files`, `five-proof-provenance/1.inputs` (case-relative) plus `shared_inputs` (repository-relative), and `five-proof-inputs/1.dependency_sha256` (repository-relative, with pinned external semantic hashes) indexes explicitly; missing, malformed or unknown layouts fail. Historical input/configuration receipts stay immutable; fresh current bindings govern the active verification.

Run `python3 scripts/check-example-artifacts.py` for reference metadata validation; `--compile` additionally reruns only active proof checkers. This complements semantic review and kernel checking; metadata validation cannot prove proposition adequacy.
