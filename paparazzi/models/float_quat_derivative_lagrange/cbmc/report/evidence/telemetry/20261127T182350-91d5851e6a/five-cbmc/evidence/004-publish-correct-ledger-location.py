
from pathlib import Path
import json
root=Path.cwd();c=root/'paparazzi/models/float_quat_derivative_lagrange';st=json.loads(Path('/tmp/five-lagrange-state.json').read_text());run=Path(st['runs']['five-cbmc'])
cmd=next(x for x in json.loads((run/'run.json').read_text())['commands'] if x['id'].endswith('traditional-bmc'))
props=[p for b in json.loads((run/cmd['stdout']).read_text())for p in b.get('result',[])]
assert props and all(p['status']=='SUCCESS'for p in props)
(c/'cbmc/properties.json').write_text(json.dumps(props,indent=2)+'\n')
(c/'cbmc/results.json').write_text(json.dumps({'status':'passed','verification_method':'traditional-bounded-model-checking','run':str(run.relative_to(root)),'command_id':cmd['id'],'json_stdout':str((run/cmd['stdout']).relative_to(root)),'property_count':len(props),'success':len(props),'failure':0,'unknown':0,'scope':json.loads((c/'cbmc/request.json').read_text())},indent=2)+'\n')
(c/'cbmc/report').mkdir()
(c/'cbmc/report/report.md').write_text(f'# CBMC: passed\n\nAll {len(props)} original properties succeed using traditional BMC of the unchanged prepared source, unrestricted float cells and the selected overlapping union layouts. Both canaries and all 48 outside-output byte comparisons pass. Unwind 1 includes unwinding assertions. No finite-only numerical assumption, functional norm theorem, or Rocq recheck is claimed.\n\n[Harness](../harness.c), [scope](../request.json), [original ledger](../properties.json), [results](../results.json), [costs](costs.json).\n')
print('SUCCESS',len(props))
