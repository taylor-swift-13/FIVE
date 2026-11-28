
from pathlib import Path
import subprocess
c=Path('paparazzi/models/float_quat_comp_norm_shortest').resolve()
cmds=[['gcc','-std=c99','-m64','-Wall','-Wextra','-Werror','-pedantic','-fno-fast-math','-ffp-contract=off','-I'+str(c/'prepare/source'),'-fsyntax-only',str(c/'prepare/source/float_quat_comp_norm_shortest.c')],['gcc','-std=c11','-m64','-fsyntax-only',str(c/'prepare/layout.c')],['ccomp','-O0','-I'+str(c/'prepare/source'),'-c',str(c/'prepare/source/float_quat_comp_norm_shortest.c'),'-o','/tmp/five-quat-comp-prepared.o']]
for argv in cmds:subprocess.run(argv,check=True);print(argv)
