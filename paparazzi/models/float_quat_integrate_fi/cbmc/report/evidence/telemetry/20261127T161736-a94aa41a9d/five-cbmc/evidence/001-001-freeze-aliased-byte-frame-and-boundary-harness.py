
from pathlib import Path
import json
c=Path('paparazzi/models/float_quat_integrate_fi');d=c/'cbmc';d.mkdir()
s=r"""#include "../prepare/source/float_quat_integrate_fi.c"
extern float nondet_float(void);
extern unsigned nondet_uint(void);
extern void __CPROVER_assume(_Bool);
extern void __CPROVER_assert(_Bool,const char*);
static unsigned bits(float x){unsigned u;__builtin_memcpy(&u,&x,4);return u;}
static float from_bits(unsigned u){float x;__builtin_memcpy(&x,&u,4);return x;}
static void boundary_probes(void) {
  struct FloatQuat q={1.0f,-0.0f,0.0f,0.0f};
  const struct FloatRates zero={0.0f,0.0f,0.0f};
  unsigned old=bits(q.qx);
  float_quat_integrate_fi(&q,&zero,0.0f);
  __CPROVER_assert(old==0x80000000u && bits(q.qx)==0u,"finite dt=0 can change negative zero bits");
  struct FloatRates inf_rate={from_bits(0x7f800000u),0.0f,0.0f};
  q=(struct FloatQuat){1.0f,0.0f,0.0f,0.0f};
  float_quat_integrate_fi(&q,&inf_rate,0.0f);
  __CPROVER_assert((bits(q.qx)&0x7f800000u)==0x7f800000u && (bits(q.qx)&0x007fffffu)!=0u,"dt=0 with infinite angular rate produces NaN");
  q=(struct FloatQuat){1.0f,0.0f,0.0f,0.0f};
  float_quat_integrate_fi(&q,&zero,from_bits(0x7f800000u));
  __CPROVER_assert((bits(q.qx)&0x7f800000u)==0x7f800000u && (bits(q.qx)&0x007fffffu)!=0u,"zero angular rates with infinite dt produce NaN");
}
void main(void) {
 struct {unsigned pre;union {struct FloatQuat quats[3];struct FloatRates rates[4];float flat[12];} data;unsigned post;} s;
 s.pre=0x1234abcdu;s.post=0xabcd1234u;
"""
for i in range(12):s+=f' s.data.flat[{i}]=nondet_float();\n'
s+=r""" unsigned qi=nondet_uint(),wi=nondet_uint();float dt=nondet_float();
 __CPROVER_assume(qi<3 && wi<4);
 unsigned char before[sizeof s.data];__builtin_memcpy(before,&s.data,sizeof s.data);
 float_quat_integrate_fi(&s.data.quats[qi],&s.data.rates[wi],dt);
 __CPROVER_assert(s.pre==0x1234abcdu,"prefix canary preserved");
 __CPROVER_assert(s.post==0xabcd1234u,"suffix canary preserved");
"""
for i in range(48):s+=f' if({i}u<16u*qi || {i}u>=16u*qi+16u)__CPROVER_assert(((unsigned char*)&s.data)[{i}]==before[{i}],"outside-output byte {i} unchanged");\n'
s+=' boundary_probes();\n}\n'
(d/'harness.c').write_text(s)
request={'verification_method':'traditional-bounded-model-checking','entry':'main','target_entry':'float_quat_integrate_fi','inputs':'Twelve arbitrary IEEE binary32 cells, arbitrary binary32 dt; quaternion index 0..2 and rates index 0..3. Union views expose all initialized bytes with selected x86-64 representation.','alias_scope':'48-byte shared storage: quaternion offsets 0,16,32; rates offsets 0,12,24,36; covers exact/partial overlap and disjoint ranges.','checks':['bounds','pointer','signed-overflow','div-by-zero','undefined-shift','unwinding assertions','all 48 outside-output byte comparisons','two outer canaries','three concrete bit-classification witnesses'],'unwind':1,'numerical_witness_scope':'Only the three concrete finite signed-zero / infinite-rate / infinite-dt instances in boundary_probes; no universal zero-dt or zero-rate identity claimed.','cbmc_recheck':{'mode':'none'}}
(d/'request.json').write_text(json.dumps(request,indent=2)+'\n')
