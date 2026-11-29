from pathlib import Path
p=Path('paparazzi/models/float_rmat_reorthogonalize/align/report/evidence/telemetry')
for f in p.rglob('*.py'):print('SCRIPT',f);print(f.read_text())