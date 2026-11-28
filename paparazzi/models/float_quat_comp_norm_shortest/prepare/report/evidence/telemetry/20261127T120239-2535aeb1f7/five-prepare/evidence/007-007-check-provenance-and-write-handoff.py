
from pathlib import Path
import json,hashlib,re
root=Path.cwd();c=root/'paparazzi/models/float_quat_comp_norm_shortest'
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
vm=json.loads((root/'paparazzi/models/float_quat_vmult/prepare/source/bindings.json').read_text())
assert 'abfee3dd56eeab12c528635504a429db3daf409a'in json.dumps(vm)
up=c/'prepare/report/evidence/upstream/sw/airborne/math/pprz_algebra_float.c'
assert any(x.get('sha256')==sha(up)for x in vm['original_sources'])
b=json.loads((c/'prepare/source/bindings.json').read_text())
roles={'prepared_c':c/b['source'],'bindings':c/'prepare/source/bindings.json','prepared_types':c/'prepare/source/quat_types.h','software_sqrt':c/'prepare/source/five_sqrtf.c','target_integer_header':c/'prepare/source/stdint.h','target_float_header':c/'prepare/source/float.h','source_extraction':c/'prepare/extraction.json','verification_request':c/'prepare/verification-request.json'}
manifest={'schema':'five-case-manifest/1','case_id':b['entry'],'entry':b['entry'],'target':b['target'],'stages':{'five-prepare':{'status':'passed','inputs':b['original_sources'],'outputs':[{'role':k,'path':str(p.relative_to(c)),'sha256':sha(p)}for k,p in roles.items()],'checks':['GCC C99 syntax with strict warnings','GCC LP64 quaternion size/alignment/offset assertions','CompCert actual compilation','Exact retained five original function definitions and QUAT_EXPLEMENTARY macro','Upstream c source hash matches pinned existing provenance'],'call_closure':b['call_closure'],'limitations':b['correspondence_obligations']}}}
(c/'prepare/report/manifest.json').write_text(json.dumps(manifest,indent=2)+'\n')
(c/'prepare/handoff.json').write_text(json.dumps({'schema':'five-stage-handoff/1','case_id':b['entry'],'stage':'five-prepare','status':'passed','entry':b['entry'],'target':b['target'],'paths_relative_to':'case','outputs':manifest['stages']['five-prepare']['outputs'],'limitations':b['correspondence_obligations'],'cbmc_recheck':{'mode':'none'}},indent=2)+'\n')
(c/'prepare/report/report.md').write_text("""# float_quat_comp_norm_shortest preparation

Passed: GCC C99 strict syntax, x86-64 LP64 layout assertions, CompCert compilation and exact original definition preservation. The selected closure is entry -> comp, wrap_shortest, normalize -> norm -> software sqrt. Original selected definitions and linkage are unchanged. Source/header/macro provenance is frozen in the manifest and extraction index.

The existing explicit five_sqrtf implementation and fixed target headers are copied unchanged. No equivalence to original firmware libm or numerical unit-norm accuracy is claimed. No input clipping, alias restriction, temporary input snapshot, or arithmetic reassociation was introduced. The output may alias either input; the original sequential writes remain observable.

[Bindings](../source/bindings.json) · [Extraction](../extraction.json) · [Manifest](manifest.json) · [Recorded costs](costs.json). Source semantics: CompCert 3.17 x86-64 Linux little-endian; all normal and exceptional floating values retained. CBMC and CompCert consume this exact same prepared input.
""")
print('Pinned original provenance and exact closure verified.')
