
from pathlib import Path
import json,sys,importlib.util
root=Path.cwd();c=root/'paparazzi/models/float_quat_comp_norm_shortest';sys.path.insert(0,str(root/'scripts'))
sp=importlib.util.spec_from_file_location('v',root/'scripts/check-example-artifacts.py');m=importlib.util.module_from_spec(sp);sp.loader.exec_module(m)
actual=m.Validator(root,['high']);actual.case(c)
default=m.Validator(root);default.case(c)
d={'status':'passed'if not actual.errors else'failed','scope':'Gold artifact format, current source/snapshot hashes, exact goal/certificate/kernel receipts; actual observed high configuration','errors':actual.errors,'reference_default_runtime_profile':{'status':'differs'if default.errors else'passed','errors':default.errors}}
(c/'rocq/report/evidence/artifact-acceptance.json').write_text(json.dumps(d,indent=2)+'\n');print(json.dumps(d,indent=2));assert not actual.errors
assert all('proof runtime model/effort:'in e for e in default.errors)
