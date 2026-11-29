
from pathlib import Path
import json,hashlib,re,shutil,subprocess
root=Path.cwd();c=root/'paparazzi/models/float_quat_comp_inv_norm_shortest';ref=root/'paparazzi/models/float_quat_comp_norm_shortest';p=c/'prepare/source';p.mkdir(parents=True)
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
u=ref/'prepare/report/evidence/upstream/sw/airborne/math';snap=c/'prepare/report/evidence/upstream/sw/airborne/math';snap.mkdir(parents=True)
for fn in ['pprz_algebra_float.c','pprz_algebra_float.h','pprz_algebra.h']:shutil.copyfile(u/fn,snap/fn)
(c/'prepare/report/evidence/upstream/COPYING').write_bytes((ref/'prepare/report/evidence/upstream/COPYING').read_bytes())
src=(snap/'pprz_algebra_float.c').read_text();hdr=(snap/'pprz_algebra_float.h').read_text()
def definition(text,name):
 m=re.search(r'(?m)^(?:static inline )?(?:void|float) '+re.escape(name)+r'\(',text);assert m,name
 a=m.start();b=text.index('\n}',a)+2;return text[a:b]
selected={}
for name in ['float_quat_norm','float_quat_normalize','float_quat_wrap_shortest']:selected[name]=definition(hdr,name)
for name in ['float_quat_comp_inv','float_quat_comp_inv_norm_shortest']:selected[name]=definition(src,name)
s=(ref/'prepare/source/float_quat_comp_norm_shortest.c').read_text()
for old,new in [('float_quat_comp_norm_shortest','float_quat_comp_inv_norm_shortest'),('float_quat_comp','float_quat_comp_inv')]:
 oldbody=definition(s,old);s=s.replace(oldbody,selected[new],1)
for name,body in selected.items():assert body in s,name
f=p/'float_quat_comp_inv_norm_shortest.c';f.write_text(s)
for fn in ['quat_types.h','five_sqrtf.c','stdint.h','float.h','COPYING.upstream']:shutil.copyfile(ref/'prepare/source'/fn,p/fn)
x=json.loads((ref/'prepare/source/bindings.json').read_text().replace('float_quat_comp_norm_shortest','float_quat_comp_inv_norm_shortest').replace('"float_quat_comp"','"float_quat_comp_inv"'))
x['entry_signature']=selected['float_quat_comp_inv_norm_shortest'].split('\n{')[0];x['sha256']=sha(f);x['prepared_source']['sha256']=sha(f)
x['original_sources']=[{'path':str((snap/fn).relative_to(c)),'sha256':sha(snap/fn),'upstream_repository':'https://github.com/paparazzi/paparazzi','upstream_commit':'abfee3dd56eeab12c528635504a429db3daf409a','upstream_path':'sw/airborne/math/'+fn}for fn in ['pprz_algebra_float.c','pprz_algebra_float.h','pprz_algebra.h']]
ex={'schema':'five-source-extraction/1','definitions':{name:hashlib.sha256(body.encode()).hexdigest()for name,body in selected.items()},'types':{'FloatQuat':hashlib.sha256(re.search(r'struct FloatQuat\s*\{.*?\};',hdr,re.S).group().encode()).hexdigest()},'body_transformations':[],'macros':['SQUARE','QUAT_EXPLEMENTARY'],'external_binding':'Exact existing five_sqrtf C fixture; no native-libm/correct-rounding equivalence assumed.','source_parameter_roles':{'output':'a2b','first_input':'a2c','second_input':'b2c'}}
(c/'prepare/extraction.json').write_text(json.dumps(ex,indent=2)+'\n');x['extraction']={'path':'prepare/extraction.json','sha256':sha(c/'prepare/extraction.json')}
(p/'bindings.json').write_text(json.dumps(x,indent=2)+'\n')
req=json.loads(Path('/tmp/five-qcompinv-state.json').read_text())['request'];(c/'workflow-request.json').write_text(json.dumps(req,indent=2)+'\n')
req['target']=x['target'];(c/'prepare/verification-request.json').write_text(json.dumps(req,indent=2)+'\n')
(c/'prepare/report/evidence/layout.c').write_text('#include <stddef.h>\n#include "../../source/quat_types.h"\n_Static_assert(sizeof(void*)==8,"ptr");\n_Static_assert(sizeof(float)==4 && sizeof(double)==8,"float");\n_Static_assert(sizeof(struct FloatQuat)==16 && _Alignof(struct FloatQuat)==4,"quat");\n_Static_assert(offsetof(struct FloatQuat,qz)==12,"qz");\n')
for cmd in [
 ['gcc','-std=c99','-m64','-Wall','-Wextra','-Werror','-pedantic','-fno-fast-math','-ffp-contract=off','-I'+str(p),'-fsyntax-only',str(f)],
 ['gcc','-std=c11','-m64','-Wall','-Werror','-pedantic','-fsyntax-only',str(c/'prepare/report/evidence/layout.c')],
 ['ccomp','-O0','-I'+str(p),'-c',str(f),'-o','/tmp/five-qcompinv-prepared.o']]:
 subprocess.run(cmd,check=True);print('PASSED',cmd)
roles={'prepared_c':f,'bindings':p/'bindings.json','prepared_types':p/'quat_types.h','software_sqrt':p/'five_sqrtf.c','target_integer_header':p/'stdint.h','target_float_header':p/'float.h','source_extraction':c/'prepare/extraction.json','verification_request':c/'prepare/verification-request.json'}
out=[{'role':r,'path':str(v.relative_to(c)),'sha256':sha(v)}for r,v in roles.items()]
(c/'prepare/report/manifest.json').write_text(json.dumps({'schema':'five-case-manifest/1','entry':x['entry'],'target':x['target'],'outputs':out,'original_function_bodies_unchanged':True},indent=2)+'\n')
(c/'prepare/handoff.json').write_text(json.dumps({'schema':'five-stage-handoff/1','case_id':x['entry'],'entry':x['entry'],'stage':'five-prepare','status':'passed','target':x['target'],'paths_relative_to':'case','outputs':out,'limitations':x['correspondence_obligations'],'cbmc_recheck':{'mode':'none'}},indent=2)+'\n')
(c/'prepare/report/report.md').write_text('# Preparation: passed\n\nExact original comp_inv -> wrap_shortest -> normalize -> norm call closure frozen from Paparazzi abfee3dd56eeab12c528635504a429db3daf409a. Struct, macros, all original signs/arithmetic association, sequential stores, sign/norm threshold branches and linkage retained. Software sqrt is explicitly the same existing frozen five_sqrtf C fixture for both backends. No native-libm/correct-rounding theorem. Target syntax/layout and CompCert O0 compilation passed.\n\n[Source](../source/float_quat_comp_inv_norm_shortest.c), [bindings](../source/bindings.json), [extraction](../extraction.json), [manifest](manifest.json), [costs](costs.json).\n')
print('PREPARED_SHA',sha(f))
