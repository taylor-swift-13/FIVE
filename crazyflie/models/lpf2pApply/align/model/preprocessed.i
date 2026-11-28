# 0 "/home/yangfp/five/crazyflie/models/lpf2pApply/prepare/source/lpf2pApply.c"
# 0 "<built-in>"
# 0 "<command-line>"
# 1 "/usr/include/stdc-predef.h" 1 3 4
# 0 "<command-line>" 2
# 1 "/home/yangfp/five/crazyflie/models/lpf2pApply/prepare/source/lpf2pApply.c"
# 27 "/home/yangfp/five/crazyflie/models/lpf2pApply/prepare/source/lpf2pApply.c"
# 1 "/home/yangfp/five/crazyflie/models/lpf2pApply/prepare/source/filter.h" 1
# 28 "/home/yangfp/five/crazyflie/models/lpf2pApply/prepare/source/filter.h"
typedef struct {
  float a1;
  float a2;
  float b0;
  float b1;
  float b2;
  float delay_element_1;
  float delay_element_2;
} lpf2pData;
float lpf2pApply(lpf2pData*, float);
# 28 "/home/yangfp/five/crazyflie/models/lpf2pApply/prepare/source/lpf2pApply.c" 2
# 1 "/home/yangfp/five/crazyflie/models/lpf2pApply/prepare/source/math.h" 1





static __inline unsigned __FLOAT_BITS(float __f)
{
 union {float __f; unsigned __i;} __u;
 __u.__f = __f;
 return __u.__i;
}
# 29 "/home/yangfp/five/crazyflie/models/lpf2pApply/prepare/source/lpf2pApply.c" 2

float lpf2pApply(lpf2pData* lpfData, float sample)
{
  float delay_element_0 = sample - lpfData->delay_element_1 * lpfData->a1 - lpfData->delay_element_2 * lpfData->a2;
  if (!((__FLOAT_BITS(delay_element_0) & 0x7fffffff) < 0x7f800000)) {

    delay_element_0 = sample;
  }

  float output = delay_element_0 * lpfData->b0 + lpfData->delay_element_1 * lpfData->b1 + lpfData->delay_element_2 * lpfData->b2;

  lpfData->delay_element_2 = lpfData->delay_element_1;
  lpfData->delay_element_1 = delay_element_0;
  return output;
}
