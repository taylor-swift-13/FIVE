
from pathlib import Path
import json
root=Path.cwd();c=root/'paparazzi/models/float_rmat_integrate_fi';run=Path(json.loads(Path('/tmp/five-rmat-integrate-state.json').read_text())['runs']['five-cbmc']);meta=json.loads((run/'run.json').read_text())
cmd=next(x for x in meta['commands']if x['id'].endswith('traditional-bmc-matrix-integration'))
props=[p for b in json.loads((run/cmd['stdout']).read_text())for p in b.get('result',[])];assert props and all(p['status']=='SUCCESS'for p in props)
(c/'cbmc/properties.json').write_text(json.dumps(props,indent=2)+'\n')
(c/'cbmc/results.json').write_text(json.dumps({'status':'passed','verification_method':'traditional-bounded-model-checking','run':str(run.relative_to(root)),'command_id':cmd['id'],'json_stdout':str((run/cmd['stdout']).relative_to(root)),'property_count':len(props),'success':len(props),'failure':0,'unknown':0,'counterexamples':'not_applicable','scope':json.loads((c/'cbmc/request.json').read_text()),'input_sha256':{str(Path(x['source']).relative_to(root)):x['sha256']for x in meta['inputs']}},indent=2)+'\n')
(c/'cbmc/report').mkdir()
(c/'cbmc/report/report.md').write_text(f'# CBMC: passed\n\nAll {len(props)} original properties pass under traditional BMC of the exact prepared C and fixed-size copy helper. Inputs captured before invocation. Shared union of two matrices/six rate objects, 18 arbitrary binary32 cells and arbitrary dt. Independent selections include overlapping/disjoint layouts. Both canaries and 72 outside-output byte checks pass. Unwind 1 includes unwinding assertions. No numerical/finite-only premise. Finite harness layouts do not replace the Rocq memory-domain proof.\n\n[Harness](../harness.c), [scope](../request.json), [ledger](../properties.json), [results](../results.json), [costs](costs.json). No recheck requested.\n')
print('CBMC_SUCCESS',len(props))
