
from pathlib import Path
import re
root=Path.cwd()
for p in [Path('/AGENTS.md'),Path('/home/AGENTS.md'),Path('/home/yangfp/AGENTS.md'),root/'AGENTS.md',root/'paparazzi/AGENTS.md',root/'paparazzi/models/AGENTS.md']:
 if p.exists():print('INSTRUCTIONS',str(p),p.read_text())
u=root/'paparazzi/models/float_quat_comp_norm_shortest/prepare/report/evidence/upstream/sw/airborne/math'
s=(u/'pprz_algebra_float.c').read_text()
for name in ['renorm_factor','float_rmat_reorthogonalize']:
 a=s.index(('static inline float 'if name=='renorm_factor'else'float ')+name+'(');b=s.index('\n}',a)+2;print(s[a:b])
for fn in ['pprz_algebra_float.h','pprz_algebra.h']:
 s=(u/fn).read_text()
 for name in ['FloatVect3','FloatRMat']:
  m=re.search(r'struct '+name+r'\s*\{.*?\};',s,re.S)
  if m:print(fn,m.group())
 lines=s.splitlines();i=0
 while i<len(lines):
  line=lines[i];i+=1
  if re.match(r'#define\s+(VECT3_DOT_PRODUCT|VECT3_SUM_SCALED|VECT3_CROSS_PRODUCT|VECT3_NORM2|MAT33_ROW_VECT3_SMUL|RMAT_ELMT)\b',line):
   chunk=[line]
   while chunk[-1].endswith('\\') and i<len(lines):chunk.append(lines[i]);i+=1
   print(fn,'\n'.join(chunk))
