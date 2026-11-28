from pathlib import Path
import json,sys
R=Path.cwd();sys.path.insert(0,'scripts');from five_telemetry import Run
C=R/'paparazzi/models/float_rmat_of_quat';P=R/'paparazzi/report/quat_rotation_paths';run=Run(json.load(open('_build/quat-rotation-ultra/ofquat-run.json'))['run']);M=json.load(open(P/'mappings.json'))
M.update({'FiveRmatOfQuatCase':'paparazzi/models/float_rmat_of_quat/rocq/support','FiveRmatVmultCase':'paparazzi/models/float_rmat_vmult/rocq/support','FiveRmatOfQuatNoError':'paparazzi/models/float_rmat_of_quat/rocq/no_error/problem','FiveRmatOfQuatRecheck':'paparazzi/models/float_rmat_of_quat/rocq/cbmc_recheck/problem'})
modules={'FiveRmatOfQuatNoError.Proof':'paparazzi/models/float_rmat_of_quat/rocq/no_error/attempts/001/Proof.v','FiveRmatOfQuatRecheck.Proof':'paparazzi/models/float_rmat_of_quat/rocq/cbmc_recheck/attempts/001/Proof.v'}
for kind,ns,goal,theorem in [('no_error','FiveRmatOfQuatNoError','NoError','no_error_proved'),('cbmc_recheck','FiveRmatOfQuatRecheck','AllOriginal87','all_original_87_proved')]:
 A=C/'rocq'/kind/'attempts/001';A.mkdir(parents=True,exist_ok=True)
 text='''#!/usr/bin/env python3
from pathlib import Path
import argparse,importlib.util,json
A=Path(__file__).resolve().parent
R=A.parents[6]
s=importlib.util.spec_from_file_location("quat_receipts",R/"paparazzi/report/quat_rotation_paths/evidence_tools.py")
h=importlib.util.module_from_spec(s);s.loader.exec_module(h)
p=argparse.ArgumentParser();p.add_argument("--record-run");a=p.parse_args()
c=json.loads((A/"check-config.json").read_text());c["root"]=str(R)
print(json.dumps(h.check(c,a.record_run),indent=2))
'''
 (A/'check.py').write_text(text)
 config={'root':str(R),'attempt':str(A.relative_to(R)),'namespace':ns,'mappings':M,'modules':modules,'imports':[ns+'.Spec',ns+'.Proof'],'goal_bindings':[{'requested_goal':goal,'theorem':ns+'.Proof.'+theorem,'type':ns+'.Spec.'+goal}],'build':'_build/quat-rotation-ultra/ofquat-proof/checked-20261120T102324','extra_inputs':[str((C/x).relative_to(R))for x in ['prepare/source/bindings.json','prepare/verification-request.json','align/request.json','align/model/compcert-manifest.json','cbmc/properties.json']]+[str((run.folder/'evidence/runtime-configuration.json').relative_to(R)),str((A/'check-config.json').relative_to(R))],'gate_inputs':[str((C/x).relative_to(R))for x in ['prepare/source/float_rmat_of_quat.c','align/model/Source.v','align/model/Execution.v','prepare/source/quat_types.h']]}
 (A/'check-config.json').write_text(json.dumps(config,indent=2)+'\n')
 import importlib.util
 spec=importlib.util.spec_from_file_location('evidence_tools',P/'evidence_tools.py');mod=importlib.util.module_from_spec(spec);spec.loader.exec_module(mod)
 print(json.dumps(mod.check(config,str(run.folder)),indent=2),flush=True)
