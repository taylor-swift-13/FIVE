from pathlib import Path
import sys,json
sys.path.insert(0,'scripts');from five_telemetry import Run
r=Run(json.load(open('_build/quat-rotation-ultra/ofquat-run.json'))['run']);maps=json.load(open('paparazzi/report/quat_rotation_paths/mappings.json'));maps['FiveRmatOfQuatNoError']='paparazzi/models/float_rmat_of_quat/rocq/no_error/problem';maps['FiveRmatOfQuatCase']='paparazzi/models/float_rmat_of_quat/rocq/support';maps['FiveRmatVmultCase']='paparazzi/models/float_rmat_vmult/rocq/support';maps['FiveRmatOfQuatRecheck']='paparazzi/models/float_rmat_of_quat/rocq/cbmc_recheck/problem';flags=[]
for n,p in maps.items():flags+=['-Q',str(Path(p).resolve()),n]
flags+=['-Q',str(Path('paparazzi/models/float_rmat_of_quat/rocq/no_error/attempts/001').resolve()),'FiveRmatOfQuatNoError','-Q',str(Path('paparazzi/models/float_rmat_of_quat/rocq/cbmc_recheck/attempts/001').resolve()),'FiveRmatOfQuatRecheck']
for p in sys.argv[1:]:r.command(['/home/yangfp/.opam/five/bin/rocq','compile',*flags,str(Path(p).resolve())],'ofquat-'+Path(p).stem,600);print('compiled',p)
