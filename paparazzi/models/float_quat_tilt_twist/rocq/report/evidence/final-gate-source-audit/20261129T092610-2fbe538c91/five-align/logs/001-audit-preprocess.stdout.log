# 0 "/home/yangfp/five/paparazzi/models/float_quat_tilt_twist/prepare/source/float_quat_tilt_twist.c"
# 0 "<built-in>"
# 0 "<command-line>"
# 1 "/usr/include/stdc-predef.h" 1 3 4
# 0 "<command-line>" 2
# 1 "/home/yangfp/five/paparazzi/models/float_quat_tilt_twist/prepare/source/float_quat_tilt_twist.c"
# 20 "/home/yangfp/five/paparazzi/models/float_quat_tilt_twist/prepare/source/float_quat_tilt_twist.c"
# 1 "/home/yangfp/.opam/five/bin/../share/../lib/compcert/include/float.h" 1
# 21 "/home/yangfp/five/paparazzi/models/float_quat_tilt_twist/prepare/source/float_quat_tilt_twist.c" 2
# 1 "/home/yangfp/five/paparazzi/models/float_quat_tilt_twist/prepare/source/quat_types.h" 1
# 22 "/home/yangfp/five/paparazzi/models/float_quat_tilt_twist/prepare/source/quat_types.h"
struct FloatQuat {
  float qi;
  float qx;
  float qy;
  float qz;
};

struct FloatVect3 {
  float x;
  float y;
  float z;
};
# 22 "/home/yangfp/five/paparazzi/models/float_quat_tilt_twist/prepare/source/float_quat_tilt_twist.c" 2
# 1 "/home/yangfp/five/paparazzi/models/float_quat_tilt_twist/prepare/source/five_sqrtf.c" 1
# 13 "/home/yangfp/five/paparazzi/models/float_quat_tilt_twist/prepare/source/five_sqrtf.c"
# 1 "/home/yangfp/five/paparazzi/models/float_quat_tilt_twist/prepare/source/stdint.h" 1





typedef unsigned int uint32_t;
typedef unsigned long uint64_t;
# 14 "/home/yangfp/five/paparazzi/models/float_quat_tilt_twist/prepare/source/five_sqrtf.c" 2

