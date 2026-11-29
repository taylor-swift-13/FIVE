
import subprocess
for name in ['no_error','termination']:
 subprocess.run(['python3','scripts/check-example-artifacts.py','--problem-only','paparazzi/models/float_quat_of_rmat/rocq/'+name+'/problem'],check=True)
