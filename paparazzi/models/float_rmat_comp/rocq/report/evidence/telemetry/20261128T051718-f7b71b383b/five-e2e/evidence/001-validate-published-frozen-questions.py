import subprocess
for n in ['no_error','termination']:subprocess.run(['python3','scripts/check-example-artifacts.py','--problem-only','paparazzi/models/float_rmat_comp/rocq/'+n+'/problem'],check=True)