
from pathlib import Path
r=Path('/home/yangfp/five')
for p in (r/'crazyflie').rglob('TargetTermination.v'):
 if 'evidence' not in p.parts:print('TARGET_TERMINATION',p.relative_to(r),p.stat().st_size)
base=r/'paparazzi/relations/guidance_mode/support/software'
for name in ['FunctionEntry.v','SourceCertificate.v','FlatStatements.v','ValueStatementSound.v','LocalMemory.v']:
 p=base/name;print('FILE',name);print(p.read_text()[:19000])
