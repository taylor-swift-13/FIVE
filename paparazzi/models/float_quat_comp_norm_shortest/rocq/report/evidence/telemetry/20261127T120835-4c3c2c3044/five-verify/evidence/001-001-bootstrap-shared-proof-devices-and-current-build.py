
from pathlib import Path
import json
root=Path.cwd();old=root/'paparazzi/models/float_quat_normalize';c=root/'paparazzi/models/float_quat_comp_norm_shortest';s=c/'rocq/support';s.mkdir()
for name in ['QuatMemory.v','Locals.v','SoftwareSqrt.v','Norm.v','Atomic.v','CallAssign.v','Body.v','Closure.v','ClosureTermination.v','build.py','checker.py']:
 text=(old/'rocq/support'/name).read_text().replace('float_quat_normalize/','float_quat_comp_norm_shortest/').replace('FiveQuatNormalize','FiveQuatComp').replace('FiveQuatProof','FiveQuatCompProof').replace('FiveQuatNoError','FiveQuatCompNoError').replace('FiveQuatTermination','FiveQuatCompTermination')
 if name=='build.py':text=text.replace("CASE=ROOT/'paparazzi/models/float_quat_normalize'","CASE=ROOT/'paparazzi/models/float_quat_comp_norm_shortest'")
 (s/name).write_text(text)
for name in ['no_error','termination']:
 a=c/'rocq'/name/'attempts/001';a.mkdir(parents=True)
 text=(old/'rocq'/name/'attempts/001/Proof.v').read_text().replace('FiveQuatNormalize','FiveQuatComp').replace('FiveQuatProof','FiveQuatCompProof').replace('FiveQuatNoError','FiveQuatCompNoError').replace('FiveQuatTermination','FiveQuatCompTermination')
 if name=='termination':(a/'Proof.v').write_text(text)
 (a/'check.py').write_text((old/'rocq'/name/'attempts/001/check.py').read_text())
print('Fresh case-local devices; old case untouched.')
