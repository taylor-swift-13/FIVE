
from pathlib import Path
import subprocess
p=Path('paparazzi/models/float_quat_of_rmat')
commands=[
 ['gcc','-std=c99','-m64','-Wall','-Wextra','-Werror','-pedantic','-fno-fast-math','-ffp-contract=off','-fsyntax-only',str(p/'prepare/source/float_quat_of_rmat.c')],
 ['gcc','-std=c11','-m64','-Wall','-Werror','-pedantic','-fsyntax-only',str(p/'prepare/report/evidence/layout.c')],
 ['ccomp','-O0','-c',str(p/'prepare/source/float_quat_of_rmat.c'),'-o','/tmp/five-ofrmat-prepared.o']]
for cmd in commands:subprocess.run(cmd,check=True);print('PASSED',cmd)
