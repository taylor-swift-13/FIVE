# 0 "/home/yangfp/five/paparazzi/models/float_quat_derivative_lagrange/prepare/source/float_quat_derivative_lagrange.c"
# 0 "<built-in>"
# 0 "<command-line>"
# 1 "/usr/include/stdc-predef.h" 1 3 4
# 0 "<command-line>" 2
# 1 "/home/yangfp/five/paparazzi/models/float_quat_derivative_lagrange/prepare/source/float_quat_derivative_lagrange.c"
# 21 "/home/yangfp/five/paparazzi/models/float_quat_derivative_lagrange/prepare/source/float_quat_derivative_lagrange.c"
# 1 "/home/yangfp/five/paparazzi/models/float_quat_derivative_lagrange/prepare/source/quat_types.h" 1
# 24 "/home/yangfp/five/paparazzi/models/float_quat_derivative_lagrange/prepare/source/quat_types.h"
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
# 22 "/home/yangfp/five/paparazzi/models/float_quat_derivative_lagrange/prepare/source/float_quat_derivative_lagrange.c" 2
# 1 "/home/yangfp/five/paparazzi/models/float_quat_derivative_lagrange/prepare/source/five_sqrtf.c" 1
# 13 "/home/yangfp/five/paparazzi/models/float_quat_derivative_lagrange/prepare/source/five_sqrtf.c"
# 1 "/home/yangfp/five/paparazzi/models/float_quat_derivative_lagrange/prepare/source/stdint.h" 1





typedef unsigned int uint32_t;
typedef unsigned long uint64_t;
# 14 "/home/yangfp/five/paparazzi/models/float_quat_derivative_lagrange/prepare/source/five_sqrtf.c" 2

union FiveSqrtBits { float f; uint32_t u; };
# 38 "/home/yangfp/five/paparazzi/models/float_quat_derivative_lagrange/prepare/source/five_sqrtf.c"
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
# 23 "/home/yangfp/five/paparazzi/models/float_quat_derivative_lagrange/prepare/source/float_quat_derivative_lagrange.c" 2


static inline float float_quat_norm(const struct FloatQuat *q)
{
  return five_sqrtf(((q->qi)*(q->qi)) + ((q->qx)*(q->qx)) + ((q->qy)*(q->qy)) + ((q->qz)*(q->qz)));
}

void float_quat_derivative_lagrange(struct FloatQuat *qd, const struct FloatRates *r, const struct FloatQuat *q)
{
  const float K_LAGRANGE = 1.;
  const float c = K_LAGRANGE * (1 - float_quat_norm(q)) / -0.5;
  qd->qi = -0.5 * (c * q->qi + r->p * q->qx + r->q * q->qy + r->r * q->qz);
  qd->qx = -0.5 * (-r->p * q->qi + c * q->qx - r->r * q->qy + r->q * q->qz);
  qd->qy = -0.5 * (-r->q * q->qi + r->r * q->qx + c * q->qy - r->p * q->qz);
  qd->qz = -0.5 * (-r->r * q->qi - r->q * q->qx + r->p * q->qy + c * q->qz);
}
