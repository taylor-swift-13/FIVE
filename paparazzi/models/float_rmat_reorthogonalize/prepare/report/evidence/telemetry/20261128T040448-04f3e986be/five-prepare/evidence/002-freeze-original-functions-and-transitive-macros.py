
from pathlib import Path
import re,json,hashlib,shutil
root=Path.cwd();c=root/'paparazzi/models/float_rmat_reorthogonalize';p=c/'prepare/source';p.mkdir(parents=True)
prev=root/'paparazzi/models/float_quat_of_rmat'
u=root/'paparazzi/models/float_quat_comp_norm_shortest/prepare/report/evidence/upstream/sw/airborne/math'
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
snap=c/'prepare/report/evidence/upstream/sw/airborne/math';snap.mkdir(parents=True)
for fn in ['pprz_algebra_float.c','pprz_algebra_float.h','pprz_algebra.h']:shutil.copyfile(u/fn,snap/fn)
src=(u/'pprz_algebra_float.c').read_text();hdr=(u/'pprz_algebra_float.h').read_text()
license=src[src.index('/*'):src.index('*/')+2]
defs=[]
for name in ['renorm_factor','float_rmat_reorthogonalize']:
 a=src.index(('static inline float 'if name=='renorm_factor'else'float ')+name+'(');b=src.index('\n}',a)+2;defs.append(src[a:b])
types=[re.search(r'struct '+n+r'\s*\{.*?\};',hdr,re.S).group()for n in ['FloatVect3','FloatRMat']]
macros={}
for fn in ['pprz_algebra.h','pprz_algebra_float.h']:
 lines=(u/fn).read_text().splitlines(keepends=True);i=0
 while i<len(lines):
  chunk=lines[i];i+=1;m=re.match(r'#define\s+(\w+)',chunk)
  if not m:continue
  while chunk.rstrip('\n\r').endswith('\\') and i<len(lines):chunk+=lines[i];i+=1
  macros[m.group(1)]=chunk.rstrip('\n')
needed=set();todo=[]
for body in defs:todo+=re.findall(r'\b[A-Z][A-Z0-9_]+\b',body)
while todo:
 n=todo.pop()
 if n not in macros or n in needed:continue
 needed.add(n);todo+=re.findall(r'\b[A-Z][A-Z0-9_]+\b',macros[n].split(None,2)[-1])
selected=[macros[n]for n in macros if n in needed]
(p/'matrix_types.h').write_text(license+'\n#ifndef FIVE_REORTH_TYPES\n#define FIVE_REORTH_TYPES\n'+'\n\n'.join(types+selected)+'\n#endif\n')
for fn in ['five_sqrtf.c','stdint.h','COPYING.upstream']:shutil.copyfile(prev/'prepare/source'/fn,p/fn)
(p/'float_rmat_reorthogonalize.c').write_text(license+'\n#include "matrix_types.h"\n#include "five_sqrtf.c"\n#define sqrtf five_sqrtf\n'+'\n\n'.join(defs)+'\n#undef sqrtf\n')
req=json.loads(Path('/tmp/five-reorth-state.json').read_text())['request'];(c/'workflow-request.json').write_text(json.dumps(req,indent=2)+'\n')
old=json.loads((prev/'prepare/source/bindings.json').read_text())
x={k:old[k]for k in ['schema','c_dialect','target','preprocessor_arguments','compilation_options','external_call_bindings','correspondence_obligations']}
x.update({'entry':'float_rmat_reorthogonalize','entry_signature':'float float_rmat_reorthogonalize(struct FloatRMat *rm)','source':'prepare/source/float_rmat_reorthogonalize.c','sha256':sha(p/'float_rmat_reorthogonalize.c'),'prepared_source':{'path':'prepare/source/float_rmat_reorthogonalize.c','sha256':sha(p/'float_rmat_reorthogonalize.c')},'original_sources':[{'path':str((snap/fn).relative_to(c)),'sha256':sha(snap/fn),'upstream_repository':'https://github.com/paparazzi/paparazzi','upstream_commit':'abfee3dd56eeab12c528635504a429db3daf409a','upstream_path':'sw/airborne/math/'+fn}for fn in ['pprz_algebra_float.c','pprz_algebra_float.h','pprz_algebra.h']],'dependencies':[{'path':'prepare/source/'+fn,'sha256':sha(p/fn)}for fn in ['matrix_types.h','five_sqrtf.c','stdint.h']],'call_closure':{'entry':'float_rmat_reorthogonalize','function_definitions':['float_rmat_reorthogonalize','renorm_factor','five_sqrtf'],'external_calls_after_preparation':[],'function_pointers':[],'globals':[],'complete_for_selected_binding':True,'runtime_branches':'Original renorm thresholds/short-circuit conditions and all concrete sqrt branches retained.'},'external_environment':[],'input_restrictions_added':[],'unresolved_dependencies':[]})
ex={'schema':'five-source-extraction/1','definitions':dict(zip(['renorm_factor','float_rmat_reorthogonalize'],[hashlib.sha256(v.encode()).hexdigest()for v in defs])),'types':dict(zip(['FloatVect3','FloatRMat'],[hashlib.sha256(v.encode()).hexdigest()for v in types])),'macros':sorted(needed),'macro_definition_sha256':{n:hashlib.sha256(macros[n].encode()).hexdigest()for n in sorted(needed)},'body_transformations':[],'external_binding':'Original sqrtf explicitly bound to unchanged repository five_sqrtf; no native-libm/correct-rounding theorem.'}
(c/'prepare/extraction.json').write_text(json.dumps(ex,indent=2)+'\n');x['extraction']={'path':'prepare/extraction.json','sha256':sha(c/'prepare/extraction.json')}
(p/'bindings.json').write_text(json.dumps(x,indent=2)+'\n')
req['target']=x['target'];(c/'prepare/verification-request.json').write_text(json.dumps(req,indent=2)+'\n')
(c/'prepare/report/evidence/layout.c').write_text('#include <stddef.h>\n#include "../../source/matrix_types.h"\n_Static_assert(sizeof(void*)==8,"ptr");\n_Static_assert(sizeof(float)==4 && sizeof(double)==8,"float");\n_Static_assert(sizeof(struct FloatVect3)==12 && _Alignof(struct FloatVect3)==4,"vec");\n_Static_assert(sizeof(struct FloatRMat)==36 && _Alignof(struct FloatRMat)==4,"matrix");\n_Static_assert(offsetof(struct FloatVect3,z)==8,"z");\n')
print('MACROS',sorted(needed));print('SOURCE_SHA',x['sha256'])
