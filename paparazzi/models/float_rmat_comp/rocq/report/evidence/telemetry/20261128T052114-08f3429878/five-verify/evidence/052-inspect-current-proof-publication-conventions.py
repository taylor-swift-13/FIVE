
from pathlib import Path
p=Path('paparazzi/models/float_rmat_reorthogonalize/rocq/report/evidence/telemetry/20261128T040906-6f74a7e400/five-verify/evidence/178-publish-current-proof-reports-runtime-and-contract.py')
s=p.read_text();print(s[:15500])
print('SUFFIX',s[15500:])
