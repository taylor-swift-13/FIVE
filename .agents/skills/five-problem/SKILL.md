---
name: five-problem
description: Author frozen FIVE questions for a named function. Accept an optional functional relation and the exact goals to generate. Ordinary defaults cover no-error, termination and CBMC recheck.
---

# FIVE 出题

输入包括目标函数（名称及源码、形式模型或能唯一确定入口的案例路径）、可选的高层 `relation`，以及本次要出题的 `generate` 清单。自然语言等效，如“给 sum3 只出终止性题”。跨函数关系另列参与比较的函数或模型。完整输入规则见[请求范围](../five-verify/references/case-contract.md#request-scope)。

**前置。** C 案例依次读取 [five-prepare](../five-prepare/SKILL.md)、[five-cbmc](../five-cbmc/SKILL.md) 和 [five-align](../five-align/SKILL.md) 的 `prepare/handoff.json`、`cbmc/handoff.json` 和 `align/handoff.json`，核对入口、目标配置、来源及哈希。独立调用时指出缺失的前置。纯 Rocq 输入沿用原来的模型入口。

**确定本次题目。** 用户未指定 `generate` 时，为目标函数在 `<case>/rocq/` 下准备三道待证问题。

1. `no_error/problem/`：在列明的前条件下，入口的所有可达状态都能继续执行或已经正常返回。
2. `termination/problem/`：在列明的前条件下，入口的所有执行分支都终止。
3. `cbmc_recheck/problem/`：针对该模块原始 CBMC 属性提出在 CompCert 语义下独立重验的问题。保留来源、范围及模型绑定；下文说明依赖未齐时如何记录。

默认范围只在用户提供或选定高层 `relation` 时增加该关系。显式 `generate` 完全决定出题范围，未列入的基础题或关系均不追加。`generate: []` 不创建问题，也不产生出题成本。目录中的其他题目不自动入选。只询问候选时，在答复中列出供选择的关系。需要串联出题和求证时由 [five-e2e](../five-e2e/SKILL.md) 分别传递 `generate` 和 `prove`。

**冻结问题。** 用用户的术语说明量词、输入与初始条件、执行入口、调用顺序、环境、观察与成功条件。两次执行要写明两侧共享和允许改变的状态，跨模型要绑定各入口和表示关系。明确数值相等、位模式相等、内存字节相等或允许的误差；有限展开和任意有限次执行属于不同的范围。初始条件独立于结论，说明可实际构造的初始状态。缺少会改变命题含义的前提时请用户确认；缺少必需代码或模型时记录缺口。不能把安全前条件悄悄加到原请求或原执行模型上。

**用户已选的功能关系。** 在已有的 `problem/report.md` 中用一段话说明目标名、比较的执行、共享输入、初始条件、执行长度和观察量。目标名和规约及 `requested_goals` 一致。例如，金标准 [sum2/sum3 的题目报告](../../../examples/relations/sum2_sum3/problem/report.md) 用普通段落描述 `Sum2EqualsSum3`。对任意三个 binary32 输入 a、b、c，在三次调用均正常返回时，连续两次调用 sum2 得到的结果与一次调用 sum3 得到的结果逐位相同。

**选择最接近请求的规约表示。** 这属于出题入口内部的决定，不要求用户选择。

- 对形式模型的性质，在 `problem/Spec.v` 中以具名、带显式参数的 `Prop` 定义命题，引用真实的执行关系。无错误量化所有可达状态，终止性量化所有可能的后继。涉及返回值的条件命题要说明执行存在性或引用独立的存在性前提。比较实现和参考模型时分别定义观察，把有关求值顺序、舍入和内存表示保留在相应模型中。
- 传统 CBMC 的属性和范围沿用 `cbmc/` 中的原始 harness、断言位置和运行记录。新建的 Rocq 问题沿用黄金案例的 `problem/Spec.v`。若已有独立的 C 断言题使用 `Spec.json`，按原描述中的来源和摘要读取。

- 对第三题，核对同一起源的 C/harness、原始 CBMC 结果及 ID、原输入域、程序位置、展开界、内存观察和 CompCert 模型绑定。有明确属性范围且输入完备时，按相应原始 ID 冻结可检查命题。已有原始清单可作为待选范围的来源。没有原始结果、有效 ID、必需模型绑定或必要的范围选择时，在第三题的报告中逐项列明待补输入和已知来源，仅交接其现有材料；不得虚构 ID 或以 `True`、未约束的占位参数冒充已冻结的属性命题。CBMC 结果不能充当 Rocq 前提。出第三道待证题与启用重验彼此独立。保留调用方的 `none`、`selected` 或 `all` 执行选择，不因第三题存在而自动安排全量重验。已有 `sum3` 的[模型规约](../../../examples/reference/model/README.md)、[重验规约](../../../examples/reference/cbmc-recheck/README.md)及 [sum2/sum3 组合规约](../../../examples/relations/sum2_sum3/problem/Spec.v)可供对照。

**只交付具名任务的 `problem/`。** 沿用项目已有任务位置，例如单模型的 `<case>/rocq/<name>/problem/` 或跨执行关系的 `<project>/relations/<name>/problem/`。遵守[共享案例契约](../five-verify/references/case-contract.md)。

| 文件 | 内容 |
|---|---|
| `Spec.v` | 按黄金案例定义待检验的 Rocq 命题。 |
| `report.md` | 用自然语言说明结论、前提、范围及观察，标明版本、配置、证据来源、目标名和成本位置。 |
| `status.json` | 沿用 `five-proof-problem/1`。出题时 `status` 为 `pending`，`active_attempt` 为 `null`，`specification` 与 `requested_goals` 绑定这份规约及其具名目标。 |

每次实际出题按[计量契约](../five-verify/references/run-contract.md)以 `--skill five-problem` 和真实 session 记录时间、token、工具峰值内存、模型及推理强度。模型题在现有 `rocq/report/costs.json` 登记，共享运行计一次。跨模型题可由题目报告链接实际运行回执或所属账本。验收以出题时的回执绑定规约、报告及初始状态。已有独立成本账本可以复用。用 `python3 scripts/check-example-artifacts.py --problem-only <problem-dir>` 验收题目。

已有完全相同的题目时引用冻结版本。语义发生变化时另建具名问题或版本，并保留旧问题和历史尝试。出题不生成 `attempts/`、证明文件、`Admitted` 或新公理，不改写解题产物。解题统一交给 [five-verify](../five-verify/SKILL.md)，由它在 `attempts/<编号>/` 中交付结果，并按金标准更新已有 `problem/status.json` 中的当前状态和尝试指针。
