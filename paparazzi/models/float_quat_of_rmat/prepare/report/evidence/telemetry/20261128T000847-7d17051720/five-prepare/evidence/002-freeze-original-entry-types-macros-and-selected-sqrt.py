
from pathlib import Path
import json,re,hashlib,shutil
root=Path.cwd();c=root/'paparazzi/models/float_quat_of_rmat';p=c/'prepare/source';p.mkdir(parents=True)
old=root/'paparazzi/models/float_quat_derivative_lagrange'
u=root/'paparazzi/models/float_quat_comp_norm_shortest/prepare/report/evidence/upstream/sw/airborne/math'
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
snap=c/'prepare/report/evidence/upstream/sw/airborne/math';snap.mkdir(parents=True)
for name in ['pprz_algebra_float.c','pprz_algebra_float.h','pprz_algebra.h']:shutil.copyfile(u/name,snap/name)
s=(u/'pprz_algebra_float.c').read_text();header=(u/'pprz_algebra_float.h').read_text();mac=(u/'pprz_algebra.h').read_text()
license=s[s.index('/*'):s.index('*/')+2]
a=s.index('void float_quat_of_rmat(');b=s.index('\n}',a)+2;entry=s[a:b]
types=[re.search(r'struct '+n+r'\s*\{.*?\};',header,re.S).group()for n in ['FloatQuat','FloatRMat']]
macros=[next(line for line in mac.splitlines()if re.match(r'#define\s+'+n+r'\b',line))for n in ['MAT33_ELMT','RMAT_ELMT','RMAT_TRACE']]
(p/'quat_types.h').write_text(license+'\n#ifndef FIVE_OFRMAT_TYPES\n#define FIVE_OFRMAT_TYPES\n'+'\n\n'.join(types+macros)+'\n#endif\n')
for name in ['five_sqrtf.c','stdint.h','COPYING.upstream']:shutil.copyfile(old/'prepare/source'/name,p/name)
(p/'float_quat_of_rmat.c').write_text(license+'\n#include "quat_types.h"\n#include "five_sqrtf.c"\n#define sqrtf five_sqrtf\n'+entry+'\n#undef sqrtf\n')
(c/'workflow-request.json').write_text(Path('/tmp/five-ofrmat-state.json').read_text()if False else json.dumps(json.loads(Path('/tmp/five-ofrmat-state.json').read_text())['request'],indent=2)+'\n')
x=json.loads((old/'prepare/source/bindings.json').read_text())
print('BINDING_KEYS',list(x))
# Preserve target and concrete sqrt provenance; replace all source/entry-specific records.
x['entry']='float_quat_of_rmat'
for key in ['original_sources','prepared_sources','dependencies']:x.pop(key,None)
x['original_sources']=[{'path':str((snap/name).relative_to(c)),'sha256':sha(snap/name),'upstream_repository':'https://github.com/paparazzi/paparazzi','upstream_commit':'abfee3dd56eeab12c528635504a429db3daf409a','upstream_path':'sw/airborne/math/'+name}for name in ['pprz_algebra_float.c','pprz_algebra_float.h','pprz_algebra.h']]
x['prepared_source']={'path':'prepare/source/float_quat_of_rmat.c','sha256':sha(p/'float_quat_of_rmat.c'),'signature':'void float_quat_of_rmat(struct FloatQuat *q, const struct FloatRMat *rm)'}
x['dependencies']=[{'path':'prepare/source/'+name,'sha256':sha(p/name)}for name in ['quat_types.h','five_sqrtf.c','stdint.h']]
x['call_closure']={'entry':'float_quat_of_rmat','function_definitions':['float_quat_of_rmat','five_sqrtf'],'external_calls_after_preparation':[],'function_pointers':[],'globals':[],'runtime_branches':'All four original matrix-selection branches, short-circuit comparisons and concrete sqrt branches retained.','complete_for_selected_binding':True}
extract={'schema':'five-source-extraction/1','entry':'float_quat_of_rmat','definition_sha256':hashlib.sha256(entry.encode()).hexdigest(),'type_definitions':dict(zip(['FloatQuat','FloatRMat'],[hashlib.sha256(t.encode()).hexdigest()for t in types])),'macros':macros,'body_transformations':[],'external_binding':'Original sqrtf explicitly bound to unchanged concrete five_sqrtf. No native-libm/correct-rounding theorem claimed.','scope':'Only exact entry, exact types and used macros retained; unrelated upstream declarations excluded.'}
(c/'prepare/extraction.json').write_text(json.dumps(extract,indent=2)+'\n');x['extraction']={'path':'prepare/extraction.json','sha256':sha(c/'prepare/extraction.json')}
# Remove obsolete singleton-original keys from the previous extraction.
for key in list(x):
 if 'float_quat_derivative_lagrange'in json.dumps({key:x[key]}):print('REMOVING_STALE_KEY',key);del x[key]
(p/'bindings.json').write_text(json.dumps(x,indent=2)+'\n')
req=json.loads((c/'workflow-request.json').read_text());req['target']=x['target'];(c/'prepare/verification-request.json').write_text(json.dumps(req,indent=2)+'\n')
(c/'prepare/report/evidence/layout.c').write_text('#include <stddef.h>\n#include "../../source/quat_types.h"\n_Static_assert(sizeof(void*)==8,"ptr");\n_Static_assert(sizeof(float)==4 && sizeof(double)==8,"float");\n_Static_assert(sizeof(struct FloatQuat)==16 && _Alignof(struct FloatQuat)==4,"quat");\n_Static_assert(sizeof(struct FloatRMat)==36 && _Alignof(struct FloatRMat)==4,"rmat");\n_Static_assert(offsetof(struct FloatRMat,m)==0,"m");\n')
print('PREPARED_SHA256',sha(p/'float_quat_of_rmat.c'))
