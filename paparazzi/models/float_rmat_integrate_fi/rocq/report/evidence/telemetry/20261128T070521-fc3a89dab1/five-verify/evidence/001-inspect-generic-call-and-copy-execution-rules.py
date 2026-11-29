
from pathlib import Path
p=Path('paparazzi/relations/guidance_mode/support')
for f in p.rglob('CallPrefix.v'):print('FILE',f);print(f.read_text())
for f in p.rglob('ImmediateCall.v'):print('FILE',f);print(f.read_text())
print('COPY_SOURCE',Path('paparazzi/models/float_rmat_integrate_fi/align/model/Source.v').read_text().split('Definition f_five_memcpy36 :=')[1].split('Definition f_float_rmat_comp')[0])
