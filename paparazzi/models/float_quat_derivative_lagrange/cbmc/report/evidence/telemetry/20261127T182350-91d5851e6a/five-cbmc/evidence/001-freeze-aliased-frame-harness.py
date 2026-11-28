
from pathlib import Path
import json
c=Path('paparazzi/models/float_quat_derivative_lagrange');d=c/'cbmc';d.mkdir()
s='#include <string.h>\n#include "../prepare/source/float_quat_derivative_lagrange.c"\nextern float nondet_float(void);\nextern unsigned nondet_uint(void);\nvoid main(void){\n struct {unsigned pre;union{struct FloatQuat quats[3];struct FloatRates rates[4];float flat[12];}data;unsigned post;}s;\n s.pre=0x1234abcdu;s.post=0xabcd1234u;\n'
for i in range(12):s+=f' s.data.flat[{i}]=nondet_float();\n'
s+=' unsigned oi=nondet_uint(),qi=nondet_uint(),ri=nondet_uint();\n __CPROVER_assume(oi<3 && qi<3 && ri<4);\n unsigned char before[sizeof s.data];memcpy(before,&s.data,sizeof s.data);\n float_quat_derivative_lagrange(&s.data.quats[oi],&s.data.rates[ri],&s.data.quats[qi]);\n __CPROVER_assert(s.pre==0x1234abcdu,"prefix canary preserved");\n __CPROVER_assert(s.post==0xabcd1234u,"suffix canary preserved");\n'
for i in range(48):s+=f' if({i}u<16u*oi || {i}u>=16u*oi+16u)__CPROVER_assert(((unsigned char*)&s.data)[{i}]==before[{i}],"outside-output byte {i} unchanged");\n'
s+='}\n';(d/'harness.c').write_text(s)
(d/'request.json').write_text(json.dumps({'verification_method':'traditional-bounded-model-checking','entry':'main','target_entry':'float_quat_derivative_lagrange','inputs':'12 unrestricted IEEE binary32 cells; output and input quaternion indices 0..2, rates index 0..3','alias_scope':'48-byte union, quaternion offsets 0,16,32 and rates offsets 0,12,24,36; exact/partial overlap and disjoint ranges','checks':['bounds','pointer','signed-overflow','div-by-zero','undefined-shift','unwinding assertions','48 outside-output byte assertions','two canaries'],'unwind':1,'cbmc_recheck':{'mode':'none'}},indent=2)+'\n')
