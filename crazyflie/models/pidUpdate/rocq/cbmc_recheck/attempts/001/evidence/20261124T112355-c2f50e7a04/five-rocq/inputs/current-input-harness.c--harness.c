#include "pid.h"
#include <math.h>
#include <stddef.h>
#include <stdint.h>
float nondet_float(void);
static void bounded(float x,float lo,float hi) { __CPROVER_assume(x>=lo && x<=hi); }
static int mutable_byte(size_t j) {
#define FIELD(f) (j>=offsetof(PidObject,f) && j<offsetof(PidObject,f)+sizeof(float))
 return FIELD(error)||FIELD(prevMeasured)||FIELD(integ)||FIELD(deriv)||FIELD(outP)||FIELD(outI)||FIELD(outD)||FIELD(outFF);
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
 w.p.dt=0.0078125f;w.p.iLimit=64.0f;w.p.outputLimit=256.0f;w.p.enableDFilter=0;
 float measured=nondet_float();bounded(measured,-16.0f,16.0f);
 unsigned char before[sizeof w];
 for(size_t j=0;j<sizeof w;j++) before[j]=((unsigned char*)&w)[j];
 float output=pidUpdate(&w.p,measured,0);
 __CPROVER_assert(isfinite(output),"finite output");
 __CPROVER_assert(isfinite(w.p.error)&&isfinite(w.p.deriv)&&isfinite(w.p.integ),"finite error derivative integral");
 __CPROVER_assert(isfinite(w.p.outP)&&isfinite(w.p.outD)&&isfinite(w.p.outI)&&isfinite(w.p.outFF),"finite component outputs");
 __CPROVER_assert(w.p.error>=-32.0f&&w.p.error<=32.0f,"error interval");
 __CPROVER_assert(w.p.deriv>=-4096.0f&&w.p.deriv<=4096.0f,"derivative interval");
 __CPROVER_assert(w.p.integ>=-64.0f&&w.p.integ<=64.0f,"integral clamp");
 __CPROVER_assert(output>=-256.0f&&output<=256.0f,"output clamp");
 __CPROVER_assert(__FLOAT_BITS(w.p.prevMeasured)==__FLOAT_BITS(measured),"previous measurement exact bits");
 for(size_t j=0;j<sizeof w;j++) {
  size_t offset=offsetof(typeof(w),p);
  if(j<offset || j>=offset+sizeof(PidObject) || !mutable_byte(j-offset))
   __CPROVER_assert(((unsigned char*)&w)[j]==before[j],"all bytes outside actual PID write set unchanged");
 }
 return 0;
}
