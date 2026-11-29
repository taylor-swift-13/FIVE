# 0 "/home/yangfp/five/paparazzi/models/float_quat_of_rmat/prepare/source/float_quat_of_rmat.c"
# 0 "<built-in>"
# 0 "<command-line>"
# 1 "/usr/include/stdc-predef.h" 1 3 4
# 0 "<command-line>" 2
# 1 "/home/yangfp/five/paparazzi/models/float_quat_of_rmat/prepare/source/float_quat_of_rmat.c"
# 20 "/home/yangfp/five/paparazzi/models/float_quat_of_rmat/prepare/source/float_quat_of_rmat.c"
# 1 "/home/yangfp/five/paparazzi/models/float_quat_of_rmat/prepare/source/quat_types.h" 1
# 22 "/home/yangfp/five/paparazzi/models/float_quat_of_rmat/prepare/source/quat_types.h"
struct FloatQuat {
  float qi;
  float qx;
  float qy;
  float qz;
};

struct FloatRMat {
  float m[3 * 3];
};
# 21 "/home/yangfp/five/paparazzi/models/float_quat_of_rmat/prepare/source/float_quat_of_rmat.c" 2
# 1 "/home/yangfp/five/paparazzi/models/float_quat_of_rmat/prepare/source/five_sqrtf.c" 1
# 13 "/home/yangfp/five/paparazzi/models/float_quat_of_rmat/prepare/source/five_sqrtf.c"
# 1 "/home/yangfp/five/paparazzi/models/float_quat_of_rmat/prepare/source/stdint.h" 1





typedef unsigned int uint32_t;
typedef unsigned long uint64_t;
# 14 "/home/yangfp/five/paparazzi/models/float_quat_of_rmat/prepare/source/five_sqrtf.c" 2

union FiveSqrtBits { float f; uint32_t u; };
# 38 "/home/yangfp/five/paparazzi/models/float_quat_of_rmat/prepare/source/five_sqrtf.c"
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
# 22 "/home/yangfp/five/paparazzi/models/float_quat_of_rmat/prepare/source/float_quat_of_rmat.c" 2

void float_quat_of_rmat(struct FloatQuat *q, const struct FloatRMat *rm)
{
  const float tr = (((*rm).m[(0)*3+(0)])+((*rm).m[(1)*3+(1)])+((*rm).m[(2)*3+(2)]));
  if (tr > 0) {
    const float two_qi = five_sqrtf(1. + tr);
    const float four_qi = 2. * two_qi;
    q->qi = 0.5 * two_qi;
    q->qx = (((*rm).m[(1)*3+(2)]) - ((*rm).m[(2)*3+(1)])) / four_qi;
    q->qy = (((*rm).m[(2)*3+(0)]) - ((*rm).m[(0)*3+(2)])) / four_qi;
    q->qz = (((*rm).m[(0)*3+(1)]) - ((*rm).m[(1)*3+(0)])) / four_qi;

  } else {
    if (((*rm).m[(0)*3+(0)]) > ((*rm).m[(1)*3+(1)]) &&
        ((*rm).m[(0)*3+(0)]) > ((*rm).m[(2)*3+(2)])) {
      const float two_qx = five_sqrtf(((*rm).m[(0)*3+(0)]) - ((*rm).m[(1)*3+(1)])
                                 - ((*rm).m[(2)*3+(2)]) + 1);
      const float four_qx = 2. * two_qx;
      q->qi = (((*rm).m[(1)*3+(2)]) - ((*rm).m[(2)*3+(1)])) / four_qx;
      q->qx = 0.5 * two_qx;
      q->qy = (((*rm).m[(0)*3+(1)]) + ((*rm).m[(1)*3+(0)])) / four_qx;
      q->qz = (((*rm).m[(2)*3+(0)]) + ((*rm).m[(0)*3+(2)])) / four_qx;

    } else if (((*rm).m[(1)*3+(1)]) > ((*rm).m[(2)*3+(2)])) {
      const float two_qy =
        five_sqrtf(((*rm).m[(1)*3+(1)]) - ((*rm).m[(0)*3+(0)]) - ((*rm).m[(2)*3+(2)]) + 1);
      const float four_qy = 2. * two_qy;
      q->qi = (((*rm).m[(2)*3+(0)]) - ((*rm).m[(0)*3+(2)])) / four_qy;
      q->qx = (((*rm).m[(0)*3+(1)]) + ((*rm).m[(1)*3+(0)])) / four_qy;
      q->qy = 0.5 * two_qy;
      q->qz = (((*rm).m[(1)*3+(2)]) + ((*rm).m[(2)*3+(1)])) / four_qy;

    } else {
      const float two_qz =
        five_sqrtf(((*rm).m[(2)*3+(2)]) - ((*rm).m[(0)*3+(0)]) - ((*rm).m[(1)*3+(1)]) + 1);
      const float four_qz = 2. * two_qz;
      q->qi = (((*rm).m[(0)*3+(1)]) - ((*rm).m[(1)*3+(0)])) / four_qz;
      q->qx = (((*rm).m[(2)*3+(0)]) + ((*rm).m[(0)*3+(2)])) / four_qz;
      q->qy = (((*rm).m[(1)*3+(2)]) + ((*rm).m[(2)*3+(1)])) / four_qz;
      q->qz = 0.5 * two_qz;

    }
  }
}
