# filterReset：明确 C 数学实现

验证入口为 `filterReset`，入口文件为[filterReset.c](prepare/source/filterReset.c)。其依赖闭包为 `lpf2pInit`、`lpf2pSetCutoffFreq` 和[冻结的 C 三角表达式](prepare/source/five_trig.h)。原函数体保留，外部数学绑定的变更记录在[bindings.json](prepare/source/bindings.json)中。它是单独的所选 C 配置，旧 stock-libm 模型保留不变。

|阶段|主要产物|实际状态与成本|
|---|---|---|
|prepare|入口、头文件、绑定、来源与交接|[报告](prepare/report/report.md)、[成本](prepare/report/costs.json)|
|cbmc|本次未运行，无harness或属性ID|[状态](cbmc/report/report.md)、[成本状态](cbmc/report/costs.json)|
|align|原始CompCert AST、执行包装、预处理输入、自动待证目标|[报告](align/report/report.md)、[成本](align/report/costs.json)|
|rocq|[无错误](rocq/no_error/problem/report.md)、[终止性](rocq/termination/problem/report.md)|[报告](rocq/report/report.md)、[共享成本](rocq/report/costs.json)|

## Model configuration

源码版本 `d794c5ca081d19aa1e1bbcb6fd4a3711784fb8b1`；CompCert3.17、x86-64/Linux、小端、IEEE754 binary32、最近偶数舍入。[生成manifest](align/model/compcert-manifest.json)固定实际源码、目标、工具及语义依赖哈希；[Source.v](align/model/Source.v)是自动导出的Csyntax，[Execution.v](align/model/Execution.v)是原始执行包装。未裁剪机器输入和内存，也未删除关闭滤波或截止频率非正的分支。

两项单模型目标均已证明，条件为实际对象存储与正有限截止频率等明确条件，范围见各自规范；全可达状态无错误与所有后继Acc终止分别陈述。原始待证模板不是实际证明，实际证明位于`rocq/`。

[跨模型完整复位关系](../../relations/pid_complete_reset/README.md)组合已有`pidReset`、此入口和已有`pidUpdate`，证明相同后续输入的任意有限拍输出逐位一致。对应符号化证明、非空性、当前内核回执和全部历史成本在那里统一索引。三角近似精度不属于本关系目标。
