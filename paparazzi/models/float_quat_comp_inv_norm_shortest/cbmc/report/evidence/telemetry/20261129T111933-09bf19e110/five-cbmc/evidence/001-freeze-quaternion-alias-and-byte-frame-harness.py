
from pathlib import Path
import json,hashlib
c=Path('paparazzi/models/float_quat_comp_inv_norm_shortest');d=c/'cbmc';d.mkdir()
for row in json.loads((c/'prepare/handoff.json').read_text())['outputs']:assert hashlib.sha256((c/row['path']).read_bytes()).hexdigest()==row['sha256']
s='#include <string.h>\n#include "../prepare/source/float_quat_comp_inv_norm_shortest.c"\nextern float nondet_float(void);\nextern unsigned nondet_uint(void);\nvoid main(void){\n struct{unsigned pre;union{struct FloatQuat q[3];float flat[12];}data;unsigned post;}s;\n s.pre=0x1234abcdu;s.post=0xabcd1234u;\n'
for i in range(12):s+=f' s.data.flat[{i}]=nondet_float();\n'
s+=' unsigned oi=nondet_uint(),ai=nondet_uint(),bi=nondet_uint();__CPROVER_assume(oi<3 && ai<3 && bi<3);\n unsigned char before[sizeof s.data];memcpy(before,&s.data,sizeof s.data);\n float_quat_comp_inv_norm_shortest(&s.data.q[oi],&s.data.q[ai],&s.data.q[bi]);\n __CPROVER_assert(s.pre==0x1234abcdu,"prefix canary preserved");\n __CPROVER_assert(s.post==0xabcd1234u,"suffix canary preserved");\n'
for i in range(48):s+=f' if({i}u<16u*oi || {i}u>=16u*oi+16u)__CPROVER_assert(((unsigned char*)&s.data)[{i}]==before[{i}],"outside-output byte {i} unchanged");\n'
s+='}\n';(d/'harness.c').write_text(s)
(d/'request.json').write_text(json.dumps({'verification_method':'traditional-bounded-model-checking','entry':'main','target_entry':'float_quat_comp_inv_norm_shortest','inputs':'12 unrestricted binary32 cells across three quaternions; output/left/right positions independently selected. Includes exact alias and disjoint configurations.','checks':['bounds','pointer','signed-overflow','div-by-zero','undefined-shift','unwinding assertions','48 outside-output byte assertions','two canaries'],'unwind':1,'numerical_scope':'Original composition, sign wrapping, normalization threshold and concrete software sqrt. Safety/byte frame only; no finite-only, unit-norm or mathematical inverse accuracy premise.','cbmc_recheck':{'mode':'none'}},indent=2)+'\n')
