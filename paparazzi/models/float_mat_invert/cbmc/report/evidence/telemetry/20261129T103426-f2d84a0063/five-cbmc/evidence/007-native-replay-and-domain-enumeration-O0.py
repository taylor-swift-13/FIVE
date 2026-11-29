from pathlib import Path
import json,subprocess,time
c=Path('/home/yangfp/five/paparazzi/models/float_mat_invert')
w=json.loads((c/'cbmc/cbmc-witness.json').read_text())['input']['matrix'];args=[str(x)for row in w for x in row]
p='/tmp/five-inverse-replay-O0'
print('CBMC_WITNESS',flush=True)
subprocess.run([p,*args],check=True)
print('MINIMAL_PERMUTATION',flush=True)
subprocess.run([p],check=True)
print('ALL_48',flush=True)
subprocess.run([p,'--all'],check=True)
time.sleep(0.06)
