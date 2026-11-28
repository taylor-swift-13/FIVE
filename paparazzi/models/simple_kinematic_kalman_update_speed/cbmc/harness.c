#include "../prepare/source/kalman_types.h"
#include <stdint.h>
#include <string.h>
#ifndef __CPROVER__
#include <stdio.h>
#include <fenv.h>
#endif
extern void simple_kinematic_kalman_init(struct SimpleKinematicKalman *,float,float,float,float,float);
extern void simple_kinematic_kalman_update_speed(struct SimpleKinematicKalman *,struct FloatVect3,uint8_t);
static uint32_t bits(float x) { uint32_t u; memcpy(&u,&x,sizeof u); return u; }
int main(void) {
#ifndef __CPROVER__
  if (fesetround(FE_TONEAREST)) return 2;
#endif
  struct SimpleKinematicKalman k;
  simple_kinematic_kalman_init(&k,1.f,4.f,0.f,1.f,0x1p-7f);
  struct FloatVect3 measured={1.f,0.f,0.f};
  simple_kinematic_kalman_update_speed(&k,measured,SIMPLE_KINEMATIC_KALMAN_SPEED_3D);
#ifdef __CPROVER__
  __CPROVER_assert(k.state[1]>=0.f && k.state[1]<=1.f,"Posterior speed between zero prior and unit observation");
  __CPROVER_assert(k.P[1][1]>=0.f,"Posterior speed variance nonnegative");
  __CPROVER_assert(bits(k.state[1])==0x40000000u,"Witness actual speed bits equal two");
  __CPROVER_assert(bits(k.P[1][1])==0xc0800000u,"Witness actual variance bits equal minus four");
#else
  printf("{\"speed\":%.9g,\"speed_bits\":\"%08x\",\"variance\":%.9g,\"variance_bits\":\"%08x\",\"standard_real_speed\":\"4/5\",\"standard_real_variance\":\"4/5\"}\n",(double)k.state[1],bits(k.state[1]),(double)k.P[1][1],bits(k.P[1][1]));
#endif
  return 0;
}
