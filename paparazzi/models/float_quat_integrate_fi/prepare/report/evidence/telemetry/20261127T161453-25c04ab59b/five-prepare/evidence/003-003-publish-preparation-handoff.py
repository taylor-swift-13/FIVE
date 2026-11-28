
from pathlib import Path
import json,hashlib
c=Path('paparazzi/models/float_quat_integrate_fi');b=json.loads((c/'prepare/source/bindings.json').read_text())
def row(role,p):return {'role':role,'path':str(p.relative_to(c)),'sha256':hashlib.sha256(p.read_bytes()).hexdigest()}
out=[row('prepared_c',c/b['source']),row('bindings',c/'prepare/source/bindings.json'),row('prepared_types',c/'prepare/source/quat_types.h'),row('source_extraction',c/'prepare/extraction.json'),row('verification_request',c/'prepare/verification-request.json')]
manifest={'schema':'five-case-manifest/1','case_id':b['entry'],'entry':b['entry'],'target':b['target'],'stages':{'five-prepare':{'status':'passed','inputs':b['original_sources'],'outputs':out,'checks':['exact original definition/types preserved','strict GCC C99 syntax','LP64 type size/alignment/offset checks','actual CompCert compilation'],'call_closure':b['call_closure'],'limitations':b['correspondence_obligations']}}}
(c/'prepare/report/manifest.json').write_text(json.dumps(manifest,indent=2)+'\n')
(c/'prepare/handoff.json').write_text(json.dumps({'schema':'five-stage-handoff/1','case_id':b['entry'],'stage':'five-prepare','status':'passed','entry':b['entry'],'target':b['target'],'paths_relative_to':'case','outputs':out,'limitations':b['correspondence_obligations'],'cbmc_recheck':{'mode':'none'}},indent=2)+'\n')
(c/'prepare/report/report.md').write_text("""# float_quat_integrate_fi preparation

Original function definition, linkage, seven cached scalar locals, FloatQuat/FloatRates type definitions and arithmetic are preserved exactly. Original 0.5 double constants and all binary64/binary32 conversions are retained. Closure is one function with no external dependency, software replacement, loop, recursion, volatile or global state.

Strict GCC syntax, LP64 sizes/alignment/offset assertions and actual CompCert compilation passed. [Source](../source/float_quat_integrate_fi.c), [bindings](../source/bindings.json), [extraction](../extraction.json), [manifest](manifest.json), [recorded costs](costs.json). No finite-only or alias constraint clips the prepared input. No continuous-time integration accuracy or native hardware equivalence claim.
""")
