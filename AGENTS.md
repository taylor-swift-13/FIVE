# FIVE repository instructions

## Property placement

用户要求：只有常规的终止性、无错性和 CBMC recheck 题目放在 model 中；其他性质全部放在 relation 中。

- 模型案例的 `rocq/` 仅放 `no_error/`、`termination/`、`cbmc_recheck/` 这三类性质题目，以及支撑它们的共享 `support/`、报告和执行语义对应证据。
- 功能关系、数值正确性、误差界、不变量、等价性、反例及其反驳等其他性质，统一放到所属项目的 `relations/<name>/`，由该目录实际持有 `problem/` 和 `attempts/<编号>/`；不能只建 README 索引而把题目或证明留在 model 中。
- Relation 可以引用 model 的原始 C、CompCert 模型及共享执行引理。迁移时同步更新构建、检查器、引用、当前证据及哈希；历史运行和快照保持原样，并记录路径迁移映射。