union FiveSqrtBits { float f; uint32_t u; };
# 38 "/home/yangfp/five/paparazzi/models/float_quat_tilt_twist/prepare/source/five_sqrtf.c"
static float five_sqrtf(float x)
{
  union FiveSqrtBits view;
  uint32_t magnitude;
  uint32_t exponent_bits;
  uint32_t mantissa;
  int exponent;
  int result_exponent;
  uint64_t radicand;
  uint32_t pair;
  uint32_t remainder;
  uint32_t trial;
  uint32_t root;

  view.f = x;
  magnitude = view.u & 0x7fffffffU;
  if (magnitude > 0x7f800000U) {
    view.u = view.u | 0x00400000U;
    return view.f;
  }
  if (magnitude == 0U) {
    return x;
  }
  if ((view.u & 0x80000000U) != 0U) {
    view.u = 0x7fc00000U;
    return view.f;
  }
  if (magnitude == 0x7f800000U) {
    return x;
  }

  exponent_bits = magnitude >> 23;
  mantissa = magnitude & 0x007fffffU;
  if (exponent_bits == 0U) {
    exponent = -126;
    { if (mantissa < 0x00800000U) { mantissa = mantissa << 1; exponent = exponent - 1; } }
    { if (mantissa < 0x00800000U) { mantissa = mantissa << 1; exponent = exponent - 1; } }
    { if (mantissa < 0x00800000U) { mantissa = mantissa << 1; exponent = exponent - 1; } }
    { if (mantissa < 0x00800000U) { mantissa = mantissa << 1; exponent = exponent - 1; } }
    { if (mantissa < 0x00800000U) { mantissa = mantissa << 1; exponent = exponent - 1; } }
    { if (mantissa < 0x00800000U) { mantissa = mantissa << 1; exponent = exponent - 1; } }
    { if (mantissa < 0x00800000U) { mantissa = mantissa << 1; exponent = exponent - 1; } }
    { if (mantissa < 0x00800000U) { mantissa = mantissa << 1; exponent = exponent - 1; } }
    { if (mantissa < 0x00800000U) { mantissa = mantissa << 1; exponent = exponent - 1; } }
    { if (mantissa < 0x00800000U) { mantissa = mantissa << 1; exponent = exponent - 1; } }
    { if (mantissa < 0x00800000U) { mantissa = mantissa << 1; exponent = exponent - 1; } }
    { if (mantissa < 0x00800000U) { mantissa = mantissa << 1; exponent = exponent - 1; } }
    { if (mantissa < 0x00800000U) { mantissa = mantissa << 1; exponent = exponent - 1; } }
    { if (mantissa < 0x00800000U) { mantissa = mantissa << 1; exponent = exponent - 1; } }
    { if (mantissa < 0x00800000U) { mantissa = mantissa << 1; exponent = exponent - 1; } }
    { if (mantissa < 0x00800000U) { mantissa = mantissa << 1; exponent = exponent - 1; } }
    { if (mantissa < 0x00800000U) { mantissa = mantissa << 1; exponent = exponent - 1; } }
    { if (mantissa < 0x00800000U) { mantissa = mantissa << 1; exponent = exponent - 1; } }
    { if (mantissa < 0x00800000U) { mantissa = mantissa << 1; exponent = exponent - 1; } }
    { if (mantissa < 0x00800000U) { mantissa = mantissa << 1; exponent = exponent - 1; } }
    { if (mantissa < 0x00800000U) { mantissa = mantissa << 1; exponent = exponent - 1; } }
    { if (mantissa < 0x00800000U) { mantissa = mantissa << 1; exponent = exponent - 1; } }
    { if (mantissa < 0x00800000U) { mantissa = mantissa << 1; exponent = exponent - 1; } }
  } else {
    exponent = (int)exponent_bits - 127;
    mantissa = mantissa | 0x00800000U;
  }
  if (exponent % 2 != 0) {
    mantissa = mantissa << 1;
    exponent = exponent - 1;
  }
  radicand = (uint64_t)mantissa << 23;
  remainder = 0U;
  root = 0U;
  { pair = (uint32_t)((radicand >> (46)) & 3ULL); remainder = (remainder << 2) | pair; trial = (root << 2) | 1U; if (remainder >= trial) { remainder = remainder - trial; root = (root << 1) | 1U; } else { root = root << 1; } }
  { pair = (uint32_t)((radicand >> (44)) & 3ULL); remainder = (remainder << 2) | pair; trial = (root << 2) | 1U; if (remainder >= trial) { remainder = remainder - trial; root = (root << 1) | 1U; } else { root = root << 1; } }
  { pair = (uint32_t)((radicand >> (42)) & 3ULL); remainder = (remainder << 2) | pair; trial = (root << 2) | 1U; if (remainder >= trial) { remainder = remainder - trial; root = (root << 1) | 1U; } else { root = root << 1; } }
  { pair = (uint32_t)((radicand >> (40)) & 3ULL); remainder = (remainder << 2) | pair; trial = (root << 2) | 1U; if (remainder >= trial) { remainder = remainder - trial; root = (root << 1) | 1U; } else { root = root << 1; } }
  { pair = (uint32_t)((radicand >> (38)) & 3ULL); remainder = (remainder << 2) | pair; trial = (root << 2) | 1U; if (remainder >= trial) { remainder = remainder - trial; root = (root << 1) | 1U; } else { root = root << 1; } }
  { pair = (uint32_t)((radicand >> (36)) & 3ULL); remainder = (remainder << 2) | pair; trial = (root << 2) | 1U; if (remainder >= trial) { remainder = remainder - trial; root = (root << 1) | 1U; } else { root = root << 1; } }
  { pair = (uint32_t)((radicand >> (34)) & 3ULL); remainder = (remainder << 2) | pair; trial = (root << 2) | 1U; if (remainder >= trial) { remainder = remainder - trial; root = (root << 1) | 1U; } else { root = root << 1; } }
  { pair = (uint32_t)((radicand >> (32)) & 3ULL); remainder = (remainder << 2) | pair; trial = (root << 2) | 1U; if (remainder >= trial) { remainder = remainder - trial; root = (root << 1) | 1U; } else { root = root << 1; } }
  { pair = (uint32_t)((radicand >> (30)) & 3ULL); remainder = (remainder << 2) | pair; trial = (root << 2) | 1U; if (remainder >= trial) { remainder = remainder - trial; root = (root << 1) | 1U; } else { root = root << 1; } }
  { pair = (uint32_t)((radicand >> (28)) & 3ULL); remainder = (remainder << 2) | pair; trial = (root << 2) | 1U; if (remainder >= trial) { remainder = remainder - trial; root = (root << 1) | 1U; } else { root = root << 1; } }
  { pair = (uint32_t)((radicand >> (26)) & 3ULL); remainder = (remainder << 2) | pair; trial = (root << 2) | 1U; if (remainder >= trial) { remainder = remainder - trial; root = (root << 1) | 1U; } else { root = root << 1; } }
  { pair = (uint32_t)((radicand >> (24)) & 3ULL); remainder = (remainder << 2) | pair; trial = (root << 2) | 1U; if (remainder >= trial) { remainder = remainder - trial; root = (root << 1) | 1U; } else { root = root << 1; } }
  { pair = (uint32_t)((radicand >> (22)) & 3ULL); remainder = (remainder << 2) | pair; trial = (root << 2) | 1U; if (remainder >= trial) { remainder = remainder - trial; root = (root << 1) | 1U; } else { root = root << 1; } }
  { pair = (uint32_t)((radicand >> (20)) & 3ULL); remainder = (remainder << 2) | pair; trial = (root << 2) | 1U; if (remainder >= trial) { remainder = remainder - trial; root = (root << 1) | 1U; } else { root = root << 1; } }
  { pair = (uint32_t)((radicand >> (18)) & 3ULL); remainder = (remainder << 2) | pair; trial = (root << 2) | 1U; if (remainder >= trial) { remainder = remainder - trial; root = (root << 1) | 1U; } else { root = root << 1; } }
  { pair = (uint32_t)((radicand >> (16)) & 3ULL); remainder = (remainder << 2) | pair; trial = (root << 2) | 1U; if (remainder >= trial) { remainder = remainder - trial; root = (root << 1) | 1U; } else { root = root << 1; } }
  { pair = (uint32_t)((radicand >> (14)) & 3ULL); remainder = (remainder << 2) | pair; trial = (root << 2) | 1U; if (remainder >= trial) { remainder = remainder - trial; root = (root << 1) | 1U; } else { root = root << 1; } }
  { pair = (uint32_t)((radicand >> (12)) & 3ULL); remainder = (remainder << 2) | pair; trial = (root << 2) | 1U; if (remainder >= trial) { remainder = remainder - trial; root = (root << 1) | 1U; } else { root = root << 1; } }
  { pair = (uint32_t)((radicand >> (10)) & 3ULL); remainder = (remainder << 2) | pair; trial = (root << 2) | 1U; if (remainder >= trial) { remainder = remainder - trial; root = (root << 1) | 1U; } else { root = root << 1; } }
  { pair = (uint32_t)((radicand >> (8)) & 3ULL); remainder = (remainder << 2) | pair; trial = (root << 2) | 1U; if (remainder >= trial) { remainder = remainder - trial; root = (root << 1) | 1U; } else { root = root << 1; } }
  { pair = (uint32_t)((radicand >> (6)) & 3ULL); remainder = (remainder << 2) | pair; trial = (root << 2) | 1U; if (remainder >= trial) { remainder = remainder - trial; root = (root << 1) | 1U; } else { root = root << 1; } }
  { pair = (uint32_t)((radicand >> (4)) & 3ULL); remainder = (remainder << 2) | pair; trial = (root << 2) | 1U; if (remainder >= trial) { remainder = remainder - trial; root = (root << 1) | 1U; } else { root = root << 1; } }
  { pair = (uint32_t)((radicand >> (2)) & 3ULL); remainder = (remainder << 2) | pair; trial = (root << 2) | 1U; if (remainder >= trial) { remainder = remainder - trial; root = (root << 1) | 1U; } else { root = root << 1; } }
  { pair = (uint32_t)((radicand >> (0)) & 3ULL); remainder = (remainder << 2) | pair; trial = (root << 2) | 1U; if (remainder >= trial) { remainder = remainder - trial; root = (root << 1) | 1U; } else { root = root << 1; } }
  if (remainder > root) {
    root = root + 1U;
  }
  result_exponent = exponent / 2 + 127;
  if (root == 0x01000000U) {
    root = root >> 1;
    result_exponent = result_exponent + 1;
  }
  view.u = ((uint32_t)result_exponent << 23) | (root & 0x007fffffU);
  return view.f;
}
# 23 "/home/yangfp/five/paparazzi/models/float_quat_tilt_twist/prepare/source/float_quat_tilt_twist.c" 2


