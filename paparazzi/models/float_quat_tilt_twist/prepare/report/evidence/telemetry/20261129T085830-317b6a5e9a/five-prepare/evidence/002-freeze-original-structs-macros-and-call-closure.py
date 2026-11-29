
from pathlib import Path
import json,hashlib,re,shutil,subprocess
root=Path.cwd();c=root/'paparazzi/models/float_quat_tilt_twist';ref=root/'paparazzi/models/float_quat_inv_comp_norm_shortest';p=c/'prepare/source';p.mkdir(parents=True)
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
u=ref/'prepare/report/evidence/upstream/sw/airborne/math';snap=c/'prepare/report/evidence/upstream/sw/airborne/math';snap.mkdir(parents=True)
for fn in ['pprz_algebra_float.c','pprz_algebra_float.h','pprz_algebra.h']:shutil.copyfile(u/fn,snap/fn)
shutil.copyfile(ref/'prepare/report/evidence/upstream/COPYING',c/'prepare/report/evidence/upstream/COPYING')
src=(snap/'pprz_algebra_float.c').read_text();hdr=(snap/'pprz_algebra_float.h').read_text()
def definition(text,name):
 m=re.search(r'(?m)^(?:static inline )?(?:void|float) '+re.escape(name)+r'\(',text);assert m,name
 return text[m.start():text.index('\n}',m.start())+2]
names=['float_quat_norm','float_quat_normalize','float_quat_inv_comp','float_quat_wrap_shortest','float_quat_inv_comp_norm_shortest','float_quat_invert','float_quat_vmult','float_quat_tilt_twist']
selected={n:definition(hdr if n in ['float_quat_norm','float_quat_normalize','float_quat_wrap_shortest','float_quat_invert']else src,n)for n in names}
license=src[:src.index('*/')+2]
s=license+'\n#include <float.h>\n#include "quat_types.h"\n#include "five_sqrtf.c"\n#define sqrtf five_sqrtf\n\n'+'\n\n'.join(selected[n]for n in names)+'\n#undef sqrtf\n'
f=p/'float_quat_tilt_twist.c';f.write_text(s)
types={n:re.search(r'struct '+n+r'\s*\{.*?\};',hdr,re.S).group()for n in ['FloatQuat','FloatVect3']}
macros={}
for fn in ['pprz_algebra.h','pprz_algebra_float.h']:
 lines=(snap/fn).read_text().splitlines(keepends=True);i=0
 while i<len(lines):
  chunk=lines[i];i+=1;m=re.match(r'#define\s+(\w+)',chunk)
  if not m:continue
  while chunk.rstrip('\n\r').endswith('\\')and i<len(lines):chunk+=lines[i];i+=1
  macros[m.group(1)]=chunk.rstrip('\n')
needed=set();todo=[]
for body in selected.values():todo+=re.findall(r'\b[A-Z][A-Z0-9_]+\b',body)
while todo:
 n=todo.pop()
 if n not in macros or n in needed:continue
 needed.add(n);todo+=re.findall(r'\b[A-Z][A-Z0-9_]+\b',macros[n].split(None,2)[-1])
