
from pathlib import Path
import json
c=Path('paparazzi/models/float_quat_of_rmat');d=c/'cbmc';d.mkdir()
s='#include <string.h>\n#include "../prepare/source/float_quat_of_rmat.c"\nextern float nondet_float(void);\nextern unsigned nondet_uint(void);\nvoid main(void){\n struct {unsigned pre;union {struct FloatQuat q[9];struct FloatRMat rm[4];float flat[36];}data;unsigned post;}s;\n s.pre=0x1234abcdu;s.post=0xabcd1234u;\n'
for i in range(36):s+=f' s.data.flat[{i}]=nondet_float();\n'
s+=' unsigned qi=nondet_uint(),mi=nondet_uint();\n __CPROVER_assume(qi<9 && mi<4);\n unsigned char before[sizeof s.data];memcpy(before,&s.data,sizeof s.data);\n float_quat_of_rmat(&s.data.q[qi],&s.data.rm[mi]);\n __CPROVER_assert(s.pre==0x1234abcdu,"prefix canary preserved");\n __CPROVER_assert(s.post==0xabcd1234u,"suffix canary preserved");\n'
for i in range(144):s+=f' if({i}u<16u*qi || {i}u>=16u*qi+16u)__CPROVER_assert(((unsigned char*)&s.data)[{i}]==before[{i}],"outside-output byte {i} unchanged");\n'
s+='}\n';(d/'harness.c').write_text(s)
(d/'request.json').write_text(json.dumps({'verification_method':'traditional-bounded-model-checking','entry':'main','target_entry':'float_quat_of_rmat','inputs':'36 arbitrary IEEE binary32 cells; output quaternion index 0..8; input matrix index 0..3. No finite, orthogonality or rotation-matrix premise.','alias_scope':'144-byte shared union: quaternion offsets16*i and matrix offsets36*j. Exact/partial overlaps and disjoint object ranges. Finite harness layouts are not a universal alias proof.','checks':['bounds','pointer','signed-overflow','div-by-zero','undefined-shift','unwinding assertions','144 outside-output byte assertions','two canaries'],'unwind':1,'cbmc_recheck':{'mode':'none'}},indent=2)+'\n')
