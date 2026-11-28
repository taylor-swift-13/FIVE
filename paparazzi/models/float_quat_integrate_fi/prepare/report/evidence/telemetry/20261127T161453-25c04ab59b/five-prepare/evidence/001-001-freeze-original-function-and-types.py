
from pathlib import Path
import re,json,hashlib,shutil
root=Path.cwd();c=root/'paparazzi/models/float_quat_integrate_fi';src=c/'prepare/source';src.mkdir(parents=True)
old=root/'paparazzi/models/float_quat_comp_norm_shortest';up=old/'prepare/report/evidence/upstream/sw/airborne/math'
s=(up/'pprz_algebra_float.c').read_text();h=(up/'pprz_algebra_float.h').read_text()
def fun(text,name):
 m=re.search(r'^void '+name+r'\([^;]*?\)\s*\{',text,re.M);assert m
 n=1;i=m.end()
 while n:
  n+=(text[i]=='{')-(text[i]=='}');i+=1
 return text[m.start():i]
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
body=fun(s,'float_quat_integrate_fi')
types=[]
for name in ['FloatQuat','FloatRates']:
 m=re.search(r'struct '+name+r'\s*\{.*?\};',h,re.S);assert m;types.append(m.group())
license=s[:s.index('*/')+2]
(src/'quat_types.h').write_text(license+'\n#ifndef FIVE_QUAT_INTEGRATE_FI_TYPES_H\n#define FIVE_QUAT_INTEGRATE_FI_TYPES_H\n\n'+'\n\n'.join(types)+'\n\n#endif\n')
entry=src/'float_quat_integrate_fi.c';entry.write_text(license+'\n\n#include "quat_types.h"\n\n'+body+'\n')
shutil.copyfile(old/'prepare/source/COPYING.upstream',src/'COPYING.upstream')
orig=[]
for p in [up/'pprz_algebra_float.c',up/'pprz_algebra_float.h']:
 d=c/'prepare/report/evidence/upstream/sw/airborne/math'/p.name;d.parent.mkdir(parents=True,exist_ok=True);shutil.copyfile(p,d)
 orig.append({'repository':'https://github.com/paparazzi/paparazzi','commit':'abfee3dd56eeab12c528635504a429db3daf409a','path':'sw/airborne/math/'+p.name,'sha256':sha(p),'snapshot':str(d.relative_to(c))})
b0=json.loads((old/'prepare/source/bindings.json').read_text());assert all(any(x['sha256']==y['sha256']for y in b0['original_sources'])for x in orig)
target=b0['target'];target['nan_policy']='Fixed CompCert Floats/Archi policy; all IEEE values retained, no external implementation.'
ex={'schema':'five-source-extraction/1','function':'float_quat_integrate_fi','original_source_sha256':sha(up/'pprz_algebra_float.c'),'exact_definition_sha256':hashlib.sha256(body.encode()).hexdigest(),'type_definitions':[{'name':n,'sha256':hashlib.sha256(t.encode()).hexdigest()}for n,t in zip(['FloatQuat','FloatRates'],types)],'transformations':[],'notes':'Exact original function definition and arithmetic; cached qi/qx/qy/qz and dp/dq/dr remain original local float objects. No callee or external binding.'}
(c/'prepare/extraction.json').write_text(json.dumps(ex,indent=2)+'\n')
b={'schema':'five-source-bindings/1','entry':'float_quat_integrate_fi','entry_signature':'void float_quat_integrate_fi(struct FloatQuat *q, const struct FloatRates *omega, const float dt)','source':str(entry.relative_to(c)),'sha256':sha(entry),'prepared_source':{'path':str(entry.relative_to(c)),'sha256':sha(entry)},'original_sources':orig,'dependencies':[{'path':'prepare/source/quat_types.h','sha256':sha(src/'quat_types.h'),'role':'Exact original FloatQuat and FloatRates definitions'}],'c_dialect':'C99','target':target,'preprocessor_arguments':['-Iprepare/source'],'compilation_options':{'gcc':['-std=c99','-m64','-fno-fast-math','-ffp-contract=off'],'compcert':['-O0'],'source_semantics':'Original float/double types and association; no FMA/reassociation/fast-math.'},'external_call_bindings':[],'call_closure':{'entry':'float_quat_integrate_fi','function_definitions':['float_quat_integrate_fi'],'external_calls_after_preparation':[],'function_pointers':[],'globals':[],'complete_for_selected_binding':True},'external_environment':[],'input_restrictions_added':[],'unresolved_dependencies':[],'extraction':{'path':'prepare/extraction.json','sha256':sha(c/'prepare/extraction.json')},'correspondence_obligations':['No complete firmware TU, ARM/GCC binary or hardware equivalence is asserted. Prepared source is checked under fixed CompCert semantics.','No continuous-time integration error/accuracy theorem is claimed.']}
(src/'bindings.json').write_text(json.dumps(b,indent=2)+'\n')
r=json.loads((c/'workflow-request.json').read_text());r['target']=target;(c/'prepare/verification-request.json').write_text(json.dumps(r,indent=2)+'\n')
(c/'prepare/layout.c').write_text('#include "source/quat_types.h"\n#include <stddef.h>\n_Static_assert(sizeof(void*)==8,"LP64");\n_Static_assert(sizeof(float)==4,"binary32");\n_Static_assert(sizeof(struct FloatQuat)==16,"quat");\n_Static_assert(sizeof(struct FloatRates)==12,"rates");\n_Static_assert(_Alignof(struct FloatQuat)==4,"quat align");\n_Static_assert(_Alignof(struct FloatRates)==4,"rates align");\n_Static_assert(offsetof(struct FloatQuat,qz)==12,"qz");\n_Static_assert(offsetof(struct FloatRates,p)==0,"p");\n_Static_assert(offsetof(struct FloatRates,q)==4,"q");\n_Static_assert(offsetof(struct FloatRates,r)==8,"r");\n')
print(body);print('\n'.join(types));print('source sha',sha(entry))
