
import subprocess
for name in ['no_error','termination']:
 subprocess.run(['python3','scripts/check-example-artifacts.py','--problem-only','paparazzi/models/float_rmat_reorthogonalize/rocq/'+name+'/problem'],check=True)
