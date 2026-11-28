# Crazyflie PID：完整复位后的历史独立性

**指定 C 数学实现下已证明：旧历史不同的两份 PID，完整复位后接收相同输入，任意拍数的输出都逐位相同。** 关系10项目标、模型无错误1项和终止性1项均已通过编译、独立 Rocq 内核及当前输入绑定检查。

## 关系与调用

两份 `PidObject` 的保留字段、增益、限幅、采样周期及复位参数相同。旧 `error/prevMeasured/integ/deriv` 和全部七个滤波字段可以不同，包括将被覆盖的任意 binary32 位模式。分别执行：

```c
pidReset(&pid, actual);
filterReset(&pid, samplingRate, cutoffFreq, true);
```

随后每拍设置相同目标值 `r(k)`，以相同测量值 `y(k)` 调用 `pidUpdate(&pid, y(k), false)`。令 `u_k^A`、`u_k^B` 为第 k 拍的 binary32 返回值，拍号从0开始。对任意自然数 n，已证明：

\[
\forall k<n,\quad \operatorname{Float32.to\_bits}(u_k^A)=\operatorname{Float32.to\_bits}(u_k^B).
\]

证明覆盖实际 Csem 复位协议的存在性和每种正常返回、后续执行的输出位模式、23个浮点字段的相同最终状态，以及各自续执行的未写字节保持性。拍数通过归纳处理，不是固定展开64拍。续执行的字节 frame 从各自复位后内存开始，不要求两份对象原来的 padding 相同。

## 前条件

- 两个 PID 对象具有规范要求的有效可读写存储；保留字段相同。
- 开启 D 项滤波，截止频率为正且有限，两次复位参数相同。
- 初始化后满足 `F.Admissible`：采样周期1/128，积分限幅64，输出限幅256；目标、上次测量、四个增益及每拍目标/测量的绝对值不超过16，初始化后的23个浮点字段均有限。
- 初始滤波系数范围为：`-a1`∈[0.94,0.945]，`a2`∈[0.332,0.334]，`b0,b2`∈[3/32,1/8]，`b1`∈[3/16,1/4]。积分和两个滤波历史经复位为0。

这些是证明前条件；执行模型仍接受全部机器参数与 CompCert 内存状态。前条件中没有未来安全、未来状态范围或输出相等假设。非空性由真实对象分配和实际 C 计算系数共同证明，例如采样频率128、截止频率16满足所用初始域。

## 实际 C 配置

[filterReset_cmath模型](../../models/filterReset_cmath/README.md)保留固定 Crazyflie 源版本 `d794c5ca081d19aa1e1bbcb6fd4a3711784fb8b1` 的三个函数体，使用[明确的 C Horner 三角近似](../../models/filterReset_cmath/prepare/source/five_trig.h)替代三处外部数学调用。C 编译和 CompCert 导出读取同一份冻结头文件；新主定理没有 `MathInterface` 前提。此关系验证复位独立性，不证明三角近似的数值精度。

目标为 CompCert3.17 Csyntax/Csem/Cexec、x86-64/Linux、小端、binary32、最近偶数舍入。函数实现由 CompCert直接导出；高层规约与证明另行组织。旧系统数学库配置仍作为独立未完成版本保留在[规范状态](problem/status.json)，其原问题、条件性证明及成本没有删除。

## 证据

- [规范与版本记录](problem/Spec.v)、[实际状态：selected配置proved10/10](problem/status.json)。
- [本次证明、假设、模型配置和成本报告](attempts/003/report.md)，实际证明作者为 GPT-6.1 Sol / Ultra。
- [原始模型的无错误问题](../../models/filterReset_cmath/rocq/no_error/problem/report.md)和[终止性问题](../../models/filterReset_cmath/rocq/termination/problem/report.md)。
- [旧尝试001](attempts/001/report.md)、[旧尝试002](attempts/002/report.md)及各自用量、失败和检查记录均保留。

原始 C 的补充检查为512对旧状态、每对64拍，共32,768次输出位模式与对象字节比较，全部一致。试验双方 padding 初始相同。截止频率为0或-1时，原初始化函数提前返回，旧历史仍可导致下一拍输出分别为`00000000`和`3e931200`（0与0.2872467041015625），说明正截止频率条件不可省略。关闭滤波的对照中输出相同，但旧滤波数据仍不同。

本次继续工作没有运行新的 CBMC，也没有新增或声称重验任何 CBMC 属性ID；对应阶段明确为`not_run`。

## 全部成本

[累计成本账本](attempts/003/evidence/full-costs.json)包含原始配置准备、旧尝试001/002、先前复查、新 C 配置准备/对齐/尝试003、元数据修复和总协调中的实际记录，保留全部失败与重试。[可读总报告](../../../runs/20261126T033248-1d23b5ddc3/five-verify/report.md)给出总量与计量范围。

Token按供应商事件ID取并集；缓存和reasoning分别是输入和输出的子集。未关闭旧包装的原始用量已从同一会话的归档日志恢复，本轮计量启动前的158,581 tokens也按真实事件补齐。墙钟含中断和等待，另列阶段观测区间并集；内存区分实际工具采样峰值、GNU time单进程峰值与未测得的并发联合峰值。复用的既有pidReset/pidUpdate构造成本不重复计费，共享证明行不能相加。
