
from pathlib import Path
import subprocess,hashlib,json
root=Path('/home/yangfp/five');up=root/'_build/paparazzi/upstream'
for p in [Path('/AGENTS.md'),Path('/home/AGENTS.md'),Path('/home/yangfp/AGENTS.md'),root/'AGENTS.md',root/'paparazzi/AGENTS.md',root/'paparazzi/models/AGENTS.md']:
 if p.is_file():print('INSTRUCTIONS',str(p),p.read_text())
case=root/'paparazzi/models/float_quat_normalize';print('CASE_EXISTS',case.exists())
print('UPSTREAM_HEAD',subprocess.check_output(['git','-C',str(up),'rev-parse','HEAD'],text=True).strip())
for rel,ranges in [('sw/airborne/math/pprz_algebra_float.h',[(1,145),(330,408)]),('sw/airborne/math/pprz_algebra.h',[(1,110),(340,405)]),('sw/include/std.h',[(1,105)])]:
 p=up/rel;print('FILE',rel,'SHA256',hashlib.sha256(p.read_bytes()).hexdigest())
 lines=p.read_text().splitlines()
 for lo,hi in ranges:
  for i in range(lo,min(hi,len(lines))+1):print(f'{i}: {lines[i-1]}')
print('MODEL_EXAMPLE')
for rel in ['paparazzi/models/float_quat_vmult/prepare/handoff.json','paparazzi/models/float_quat_vmult/prepare/source/bindings.json']:
 p=root/rel;print('FILE',rel);print(p.read_text()[:11000])
