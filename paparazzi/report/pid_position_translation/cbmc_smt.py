import sys,json
sys.path.insert(0,'paparazzi/report/pid_position_translation');from stages import *
r=Run(json.loads((BASE/'cbmc-run.json').read_text())['run']);p=CASE/'cbmc'
args=['/home/yangfp/five/.tools/cbmc/usr/bin/cbmc',str(p/'harness.c'),'-I',str(CASE/'prepare/source'),'--function','main','--64','--little-endian','--bounds-check','--pointer-check','--signed-overflow-check','--undefined-shift-check','--unwind','1','--unwinding-assertions','--json-ui','--z3','--fpa']
try:r.command(args,label='safety-equality-smt-z3-fpa',timeout=180)
except RuntimeError as e:print(e)
r.command(args[:-2]+['--show-properties'],label='retry-emitted-property-index',timeout=30)
print(r.folder)
