
from pathlib import Path
import re,json,hashlib,shutil,subprocess
root=Path.cwd();c=root/'paparazzi/models/float_rmat_comp_inv';p=c/'prepare/source';p.mkdir(parents=True)
prev=root/'paparazzi/models/float_rmat_reorthogonalize';u=prev/'prepare/report/evidence/upstream/sw/airborne/math'
for a in [Path('/AGENTS.md'),Path('/home/AGENTS.md'),Path('/home/yangfp/AGENTS.md')]:
 if a.exists():print('ANCESTOR_INSTRUCTIONS',a,a.read_text())
src=(u/'pprz_algebra_float.c').read_text();hdr=(u/'pprz_algebra_float.h').read_text();license=src[:src.index('*/')+2]
a=src.index('void float_rmat_comp_inv(');b=src.index('\n}',a)+2;body=src[a:b];typ=re.search(r'struct FloatRMat\s*\{.*?\};',hdr,re.S).group()
(p/'matrix_types.h').write_text(license+'\n#ifndef FIVE_RMAT_COMP_INV_TYPES\n#define FIVE_RMAT_COMP_INV_TYPES\n'+typ+'\n#endif\n')
(p/'float_rmat_comp_inv.c').write_text(license+'\n#include "matrix_types.h"\n\n'+body+'\n')
shutil.copyfile(prev/'prepare/source/COPYING.upstream',p/'COPYING.upstream')
snap=c/'prepare/report/evidence/upstream/sw/airborne/math';snap.mkdir(parents=True)
for fn in ['pprz_algebra_float.c','pprz_algebra_float.h']:shutil.copyfile(u/fn,snap/fn)
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
old=json.loads((prev/'prepare/source/bindings.json').read_text());x={k:old[k]for k in ['schema','c_dialect','target','compilation_options']}
x['target']['nan_policy']='CompCert target policy for ordinary float operations.'
x.update({'entry':'float_rmat_comp_inv','entry_signature':body[:body.index('\n{')],'source':'prepare/source/float_rmat_comp_inv.c','sha256':sha(p/'float_rmat_comp_inv.c'),'prepared_source':{'path':'prepare/source/float_rmat_comp_inv.c','sha256':sha(p/'float_rmat_comp_inv.c')},'preprocessor_arguments':['-Iprepare/source'],'external_call_bindings':[],'correspondence_obligations':['No theorem transfers this extracted entry to the complete firmware translation unit, GCC or native hardware.'],'original_sources':[{'path':str((snap/fn).relative_to(c)),'sha256':sha(snap/fn),'upstream_repository':'https://github.com/paparazzi/paparazzi','upstream_commit':'abfee3dd56eeab12c528635504a429db3daf409a','upstream_path':'sw/airborne/math/'+fn}for fn in ['pprz_algebra_float.c','pprz_algebra_float.h']],'dependencies':[{'path':'prepare/source/matrix_types.h','sha256':sha(p/'matrix_types.h')}],'call_closure':{'entry':'float_rmat_comp_inv','function_definitions':['float_rmat_comp_inv'],'external_calls_after_preparation':[],'function_pointers':[],'globals':[],'complete_for_selected_binding':True},'external_environment':[],'input_restrictions_added':[],'unresolved_dependencies':[]})
ex={'schema':'five-source-extraction/1','definitions':{'float_rmat_comp_inv':hashlib.sha256(body.encode()).hexdigest()},'types':{'FloatRMat':hashlib.sha256(typ.encode()).hexdigest()},'macros':[],'body_transformations':[],'external_binding':'No calls or external functions.'}
(c/'prepare/extraction.json').write_text(json.dumps(ex,indent=2)+'\n');x['extraction']={'path':'prepare/extraction.json','sha256':sha(c/'prepare/extraction.json')}
(p/'bindings.json').write_text(json.dumps(x,indent=2)+'\n')
req=json.loads(Path('/tmp/five-compinv-state.json').read_text())['request'];(c/'workflow-request.json').write_text(json.dumps(req,indent=2)+'\n')
req['target']=x['target'];(c/'prepare/verification-request.json').write_text(json.dumps(req,indent=2)+'\n')
(c/'prepare/report/evidence/layout.c').write_text('#include <stddef.h>\n#include "../../source/matrix_types.h"\n_Static_assert(sizeof(void*)==8,"ptr");\n_Static_assert(sizeof(float)==4 && sizeof(double)==8,"float");\n_Static_assert(sizeof(struct FloatRMat)==36 && _Alignof(struct FloatRMat)==4,"matrix");\n_Static_assert(offsetof(struct FloatRMat,m)==0,"m");\n')
for cmd in [
 ['gcc','-std=c99','-m64','-Wall','-Wextra','-Werror','-pedantic','-fno-fast-math','-ffp-contract=off','-fsyntax-only',str(p/'float_rmat_comp_inv.c')],
 ['gcc','-std=c11','-m64','-Wall','-Werror','-pedantic','-fsyntax-only',str(c/'prepare/report/evidence/layout.c')],
 ['ccomp','-O0','-c',str(p/'float_rmat_comp_inv.c'),'-o','/tmp/five-compinv-prepared.o']]:
 subprocess.run(cmd,check=True);print('PASSED',cmd)
roles={'prepared_c':p/'float_rmat_comp_inv.c','bindings':p/'bindings.json','prepared_types':p/'matrix_types.h','source_extraction':c/'prepare/extraction.json','verification_request':c/'prepare/verification-request.json'}
out=[{'role':r,'path':str(v.relative_to(c)),'sha256':sha(v)}for r,v in roles.items()]
(c/'prepare/report/manifest.json').write_text(json.dumps({'schema':'five-case-manifest/1','entry':x['entry'],'target':x['target'],'outputs':out,'original_function_bodies_unchanged':True},indent=2)+'\n')
(c/'prepare/handoff.json').write_text(json.dumps({'schema':'five-stage-handoff/1','case_id':x['entry'],'stage':'five-prepare','entry':x['entry'],'status':'passed','target':x['target'],'paths_relative_to':'case','outputs':out,'limitations':x['correspondence_obligations'],'cbmc_recheck':{'mode':'none'}},indent=2)+'\n')
(c/'prepare/report/report.md').write_text('# Preparation: passed\n\nExact original float_rmat_comp_inv and FloatRMat frozen from Paparazzi abfee3dd56eeab12c528635504a429db3daf409a. Transposed read indices, nine sequential assignments, floating-point association and pointer qualifiers are unchanged. No transitive macros or runtime calls. Original snapshots, definition hashes and license retained. GCC C99, C11 LP64 layout and CompCert O0 compilation passed.\n\n[Source](../source/float_rmat_comp_inv.c), [bindings](../source/bindings.json), [extraction](../extraction.json), [manifest](manifest.json), [costs](costs.json).\n')
print('PREPARED_SHA',x['sha256']);print(body)