static inline float float_quat_norm(const struct FloatQuat *q)
{
  return five_sqrtf(((q->qi)*(q->qi)) + ((q->qx)*(q->qx)) + ((q->qy)*(q->qy)) + ((q->qz)*(q->qz)));
}

static inline void float_quat_normalize(struct FloatQuat *q)
{
  float qnorm = float_quat_norm(q);
  if (qnorm > 0x1p-126F) {
    q->qi = q->qi / qnorm;
    q->qx = q->qx / qnorm;
    q->qy = q->qy / qnorm;
    q->qz = q->qz / qnorm;
  }
}

void float_quat_inv_comp(struct FloatQuat *b2c, const struct FloatQuat *a2b, const struct FloatQuat *a2c)
{
  b2c->qi = a2b->qi * a2c->qi + a2b->qx * a2c->qx + a2b->qy * a2c->qy + a2b->qz * a2c->qz;
  b2c->qx = a2b->qi * a2c->qx - a2b->qx * a2c->qi - a2b->qy * a2c->qz + a2b->qz * a2c->qy;
  b2c->qy = a2b->qi * a2c->qy + a2b->qx * a2c->qz - a2b->qy * a2c->qi - a2b->qz * a2c->qx;
  b2c->qz = a2b->qi * a2c->qz - a2b->qx * a2c->qy + a2b->qy * a2c->qx - a2b->qz * a2c->qi;
}

