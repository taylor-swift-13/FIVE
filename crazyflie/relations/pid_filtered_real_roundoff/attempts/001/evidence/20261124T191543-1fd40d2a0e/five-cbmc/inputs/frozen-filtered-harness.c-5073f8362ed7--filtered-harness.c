#include "pid.h"
#include <math.h>
#include <stddef.h>
#include <stdint.h>
float nondet_float(void);
static void bounded(float x,float lo,float hi) { __CPROVER_assume(x>=lo && x<=hi); }
static int mutable_byte(size_t j) {
#define FIELD(f) (j>=offsetof(PidObject,f) && j<offsetof(PidObject,f)+sizeof(float))
 return FIELD(error)||FIELD(prevMeasured)||FIELD(integ)||FIELD(deriv)||FIELD(outP)||FIELD(outI)||FIELD(outD)||FIELD(outFF)||FIELD(dFilter.delay_element_1)||FIELD(dFilter.delay_element_2);
#undef FIELD
}
int main(void) {
 struct { unsigned char left[8]; PidObject p; unsigned char right[8]; } w={0};
 w.p.desired=nondet_float(); bounded(w.p.desired,-16.0f,16.0f);
 w.p.prevMeasured=nondet_float(); bounded(w.p.prevMeasured,-16.0f,16.0f);
 w.p.integ=nondet_float(); bounded(w.p.integ,-64.0f,64.0f);
 w.p.kp=nondet_float();bounded(w.p.kp,-16.0f,16.0f);
 w.p.ki=nondet_float();bounded(w.p.ki,-16.0f,16.0f);
 w.p.kd=nondet_float();bounded(w.p.kd,-16.0f,16.0f);
 w.p.kff=nondet_float();bounded(w.p.kff,-16.0f,16.0f);
 w.p.dt=0.0078125f;w.p.iLimit=64.0f;w.p.outputLimit=256.0f;w.p.enableDFilter=1;
 w.p.dFilter.a1=nondet_float();bounded(w.p.dFilter.a1,-0x1.e3d70ap-1f,-0x1.e147b0p-1f);
 w.p.dFilter.a2=nondet_float();bounded(w.p.dFilter.a2,0x1.53f7d0p-2f,0x1.560418p-2f);
 w.p.dFilter.b0=nondet_float();bounded(w.p.dFilter.b0,0x1.8p-4f,0x1p-3f);
 w.p.dFilter.b1=nondet_float();bounded(w.p.dFilter.b1,0x1.8p-3f,0x1p-2f);
 w.p.dFilter.b2=nondet_float();bounded(w.p.dFilter.b2,0x1.8p-4f,0x1p-3f);
 w.p.dFilter.delay_element_1=nondet_float();bounded(w.p.dFilter.delay_element_1,-0x1p17f,0x1p17f);
 w.p.dFilter.delay_element_2=nondet_float();bounded(w.p.dFilter.delay_element_2,-0x1p17f,0x1p17f);
 float measured=nondet_float();bounded(measured,-16.0f,16.0f);
 unsigned char before[sizeof w];
 for(size_t j=0;j<sizeof w;j++) before[j]=((unsigned char*)&w)[j];
 float output=pidUpdate(&w.p,measured,0);
 __CPROVER_assert(isfinite(output),"finite output");
 __CPROVER_assert(isfinite(w.p.error)&&isfinite(w.p.deriv)&&isfinite(w.p.integ),"finite error derivative integral");
 __CPROVER_assert(isfinite(w.p.outP)&&isfinite(w.p.outD)&&isfinite(w.p.outI)&&isfinite(w.p.outFF),"finite component outputs");
 __CPROVER_assert(w.p.error>=-32.0f&&w.p.error<=32.0f,"error interval");
 __CPROVER_assert(w.p.deriv>=-131072.0f&&w.p.deriv<=131072.0f,"derivative interval");
 __CPROVER_assert(w.p.integ>=-64.0f&&w.p.integ<=64.0f,"integral clamp");
 __CPROVER_assert(output>=-256.0f&&output<=256.0f,"output clamp");
 __CPROVER_assert(__FLOAT_BITS(w.p.prevMeasured)==__FLOAT_BITS(measured),"previous measurement exact bits");
 for(size_t j=0;j<sizeof w;j++) {
  size_t offset=offsetof(typeof(w),p);
  if(j<offset || j>=offset+sizeof(PidObject) || !mutable_byte(j-offset))
   __CPROVER_assert(((unsigned char*)&w)[j]==before[j],"all bytes outside actual PID write set unchanged");
 }
 __CPROVER_assert(isfinite(w.p.dFilter.delay_element_1)&&isfinite(w.p.dFilter.delay_element_2),"finite filter states");
 __CPROVER_assert(w.p.dFilter.delay_element_1>=-262144.0f&&w.p.dFilter.delay_element_1<=262144.0f,"one-call filter state bound");
 return 0;
}
