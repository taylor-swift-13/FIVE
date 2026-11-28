# 0 "/home/yangfp/five/crazyflie/models/pidUpdate/prepare/source/pidUpdate.c"
# 0 "<built-in>"
# 0 "<command-line>"
# 1 "/usr/include/stdc-predef.h" 1 3 4
# 0 "<command-line>" 2
# 1 "/home/yangfp/five/crazyflie/models/pidUpdate/prepare/source/pidUpdate.c"
# 28 "/home/yangfp/five/crazyflie/models/pidUpdate/prepare/source/pidUpdate.c"
# 1 "/home/yangfp/five/crazyflie/models/pidUpdate/prepare/source/pid.h" 1
# 30 "/home/yangfp/five/crazyflie/models/pidUpdate/prepare/source/pid.h"
# 1 "/home/yangfp/.opam/five/bin/../share/../lib/compcert/include/stdbool.h" 1
# 31 "/home/yangfp/five/crazyflie/models/pidUpdate/prepare/source/pid.h" 2
# 1 "/home/yangfp/five/crazyflie/models/pidUpdate/prepare/source/filter.h" 1
# 30 "/home/yangfp/five/crazyflie/models/pidUpdate/prepare/source/filter.h"
typedef struct {
  float a1;
  float a2;
  float b0;
  float b1;
  float b2;
  float delay_element_1;
  float delay_element_2;
} lpf2pData;
float lpf2pApply(lpf2pData*,float);
# 32 "/home/yangfp/five/crazyflie/models/pidUpdate/prepare/source/pid.h" 2
typedef struct
{
  float desired;
  float error;
  float prevMeasured;
  float integ;
  float deriv;
  float kp;
  float ki;
  float kd;
  float kff;
  float outP;
  float outI;
  float outD;
  float outFF;
  float iLimit;
  float outputLimit;
  float dt;
  lpf2pData dFilter;
  _Bool enableDFilter;
} PidObject;
float pidUpdate(PidObject*,const float,const _Bool);
# 29 "/home/yangfp/five/crazyflie/models/pidUpdate/prepare/source/pidUpdate.c" 2
# 1 "/home/yangfp/five/crazyflie/models/pidUpdate/prepare/source/num.h" 1
# 28 "/home/yangfp/five/crazyflie/models/pidUpdate/prepare/source/num.h"
float constrain(float value,const float minVal,const float maxVal);
# 30 "/home/yangfp/five/crazyflie/models/pidUpdate/prepare/source/pidUpdate.c" 2
# 1 "/home/yangfp/five/crazyflie/models/pidUpdate/prepare/source/math.h" 1





int __fpclassifyl(long double);
int __signbitl(long double);
static __inline unsigned __FLOAT_BITS(float __f)
{
 union {float __f; unsigned __i;} __u;
 __u.__f = __f;
 return __u.__i;
}
static __inline unsigned long long __DOUBLE_BITS(double __f)
{
 union {double __f; unsigned long long __i;} __u;
 __u.__f = __f;
 return __u.__i;
}
# 35 "/home/yangfp/five/crazyflie/models/pidUpdate/prepare/source/math.h"
float fminf(float,float);
float fmaxf(float,float);
# 31 "/home/yangfp/five/crazyflie/models/pidUpdate/prepare/source/pidUpdate.c" 2
# 1 "/home/yangfp/.opam/five/bin/../share/../lib/compcert/include/float.h" 1
# 32 "/home/yangfp/five/crazyflie/models/pidUpdate/prepare/source/pidUpdate.c" 2
# 1 "/home/yangfp/five/crazyflie/models/pidUpdate/prepare/source/autoconf.h" 1
# 33 "/home/yangfp/five/crazyflie/models/pidUpdate/prepare/source/pidUpdate.c" 2

float pidUpdate(PidObject* pid, const float measured, const _Bool isYawAngle)
{
  float output = 0.0f;

  pid->error = pid->desired - measured;

  if (isYawAngle){
    if (pid->error > 180.0f){
      pid->error -= 360.0f;
    } else if (pid->error < -180.0f){
      pid->error += 360.0f;
    }
  }

  pid->outP = pid->kp * pid->error;
  output += pid->outP;
# 58 "/home/yangfp/five/crazyflie/models/pidUpdate/prepare/source/pidUpdate.c"
  float delta = -(measured - pid->prevMeasured);


  if (isYawAngle){
    if (delta > 180.0f){
      delta -= 360.0f;
    } else if (delta < -180.0f){
      delta += 360.0f;
    }
  }




    if (pid->enableDFilter){
      pid->deriv = lpf2pApply(&pid->dFilter, delta / pid->dt);
    } else {
      pid->deriv = delta / pid->dt;
    }

  if (( sizeof(pid->deriv) == sizeof(float) ? (__FLOAT_BITS(pid->deriv) & 0x7fffffff) > 0x7f800000 : sizeof(pid->deriv) == sizeof(double) ? (__DOUBLE_BITS(pid->deriv) & -1ULL>>1) > 0x7ffULL<<52 : __fpclassifyl(pid->deriv) == 0)) {
    pid->deriv = 0;
  }
  pid->outD = pid->kd * pid->deriv;
  output += pid->outD;

  pid->integ += pid->error * pid->dt;


  if(pid->iLimit != 0)
  {
    pid->integ = constrain(pid->integ, -pid->iLimit, pid->iLimit);
  }

  pid->outI = pid->ki * pid->integ;
  output += pid->outI;

  pid->outFF = pid->kff * pid->desired;
  output += pid->outFF;
# 113 "/home/yangfp/five/crazyflie/models/pidUpdate/prepare/source/pidUpdate.c"
  if(pid->outputLimit != 0)
  {
    output = constrain(output, -pid->outputLimit, pid->outputLimit);
  }

  pid->prevMeasured = measured;

  return output;
}

