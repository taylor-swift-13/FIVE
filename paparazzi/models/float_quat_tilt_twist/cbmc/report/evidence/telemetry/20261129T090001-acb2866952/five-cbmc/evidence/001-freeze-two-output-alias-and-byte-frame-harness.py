
from pathlib import Path
import json,hashlib
c=Path('paparazzi/models/float_quat_tilt_twist');d=c/'cbmc';d.mkdir()
for row in json.loads((c/'prepare/handoff.json').read_text())['outputs']:assert hashlib.sha256((c/row['path']).read_bytes()).hexdigest()==row['sha256']
s='#include <string.h>\n#include "../prepare/source/float_quat_tilt_twist.c"\nextern float nondet_float(void);\nextern unsigned nondet_uint(void);\nvoid main(void){\n struct{unsigned pre;union{struct FloatQuat q[3];float flat[12];}data;unsigned post;}s;\n s.pre=0x1234abcdu;s.post=0xabcd1234u;\n'
for i in range(12):s+=f' s.data.flat[{i}]=nondet_float();\n'
s+=' unsigned ti=nondet_uint(),wi=nondet_uint(),qi=nondet_uint();__CPROVER_assume(ti<3 && wi<3 && qi<3);\n unsigned char before[sizeof s.data];memcpy(before,&s.data,sizeof s.data);\n float_quat_tilt_twist(&s.data.q[ti],&s.data.q[wi],&s.data.q[qi]);\n __CPROVER_assert(s.pre==0x1234abcdu,"prefix canary preserved");\n __CPROVER_assert(s.post==0xabcd1234u,"suffix canary preserved");\n'
for i in range(48):s+=f' if(({i}u<16u*ti || {i}u>=16u*ti+16u) && ({i}u<16u*wi || {i}u>=16u*wi+16u))__CPROVER_assert(((unsigned char*)&s.data)[{i}]==before[{i}],"outside-both-outputs byte {i} unchanged");\n'
s+='}\n';(d/'harness.c').write_text(s)
(d/'request.json').write_text(json.dumps({'verification_method':'traditional-bounded-model-checking','entry':'main','target_entry':'float_quat_tilt_twist','inputs':'12 unrestricted binary32 cells across three quaternions; tilt/twist/quat positions independently selected, including all exact aliases and disjoint objects.','checks':['bounds','pointer','signed-overflow','div-by-zero','undefined-shift','unwinding assertions','48 outside-union-of-output byte assertions','two canaries'],'unwind':1,'numerical_scope':'Safety and byte frame for original local initialization/call sequence. No finite-only, unit-norm or geometric tilt/twist relation premise.','cbmc_recheck':{'mode':'none'}},indent=2)+'\n')
