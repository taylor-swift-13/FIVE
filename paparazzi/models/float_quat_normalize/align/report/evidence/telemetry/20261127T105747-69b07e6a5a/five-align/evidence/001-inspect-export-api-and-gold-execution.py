
from pathlib import Path
r=Path('/home/yangfp/five')
for rel in ['scripts/compcert_backend.py','scripts/compcert-align.py','examples/models/sum3/align/model/Execution.v']:
 p=r/rel;print('FILE',rel)
 text=p.read_text();print(text[:29000] if 'backend' in rel else text[:17000])
