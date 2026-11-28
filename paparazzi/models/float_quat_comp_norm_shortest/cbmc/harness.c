#include <stdint.h>
#include "../prepare/source/float_quat_comp_norm_shortest.c"
extern float nondet_float(void);
extern unsigned nondet_uint(void);
extern void __CPROVER_assume(_Bool);
extern void __CPROVER_assert(_Bool,const char*);
void main(void) {
  struct { uint32_t pre; struct FloatQuat q[4]; uint32_t post; } s;
  s.pre=0x1234abcdu;s.post=0xabcd1234u;
  for(unsigned i=0;i<4;i++) {
    s.q[i].qi=nondet_float();s.q[i].qx=nondet_float();
    s.q[i].qy=nondet_float();s.q[i].qz=nondet_float();
  }
  unsigned a=nondet_uint(),b=nondet_uint(),out=nondet_uint();
  __CPROVER_assume(a<4 && b<4 && out<4);
  float_quat_comp_norm_shortest(&s.q[out],&s.q[a],&s.q[b]);
  __CPROVER_assert(s.pre==0x1234abcdu,"prefix frame preserved");
  __CPROVER_assert(s.post==0xabcd1234u,"suffix frame preserved");
}
