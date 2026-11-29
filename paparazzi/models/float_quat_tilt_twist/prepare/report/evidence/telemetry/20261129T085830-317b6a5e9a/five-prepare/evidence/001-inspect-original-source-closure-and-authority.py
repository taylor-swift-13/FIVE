
from pathlib import Path
import re
root=Path.cwd()
for p in [Path('/AGENTS.md'),Path('/home/AGENTS.md'),Path('/home/yangfp/AGENTS.md'),root/'AGENTS.md',root/'paparazzi/AGENTS.md',root/'paparazzi/models/AGENTS.md']:
 if p.exists():print('INSTRUCTIONS',p,p.read_text())
for f in ['.agents/skills/five-verify/references/case-contract.md','examples/reference/model/README.md']:print('AUTHORITY',f);print(Path(f).read_text())
u=root/'paparazzi/models/float_quat_inv_comp_norm_shortest/prepare/report/evidence/upstream/sw/airborne/math'
for fn,names in [('pprz_algebra_float.c',['float_quat_vmult','float_quat_tilt_twist']),('pprz_algebra_float.h',['float_quat_invert','FloatVect3'])]:
 s=(u/fn).read_text()
 for name in names:
  if name=='FloatVect3':print(re.search(r'struct FloatVect3\s*\{.*?\};',s,re.S).group());continue
  m=re.search(r'(?m)^(?:static inline )?(?:void|float) '+name+r'\(',s);assert m
  print(s[m.start():s.index('\n}',m.start())+2])
p=root/'paparazzi/models/float_quat_vmult'
print('VMULT_SOURCE',(p/'prepare/source/float_quat_vmult.c').read_text())
print('VMULT_SUPPORT',[f.name for f in(p/'rocq/support').iterdir()])
