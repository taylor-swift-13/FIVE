# PID reset/history canonical problem

Status: proved470. 固定合法初始化族中，实际reset保留不同的D-filter delays，随后原始filtered PID调用精确返回00000000和3e931200。包含执行存在、每次执行的精确字节/状态/frame、安全、双入口全后继终止、跨模型桥接、全部源FP守卫、复制/边界、真实分配非空性及反例。

[Spec](Spec.v)、[实际status](status.json)、[完成尝试/成本](../attempts/001/report.md)、[唯一配置和API解读](../README.md#model-configuration)。460个实际实现属性逐项kernel绑定：459证明、目标等价断言反驳1。执行模型保留所有原分支；本关系是固定有限输入族和明确标准memcpy适配器，不是整个main/飞控执行证明。
