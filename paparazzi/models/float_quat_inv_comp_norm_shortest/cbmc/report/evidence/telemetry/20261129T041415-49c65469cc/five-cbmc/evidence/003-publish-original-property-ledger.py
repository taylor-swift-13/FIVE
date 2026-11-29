
from pathlib import Path
import json
root=Path.cwd();c=root/'paparazzi/models/float_quat_inv_comp_norm_shortest';run=Path(json.loads(Path('/tmp/five-qinvcomp-state.json').read_text())['runs']['five-cbmc']);meta=json.loads((run/'run.json').read_text())
cmd=next(x for x in meta['commands']if x['id'].endswith('traditional-bmc-quaternion-inverse-composition'))
props=[p for b in json.loads((run/cmd['stdout']).read_text())for p in b.get('result',[])];assert props and all(p['status']=='SUCCESS'for p in props)
(c/'cbmc/properties.json').write_text(json.dumps(props,indent=2)+'\n')
(c/'cbmc/results.json').write_text(json.dumps({'status':'passed','verification_method':'traditional-bounded-model-checking','run':str(run.relative_to(root)),'command_id':cmd['id'],'json_stdout':str((run/cmd['stdout']).relative_to(root)),'property_count':len(props),'success':len(props),'failure':0,'unknown':0,'counterexamples':'not_applicable','scope':json.loads((c/'cbmc/request.json').read_text()),'input_sha256':{str(Path(x['source']).relative_to(root)):x['sha256']for x in meta['inputs']}},indent=2)+'\n')
(c/'cbmc/report').mkdir()
(c/'cbmc/report/report.md').write_text(f'# CBMC: passed\n\nAll {len(props)} original properties pass under traditional BMC of unchanged C and concrete software sqrt. Inputs captured before invocation. Twelve arbitrary binary32 cells in three quaternions; all pointer positions selected independently, including exact aliases and disjoint objects. Both canaries and 48 outside-output byte checks pass. Original wrap/normalization/sqrt branches retained, no finite-only or unit-norm premise. Unwind 1 includes unwinding assertions. Finite layouts do not replace the Rocq memory-domain proof.\n\n[Harness](../harness.c), [scope](../request.json), [ledger](../properties.json), [results](../results.json), [costs](costs.json). No recheck requested.\n')
print('CBMC_SUCCESS',len(props))