float lpf2pApply(lpf2pData* lpfData, float sample)
{
  float delay_element_0 = sample - lpfData->delay_element_1 * lpfData->a1 - lpfData->delay_element_2 * lpfData->a2;
  if (!( sizeof(delay_element_0) == sizeof(float) ? (__FLOAT_BITS(delay_element_0) & 0x7fffffff) < 0x7f800000 : sizeof(delay_element_0) == sizeof(double) ? (__DOUBLE_BITS(delay_element_0) & -1ULL>>1) < 0x7ffULL<<52 : __fpclassifyl(delay_element_0) > 1)) {

    delay_element_0 = sample;
  }

  float output = delay_element_0 * lpfData->b0 + lpfData->delay_element_1 * lpfData->b1 + lpfData->delay_element_2 * lpfData->b2;

  lpfData->delay_element_2 = lpfData->delay_element_1;
  lpfData->delay_element_1 = delay_element_0;
  return output;
}

float constrain(float value, const float minVal, const float maxVal)
{
  return fminf(maxVal, fmaxf(minVal,value));
}



float fmaxf(float x, float y)
{
 if (( sizeof(x) == sizeof(float) ? (__FLOAT_BITS(x) & 0x7fffffff) > 0x7f800000 : sizeof(x) == sizeof(double) ? (__DOUBLE_BITS(x) & -1ULL>>1) > 0x7ffULL<<52 : __fpclassifyl(x) == 0))
  return y;
 if (( sizeof(y) == sizeof(float) ? (__FLOAT_BITS(y) & 0x7fffffff) > 0x7f800000 : sizeof(y) == sizeof(double) ? (__DOUBLE_BITS(y) & -1ULL>>1) > 0x7ffULL<<52 : __fpclassifyl(y) == 0))
  return x;

 if (( sizeof(x) == sizeof(float) ? (int)(__FLOAT_BITS(x)>>31) : sizeof(x) == sizeof(double) ? (int)(__DOUBLE_BITS(x)>>63) : __signbitl(x) ) != ( sizeof(y) == sizeof(float) ? (int)(__FLOAT_BITS(y)>>31) : sizeof(y) == sizeof(double) ? (int)(__DOUBLE_BITS(y)>>63) : __signbitl(y) ))
  return ( sizeof(x) == sizeof(float) ? (int)(__FLOAT_BITS(x)>>31) : sizeof(x) == sizeof(double) ? (int)(__DOUBLE_BITS(x)>>63) : __signbitl(x) ) ? y : x;
 return x < y ? y : x;
}



float fminf(float x, float y)
{
 if (( sizeof(x) == sizeof(float) ? (__FLOAT_BITS(x) & 0x7fffffff) > 0x7f800000 : sizeof(x) == sizeof(double) ? (__DOUBLE_BITS(x) & -1ULL>>1) > 0x7ffULL<<52 : __fpclassifyl(x) == 0))
  return y;
 if (( sizeof(y) == sizeof(float) ? (__FLOAT_BITS(y) & 0x7fffffff) > 0x7f800000 : sizeof(y) == sizeof(double) ? (__DOUBLE_BITS(y) & -1ULL>>1) > 0x7ffULL<<52 : __fpclassifyl(y) == 0))
  return x;

 if (( sizeof(x) == sizeof(float) ? (int)(__FLOAT_BITS(x)>>31) : sizeof(x) == sizeof(double) ? (int)(__DOUBLE_BITS(x)>>63) : __signbitl(x) ) != ( sizeof(y) == sizeof(float) ? (int)(__FLOAT_BITS(y)>>31) : sizeof(y) == sizeof(double) ? (int)(__DOUBLE_BITS(y)>>63) : __signbitl(y) ))
  return ( sizeof(x) == sizeof(float) ? (int)(__FLOAT_BITS(x)>>31) : sizeof(x) == sizeof(double) ? (int)(__DOUBLE_BITS(x)>>63) : __signbitl(x) ) ? x : y;
 return x < y ? x : y;
}
