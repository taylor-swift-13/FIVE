
from pathlib import Path
import json
root=Path.cwd();c=root/'paparazzi/models/float_quat_of_rmat';st=json.loads(Path('/tmp/five-ofrmat-state.json').read_text());run=Path(st['runs']['five-cbmc']);meta=json.loads((run/'run.json').read_text())
cmd=next(x for x in meta['commands']if x['id'].endswith('traditional-bmc-all-branches-and-byte-frame'))
props=[p for b in json.loads((run/cmd['stdout']).read_text())for p in b.get('result',[])]
assert props and all(p['status']=='SUCCESS'for p in props)
(c/'cbmc/properties.json').write_text(json.dumps(props,indent=2)+'\n')
(c/'cbmc/results.json').write_text(json.dumps({'status':'passed','verification_method':'traditional-bounded-model-checking','run':str(run.relative_to(root)),'command_id':cmd['id'],'json_stdout':str((run/cmd['stdout']).relative_to(root)),'property_count':len(props),'success':len(props),'failure':0,'unknown':0,'counterexamples':'not_applicable','scope':json.loads((c/'cbmc/request.json').read_text()),'input_sha256':{str(Path(x['source']).relative_to(root)):x['sha256']for x in meta['inputs']}},indent=2)+'\n')
(c/'cbmc/report').mkdir()
(c/'cbmc/report/report.md').write_text(f'# CBMC: passed\n\nAll {len(props)} original properties pass under traditional BMC of unchanged prepared C with explicit pre-command input snapshots. All binary32 values and all four source branches are retained. The harness uses initialized 144-byte shared union storage, nine output quaternion positions and four matrix positions, covering selected exact/partial overlaps and disjoint layouts. Both canaries and all outside-output byte assertions pass.\n\nNo finite-only, orthogonal-matrix or numerical unit-norm premise. These finite harness layouts do not establish a universal alias theorem. Unwind 1 includes unwinding assertions. No Rocq recheck was requested.\n\n[Harness](../harness.c), [request](../request.json), [complete original ledger](../properties.json), [results and actual command](../results.json), [costs](costs.json).\n')
print('CBMC_SUCCESS',len(props))
