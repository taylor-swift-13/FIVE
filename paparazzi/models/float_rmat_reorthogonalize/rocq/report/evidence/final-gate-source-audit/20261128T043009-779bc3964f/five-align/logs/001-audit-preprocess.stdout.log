# 0 "/home/yangfp/five/paparazzi/models/float_rmat_reorthogonalize/prepare/source/float_rmat_reorthogonalize.c"
# 0 "<built-in>"
# 0 "<command-line>"
# 1 "/usr/include/stdc-predef.h" 1 3 4
# 0 "<command-line>" 2
# 1 "/home/yangfp/five/paparazzi/models/float_rmat_reorthogonalize/prepare/source/float_rmat_reorthogonalize.c"
# 20 "/home/yangfp/five/paparazzi/models/float_rmat_reorthogonalize/prepare/source/float_rmat_reorthogonalize.c"
# 1 "/home/yangfp/five/paparazzi/models/float_rmat_reorthogonalize/prepare/source/matrix_types.h" 1
# 22 "/home/yangfp/five/paparazzi/models/float_rmat_reorthogonalize/prepare/source/matrix_types.h"
struct FloatVect3 {
  float x;
  float y;
  float z;
};

struct FloatRMat {
  float m[3 * 3];
};
# 21 "/home/yangfp/five/paparazzi/models/float_rmat_reorthogonalize/prepare/source/float_rmat_reorthogonalize.c" 2
# 1 "/home/yangfp/five/paparazzi/models/float_rmat_reorthogonalize/prepare/source/five_sqrtf.c" 1
# 13 "/home/yangfp/five/paparazzi/models/float_rmat_reorthogonalize/prepare/source/five_sqrtf.c"
# 1 "/home/yangfp/five/paparazzi/models/float_rmat_reorthogonalize/prepare/source/stdint.h" 1





typedef unsigned int uint32_t;
typedef unsigned long uint64_t;
# 14 "/home/yangfp/five/paparazzi/models/float_rmat_reorthogonalize/prepare/source/five_sqrtf.c" 2

union FiveSqrtBits { float f; uint32_t u; };
# 38 "/home/yangfp/five/paparazzi/models/float_rmat_reorthogonalize/prepare/source/five_sqrtf.c"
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
# 22 "/home/yangfp/five/paparazzi/models/float_rmat_reorthogonalize/prepare/source/float_rmat_reorthogonalize.c" 2

static inline float renorm_factor(float n)
{
  if (n < 1.5625f && n > 0.64f) {
    return .5 * (3 - n);
  } else if (n < 100.0f && n > 0.01f) {
    return 1. / five_sqrtf(n);
  } else {
    return 0.;
  }
}

float float_rmat_reorthogonalize(struct FloatRMat *rm)
{
  const struct FloatVect3 r0 = {((*rm).m[(0)*3+(0)]),
    ((*rm).m[(0)*3+(1)]),
    ((*rm).m[(0)*3+(2)])
  };
  const struct FloatVect3 r1 = {((*rm).m[(1)*3+(0)]),
    ((*rm).m[(1)*3+(1)]),
    ((*rm).m[(1)*3+(2)])
  };
  float _err = -0.5 * ((r0).x*(r1).x + (r0).y*(r1).y + (r0).z*(r1).z);
  struct FloatVect3 r0_t;
  { (r0_t).x = (r0).x + (_err)*(r1).x; (r0_t).y = (r0).y + (_err)*(r1).y; (r0_t).z = (r0).z + (_err)*(r1).z; };
  struct FloatVect3 r1_t;
  { (r1_t).x = (r1).x + (_err)*(r0).x; (r1_t).y = (r1).y + (_err)*(r0).y; (r1_t).z = (r1).z + (_err)*(r0).z; };
  struct FloatVect3 r2_t;
  { (r2_t).x = (r0_t).y*(r1_t).z - (r0_t).z*(r1_t).y; (r2_t).y = (r0_t).z*(r1_t).x - (r0_t).x*(r1_t).z; (r2_t).z = (r0_t).x*(r1_t).y - (r0_t).y*(r1_t).x; };
  float s = renorm_factor(((r0_t).x*(r0_t).x + (r0_t).y*(r0_t).y + (r0_t).z*(r0_t).z));
  { (((*rm)).m[(0)*3+(0)]) = (r0_t).x * (s); (((*rm)).m[(0)*3+(1)]) = (r0_t).y * (s); (((*rm)).m[(0)*3+(2)]) = (r0_t).z * (s); };
  s = renorm_factor(((r1_t).x*(r1_t).x + (r1_t).y*(r1_t).y + (r1_t).z*(r1_t).z));
  { (((*rm)).m[(1)*3+(0)]) = (r1_t).x * (s); (((*rm)).m[(1)*3+(1)]) = (r1_t).y * (s); (((*rm)).m[(1)*3+(2)]) = (r1_t).z * (s); };
  s = renorm_factor(((r2_t).x*(r2_t).x + (r2_t).y*(r2_t).y + (r2_t).z*(r2_t).z));
  { (((*rm)).m[(2)*3+(0)]) = (r2_t).x * (s); (((*rm)).m[(2)*3+(1)]) = (r2_t).y * (s); (((*rm)).m[(2)*3+(2)]) = (r2_t).z * (s); };

  return _err;
}
