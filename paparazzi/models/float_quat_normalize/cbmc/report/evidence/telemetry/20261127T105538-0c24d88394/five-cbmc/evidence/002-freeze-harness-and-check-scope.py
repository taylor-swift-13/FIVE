
from pathlib import Path
import json,subprocess,hashlib,shutil
r=Path('/home/yangfp/five');c=r/'paparazzi/models/float_quat_normalize';d=c/'cbmc';(d/'report/evidence').mkdir(parents=True,exist_ok=True)
harness="""#include "../prepare/source/float_quat_normalize.c"
extern float nondet_float(void);
int main(void) {
  struct { uint32_t before; struct FloatQuat q; uint32_t after; } guarded;
  guarded.before = 0x13579bdfU;
  guarded.after = 0x2468ace0U;
  guarded.q.qi = nondet_float();
  guarded.q.qx = nondet_float();
  guarded.q.qy = nondet_float();
  guarded.q.qz = nondet_float();
  float_quat_normalize(&guarded.q);
  __CPROVER_assert(guarded.before == 0x13579bdfU, "caller prefix frame is preserved");
  __CPROVER_assert(guarded.after == 0x2468ace0U, "caller suffix frame is preserved");
  return 0;
}
"""
(d/'harness.c').write_text(harness)
cbmc=shutil.which('cbmc');v=subprocess.check_output([cbmc,'--version'],text=True).strip()
checks=['--bounds-check','--pointer-check','--div-by-zero-check','--signed-overflow-check','--undefined-shift-check','--unwinding-assertions']
argv=[cbmc,str(d/'harness.c'),'-I',str(c/'prepare/source'),'--function','main','--arch','x86_64','--os','linux','--little-endian','--floatbv','--unwind','1',*checks,'--json-ui']
scope={'schema':'five-cbmc-scope/1','method':'traditional-bounded-model-checking','entry':'float_quat_normalize','harness_entry':'main','input_domain':'Four arbitrary binary32 inputs, including nonfinite bit patterns, in a live writable initialized FloatQuat embedded between two initialized frame words.','input_assumptions':[],'unwinding':{'bound':1,'assertions':True,'source_loops':0,'recursion':False,'reason':'Software sqrt normalization/restoring steps are statically unrolled macros.'},'checks':checks,'floating_overflow':'Not treated as a C error; no float-overflow or NaN check requested.','observation':'Automatic memory/arithmetic properties plus two exact uint32 caller-frame assertions; no normalization-accuracy assertion.','argv':argv,'tool':{'path':cbmc,'version':v,'sha256':hashlib.sha256(Path(cbmc).read_bytes()).hexdigest()},'harness_sha256':hashlib.sha256((d/'harness.c').read_bytes()).hexdigest(),'source_sha256':hashlib.sha256((c/'prepare/source/float_quat_normalize.c').read_bytes()).hexdigest(),'cbmc_recheck':{'mode':'none'}}
(d/'request.json').write_text(json.dumps(scope,indent=2)+'\n');print(json.dumps({'version':v,'checks':checks,'scope_file':str(d/'request.json')},indent=2))
