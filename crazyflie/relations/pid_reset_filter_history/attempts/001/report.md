# Completed reset/filter-history attempt001

全部470个冻结目标已证明：10个语义目标与460个实际CBMC属性。[四个实际status](evidence/actual-status-validation.json)逐项readback为proved4/1/72/470，共547 typed goals；[460-ID账本](evidence/spec-recheck.json)与[未修改gate](evidence/ledger-validation.json)为459 proved/1 refuted。唯一refuted是目标等价断言，不是隐藏的内存安全失败。

实际原始Csem Driver对每个Admissible族存在，每个执行的A输出为+0(00000000)、B为18825/65536(3e931200)，并有23字段words、完整caller字节frame/权限与实际整数比较false。非空性从任意starting memory实际分配12块并存两packet。两reset在新ge，两update/实际LP在不变旧PID ge；[桥接](../../support/Memory.v)、[实际Driver](../../support/Driver.v)、[每次执行](../../support/Results.v)。没有ge等同、未来调用/有限/结论假设、手译执行模型或整个main提取。

[安全/守卫/边界](../../support/Conditions.v)覆盖4调用每个可达状态、52个PID/LP源FP守卫（含2除数）、8个实际标准CompCert memcpy位置、15个阶段全部caller缓冲区。两入口全后继Acc无数值前条件。逐ID映射为300 safety、52 RuntimeSourceControl、102 CopyChecks/Bounds、5断言、1反例。[Spec](../../problem/Spec.v) SHA d35f10a84ba9d1c33434d84dc9032a1760e4edb3c8a544857a9fda05cca17084、Contract SHA75fcd84c9c1217c68bf5d727f42a2b4210e894c69c8e01e2d2b8b1a1541b75a9未变。

[Proof](Proof.v)实际485编译通过；[标准GoalBinding](GoalBinding.v)486输出恰470个[真实假设块](evidence/assumptions-validation.json)，耗时1967.326412s；独立kernel487耗时505.471255s，通过[真实receipt](evidence/kernel-evidence.json)及[当前精确gate](evidence/validation-result.json)。标准库/CompCert假设全量打印，无新增Axiom/admitted proof。

[真实native/BMC回放](evidence/counterexample-replay.json)保留1392原始trace与30个原C对象store索引；[raw](evidence/cbmc-properties.json)。ua/ub较早的0是初始化，最终1063/1083 memcpy bytes分别[00,00,00,00]/[00,12,93,3e]。Native exit0表示预期单个反例复现；此候选源于源码分析，再由native/BMC独立确认，不是无约束搜索新输入。完整[模型/域/API配置](../../README.md#model-configuration)与[Sol Ultra receipt](../../../../models/pidReset/prepare/report/evidence/runtime-config.json)明确该部分重置行为不自动构成部署缺陷。

[实测成本](costs.json)：Rocq wall10987.815669s、工具CPU4593.280000s、input/output/total tokens 81617003/376182/81993185，sampled tool-tree peak 15489585152B。15GB级峰值来自保留的失败大上下文算术搜索；最终kernel GNU峰值仅6687224KiB。copied_fields/packet_byte最小上下文消除了热点。[Rocq原始audit](evidence/rocq-cost-audit.txt)为0缺项。Doc审查作为tool-workflow计量，原audit提示它不是另一个model-authoring stage；numeric三元组真实，脚本初稿在总verify边界内，[提示原样保留](evidence/upstream-cost-audit.txt)。缓存/reasoning是子集，各重叠窗口不相加。

失败编译、namespace修复、owned中断全部保留。冻结前按真实harness修正callA/storeA/callB/storeB，[原revision](evidence/contract-revisions.json)。最初kernel monitor只匹配rocqworker；实际rocqchk在418.76s按真实PID/starttime/argv/父子链补挂1800s保护并自然退出，GNU time完整；[实际watchdog](evidence/20261125T180707-599630d79f/five-rocq/evidence/final-kernel-watchdog-rocqchk.json)与原空识别记录均保留。未来checker已增加rocqchk保护；[post-kernel Python-only修复](evidence/checker-revisions.json)保留旧index及真实新capture，没有改变任何C/model/Rocq目标或重跑kernel。Remaining goals: none.

总流程已关闭：[整体实测receipt](evidence/20261125T174611-08e0381d44/five-verify/run.json)直测wall13813.596434s（3h50m13.596s）、工具CPU5135.860000s，387个唯一actor/event合并后input/output/total tokens=97691161/476569/98167730，cached input97205632、reasoning output297231均为子集。此总行覆盖全部7个child，不能与组件行相加。联合tool-tree RSS没有同期总采样，故为null；最大单进程15491338240B与最大已测child tree15489585152B分别保留，均不冒称联合峰值。[原始总audit](evidence/verify-cost-audit.txt)逐项保留重叠RSS缺测、doc tool-workflow分类及由此产生的汇总警告；没有补造测量。所有本agent阶段/总wrapper均closed。成本与本段是在关闭后的确定性序列化，之后只有只读文件/元数据检查，没有再构造或重验证明。

[最终完整验收](evidence/final-acceptance.json)确认case+relation格式/链接、4个实际proved状态、两个完整账本、28份活跃Rocq文件无新增逃逸、196个旧基线文件未变；冻结Spec/Contract定义未变。未push、未改论文或通用脚本。
