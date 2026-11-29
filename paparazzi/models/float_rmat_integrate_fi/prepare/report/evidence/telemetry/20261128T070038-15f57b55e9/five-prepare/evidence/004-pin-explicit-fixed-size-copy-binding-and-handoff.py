
from pathlib import Path
import json,hashlib,subprocess
c=Path('paparazzi/models/float_rmat_integrate_fi');p=c/'prepare/source';sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
binding='''/* FIVE selected fixed-size memcpy binding, authored for this case.
 * Scope: size==36, aligned nonoverlapping FloatRMat objects.
 * CompCert struct assignment is a By_copy of all 36 memval bytes.
 * Not a general libc memcpy implementation. */
static void *five_memcpy36(void *dst, const void *src, unsigned long size)
{
  (void)size;
  *(struct FloatRMat *)dst = *(const struct FloatRMat *)src;
  return dst;
}
'''
(p/'five_memcpy36.c').write_text(binding)
f=p/'float_rmat_integrate_fi.c';s=f.read_text().replace('#include "matrix_types.h"','#include "matrix_types.h"\n#include "five_memcpy36.c"\n#define memcpy five_memcpy36');s+='\n#undef memcpy\n';f.write_text(s)
x=json.loads((p/'bindings.json').read_text());x['sha256']=sha(f);x['prepared_source']['sha256']=sha(f)
x['external_call_bindings']=[{'original':'memcpy','actual':'five_memcpy36','kind':'explicit internal fixed-36-byte C implementation selected for this case','path':'prepare/source/five_memcpy36.c','sha256':sha(p/'five_memcpy36.c'),'provenance':{'authored_for_case':'float_rmat_integrate_fi','upstream_library_implementation':None},'scope':'Call has constant size sizeof(FloatRMat)==36. Aligned nonoverlapping objects. CompCert By_copy copies all memval bytes. Helper deliberately ignores size and is not a general libc memcpy implementation.','implementation_verified':False,'correspondence':'Proof stage must establish exact 36-byte copy for the selected call. Native libc implementation equivalence remains outside scope.'}]
x['dependencies'].append({'path':'prepare/source/five_memcpy36.c','sha256':sha(p/'five_memcpy36.c')})
x['call_closure']['function_definitions']=['five_memcpy36','float_rmat_comp','float_rmat_integrate_fi'];x['call_closure']['external_calls_after_preparation']=[];x['call_closure']['complete_for_selected_binding']=True
x['external_environment']=[];x['unresolved_dependencies']=[]
x['correspondence_obligations']=['The original memcpy call is explicitly bound to the case-authored fixed-36-byte C helper; its exact byte copy at aligned disjoint matrix objects must be proved. It is not a general libc memcpy implementation.','No theorem claims original firmware libc implementation, complete firmware, GCC or native hardware equivalence.']
ex=json.loads((c/'prepare/extraction.json').read_text());ex['external_binding']='Original memcpy explicitly redirected by macro to case-authored five_memcpy36; original function bodies unchanged. Fixed-size scope and helper source retained.'
(c/'prepare/extraction.json').write_text(json.dumps(ex,indent=2)+'\n');x['extraction']['sha256']=sha(c/'prepare/extraction.json')
(p/'bindings.json').write_text(json.dumps(x,indent=2)+'\n')
for cmd in [
 ['gcc','-std=c99','-m64','-Wall','-Wextra','-Werror','-pedantic','-fno-fast-math','-ffp-contract=off','-fsyntax-only',str(f)],
 ['ccomp','-O0','-c',str(f),'-o','/tmp/five-rmat-integrate-prepared.o']]:
 subprocess.run(cmd,check=True);print('PASSED',cmd)
roles={'prepared_c':f,'bindings':p/'bindings.json','prepared_types':p/'matrix_types.h','memcpy_implementation':p/'five_memcpy36.c','source_extraction':c/'prepare/extraction.json','verification_request':c/'prepare/verification-request.json'}
out=[{'role':r,'path':str(v.relative_to(c)),'sha256':sha(v)}for r,v in roles.items()]
(c/'prepare/report/manifest.json').write_text(json.dumps({'schema':'five-case-manifest/1','entry':x['entry'],'target':x['target'],'outputs':out,'original_function_bodies_unchanged':True},indent=2)+'\n')
(c/'prepare/handoff.json').write_text(json.dumps({'schema':'five-stage-handoff/1','case_id':x['entry'],'stage':'five-prepare','entry':x['entry'],'status':'passed','target':x['target'],'paths_relative_to':'case','outputs':out,'limitations':x['correspondence_obligations'],'cbmc_recheck':{'mode':'none'}},indent=2)+'\n')
(c/'prepare/report/report.md').write_text('# Preparation: passed\n\nExact original float_rmat_integrate_fi, float_rmat_comp, FloatRates and FloatRMat frozen from Paparazzi abfee3dd56eeab12c528635504a429db3daf409a. Initializers, arithmetic association and call/store order unchanged. Source snapshots, definition hashes and license retained. C99/LP64/CompCert checks passed.\n\nThe initial frontend probe retained libc memcpy as an unsupported external call. Before CBMC/align, that call was explicitly bound to the case-authored five_memcpy36 helper. The helper uses actual C struct assignment, giving a CompCert By_copy of 36 memval bytes. Both backends consume the same prepared C/helper. Its scope is aligned nonoverlapping 36-byte matrix objects; size is not used to select a general memcpy length. The original call always has size 36. The proof stage must establish exact copy for this call. Native libc/full-firmware equivalence is not assumed.\n\n[Source](../source/float_rmat_integrate_fi.c), [binding](../source/five_memcpy36.c), [bindings](../source/bindings.json), [extraction](../extraction.json), [manifest](manifest.json), [costs](costs.json).\n')
print('PREPARED_SHA',sha(f))
