
from pathlib import Path
import json
root=Path.cwd();c=root/'paparazzi/models/float_quat_comp_norm_shortest';state=json.loads(Path('/tmp/five-quat-comp-state.json').read_text());run=Path(state['runs']['five-cbmc'])
meta=json.loads((run/'run.json').read_text());cmd=next(x for x in meta['commands']if 'original-bmc-with-alias-selection'in x['id']);raw=json.loads((run/cmd['stdout']).read_text())
props=[row for b in raw for row in b.get('result',[])];assert props and all(x['status']=='SUCCESS'for x in props)
out={'status':'passed','verification_method':'traditional-bounded-model-checking','run':str(run.relative_to(root)),'command_id':cmd['id'],'json_stdout':str((run/cmd['stdout']).relative_to(root)),'property_count':len(props),'success':len(props),'failure':0,'unknown':0,'counterexamples':'not_applicable','scope':json.loads((c/'cbmc/request.json').read_text())}
(c/'cbmc/results.json').write_text(json.dumps(out,indent=2)+'\n');(c/'cbmc/properties.json').write_text(json.dumps(props,indent=2)+'\n')
(c/'cbmc/report').mkdir();(c/'cbmc/report/report.md').write_text(f"""# CBMC: passed

All {len(props)} emitted original properties are SUCCESS under traditional CBMC symbolic execution/BMC of the unchanged prepared closure. Four initialized quaternion slots carry arbitrary binary32 values; independently nondeterministic source and output indices cover separated objects, exact alias with either/both inputs and identical inputs. Prefix/suffix canaries are preserved. No finite-only restriction, contract replacement, NaN/overflow-as-error check, or Rocq recheck is used.

[Harness](../harness.c) · [Frozen scope](../request.json) · [Original property ledger](../properties.json) · [Results/command](../results.json) · [Recorded costs](costs.json). The original raw JSON and all checks/bounds remain in telemetry. The harness for-loop is fully unwound with bound 5 and unwinding assertions.
""")
print('SUCCESS properties:',len(props))
