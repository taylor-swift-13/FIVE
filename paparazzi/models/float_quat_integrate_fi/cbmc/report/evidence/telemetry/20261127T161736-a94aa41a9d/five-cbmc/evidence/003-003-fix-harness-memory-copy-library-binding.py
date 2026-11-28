
from pathlib import Path
import shutil,json
c=Path('paparazzi/models/float_quat_integrate_fi');ev=c/'cbmc/evidence';ev.mkdir()
shutil.copyfile(c/'cbmc/harness.c',ev/'harness-001-unsupported-builtin-memcpy.c')
p=c/'cbmc/harness.c';p.write_text('#include <string.h>\n'+p.read_text().replace('__builtin_memcpy','memcpy'))
(ev/'harness-repair.json').write_text(json.dumps({'finding':'CBMC 6.11 reports no body for __builtin_memcpy in the initial harness. This is an unsupported harness interface, not an implementation counterexample.','repair':'Use the standard string.h memcpy entry recognized by CBMC. Prepared implementation unchanged. Initial source snapshot and raw failed properties/traces retained.','initial_source':'harness-001-unsupported-builtin-memcpy.c'},indent=2)+'\n')
