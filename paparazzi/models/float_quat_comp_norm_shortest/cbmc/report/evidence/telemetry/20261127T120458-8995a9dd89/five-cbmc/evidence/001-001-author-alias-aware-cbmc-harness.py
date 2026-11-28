
from pathlib import Path
import json
c=Path('paparazzi/models/float_quat_comp_norm_shortest');d=c/'cbmc';d.mkdir()
(d/'harness.c').write_text(r"""#include <stdint.h>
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
""")
req={'verification_method':'traditional-bounded-model-checking','entry':'main','function':'float_quat_comp_norm_shortest','inputs':'All 12? The harness initializes 16 arbitrary binary32 values across four FloatQuat slots; source/source/output indices independently select 0..3. No finite-only assumption.','alias_scope':'All independent selections from four same-allocation object slots: disjoint subranges, exact output/input alias, input/input alias, or all same. Partial overlap is handled by separate harness if requested later.','checks':['bounds','pointer','div-by-zero','signed-overflow','undefined-shift','unwinding assertions'],'unwind':5,'recheck':False}
req['inputs']=req['inputs'].replace('All 12? The','The')
(d/'request.json').write_text(json.dumps(req,indent=2)+'\n')
