
from pathlib import Path
import subprocess,json,hashlib
p=Path('paparazzi/models/float_rmat_reorthogonalize')
x=json.loads((p/'prepare/source/bindings.json').read_text());assert x['sha256']==hashlib.sha256((p/x['source']).read_bytes()).hexdigest()
for cmd in [
 ['gcc','-std=c99','-m64','-Wall','-Wextra','-Werror','-pedantic','-fno-fast-math','-ffp-contract=off','-fsyntax-only',str(p/'prepare/source/float_rmat_reorthogonalize.c')],
 ['gcc','-std=c11','-m64','-Wall','-Werror','-pedantic','-fsyntax-only',str(p/'prepare/report/evidence/layout.c')],
 ['ccomp','-O0','-c',str(p/'prepare/source/float_rmat_reorthogonalize.c'),'-o','/tmp/five-reorth-prepared.o']]:
 subprocess.run(cmd,check=True);print('PASSED',cmd)