static inline void float_quat_wrap_shortest(struct FloatQuat *q)
{
  if (q->qi < 0.) {
    { (*q).qi = -(*q).qi; (*q).qx = -(*q).qx; (*q).qy = -(*q).qy; (*q).qz = -(*q).qz; };
  }
}

void float_quat_inv_comp_norm_shortest(struct FloatQuat *b2c, const struct FloatQuat *a2b, const struct FloatQuat *a2c)
{
  float_quat_inv_comp(b2c, a2b, a2c);
  float_quat_wrap_shortest(b2c);
  float_quat_normalize(b2c);
}

static inline void float_quat_invert(struct FloatQuat *qo, const struct FloatQuat *qi)
{
  { (*qo).qi = (*qi).qi; (*qo).qx = -(*qi).qx; (*qo).qy = -(*qi).qy; (*qo).qz = -(*qi).qz; };
}

void float_quat_vmult(struct FloatVect3 *v_out, const struct FloatQuat *q, const struct FloatVect3 *v_in)
{
  const float qi2_M1_2 = q->qi * q->qi - 0.5;
  const float qiqx = q->qi * q->qx;
  const float qiqy = q->qi * q->qy;
  const float qiqz = q->qi * q->qz;
  float m01 = q->qx * q->qy;
  float m02 = q->qx * q->qz;
  float m12 = q->qy * q->qz;

  const float m00 = qi2_M1_2 + q->qx * q->qx;
  const float m10 = m01 - qiqz;
  const float m20 = m02 + qiqy;
  const float m21 = m12 - qiqx;
  m01 += qiqz;
  m02 -= qiqy;
  m12 += qiqx;
  const float m11 = qi2_M1_2 + q->qy * q->qy;
  const float m22 = qi2_M1_2 + q->qz * q->qz;
  v_out->x = 2 * (m00 * v_in->x + m01 * v_in->y + m02 * v_in->z);
  v_out->y = 2 * (m10 * v_in->x + m11 * v_in->y + m12 * v_in->z);
  v_out->z = 2 * (m20 * v_in->x + m21 * v_in->y + m22 * v_in->z);
}

void float_quat_tilt_twist(struct FloatQuat *tilt, struct FloatQuat *twist, const struct FloatQuat *quat)
{
  struct FloatVect3 z = {0., 0., 1.};
  struct FloatVect3 z_rot;


  struct FloatQuat qinv;
  float_quat_invert(&qinv, quat);
  float_quat_vmult(&z_rot, &qinv, &z);


  struct FloatVect3 axis;
  { (axis).x = (z).y*(z_rot).z - (z).z*(z_rot).y; (axis).y = (z).z*(z_rot).x - (z).x*(z_rot).z; (axis).z = (z).x*(z_rot).y - (z).y*(z_rot).x; };

  tilt->qi = 1 + z_rot.z;
  tilt->qx = axis.x;
  tilt->qy = axis.y;
  tilt->qz = axis.z;

  float_quat_normalize(tilt);


  float_quat_inv_comp_norm_shortest(twist, tilt, quat);
}
