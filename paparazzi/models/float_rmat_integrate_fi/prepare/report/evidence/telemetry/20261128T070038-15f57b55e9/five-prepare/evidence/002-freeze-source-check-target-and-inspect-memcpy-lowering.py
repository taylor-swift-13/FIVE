
from pathlib import Path
import re,shutil,json,hashlib,subprocess
root=Path.cwd();c=root/'paparazzi/models/float_rmat_integrate_fi';p=c/'prepare/source';p.mkdir(parents=True)
prev=root/'paparazzi/models/float_rmat_comp';u=prev/'prepare/report/evidence/upstream/sw/airborne/math'
src=(u/'pprz_algebra_float.c').read_text();hdr=(u/'pprz_algebra_float.h').read_text();license=src[:src.index('*/')+2]
defs=[]
for name in ['float_rmat_comp','float_rmat_integrate_fi']:
 a=src.index('void '+name+'(');b=src.index('\n}',a)+2;defs.append(src[a:b])
types=[re.search(r'struct '+n+r'\s*\{.*?\};',hdr,re.S).group()for n in ['FloatRates','FloatRMat']]
(p/'matrix_types.h').write_text(license+'\n#ifndef FIVE_RMAT_INTEGRATE_TYPES\n#define FIVE_RMAT_INTEGRATE_TYPES\n'+'\n\n'.join(types)+'\n#endif\n')
(p/'float_rmat_integrate_fi.c').write_text(license+'\n#include <string.h>\n#include "matrix_types.h"\n\n'+'\n\n'.join(defs)+'\n')
shutil.copyfile(prev/'prepare/source/COPYING.upstream',p/'COPYING.upstream')
snap=c/'prepare/report/evidence/upstream/sw/airborne/math';snap.mkdir(parents=True)
for fn in ['pprz_algebra_float.c','pprz_algebra_float.h']:shutil.copyfile(u/fn,snap/fn)
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
old=json.loads((prev/'prepare/source/bindings.json').read_text());x={k:old[k]for k in ['schema','c_dialect','target','compilation_options']}
x.update({'entry':'float_rmat_integrate_fi','entry_signature':defs[1][:defs[1].index('\n{')],'source':'prepare/source/float_rmat_integrate_fi.c','sha256':sha(p/'float_rmat_integrate_fi.c'),'prepared_source':{'path':'prepare/source/float_rmat_integrate_fi.c','sha256':sha(p/'float_rmat_integrate_fi.c')},'preprocessor_arguments':['-Iprepare/source'],'external_call_bindings':[{'original':'memcpy','actual':'CompCert constant-size memcpy frontend binding','kind':'standard string.h declaration, unchanged source call','size_bytes':36,'status':'Inspect and pin actual exported CompCert builtin; no external C implementation substituted.'}],'correspondence_obligations':['The selected semantics use the actual CompCert frontend memcpy translation; no theorem claims complete firmware, GCC or native hardware equivalence.'],'original_sources':[{'path':str((snap/fn).relative_to(c)),'sha256':sha(snap/fn),'upstream_repository':'https://github.com/paparazzi/paparazzi','upstream_commit':'abfee3dd56eeab12c528635504a429db3daf409a','upstream_path':'sw/airborne/math/'+fn}for fn in ['pprz_algebra_float.c','pprz_algebra_float.h']],'dependencies':[{'path':'prepare/source/matrix_types.h','sha256':sha(p/'matrix_types.h')}],'call_closure':{'entry':'float_rmat_integrate_fi','function_definitions':['float_rmat_comp','float_rmat_integrate_fi'],'external_calls_after_preparation':['memcpy (actual frontend lowering to inspect)'],'function_pointers':[],'globals':[],'complete_for_selected_binding':False},'input_restrictions_added':[],'unresolved_dependencies':['Pin actual memcpy builtin lowering and target header dependencies before handoff.']})
ex={'schema':'five-source-extraction/1','definitions':dict(zip(['float_rmat_comp','float_rmat_integrate_fi'],[hashlib.sha256(v.encode()).hexdigest()for v in defs])),'types':dict(zip(['FloatRates','FloatRMat'],[hashlib.sha256(v.encode()).hexdigest()for v in types])),'macros':[],'body_transformations':[],'external_binding':'Original memcpy call with standard string.h, inspect CompCert frontend builtin translation.'}
(c/'prepare/extraction.json').write_text(json.dumps(ex,indent=2)+'\n');x['extraction']={'path':'prepare/extraction.json','sha256':sha(c/'prepare/extraction.json')}
(p/'bindings.json').write_text(json.dumps(x,indent=2)+'\n')
req=json.loads(Path('/tmp/five-rmat-integrate-state.json').read_text())['request'];(c/'workflow-request.json').write_text(json.dumps(req,indent=2)+'\n')
req['target']=x['target'];(c/'prepare/verification-request.json').write_text(json.dumps(req,indent=2)+'\n')
(c/'prepare/report/evidence/layout.c').write_text('#include <stddef.h>\n#include "../../source/matrix_types.h"\n_Static_assert(sizeof(void*)==8,"ptr");\n_Static_assert(sizeof(float)==4 && sizeof(double)==8,"float");\n_Static_assert(sizeof(struct FloatRMat)==36 && _Alignof(struct FloatRMat)==4,"matrix");\n_Static_assert(sizeof(struct FloatRates)==12 && _Alignof(struct FloatRates)==4,"rates");\n')
for cmd in [
 ['gcc','-std=c99','-m64','-Wall','-Wextra','-Werror','-pedantic','-fno-fast-math','-ffp-contract=off','-fsyntax-only',str(p/'float_rmat_integrate_fi.c')],
 ['gcc','-std=c11','-m64','-Wall','-Werror','-pedantic','-fsyntax-only',str(c/'prepare/report/evidence/layout.c')],
 ['ccomp','-O0','-c',str(p/'float_rmat_integrate_fi.c'),'-o','/tmp/five-rmat-integrate-prepared.o'],
 ['clightgen','-csyntax','-o',str(c/'prepare/report/evidence/probe.v'),str(p/'float_rmat_integrate_fi.c')]]:
 subprocess.run(cmd,check=True);print('PASSED',cmd)
text=(c/'prepare/report/evidence/probe.v').read_text()
a=text.index('Definition f_float_rmat_integrate_fi');b=text.index('Definition composites',a)
print(text[a:b])
