# 固定diag(2,4)原地反例

全部209个请求目标已证明并通过独立内核/精确类型绑定：8项语义目标和201项原始CBMC属性（200proved，main.assertion.6 refuted）。实际status.json已读回proved209并通过validate_current。问题Spec.v及209目标列表保持冻结；SHA256=f47120bea2a69b1b2bd275f9c656b248526f0beca04e8b5796c6c7c593695435。当前[attempt报告](../attempts/001/report.md)提供完整结果、范围、成本、来源、继承假设和真实失败历史。

同一原C的分离调用返回false/0，输出bits=[3f000000,80000000,80000000,3e800000]；完全别名调用也返回false/0，输出最后一项为3d800000。2个负零完整保留，输出16字节不等。原地首写使in[0]从2变为0.5；最后以初始det8读取这个新值而得0.0625。A·R_alias=diag(1,0.25)，不是单位矩阵。该固定候选先由源码分析提出，再被真实native/传统CBMC及原始Csem独立复现，不是无限制输入的自动发现。

[精确模型与范围](../attempts/001/evidence/model-config.json)：原CompCert3.17 unrestricted Csyntax/Csem/Cexec，x86-64/Linux/little/binary32/RNE，旧fabs builtin绑定；原prepare/align复用not_run。Pre仅固定diag输入的当前读取、可写对齐数组与分离/完全别名关系，无未来调用/结果/有限性/安全条件。Nonvacuity从任意起始mem用实际alloc/stores构造6对象harness族。DisjointCall/AliasedCall各含正常调用存在、每个返回精确值/typed loads/字节/frame/旧有效块与权限；NoError是所有可达原Csem状态；Termination是原无条件全后继Acc；RuntimeMath包含所有真实运算前缀；CopyObservation/HarnessReplay含3次真实memcpy关系、全部word及整数断言的Csem false观察。[201-ID账本](../attempts/001/evidence/spec-recheck.json)、[真实trace回放](../attempts/001/evidence/counterexample-replay.json)及[当前验收](../attempts/001/evidence/validation-result.json)完整。

旧功能/安全前条件要求不同缓冲区块，不适用于完全别名。新证明保留原始C和全部分支，未裁剪模型或替换执行。上游文档没有明确原地/别名条款，固定snapshot中未找到活跃调用；不据此称已确认的上游API违约或部署缺陷。原生程序exit0表示预期反例复现成功，等价断言仍为假。没有论文/通用脚本修改或push。Remaining goals: none.
