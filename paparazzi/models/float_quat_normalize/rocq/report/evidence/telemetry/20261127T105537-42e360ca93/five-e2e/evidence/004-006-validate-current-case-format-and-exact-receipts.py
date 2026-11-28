
from pathlib import Path
import importlib.util,json,sys
root=Path.cwd();c=root/'paparazzi/models/float_quat_normalize';sys.path.insert(0,str(root/'scripts'))
sp=importlib.util.spec_from_file_location('metadata',root/'scripts/check-example-artifacts.py');m=importlib.util.module_from_spec(sp);sp.loader.exec_module(m)
actual=m.Validator(root,['high']);actual.case(c)
default=m.Validator(root);default.case(c)
out={'status':'passed'if not actual.errors else'failed','scope':'Gold problem/attempt format, current hash-bound exact proof receipts, stages and actual observed high runtime','errors':actual.errors,'default_reference_runtime_profile':{'status':'passed'if not default.errors else'differs','errors':default.errors},'actual_attempts':[str(p.relative_to(root))for p in actual.active]}
(c/'rocq/report/evidence/artifact-acceptance.json').write_text(json.dumps(out,indent=2)+'\n')
print(json.dumps(out,indent=2));assert not actual.errors
assert all('proof runtime model/effort:'in e for e in default.errors)
