
from pathlib import Path
p=Path('paparazzi/models/float_rmat_reorthogonalize')
for f in (p/'cbmc/report/evidence/telemetry').rglob('*.py'):print('SCRIPT',f);print(f.read_text())
print('REQUEST',(p/'align/request.json').read_text())
for p in ['.agents/skills/five-verify/references/run-contract.md','.agents/skills/five-verify/references/proof-evidence.md','.agents/skills/five-align/references/compcert-alignment.md']:print('REFERENCE',p);print(Path(p).read_text())
