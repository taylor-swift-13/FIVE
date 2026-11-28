# 0 "/home/yangfp/five/paparazzi/models/float_quat_integrate_fi/prepare/source/float_quat_integrate_fi.c"
# 0 "<built-in>"
# 0 "<command-line>"
# 1 "/usr/include/stdc-predef.h" 1 3 4
# 0 "<command-line>" 2
# 1 "/home/yangfp/five/paparazzi/models/float_quat_integrate_fi/prepare/source/float_quat_integrate_fi.c"
# 21 "/home/yangfp/five/paparazzi/models/float_quat_integrate_fi/prepare/source/float_quat_integrate_fi.c"
# 1 "/home/yangfp/five/paparazzi/models/float_quat_integrate_fi/prepare/source/quat_types.h" 1
# 23 "/home/yangfp/five/paparazzi/models/float_quat_integrate_fi/prepare/source/quat_types.h"
struct FloatQuat {
  float qi;
  float qx;
  float qy;
  float qz;
};

struct FloatRates {
  float p;
  float q;
  float r;
};
# 22 "/home/yangfp/five/paparazzi/models/float_quat_integrate_fi/prepare/source/float_quat_integrate_fi.c" 2

void float_quat_integrate_fi(struct FloatQuat *q, const struct FloatRates *omega, const float dt)
{
  const float qi = q->qi;
  const float qx = q->qx;
  const float qy = q->qy;
  const float qz = q->qz;
  const float dp = 0.5 * dt * omega->p;
  const float dq = 0.5 * dt * omega->q;
  const float dr = 0.5 * dt * omega->r;
  q->qi = qi - dp * qx - dq * qy - dr * qz;
  q->qx = dp * qi + qx + dr * qy - dq * qz;
  q->qy = dq * qi - dr * qx + qy + dp * qz;
  q->qz = dr * qi + dq * qx - dp * qy + qz;
}
