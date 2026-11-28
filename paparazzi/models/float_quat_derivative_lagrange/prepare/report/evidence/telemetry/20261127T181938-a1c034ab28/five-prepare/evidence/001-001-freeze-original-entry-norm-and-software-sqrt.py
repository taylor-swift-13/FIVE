
from pathlib import Path
import re,json,hashlib,shutil
root=Path.cwd();c=root/'paparazzi/models/float_quat_derivative_lagrange';src=c/'prepare/source';src.mkdir(parents=True)
old=root/'paparazzi/models/float_quat_comp_norm_shortest';up=old/'prepare/report/evidence/upstream/sw/airborne/math'
cs=(up/'pprz_algebra_float.c').read_text();hs=(up/'pprz_algebra_float.h').read_text()
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def fun(text,name):
 m=re.search(r'^(?:static inline )?(?:void|float) '+name+r'\([^;]*?\)\s*\{',text,re.M);assert m
 n=1;i=m.end()
 while n:n+=(text[i]=='{')-(text[i]=='}');i+=1
 return text[m.start():i]
parts=[fun(hs,'float_quat_norm'),fun(cs,'float_quat_derivative_lagrange')]
license=cs[:cs.index('*/')+2];types=[re.search(r'struct '+n+r'\s*\{.*?\};',hs,re.S).group()for n in ['FloatQuat','FloatRates']]
square=re.search(r'^#define SQUARE[^\n]+', (up/'pprz_algebra.h').read_text(),re.M).group() if re.search(r'^#define SQUARE[^\n]+',(up/'pprz_algebra.h').read_text(),re.M)else '#define SQUARE(_a) ((_a)*(_a))'
# SQUARE's exact previously frozen definition is verified against the normalize extraction.
assert square in (root/'paparazzi/models/float_quat_normalize/prepare/source/quat_types.h').read_text()
(src/'quat_types.h').write_text(license+'\n#ifndef FIVE_LAGRANGE_TYPES_H\n#define FIVE_LAGRANGE_TYPES_H\n'+square+'\n\n'+'\n\n'.join(types)+'\n#endif\n')
for name in ['five_sqrtf.c','stdint.h','COPYING.upstream']:shutil.copyfile(old/'prepare/source'/name,src/name)
entry=src/'float_quat_derivative_lagrange.c';entry.write_text(license+'\n\n#include "quat_types.h"\n#include "five_sqrtf.c"\n#define sqrtf five_sqrtf\n\n'+'\n\n'.join(parts)+'\n\n#undef sqrtf\n')
b=json.loads((old/'prepare/source/bindings.json').read_text())
b['entry']='float_quat_derivative_lagrange';b['entry_signature']='void float_quat_derivative_lagrange(struct FloatQuat *qd, const struct FloatRates *r, const struct FloatQuat *q)'
b['source']=str(entry.relative_to(c));b['sha256']=sha(entry);b['prepared_source']={'path':b['source'],'sha256':b['sha256']}
orig=[]
for p in [up/'pprz_algebra_float.c',up/'pprz_algebra_float.h',up/'pprz_algebra.h']:
 d=c/'prepare/report/evidence/upstream/sw/airborne/math'/p.name;d.parent.mkdir(parents=True,exist_ok=True);shutil.copyfile(p,d);orig.append({'repository':'https://github.com/paparazzi/paparazzi','commit':'abfee3dd56eeab12c528635504a429db3daf409a','path':'sw/airborne/math/'+p.name,'sha256':sha(p),'snapshot':str(d.relative_to(c))})
assert all(any(x['sha256']==y['sha256']for y in b['original_sources'])for x in orig)
b['original_sources']=orig
b['dependencies']=[{'path':'prepare/source/'+n,'sha256':sha(src/n),'role':role}for n,role in [('quat_types.h','Exact selected FloatQuat/FloatRates/SQUARE'),('five_sqrtf.c','Unchanged explicit software sqrt binding'),('stdint.h','Fixed LP64 integer types for software sqrt')]]
b['call_closure']={'entry':b['entry'],'function_definitions':['float_quat_derivative_lagrange','float_quat_norm','five_sqrtf'],'external_calls_after_preparation':[],'function_pointers':[],'globals':[],'runtime_branches':'All concrete software sqrt branches retained; derivative sequential writes unchanged.','complete_for_selected_binding':True}
ex={'schema':'five-source-extraction/1','definitions':[{'function':n,'exact_definition_sha256':hashlib.sha256(t.encode()).hexdigest(),'definition_preserved':True}for n,t in zip(['float_quat_norm','float_quat_derivative_lagrange'],parts)],'transformations':[],'notes':'Original expression association, constants, const/linkage and sequential writes retained. Only the documented existing sqrtf implementation binding is selected.'}
(c/'prepare/extraction.json').write_text(json.dumps(ex,indent=2)+'\n');b['extraction']={'path':'prepare/extraction.json','sha256':sha(c/'prepare/extraction.json')};(src/'bindings.json').write_text(json.dumps(b,indent=2)+'\n')
req=json.loads((c/'workflow-request.json').read_text());req['target']=b['target'];(c/'prepare/verification-request.json').write_text(json.dumps(req,indent=2)+'\n')
(c/'prepare/layout.c').write_text('#include "source/quat_types.h"\n#include <stddef.h>\n_Static_assert(sizeof(void*)==8,"LP64");\n_Static_assert(sizeof(float)==4 && sizeof(double)==8,"IEEE sizes");\n_Static_assert(sizeof(struct FloatQuat)==16 && _Alignof(struct FloatQuat)==4,"quat");\n_Static_assert(sizeof(struct FloatRates)==12 && _Alignof(struct FloatRates)==4,"rates");\n_Static_assert(offsetof(struct FloatQuat,qz)==12,"qz");\n_Static_assert(offsetof(struct FloatRates,r)==8,"r");\n')
print(parts[1]);print('source sha',sha(entry))
