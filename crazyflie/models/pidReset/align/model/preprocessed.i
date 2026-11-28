# 0 "/home/yangfp/five/crazyflie/models/pidReset/prepare/source/pidReset.c"
# 0 "<built-in>"
# 0 "<command-line>"
# 1 "/usr/include/stdc-predef.h" 1 3 4
# 0 "<command-line>" 2
# 1 "/home/yangfp/five/crazyflie/models/pidReset/prepare/source/pidReset.c"
# 28 "/home/yangfp/five/crazyflie/models/pidReset/prepare/source/pidReset.c"
# 1 "/home/yangfp/five/crazyflie/models/pidReset/prepare/source/pid.h" 1
# 30 "/home/yangfp/five/crazyflie/models/pidReset/prepare/source/pid.h"
# 1 "/home/yangfp/.opam/five/bin/../share/../lib/compcert/include/stdbool.h" 1
# 31 "/home/yangfp/five/crazyflie/models/pidReset/prepare/source/pid.h" 2
# 1 "/home/yangfp/five/crazyflie/models/pidReset/prepare/source/filter.h" 1
# 30 "/home/yangfp/five/crazyflie/models/pidReset/prepare/source/filter.h"
typedef struct {
  float a1;
  float a2;
  float b0;
  float b1;
  float b2;
  float delay_element_1;
  float delay_element_2;
} lpf2pData;
# 32 "/home/yangfp/five/crazyflie/models/pidReset/prepare/source/pid.h" 2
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
void pidReset(PidObject*,const float);
# 29 "/home/yangfp/five/crazyflie/models/pidReset/prepare/source/pidReset.c" 2

void pidReset(PidObject* pid, const float actual)
{
  pid->error = 0;
  pid->prevMeasured = actual;
  pid->integ = 0;
  pid->deriv = 0;
}
