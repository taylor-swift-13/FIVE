
from pathlib import Path
import subprocess,json
root=Path.cwd();case='paparazzi/models/float_quat_normalize'
subprocess.run(['git','add','--',case],check=True)
rows=subprocess.check_output(['git','status','--porcelain=v1','--',case],text=True).splitlines()
staged=[r for r in rows if r[:1]in('A','M','R','C','D')]
untracked=[r for r in rows if r.startswith('??')]
print(json.dumps({'scope':case,'staged_paths':len(staged),'untracked_paths':len(untracked),'untracked_examples':untracked[:5],'commit_created':False},indent=2))
