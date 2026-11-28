# Crazyflie PID reset/filter history

验证完成：pidReset 清理四个PID误差状态，保留D滤波器历史。相同的下一次目标/测量可以产生不同输出。新reset模型77项、本关系470项，共547个精确目标均已证明；[实际状态验收](attempts/001/evidence/actual-status-validation.json)。新BMC全部逐项处理：独立reset72/72成功；关系459项证明、1项反驳。见[完整报告与成本](attempts/001/report.md)。

|对象|reset后旧delay1|下一次输出bits|精确值|
|---|---:|---|---:|
|A|0|00000000|+0|
|B|1|3e931200|18825/65536|

其余输入、系数、模式和delay2相同。原始测量差分为-0；B的历史产生新状态241/256，滤波输出为(25/256)(241/256)+(25/128)=18825/65536，恰可由binary32表示。原生C、传统CBMC和原始Csem一致，逐位观察保留正负零。

## Model configuration

固定源码d794c5ca081d19aa1e1bbcb6fd4a3711784fb8b1。[新pidReset完整四阶段模型](../../models/pidReset/README.md#model-configuration)，C SHA5b9d79ea927ae7f2ca8e5eec4f5736adb178fd2bf94d31db0a8b3d1bf89f355e；复用[不变pidUpdate模型](../../models/pidUpdate/README.md#model-configuration)，C SHA9e535e6fbdfef924a2d1cbb9794d31ac37b4e24c8a877c1600d4ac5f82b662bf。二者均由真实CompCert3.17导出Csyntax/Csem/Cexec，x86-64/Linux/standard ABI、little-endian、IEEE754 binary32/RNE。update沿用显式musl C限幅/分类绑定；reset无libm依赖。[冻结请求与双模型哈希](attempts/001/evidence/inputs/request.json)。关系prepare/align为not_run复用；新reset自身阶段均真实执行。

[Admissible/初态/Driver](support/Contract.v)：两个112字节packet内嵌96字节PID，偏移8、23个float、flag92、filter64..91；另10个独立caller缓冲区。desired=measured=resetActual=+0；kp=ki=kff=0,kd=1；存储dt=1/128（选定验证配置）、LI64、LU256；D-filter=true、yaw=false、filter-all0。存储系数a1=-241/256,a2=85/256,b0=b2=25/256,b1=25/128；delay2=0，delay1为A0/B1，其余float及padding为0，guards固定。该非退化有限例子不声称覆盖默认采样配置、初始化三角函数误差或飞行可达性；前条件没有未来执行/有限/输出假设。

reset真实调用在新ge，update及LP在旧PID ge执行。字节、typed-load和权限证明连接__95/__98两种composite tag，没有等同整个环境。顺序忠实为before快照、resetA/B、history复制、updateA/storeA、updateB/storeB、output/fields复制。每个执行都有精确输出/状态/frame、源FP守卫和合法缓冲区；非空性实际分配内存。未声称提取整个main或验证原生/ARM二进制、完整飞控。

[运行配置](../../models/pidReset/prepare/report/evidence/runtime-config.json)为requested/actual GPT-6.1 Sol Ultra。[成本](attempts/001/costs.json)保留真实wall/token/toolCPU/RSS与失败历史；整体直测wall13813.596434s、工具CPU5135.86s、去重tokens98167730。缓存和reasoning是子集，重叠actor事件按ID去重，阶段时间不相加。联合RSS缺测为null，原始audit及doc审查分类提示均保留。工具RSS不包含模型服务/桌面；并行child的联合峰值不能从各自峰值恢复。

## API与调用协议

头文件将PID-error reset与D-filter reset分开描述。pidInit和启用时的filterReset调用lpf2pInit；pidReset本身只写四个字段。[固定commit的790个C/H审查](attempts/001/evidence/20261125T210610-ae68642338/five-verify/evidence/upstream-callers/audit.json)发现14个直接pidReset调用、6个filterReset调用。attitude/position有PID-reset分组，positionControllerResetAllfilters独立；controllerPidReinitialize与assist-mode初始化明确配对position PID/filter reset，所查看INDI零推力分支仅调用PID分组。[协议上下文与哈希](attempts/001/evidence/20261125T210610-ae68642338/five-verify/evidence/upstream-callers/protocol-review.json)完整保留。lpf2pReset在该扫描范围只有声明/定义，没有调用。

结论是部分重置保留历史，反驳“reset后历史无关”性质；没有据此认定接口遗漏、已部署控制缺陷或飞行风险。未修改实现。
