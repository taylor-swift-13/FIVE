
from pathlib import Path
import hashlib, json, os
root=Path('/home/yangfp/five');up=root/'_build/paparazzi/upstream'
for rel, ranges in [('sw/airborne/math/pprz_algebra_float.h',[(31,68),(376,392)]),('sw/airborne/math/pprz_algebra.h',[(36,48)])]:
 p=up/rel;print('SOURCE',rel,hashlib.sha256(p.read_bytes()).hexdigest());lines=p.read_text().splitlines()
 for lo,hi in ranges:
  for n in range(lo,hi+1):print(f'{n}: {lines[n-1]}')
for base in [root/'.tools/bin',Path('/home/yangfp/.opam/five/bin'),Path('/home/yangfp/.opam/five/lib/compcert'),Path('/home/yangfp/.opam/five/.opam-switch/sources')]:
 print('DIR',base)
 if base.exists():print([(p.name,str(p.resolve()) if p.is_symlink() else None) for p in base.iterdir() if base.name!='bin' or any(t in p.name for t in ['ccomp','clightgen','rocq'])])
for base in [Path('/home/yangfp/.opam/five/lib/compcert'),Path('/home/yangfp/.opam/five/.opam-switch/sources')]:
 if base.exists():
  for p in base.rglob('math.h'):print('MATH_HEADER',p)
