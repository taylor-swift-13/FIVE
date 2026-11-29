
from pathlib import Path
import json,hashlib
c=Path('paparazzi/models/float_rmat_comp_inv');d=c/'cbmc';d.mkdir()
for row in json.loads((c/'prepare/handoff.json').read_text())['outputs']:assert hashlib.sha256((c/row['path']).read_bytes()).hexdigest()==row['sha256']
s='#include <string.h>\n#include "../prepare/source/float_rmat_comp_inv.c"\nextern float nondet_float(void);\nextern unsigned nondet_uint(void);\nvoid main(void){\n struct{unsigned pre;union{struct FloatRMat rm[3];float flat[27];}data;unsigned post;}s;\n s.pre=0x1234abcdu;s.post=0xabcd1234u;\n'
for i in range(27):s+=f' s.data.flat[{i}]=nondet_float();\n'
s+=' unsigned oi=nondet_uint(),ai=nondet_uint(),bi=nondet_uint();__CPROVER_assume(oi<3 && ai<3 && bi<3);\n unsigned char before[sizeof s.data];memcpy(before,&s.data,sizeof s.data);\n float_rmat_comp_inv(&s.data.rm[oi],&s.data.rm[ai],&s.data.rm[bi]);\n __CPROVER_assert(s.pre==0x1234abcdu,"prefix canary preserved");\n __CPROVER_assert(s.post==0xabcd1234u,"suffix canary preserved");\n'
for i in range(108):s+=f' if({i}u<36u*oi || {i}u>=36u*oi+36u)__CPROVER_assert(((unsigned char*)&s.data)[{i}]==before[{i}],"outside-output byte {i} unchanged");\n'
s+='}\n';(d/'harness.c').write_text(s)
(d/'request.json').write_text(json.dumps({'verification_method':'traditional-bounded-model-checking','entry':'main','target_entry':'float_rmat_comp_inv','inputs':'27 unrestricted binary32 cells in three matrices; all three argument positions independently selected from these matrices. Includes exact alias and disjoint configurations. No finite-only or orthogonality premise.','checks':['bounds','pointer','signed-overflow','div-by-zero','undefined-shift','unwinding assertions','108 outside-output byte assertions','two canaries'],'unwind':1,'numerical_scope':'Safety and exact byte frame only. Sequential alias behavior preserved; no mathematical matrix product under alias claimed.','cbmc_recheck':{'mode':'none'}},indent=2)+'\n')
