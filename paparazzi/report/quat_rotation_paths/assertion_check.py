from pathlib import Path
import sys,json
sys.path.insert(0,'scripts');from five_telemetry import Run
r=Run(json.load(open('_build/quat-rotation-ultra/assertion-run.json'))['run']);M=json.load(open('paparazzi/report/quat_rotation_paths/mappings.json'));M.update({'FiveRmatVmultCase':'paparazzi/models/float_rmat_vmult/rocq/support'});flags=[]
for n,p in M.items():flags+=['-Q',str(Path(p).resolve()),n]
r.command(['/home/yangfp/.opam/five/bin/rocq','compile',*flags,str(Path('paparazzi/relations/quat_rotation_paths/support/Assertion.v').resolve())],'assertion-compile',600)
print('compiled',flush=True)
if '--kernel'in sys.argv:
 print(r.command(['/home/yangfp/.opam/five/bin/rocq','check','-silent',*flags,'FiveQuatRotationSupport.Assertion'],'assertion-independent-kernel',600)['id'],flush=True)
