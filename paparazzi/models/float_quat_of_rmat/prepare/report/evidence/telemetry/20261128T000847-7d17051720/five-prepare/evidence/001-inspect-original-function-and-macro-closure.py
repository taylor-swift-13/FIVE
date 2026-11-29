
from pathlib import Path
import re,json
root=Path.cwd()
for p in [Path('/AGENTS.md'),Path('/home/AGENTS.md'),Path('/home/yangfp/AGENTS.md'),root/'AGENTS.md',root/'paparazzi/AGENTS.md',root/'paparazzi/models/AGENTS.md']:
 if p.exists():print('INSTRUCTIONS',str(p),p.read_text())
u=root/'paparazzi/models/float_quat_comp_norm_shortest/prepare/report/evidence/upstream/sw/airborne/math'
for fn in ['pprz_algebra_float.h','pprz_algebra.h']:
 s=(u/fn).read_text()
 for name in ['FloatQuat','FloatRMat']:
  m=re.search(r'struct '+name+r'\s*\{.*?\};',s,re.S)
  if m:print(fn,m.group())
 for line in s.splitlines():
  if re.match(r'#define\s+(MAT33_ELMT|RMAT_ELMT|RMAT_TRACE|MAT33_TRACE)\b',line):print(fn,line)
s=(u/'pprz_algebra_float.c').read_text();a=s.index('void float_quat_of_rmat(');b=s.index('\n}',a)+2;print(s[a:b])
