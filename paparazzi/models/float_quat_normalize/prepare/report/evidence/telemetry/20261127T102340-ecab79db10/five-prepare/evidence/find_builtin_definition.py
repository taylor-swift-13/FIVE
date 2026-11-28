
from pathlib import Path
base=Path('/home/yangfp/.opam/five/lib/coq/user-contrib/compcert')
for p in base.rglob('*.v'):
 text=p.read_text(errors='replace')
 if 'standard_builtin_table' in text or 'platform_builtin_table' in text:
  lines=text.splitlines();print('BUILTIN_TABLE_FILE',p)
  for i,l in enumerate(lines,1):
   if 'builtin_table' in l or 'sqrt' in l or '__builtin' in l or 'fabs' in l:print(i,l)
for rel in ['common/Builtins.v']:
 print((base/rel).read_text()[:1800])
