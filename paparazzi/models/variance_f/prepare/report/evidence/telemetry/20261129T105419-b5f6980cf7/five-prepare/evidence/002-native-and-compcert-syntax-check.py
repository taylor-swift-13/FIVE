import subprocess,time
from pathlib import Path
p=Path('paparazzi/models/variance_f/prepare/source/variance_f.c')
subprocess.run(['gcc','-std=c99','-Wall','-Wextra','-pedantic-errors','-fsyntax-only',str(p)],check=True)
subprocess.run(['ccomp','-c','-O0','-I',str(p.parent),str(p),'-o','/tmp/five-variance-original.o'],check=True)
time.sleep(.06)
