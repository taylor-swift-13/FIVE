#include "filter.h"
#include <math.h>
extern float nondet_float(void);
extern unsigned char nondet_uchar(void);
extern void __CPROVER_assume(_Bool);
extern void __CPROVER_assert(_Bool, const char*);
typedef struct { unsigned char left[8]; lpf2pData data; unsigned char right[8]; } Wrapper;
_Static_assert(sizeof(lpf2pData)==28, "seven binary32 fields");
_Static_assert(sizeof(Wrapper)==44, "full byte observation");
int main(void) {
  Wrapper w;
  unsigned char before[44];
  unsigned char *bytes=(unsigned char*)&w;
  for(unsigned j=0;j<44;j++) bytes[j]=nondet_uchar();
  w.data.a1=nondet_float(); w.data.a2=nondet_float();
  w.data.b0=nondet_float(); w.data.b1=nondet_float(); w.data.b2=nondet_float();
  w.data.delay_element_1=nondet_float(); w.data.delay_element_2=nondet_float();
  float sample=nondet_float();
  __CPROVER_assume(isfinite(w.data.a1) && isfinite(w.data.a2));
  __CPROVER_assume(isfinite(w.data.b0) && isfinite(w.data.b1) && isfinite(w.data.b2));
  __CPROVER_assume(isfinite(w.data.delay_element_1) && isfinite(w.data.delay_element_2) && isfinite(sample));
  __CPROVER_assume(w.data.a1>=-0x1.e3d70a0000000p-1f && w.data.a1<=-0x1.e147b00000000p-1f);
  __CPROVER_assume(w.data.a2>=0x1.53f7d00000000p-2f && w.data.a2<=0x1.5604180000000p-2f);
  __CPROVER_assume(w.data.b0>=0x1.8p-4f && w.data.b0<=0x1p-3f);
  __CPROVER_assume(w.data.b1>=0x1.8p-3f && w.data.b1<=0x1p-2f);
  __CPROVER_assume(w.data.b2>=0x1.8p-4f && w.data.b2<=0x1p-3f);
  __CPROVER_assume(w.data.delay_element_1>=-0x1p17f && w.data.delay_element_1<=0x1p17f);
  __CPROVER_assume(w.data.delay_element_2>=-0x1p17f && w.data.delay_element_2<=0x1p17f);
  __CPROVER_assume(sample>=-0x1p12f && sample<=0x1p12f);
  for(unsigned j=0;j<44;j++) before[j]=bytes[j];
  unsigned old_delay1=__FLOAT_BITS(w.data.delay_element_1);
  float output=lpf2pApply(&w.data,sample);
  __CPROVER_assert(isfinite(output), "normal returned output is finite");
  __CPROVER_assert(output>=-0x1p17f && output<=0x1p17f, "bounded filter output");
  __CPROVER_assert(isfinite(w.data.delay_element_1), "new state is finite; fallback inactive in proved domain");
  __CPROVER_assert(w.data.delay_element_1>=-0x1p18f && w.data.delay_element_1<=0x1p18f, "one-call state bound");
  __CPROVER_assert(__FLOAT_BITS(w.data.delay_element_2)==old_delay1, "second delay has exact prior first-delay bits");
  for(unsigned j=0;j<44;j++) if(j<28 || j>=36)
    __CPROVER_assert(bytes[j]==before[j], "all bytes outside two state stores preserved");
  return 0;
}
