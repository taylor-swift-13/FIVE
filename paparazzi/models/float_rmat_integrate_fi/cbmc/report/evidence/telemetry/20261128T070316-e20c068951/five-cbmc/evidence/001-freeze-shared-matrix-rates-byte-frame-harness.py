
from pathlib import Path
import json,hashlib
c=Path('paparazzi/models/float_rmat_integrate_fi');d=c/'cbmc';d.mkdir()
for row in json.loads((c/'prepare/handoff.json').read_text())['outputs']:assert hashlib.sha256((c/row['path']).read_bytes()).hexdigest()==row['sha256']
s='#include <string.h>\n#include "../prepare/source/float_rmat_integrate_fi.c"\nextern float nondet_float(void);\nextern unsigned nondet_uint(void);\nvoid main(void){\n struct{unsigned pre;union{struct FloatRMat rm[2];struct FloatRates rates[6];float flat[18];}data;unsigned post;}s;\n s.pre=0x1234abcdu;s.post=0xabcd1234u;\n'
for i in range(18):s+=f' s.data.flat[{i}]=nondet_float();\n'
s+=' unsigned mi=nondet_uint(),ri=nondet_uint();__CPROVER_assume(mi<2 && ri<6);\n float dt=nondet_float();\n unsigned char before[sizeof s.data];memcpy(before,&s.data,sizeof s.data);\n float_rmat_integrate_fi(&s.data.rm[mi],&s.data.rates[ri],dt);\n __CPROVER_assert(s.pre==0x1234abcdu,"prefix canary preserved");\n __CPROVER_assert(s.post==0xabcd1234u,"suffix canary preserved");\n'
for i in range(72):s+=f' if({i}u<36u*mi || {i}u>=36u*mi+36u)__CPROVER_assert(((unsigned char*)&s.data)[{i}]==before[{i}],"outside-output byte {i} unchanged");\n'
s+='}\n';(d/'harness.c').write_text(s)
(d/'request.json').write_text(json.dumps({'verification_method':'traditional-bounded-model-checking','entry':'main','target_entry':'float_rmat_integrate_fi','inputs':'18 unrestricted binary32 cells in shared two-matrix/six-rates union; independent matrix/rates selection, arbitrary binary32 dt. Includes overlapping and disjoint rm/omega layouts.','checks':['bounds','pointer','signed-overflow','div-by-zero','undefined-shift','unwinding assertions','72 outside-output byte assertions','two canaries'],'unwind':1,'numerical_scope':'Safety and exact byte frame only. Same explicit fixed-36-byte C copy binding feeds both CBMC and CompCert. No finite-only or orthogonality premise.','cbmc_recheck':{'mode':'none'}},indent=2)+'\n')
