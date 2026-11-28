from pathlib import Path
import sys,json
sys.path.insert(0,'scripts');from five_telemetry import Run
r=Run(json.load(open('_build/quat-rotation-ultra/initial-run.json'))['run']);M=json.load(open('paparazzi/report/quat_rotation_paths/mappings.json'));M.update({'FiveQuatVmultCase':'paparazzi/models/float_quat_vmult/rocq/support','FiveRmatOfQuatCase':'paparazzi/models/float_rmat_of_quat/rocq/support','FiveRmatVmultCase':'paparazzi/models/float_rmat_vmult/rocq/support'});flags=[]
for n,p in M.items():flags+=['-Q',str(Path(p).resolve()),n]
for p in sys.argv[1:]:r.command(['/home/yangfp/.opam/five/bin/rocq','compile',*flags,str(Path(p).resolve())],'initial-'+Path(p).stem,600);print('compiled',p)
