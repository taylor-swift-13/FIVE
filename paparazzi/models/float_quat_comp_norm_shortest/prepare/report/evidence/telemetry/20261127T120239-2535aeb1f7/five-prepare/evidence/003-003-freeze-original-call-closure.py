
from pathlib import Path
import shutil,json,hashlib,re
root=Path.cwd();old=root/'paparazzi/models/float_quat_normalize';case=root/'paparazzi/models/float_quat_comp_norm_shortest';src=case/'prepare/source';src.mkdir(parents=True)
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def fun(s,name):
 pat=re.compile(r'^(?:static inline |static |extern )?(?:void|float) '+re.escape(name)+r'\s*\([^;]*?\)\s*\{',re.M)
 m=pat.search(s);assert m,name
 depth=1;i=m.end()
 while depth:
  if s[i]=='{':depth+=1
  elif s[i]=='}':depth-=1
  i+=1
 return s[m.start():i]
up_h=old/'prepare/report/evidence/upstream/sw/airborne/math/pprz_algebra_float.h'
up_a=old/'prepare/report/evidence/upstream/sw/airborne/math/pprz_algebra.h'
up_c=root/'paparazzi/models/float_quat_vmult/prepare/upstream/sw/airborne/math/pprz_algebra_float.c'
basebindings=json.loads((old/'prepare/source/bindings.json').read_text())
# Verify this c snapshot belongs to the same pinned upstream commit via existing vmult provenance.
vm=json.loads((root/'paparazzi/models/float_quat_vmult/prepare/source/bindings.json').read_text())
print('vmult provenance:',json.dumps(vm.get('original_sources',vm.get('original_source',{})))[:1500])
hs=up_h.read_text();cs=up_c.read_text();alg=up_a.read_text()
for name in ['five_sqrtf.c','stdint.h','float.h','COPYING.upstream']:
 shutil.copyfile(old/'prepare/source'/name,src/name)
types=(old/'prepare/source/quat_types.h').read_text().replace('FIVE_QUAT_NORMALIZE_TYPES_H','FIVE_QUAT_COMP_NORMALIZE_TYPES_H')
macro=alg[alg.index('#define QUAT_EXPLEMENTARY'):alg.index('\n\n',alg.index('#define QUAT_EXPLEMENTARY'))]
types=types.replace('\n#endif','\n'+macro+'\n\n#endif')
(src/'quat_types.h').write_text(types)
functions=[('float_quat_norm',up_h),('float_quat_normalize',up_h),('float_quat_comp',up_c),('float_quat_wrap_shortest',up_h),('float_quat_comp_norm_shortest',up_c)]
text=cs[:cs.index('*/')+2]+'\n\n/* Exact selected original call closure. sqrtf is explicitly bound to retained software C. */\n#include <float.h>\n#include "quat_types.h"\n#include "five_sqrtf.c"\n#define sqrtf five_sqrtf\n\n'
extractions=[]
for name,p in functions:
 part=fun(p.read_text(),name);text+=part+'\n\n';extractions.append({'function':name,'source':str(p.relative_to(root)),'source_sha256':sha(p),'exact_definition_sha256':hashlib.sha256(part.encode()).hexdigest(),'definition_preserved':True})
text+='#undef sqrtf\n'
entry=src/'float_quat_comp_norm_shortest.c';entry.write_text(text)
for p in [up_h,up_a,up_c]:
 dest=case/'prepare/report/evidence/upstream/sw/airborne/math'/p.name;dest.parent.mkdir(parents=True,exist_ok=True);shutil.copyfile(p,dest)
shutil.copyfile(old/'prepare/report/evidence/upstream/COPYING',case/'prepare/report/evidence/upstream/COPYING')
extract={'schema':'five-source-extraction/1','definitions':extractions,'macro':{'name':'QUAT_EXPLEMENTARY','exact_definition_sha256':hashlib.sha256(macro.encode()).hexdigest()},'body_transformations':[],'notes':'Every selected definition and its linkage is retained. Minimal original type/macros and fixed target headers only. No temporary input copy is introduced.'}
(case/'prepare/extraction.json').write_text(json.dumps(extract,indent=2)+'\n')
b=basebindings;b['entry']='float_quat_comp_norm_shortest';b['entry_signature']='void float_quat_comp_norm_shortest(struct FloatQuat *a2c, const struct FloatQuat *a2b, const struct FloatQuat *b2c)'
b['source']='prepare/source/'+entry.name;b['sha256']=sha(entry);b['prepared_source']={'path':b['source'],'sha256':b['sha256']}
b['original_sources'].insert(0,{'repository':'https://github.com/paparazzi/paparazzi','commit':'abfee3dd56eeab12c528635504a429db3daf409a','path':'sw/airborne/math/pprz_algebra_float.c','sha256':sha(up_c),'snapshot':'prepare/report/evidence/upstream/sw/airborne/math/pprz_algebra_float.c'})
for row in b['dependencies']:row['sha256']=sha(case/row['path'])
b['dependencies'][0]['role']='Exact selected FloatQuat, SQUARE and QUAT_EXPLEMENTARY definitions'
b['call_closure']['entry']=b['entry'];b['call_closure']['function_definitions']=[name for name,p in functions]+['five_sqrtf'];b['call_closure']['runtime_branches']='Original quaternion sign test, norm > FLT_MIN and software-sqrt branches; no clipping or alias adaptation.'
b['extraction']['sha256']=sha(case/'prepare/extraction.json')
b['correspondence_obligations']=[x for x in b['correspondence_obligations']if not x.startswith('No model,')]
(src/'bindings.json').write_text(json.dumps(b,indent=2)+'\n')
request=json.loads((case/'workflow-request.json').read_text());request['target']=b['target'];(case/'prepare/verification-request.json').write_text(json.dumps(request,indent=2)+'\n')
(case/'prepare/layout.c').write_text('#include "source/quat_types.h"\n#include <stddef.h>\n_Static_assert(sizeof(void*)==8,"LP64");\n_Static_assert(sizeof(struct FloatQuat)==16,"quat size");\n_Static_assert(_Alignof(struct FloatQuat)==4,"quat alignment");\n_Static_assert(offsetof(struct FloatQuat,qi)==0,"qi");\n_Static_assert(offsetof(struct FloatQuat,qx)==4,"qx");\n_Static_assert(offsetof(struct FloatQuat,qy)==8,"qy");\n_Static_assert(offsetof(struct FloatQuat,qz)==12,"qz");\n')
print(json.dumps({'entry_sha256':sha(entry),'closure':[name for name,p in functions]+['five_sqrtf'],'definitions_preserved':len(extractions)},indent=2))
