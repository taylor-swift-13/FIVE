
from pathlib import Path
import subprocess
c=Path('paparazzi/models/float_quat_derivative_lagrange').resolve()
for a in [
 ['gcc','-std=c99','-m64','-Wall','-Wextra','-Werror','-pedantic','-fno-fast-math','-ffp-contract=off','-I'+str(c/'prepare/source'),'-fsyntax-only',str(c/'prepare/source/float_quat_derivative_lagrange.c')],
 ['gcc','-std=c11','-m64','-fsyntax-only',str(c/'prepare/layout.c')],
 ['ccomp','-O0','-I'+str(c/'prepare/source'),'-c',str(c/'prepare/source/float_quat_derivative_lagrange.c'),'-o','/tmp/five-lagrange-prepared.o']]:
 subprocess.run(a,check=True);print(a)
