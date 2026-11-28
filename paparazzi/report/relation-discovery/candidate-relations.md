# Paparazzi 候选功能关系

这份清单对应 Paparazzi 版本 `abfee3dd56eeab12c528635504a429db3daf409a`。各项均为待验证的问题。证明栏留空。

| 模块 | 编号 | 两侧比较什么 | 证明 |
| --- | --- | --- | --- |
| 卡尔曼状态估计 | K1 | 三维速度观测时，比较 C 更新后的速度与标准卡尔曼更新。先选初始化可达、协方差为对角阵的状态，各轴互不相关。固定某一轴的旧速度、速度方差、测量值和测量噪声，只改变该轴的位置方差时，两次执行应得到逐位相同的更新速度。 | |
| 卡尔曼状态估计 | K2 | 同一初始条件下，若速度方差非负、测量噪声方差为正，检查观测更新后的速度方差是否仍为有限非负数。观察 C 状态中存储的速度方差。 | |
| 相机畸变校正 | C1 | 在有限正焦距、有限主点坐标和畸变参数取 1 时，把主点像素送入反投影，应返回成功，两个归一化坐标均为有限的数值零。 | |
| 相机畸变校正 | C2 | 在相同标定下，把归一化坐标 (0, 0) 送入正投影，应返回成功，输出有限像素坐标且等于主点。 | |
| 螺旋导航 | N1 | 在设定圆心保持不变的两次调用中，分别观察开始转圈阶段和持续转圈阶段传给 `nav_circle_XY` 的圆心。两者都应等于设定圆心。 | |
| 螺旋导航 | N2 | 对相同飞行阶段，将航点、圆心和当前位置同时平移 (dx, dy)。在坐标加法可精确表示且分支一致时，输出指令的圆心也应平移 (dx, dy)，半径保持不变。 | |
| 信号延迟 | D1 | 设配置延迟为 d 拍，初值为 a，输入序列为 x。调用更新从第 0 拍开始计数。第 k 拍应在 k < d 时输出 a，在 k ≥ d 时输出 x[k−d]。两侧比较 binary32 位模式。分别检查 d = 0、1 至 19，以及文档允许的 20。 | |
| 信号延迟 | D2 | 对按接口初始化且已更新的合法状态，紧随更新调用 getter 应正常返回，返回位模式与刚才的更新输出相同，并保持缓冲区不变。 | |

K1 的标准单轴参考值为 v + p/(p+r) × (z−v)。v 是旧速度，z 是同轴速度观测，p 是该轴旧速度的方差，r 是测量噪声方差。位置方差不出现在这个公式中，所以表中的两次 C 执行可以直接比较位模式。该关系检查标准模型的一项可观察推论。与实数公式的普遍误差上界属于另外的问题。

入口与原始实现：

- [卡尔曼速度更新与共用校正函数](https://github.com/paparazzi/paparazzi/blob/abfee3dd56eeab12c528635504a429db3daf409a/sw/airborne/filters/simple_kinematic_kalman.c#L186-L291)
- [相机畸变正投影与反投影](https://github.com/paparazzi/paparazzi/blob/abfee3dd56eeab12c528635504a429db3daf409a/sw/airborne/modules/computer_vision/lib/vision/undistortion.c#L47-L156)
- [螺旋导航的阶段与圆心指令](https://github.com/paparazzi/paparazzi/blob/abfee3dd56eeab12c528635504a429db3daf409a/sw/airborne/modules/nav/nav_spiral.c#L86-L139)
- [信号延迟的初始化、更新和读取](https://github.com/paparazzi/paparazzi/blob/abfee3dd56eeab12c528635504a429db3daf409a/sw/airborne/filters/transport_delay.h#L38-L102)
