
from pathlib import Path
import json
root=Path.cwd();c=root/'paparazzi/models/float_quat_integrate_fi';st=json.loads(Path('/tmp/five-integrate-state.json').read_text());run=Path(st['runs']['five-cbmc']);meta=json.loads((run/'run.json').read_text())
cmd=next(x for x in meta['commands']if 'traditional-bmc-standard-memory-copy'in x['id']);raw=json.loads((run/cmd['stdout']).read_text());props=[x for b in raw for x in b.get('result',[])];assert props and all(x['status']=='SUCCESS'for x in props)
initial=next(x for x in meta['commands']if 'traditional-bmc-with-byte-frame'in x['id']);old=json.loads((run/initial['stdout']).read_text())
(c/'cbmc/evidence/initial-properties.json').write_text(json.dumps([x for b in old for x in b.get('result',[])],indent=2)+'\n')
result={'status':'passed','verification_method':'traditional-bounded-model-checking','run':str(run.relative_to(root)),'command_id':cmd['id'],'json_stdout':str((run/cmd['stdout']).relative_to(root)),'property_count':len(props),'success':len(props),'failure':0,'unknown':0,'counterexamples':'not_applicable for final ledger; initial unsupported harness interface retained separately','scope':json.loads((c/'cbmc/request.json').read_text()),'historical_attempts':[{'command_id':initial['id'],'status':'failed','reason':'unsupported __builtin_memcpy harness interface; repaired without touching prepared C','properties':'cbmc/evidence/initial-properties.json'}]}
(c/'cbmc/results.json').write_text(json.dumps(result,indent=2)+'\n');(c/'cbmc/properties.json').write_text(json.dumps(props,indent=2)+'\n')
(c/'cbmc/report').mkdir()
(c/'cbmc/report/report.md').write_text(f"""# CBMC: passed

All {len(props)} final emitted properties are SUCCESS under traditional BMC of unchanged prepared C, arbitrary binary32 values/dt, and selected overlapping same-storage quaternion/rates layouts. All bytes outside the selected 16-byte output and both external canaries are unchanged.

Concrete boundary facts pass: finite dt=0 with zero rates can change -0 to +0; dt=0 with infinite angular rate can produce NaN; zero rates with infinite dt can produce NaN. These bit/classification witnesses do not establish universal identities or Rocq rechecks. No finite-only assumption restricts the main check.

The first harness used unsupported __builtin_memcpy; its real no-body failures and source are retained under evidence. The final harness uses standard string.h memcpy recognized by CBMC. Prepared implementation bytes did not change.

[Harness](../harness.c), [scope](../request.json), [original final ledger](../properties.json), [results/command/history](../results.json), [recorded costs](costs.json). Function and driver loops are absent; unwind 1 has unwinding assertions.
""")
print('SUCCESS',len(props))