(p/'quat_types.h').write_text(license+'\n#ifndef FIVE_TILT_TWIST_TYPES\n#define FIVE_TILT_TWIST_TYPES\n'+'\n\n'.join([*types.values(),*[macros[n]for n in macros if n in needed]])+'\n#endif\n')
for fn in ['five_sqrtf.c','stdint.h','float.h','COPYING.upstream']:shutil.copyfile(ref/'prepare/source'/fn,p/fn)
x=json.loads((ref/'prepare/source/bindings.json').read_text());x['entry']='float_quat_tilt_twist';x['entry_signature']=selected['float_quat_tilt_twist'].split('\n{')[0];x['source']='prepare/source/float_quat_tilt_twist.c';x['sha256']=sha(f);x['prepared_source']={'path':x['source'],'sha256':sha(f)}
x['original_sources']=[{'path':str((snap/fn).relative_to(c)),'sha256':sha(snap/fn),'upstream_repository':'https://github.com/paparazzi/paparazzi','upstream_commit':'abfee3dd56eeab12c528635504a429db3daf409a','upstream_path':'sw/airborne/math/'+fn}for fn in ['pprz_algebra_float.c','pprz_algebra_float.h','pprz_algebra.h']]
x['dependencies']=[{'path':'prepare/source/'+fn,'sha256':sha(p/fn)}for fn in ['quat_types.h','five_sqrtf.c','stdint.h','float.h']]
x['call_closure'].update({'entry':'float_quat_tilt_twist','function_definitions':names+['five_sqrtf'],'runtime_branches':'Original sign wrapping, norm > FLT_MIN and concrete software sqrt branches, no clipping/alias adaptation.'})
ex={'schema':'five-source-extraction/1','definitions':{n:hashlib.sha256(v.encode()).hexdigest()for n,v in selected.items()},'types':{n:hashlib.sha256(v.encode()).hexdigest()for n,v in types.items()},'macros':sorted(needed),'macro_definition_sha256':{n:hashlib.sha256(macros[n].encode()).hexdigest()for n in needed},'body_transformations':[],'external_binding':'Exact existing five_sqrtf C fixture; no original-libm/correct-rounding equivalence.'}
(c/'prepare/extraction.json').write_text(json.dumps(ex,indent=2)+'\n');x['extraction']={'path':'prepare/extraction.json','sha256':sha(c/'prepare/extraction.json')}
(p/'bindings.json').write_text(json.dumps(x,indent=2)+'\n')
req=json.loads(Path('/tmp/five-tilttwist-state.json').read_text())['request'];(c/'workflow-request.json').write_text(json.dumps(req,indent=2)+'\n');req['target']=x['target'];(c/'prepare/verification-request.json').write_text(json.dumps(req,indent=2)+'\n')
(c/'prepare/report/evidence/layout.c').write_text('#include <stddef.h>\n#include "../../source/quat_types.h"\n_Static_assert(sizeof(void*)==8,"ptr");\n_Static_assert(sizeof(float)==4 && sizeof(double)==8,"float");\n_Static_assert(sizeof(struct FloatQuat)==16 && _Alignof(struct FloatQuat)==4,"quat");\n_Static_assert(sizeof(struct FloatVect3)==12 && _Alignof(struct FloatVect3)==4,"vec");\n')
for cmd in [
 ['gcc','-std=c99','-m64','-Wall','-Wextra','-Werror','-pedantic','-fno-fast-math','-ffp-contract=off','-I'+str(p),'-fsyntax-only',str(f)],
 ['gcc','-std=c11','-m64','-Wall','-Werror','-pedantic','-fsyntax-only',str(c/'prepare/report/evidence/layout.c')],
 ['ccomp','-O0','-I'+str(p),'-c',str(f),'-o','/tmp/five-tilttwist-prepared.o']]:
 subprocess.run(cmd,check=True);print('PASSED',cmd)
roles={'prepared_c':f,'bindings':p/'bindings.json','prepared_types':p/'quat_types.h','software_sqrt':p/'five_sqrtf.c','target_integer_header':p/'stdint.h','target_float_header':p/'float.h','source_extraction':c/'prepare/extraction.json','verification_request':c/'prepare/verification-request.json'}
out=[{'role':r,'path':str(v.relative_to(c)),'sha256':sha(v)}for r,v in roles.items()]
(c/'prepare/report/manifest.json').write_text(json.dumps({'schema':'five-case-manifest/1','entry':x['entry'],'target':x['target'],'outputs':out,'original_function_bodies_unchanged':True},indent=2)+'\n')
(c/'prepare/handoff.json').write_text(json.dumps({'schema':'five-stage-handoff/1','case_id':x['entry'],'entry':x['entry'],'stage':'five-prepare','status':'passed','target':x['target'],'paths_relative_to':'case','outputs':out,'limitations':x['correspondence_obligations'],'cbmc_recheck':{'mode':'none'}},indent=2)+'\n')
(c/'prepare/report/report.md').write_text('# Preparation: passed\n\nOriginal tilt/twist entry, invert, vector multiplication, inverse-composition/wrap/normalize/norm, two structs and full macro closure frozen from Paparazzi abfee3dd56eeab12c528635504a429db3daf409a. Initializers, binary64 constants, all arithmetic signs/association, linkage and sequential stores/calls unchanged. Existing concrete software sqrt is identical for both backends; no native-libm/accuracy theorem. No runtime external calls. C99, LP64 layout and CompCert compilation passed.\n\n[Source](../source/float_quat_tilt_twist.c), [bindings](../source/bindings.json), [extraction](../extraction.json), [manifest](manifest.json), [costs](costs.json).\n')
print('PREPARED_SHA',sha(f));print('MACROS',sorted(needed))
