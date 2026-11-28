
from pathlib import Path
import json,hashlib
c=Path('paparazzi/models/float_quat_derivative_lagrange');b=json.loads((c/'prepare/source/bindings.json').read_text())
def row(role,p):return {'role':role,'path':str(p.relative_to(c)),'sha256':hashlib.sha256(p.read_bytes()).hexdigest()}
out=[row(role,c/'prepare/source'/name)for role,name in [('prepared_c','float_quat_derivative_lagrange.c'),('bindings','bindings.json'),('prepared_types','quat_types.h'),('software_sqrt','five_sqrtf.c'),('target_integer_header','stdint.h')]]
out+=[row('source_extraction',c/'prepare/extraction.json'),row('verification_request',c/'prepare/verification-request.json')]
man={'schema':'five-case-manifest/1','case_id':b['entry'],'entry':b['entry'],'target':b['target'],'stages':{'five-prepare':{'status':'passed','inputs':b['original_sources'],'outputs':out,'checks':['Exact selected function/type/macro definitions and linkage','GCC C99 strict syntax','LP64 struct and IEEE sizes/layout assertions','Actual CompCert compilation'],'limitations':b['correspondence_obligations']}}}
(c/'prepare/report/manifest.json').write_text(json.dumps(man,indent=2)+'\n')
(c/'prepare/handoff.json').write_text(json.dumps({'schema':'five-stage-handoff/1','case_id':b['entry'],'entry':b['entry'],'stage':'five-prepare','status':'passed','target':b['target'],'paths_relative_to':'case','outputs':out,'limitations':b['correspondence_obligations'],'cbmc_recheck':{'mode':'none'}},indent=2)+'\n')
(c/'prepare/report/report.md').write_text("""# float_quat_derivative_lagrange preparation

Original derivative and norm definitions, FloatQuat/FloatRates/SQUARE, linkage, arithmetic association and sequential output writes are preserved. Closure: derivative -> norm -> unchanged concrete software sqrt. The explicit sqrtf binding matches the previously frozen implementation; no original-libm equivalence is asserted.

Strict C99 syntax, LP64 float/double/struct layout and actual CompCert compilation passed. No finite-only or alias restriction was introduced. [Source](../source/float_quat_derivative_lagrange.c), [bindings](../source/bindings.json), [extraction](../extraction.json), [manifest](manifest.json), [recorded costs](costs.json). No mathematical norm-stabilization/derivative-accuracy or native hardware theorem is claimed.
""")
