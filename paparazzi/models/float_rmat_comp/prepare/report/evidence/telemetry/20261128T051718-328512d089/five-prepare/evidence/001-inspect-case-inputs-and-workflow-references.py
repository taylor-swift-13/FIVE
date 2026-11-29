
from pathlib import Path
import json
root=Path.cwd();ref=root/'paparazzi/models/float_rmat_reorthogonalize'
for p in [root/'AGENTS.md',root/'paparazzi/AGENTS.md',root/'paparazzi/models/AGENTS.md']:
 print('AGENTS',p,p.read_text()if p.exists()else'absent')
for name in ['five-prepare','five-cbmc','five-align']:
 p=root/'.agents/skills'/name/'SKILL.md';print('SKILL',name);print(p.read_text())
for p in (ref/'prepare/report/evidence/telemetry').rglob('*.py'):
 print('PREPARE_SCRIPT',p);print(p.read_text())
print('BINDINGS', (ref/'prepare/source/bindings.json').read_text())
