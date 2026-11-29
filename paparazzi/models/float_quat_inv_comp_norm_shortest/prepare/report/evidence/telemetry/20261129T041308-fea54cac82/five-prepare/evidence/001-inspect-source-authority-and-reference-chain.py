
from pathlib import Path
root=Path.cwd()
for p in [Path('/AGENTS.md'),Path('/home/AGENTS.md'),Path('/home/yangfp/AGENTS.md'),root/'AGENTS.md',root/'paparazzi/AGENTS.md',root/'paparazzi/models/AGENTS.md']:
 if p.exists():print('INSTRUCTIONS',p,p.read_text())
for f in ['.agents/skills/five-verify/references/case-contract.md','examples/reference/model/README.md']:
 print('AUTHORITY',f);print(Path(f).read_text())
p=root/'paparazzi/models/float_quat_comp_norm_shortest'
for f in ['prepare/source/float_quat_comp_norm_shortest.c','prepare/source/bindings.json','prepare/source/quat_types.h']:print('FILE',f);print((p/f).read_text())
print('SUPPORT',[x.name for x in(p/'rocq/support').iterdir()])
print('SPEC',(p/'rocq/no_error/problem/Spec.v').read_text())
