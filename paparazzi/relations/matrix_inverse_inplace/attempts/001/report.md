# 固定矩阵原地调用的别名行为反例

本次209个目标已通过全依赖重新编译、标准精确类型绑定和独立Rocq内核检查。201个正确范围内的原始CBMC属性逐项核验：200项proved，唯一main.assertion.6为refuted。反驳的是“相同输入下原地/分离输出的完整位相等”，安全性没有被反驳。真实状态文件已读回proved209并通过validate_current；[完整账本验收](evidence/ledger-validation.json)、[精确目标验收](evidence/goal-validation.json)与[实际状态回执](evidence/validation-result.json)可独立检查。

这个候选来自本次源码分析；之后用同一冻结原C进行本机复现、传统CBMC和原始Csem证明。不是对不受限矩阵输入的自动发现。本机程序exit0表示预期反例恰好复现一次（failures==1），不表示位等价断言通过。

| 项目 | 初始输入 | 分离输出 | 完全别名输出 |
|---|---|---|---|
| binary32完整32位 |40000000 00000000 00000000 40800000|3f000000 80000000 80000000 3e800000|3f000000 80000000 80000000 3d800000|
| 数值矩阵 |diag(2,4)|diag(0.5,0.25)|diag(0.5,0.0625)|
| 返回码 |—|false/0，成功|false/0，成功|

两个80000000都是负零，证明和复制观察保留其全部位。小端输出最后四字节分别为00 00 80 3e和00 00 80 3d。行列式先求得8（41000000）；原地第一次写把输入首项2改为0.5，最后仍以原行列式8作除数读取已修改的首项，写出0.0625。原输入A与原地结果R的实数乘积是diag(1,0.25)，不等于单位矩阵；差异包含实际数值错误。[真实188步trace回放](evidence/counterexample-replay.json)保留8次可见原C输出写、2次实际det8赋值、实际复制words及rd/ra；CBMC内部隐藏初始化/库变量不冒充原C语句，未知指针值仍为unknown，不伪造Csem与IR逐步同构。

问题是[冻结的Spec.v](../../problem/Spec.v)，答案是[Proof.v](Proof.v)，标准证书为[GoalBinding.v](GoalBinding.v)。[可复现检查器](check.py)记录完整实际命令、已编译依赖快照、Print Assumptions和[独立内核回执](evidence/kernel-evidence.json)。当前独立run为paparazzi/relations/matrix_inverse_inplace/attempts/001/evidence/20261125T144615-2761e255e4/five-rocq，052精确证书与053独立kernel均实际exit0；[checker记录](evidence/checker-run.json)保留所有实际输入和超时监视数据。原问题SHA256=f47120bea2a69b1b2bd275f9c656b248526f0beca04e8b5796c6c7c593695435，冻结命题、定义与MathGuards保持不变，通用门禁未修改。Contract仅补入Cop/Csyntaxdefs导入；原SHA256=2e15e251e1b18a625980dfb6f1889f1ebffbf92dc91aa88d5612c93c1a2429b0，当前SHA256=77d13e625f90c1d2e27b09772767ef8b5bbb70ec19e0bb01d54bdd01ff0a7ce8，所有定义/前条件/结论逐字相同，当前文件已经包含在本次fresh内核输入中。

八项目标范围如下：Nonvacuity从任意起始mem实际分配并初始化3个24字节packet、再分配3个16字节复制目标，证明6块互异和全部内存前条件；DisjointCall/AliasedCall分别构造原始入口正常调用并证明所有返回的精确值、typed loads、16字节编码、完整写区外frame、旧有效块和访问权限；NoError覆盖各见证内存族的所有原始Csem可达状态；Termination复用原无条件所有后继Acc定理；RuntimeMath覆盖每个真实ExprState的有限性和非零分母，明确包含det的3次运算与4次除法，非仅终态有限；CopyObservation构造真实extcall_memcpy_sem/Mem.storebytes和跨chunk位解释；Counterexample串联两次真实调用、3次实际复制、每个word、源保持、packet frame和真实Csem整数断言true/完整等价表达式false。Harness.three_copy_positions把9个实际memcpy前条件从6对象初态，经两次call的frame/access保持，分别实例化在ma、c1和c2；harness_sentinels另由完整字节frame得到6个uint32哨兵。每个[原始属性ID/位置/命题/定理](evidence/property-bindings.json)均有绑定。

原执行模型保持全部机器输入和分支。旧Call/功能证明的Precondition要求输入输出块不同，不能用在本次别名路径。新证明的rhs独立使用初始det8，当前输入snapshot随实际store更新；通过原始AST的body_syntax、实际fabs builtin调用、入口分配/参数绑定与清理连接，没有手写C执行模型，也没有把未来调用/安全/有限/输出当作条件。全部209证明声明和支持模块无新增Axiom或Admitted。实际Print Assumptions保留继承的CompCert/标准库假设；这些与新未证明环境前提分开。

