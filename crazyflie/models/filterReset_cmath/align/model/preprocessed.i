# 0 "/home/yangfp/five/crazyflie/models/filterReset_cmath/prepare/source/filterReset.c"
# 0 "<built-in>"
# 0 "<command-line>"
# 1 "/usr/include/stdc-predef.h" 1 3 4
# 0 "<command-line>" 2
# 1 "/home/yangfp/five/crazyflie/models/filterReset_cmath/prepare/source/filterReset.c"
# 28 "/home/yangfp/five/crazyflie/models/filterReset_cmath/prepare/source/filterReset.c"
# 1 "/home/yangfp/five/crazyflie/models/filterReset_cmath/prepare/source/pid.h" 1
# 30 "/home/yangfp/five/crazyflie/models/filterReset_cmath/prepare/source/pid.h"
# 1 "/home/yangfp/.opam/five/bin/../share/../lib/compcert/include/stdbool.h" 1
# 31 "/home/yangfp/five/crazyflie/models/filterReset_cmath/prepare/source/pid.h" 2
# 1 "/home/yangfp/five/crazyflie/models/filterReset_cmath/prepare/source/filter.h" 1
# 30 "/home/yangfp/five/crazyflie/models/filterReset_cmath/prepare/source/filter.h"
typedef struct {
  float a1;
  float a2;
  float b0;
  float b1;
  float b2;
  float delay_element_1;
  float delay_element_2;
} lpf2pData;
# 32 "/home/yangfp/five/crazyflie/models/filterReset_cmath/prepare/source/pid.h" 2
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
void filterReset(PidObject*,const float,const float,_Bool);
# 29 "/home/yangfp/five/crazyflie/models/filterReset_cmath/prepare/source/filterReset.c" 2
# 1 "/home/yangfp/.opam/five/bin/../share/../lib/compcert/include/stddef.h" 1
# 67 "/home/yangfp/.opam/five/bin/../share/../lib/compcert/include/stddef.h"
typedef unsigned long size_t;
# 76 "/home/yangfp/.opam/five/bin/../share/../lib/compcert/include/stddef.h"
typedef signed long ptrdiff_t;
# 98 "/home/yangfp/.opam/five/bin/../share/../lib/compcert/include/stddef.h"
typedef int wchar_t;
# 122 "/home/yangfp/.opam/five/bin/../share/../lib/compcert/include/stddef.h"
typedef long long max_align_t;
# 30 "/home/yangfp/five/crazyflie/models/filterReset_cmath/prepare/source/filterReset.c" 2
# 1 "/home/yangfp/five/crazyflie/models/filterReset_cmath/prepare/source/physicalConstants.h" 1
# 26 "/home/yangfp/five/crazyflie/models/filterReset_cmath/prepare/source/physicalConstants.h"
       
# 31 "/home/yangfp/five/crazyflie/models/filterReset_cmath/prepare/source/filterReset.c" 2

# 1 "/home/yangfp/five/crazyflie/models/filterReset_cmath/prepare/source/five_trig.h" 1
# 33 "/home/yangfp/five/crazyflie/models/filterReset_cmath/prepare/source/filterReset.c" 2
void lpf2pSetCutoffFreq(lpf2pData*,float,float);

void lpf2pInit(lpf2pData* lpfData, float sample_freq, float cutoff_freq)
{
  if (lpfData == ((void *) 0) || cutoff_freq <= 0.0f) {
    return;
  }

  lpf2pSetCutoffFreq(lpfData, sample_freq, cutoff_freq);
}

void lpf2pSetCutoffFreq(lpf2pData* lpfData, float sample_freq, float cutoff_freq)
{
  float fr = sample_freq/cutoff_freq;
  float ohm = (((3.14159265358979323846f)/fr) + (((3.14159265358979323846f)/fr)*(((3.14159265358979323846f)/fr)*((3.14159265358979323846f)/fr)))*(0x1.5555560000000p-2f + (((3.14159265358979323846f)/fr)*((3.14159265358979323846f)/fr))*(0x1.1111120000000p-3f + (((3.14159265358979323846f)/fr)*((3.14159265358979323846f)/fr))*(0x1.ba1ba20000000p-5f + (((3.14159265358979323846f)/fr)*((3.14159265358979323846f)/fr))*0x1.664f480000000p-6f))));
  float c = 1.0f+2.0f*(1.0f + (((3.14159265358979323846f)/4.0f)*((3.14159265358979323846f)/4.0f))*(-0x1.0000000000000p-1f + (((3.14159265358979323846f)/4.0f)*((3.14159265358979323846f)/4.0f))*(0x1.5555560000000p-5f + (((3.14159265358979323846f)/4.0f)*((3.14159265358979323846f)/4.0f))*(-0x1.6c16c20000000p-10f + (((3.14159265358979323846f)/4.0f)*((3.14159265358979323846f)/4.0f))*(0x1.a01a020000000p-16f + (((3.14159265358979323846f)/4.0f)*((3.14159265358979323846f)/4.0f))*-0x1.27e4fc0000000p-22f)))))*ohm+ohm*ohm;
  lpfData->b0 = ohm*ohm/c;
  lpfData->b1 = 2.0f*lpfData->b0;
  lpfData->b2 = lpfData->b0;
  lpfData->a1 = 2.0f*(ohm*ohm-1.0f)/c;
  lpfData->a2 = (1.0f-2.0f*(1.0f + (((3.14159265358979323846f)/4.0f)*((3.14159265358979323846f)/4.0f))*(-0x1.0000000000000p-1f + (((3.14159265358979323846f)/4.0f)*((3.14159265358979323846f)/4.0f))*(0x1.5555560000000p-5f + (((3.14159265358979323846f)/4.0f)*((3.14159265358979323846f)/4.0f))*(-0x1.6c16c20000000p-10f + (((3.14159265358979323846f)/4.0f)*((3.14159265358979323846f)/4.0f))*(0x1.a01a020000000p-16f + (((3.14159265358979323846f)/4.0f)*((3.14159265358979323846f)/4.0f))*-0x1.27e4fc0000000p-22f)))))*ohm+ohm*ohm)/c;
  lpfData->delay_element_1 = 0.0f;
  lpfData->delay_element_2 = 0.0f;
}

void filterReset(PidObject* pid, const float samplingRate, const float cutoffFreq, _Bool enableDFilter) {
  pid->enableDFilter = enableDFilter;
  if (pid->enableDFilter)
  {
    lpf2pInit(&pid->dFilter, samplingRate, cutoffFreq);
  }
}
