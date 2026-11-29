
from pathlib import Path
import subprocess
print(subprocess.run(['ccomp','-help'],capture_output=True,text=True).stdout)
for p in [Path('.tools/compcert'),Path('vendor/CompCert')]:print('SOURCE_DIR',p,p.exists())
p=Path('paparazzi/models/float_rmat_vmult/rocq/support/Memcpy.v');print(p.read_text()[:10000])