[唯一模型配置](evidence/model-config.json)和[冻结请求](evidence/inputs/request.json)绑定CompCert3.17、x86-64 Linux standard ABI、小端、IEEE754 binary32、RNE及原__builtin_fabsf绑定。原C SHA256=5ff0fbc7d7284628788464d5b8d505756da59d0cddba3b97afe2a7c8d25b85e4；原Source.v SHA256=9cc1524a49e10a888c1381d5e77f6042748ebf43d2a8c2deaa7dcfd63b65e2a4；Execution.v SHA256=03a7039fe82bf6df94795cd66ad95f1807dee7683cb40c32551aaa2f060c772e。本次prepare/align为not_run，复用原始程序和自动模型，不复制或修改旧C/模型/Spec/证明/收据。原生工具GCC11.4.0使用-O0、-fno-fast-math、-ffp-contract=off、-frounding-math、-fsigned-zeros、-fexcess-precision=standard，实际设置并检查FE_TONEAREST；CBMC6.11.0显式-D__CPROVER，传统BMC、unwind8及完整安全/数值检查；证明工具Rocq9.2。原生复现不是整个GCC/CompCert二进制或飞控系统的等价定理。

上游固定commit abfee3dd56eeab12c528635504a429db3daf409a。已审计[固定snapshot头文件/定义/完整调用引用审计](evidence/upstream-interface-audit.json)：定义注释只给输入/输出与0成功、1不可逆；头是普通extern，无restrict/明确别名条款；另一处调用已注释，未找到活跃调用。该非const实际数组的完全别名调用在本题初始化/权限条件下无UB，但文档没有明确承诺原地求逆。结论是这个固定输入的原地别名行为反例，不称上游已确认的API违约或部署飞控缺陷。没有3D扩展、补丁、论文修改或push。

## 实际成本

请求与实际运行均为gpt-6.1-sol Ultra，[当前actor运行配置](evidence/runtime-config.json)只保存身份/usage/runtime元数据，不保存聊天或思维内容。以下数字来自原始run/metrics/GNU time；时间单位秒，内存单位bytes。缓存input和reasoning是对应input/output的子集，不再相加。父子窗口按actor/event ID并集去重，端到端墙钟直接计时；这些分阶段行不加总为总成本。工具RSS为本地编译/求解/检查进程，排除模型服务器/桌面内存；10ms采样可能漏峰或重复计共享页。

| 实际记录 | 墙钟秒 | 工具CPU秒 | 模型input/output/total token | 缓存input / reasoning子集 | 工具树峰值bytes |
|---|---:|---:|---|---|---:|
|CBMC首次配置失败|137.690|0.16|737033 / 5659 / 742692|731776 / 1894|31039488|
|CBMC正确固定范围|58.073|0.09999999999999999|382825 / 2078 / 384903|382080 / 267|29433856|
|Rocq构造与修复|3675.534|253.95|27576210 / 117015 / 27693225|27451392 / 63535|1934299136|
|Rocq全新独立复验|293.074|283.25|829121 / 8119 / 837240|828416 / 6929|1385656320|

原C本机build+运行是外层verify的工具子集：实际工具墙钟0.269759秒、CPU0.070000秒；build观察到工具树峰值22880256bytes，运行命令约4ms，采样器未抓到非零RSS，故不宣称这两条命令的完整联合树峰值。两条GNU单进程RSS收据都在。没有独立模型边界，不编造单独token分摊。外层verify现已closed passed，端到端实测墙钟5312.807962秒、工具CPU原始命令合计548.180000秒，input/output/total=33909579/168480/34078059 tokens，缓存input=33691008、reasoning=95285（子集）。这些token按actor/event并集去重，包含child窗口，不与分阶段行再相加；父review为另一actor。工具树完整峰值为null，GNU单进程最大RSS=1932259328bytes。[外层成本审计](evidence/verify-cost-audit.txt)保留incomplete/exit1：极短的native运行002与GCC版本004只取得零值采样，视为缺测；native001/002落在首次CBMC的actor时间窗中，审计也保留CPU/RSS可能重复的保守告警。原始aggregate metrics所报1934299136bytes只是已有命令观察值之最大值，不冒称补回缺失/联合峰值。所有GNU CPU/单进程RSS、阶段审计、边界和缺项完整保留，无重跑替代历史测量或估算。证明与文件验收通过不表示这些计量缺项消失。[proof/verify成本](costs.json)与[BMC成本](cbmc-costs.json)记录原数值、null与原因。关闭后只做已有metrics到报告/JSON及最终SHA的确定性序列化与元数据读回，不冒称额外证明或实验。

首次CBMC遗漏显式宏，走了native CHECK计数分支，195项工具检查成功但没有本题断言，因此作为配置失败保留，未纳入本题验收；正确新范围显式-D__CPROVER后才得到201项/唯一反例。两个真实CBMC span分别closed failed/passed，原scope/request快照与全部195历史ID保留。构造的所有失败、修复与版本快照、131条实际命令都有原始GNU CPU/RSS收据，未用成功复验覆盖构造费用。[构造成本审计](evidence/construction-cost-audit.txt)、[当前独立复验审计](evidence/current-cost-audit.txt)和[BMC审计](evidence/cbmc-cost-audit.txt)均exit0。Remaining goals: none.
