
from pathlib import Path
import re
root=Path.cwd()
for p in [Path('/AGENTS.md'),Path('/home/AGENTS.md'),Path('/home/yangfp/AGENTS.md'),root/'AGENTS.md',root/'paparazzi/AGENTS.md',root/'paparazzi/models/AGENTS.md']:
 if p.exists():print('INSTRUCTIONS',p,p.read_text())
for f in ['.agents/skills/five-verify/references/case-contract.md','examples/reference/model/README.md']:
 print('AUTHORITY',f);print(Path(f).read_text())
u=root/'paparazzi/models/float_rmat_comp/prepare/report/evidence/upstream/sw/airborne/math'
s=(u/'pprz_algebra_float.c').read_text();h=(u/'pprz_algebra_float.h').read_text()
for name in ['float_rmat_comp','float_rmat_integrate_fi']:
 a=s.index('void '+name+'(');b=s.index('\n}',a)+2;print(s[a:b])
for name in ['FloatRates','FloatRMat']:print(re.search(r'struct '+name+r'\s*\{.*?\};',h,re.S).group())
print('EXISTING_MEMCPY_BINDING',Path('paparazzi/models/float_rmat_vmult/prepare/source/bindings.json').read_text())
