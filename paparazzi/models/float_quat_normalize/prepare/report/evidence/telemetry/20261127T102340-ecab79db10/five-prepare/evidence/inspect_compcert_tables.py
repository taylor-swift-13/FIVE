
from pathlib import Path
base=Path('/home/yangfp/.opam/five/lib/coq/user-contrib/compcert')
for rel in ['common/Builtins.v','lib/Floats.v','cparser','driver']:
 p=base/rel;print('FILE',p)
 if p.is_dir():print([q.name for q in p.iterdir()]);continue
 lines=p.read_text().splitlines()
 if rel=='common/Builtins.v':
  for i,l in enumerate(lines,1):
   if 'builtin_function_table' in l or 'lookup_builtin_function' in l or '__builtin_' in l or 'standard_builtin' in l:print(i,l)
 else:
  for i,l in enumerate(lines,1):
   if 'sqrt' in l: print(i,l)
