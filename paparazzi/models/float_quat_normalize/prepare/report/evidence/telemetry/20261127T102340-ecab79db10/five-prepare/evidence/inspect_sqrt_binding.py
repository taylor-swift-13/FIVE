
from pathlib import Path
import os
for base in [Path('/home/yangfp'),Path('/home/yangfp/.opam/five/lib/compcert/include')]:
 print('DIR',base)
 if base.exists():print([p.name for p in base.iterdir() if base.name=='include' or 'compcert' in p.name.lower()])
base=Path('/home/yangfp/.opam/five/lib/coq/user-contrib/compcert')
print('COQBASE',base,base.exists())
for b in [base,Path('/home/yangfp/.opam/five/lib/compcert/include')]:
 if not b.exists():continue
 for p in b.rglob('*'):
  if p.is_file() and p.suffix in {'.v','.h','.ml'}:
   text=p.read_text(errors='replace')
   hits=[(i,l.strip()) for i,l in enumerate(text.splitlines(),1) if 'sqrt' in l.lower()]
   if hits and (p.name in {'Builtins.v','C2C.ml','Builtins.ml','__builtin.h'} or p.suffix=='.h'):print('SQRT',p,hits[:40])
