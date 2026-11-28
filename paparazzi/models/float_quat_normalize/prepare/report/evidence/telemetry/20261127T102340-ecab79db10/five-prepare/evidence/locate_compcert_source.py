
from pathlib import Path
import os
base=Path('/home/yangfp/.opam/five/lib/coq/user-contrib/compcert')
print('CONTENTS',[(p.name,p.is_dir(),p.is_symlink(),str(p.resolve())) for p in base.iterdir()])
for p in base.iterdir():
 if p.is_dir():
  for f in p.glob('*'):
   if f.name in {'Builtins.v','Builtins.vo','Csyntax.v','Floats.v','C2C.ml','Builtins.ml'}:print('FILE',f,'RESOLVED',f.resolve())
print('SYSTEM_LIBM_SOURCE_PATHS')
for base in [Path('/home/yangfp/.opam/five/.opam-switch/build'),Path('/home/yangfp/.cache')]:
 if base.exists():print(base,[p.name for p in base.iterdir() if 'compcert' in p.name.lower()])
