
from pathlib import Path
root=Path.cwd()
for p in [Path('/AGENTS.md'),Path('/home/AGENTS.md'),Path('/home/yangfp/AGENTS.md'),root/'AGENTS.md',root/'paparazzi/AGENTS.md',root/'paparazzi/models/AGENTS.md']:
 if p.exists():print('INSTRUCTIONS',p,p.read_text())
for f in ['.agents/skills/five-verify/references/case-contract.md','examples/reference/model/README.md']:
 print('AUTHORITY',f);print(Path(f).read_text())
p=root/'paparazzi/models/float_rmat_comp/prepare/report/evidence/telemetry/20261128T051718-328512d089/five-prepare/evidence/002-freeze-original-source-and-check-target.py'
print('PREPARE_TEMPLATE',p.read_text())
