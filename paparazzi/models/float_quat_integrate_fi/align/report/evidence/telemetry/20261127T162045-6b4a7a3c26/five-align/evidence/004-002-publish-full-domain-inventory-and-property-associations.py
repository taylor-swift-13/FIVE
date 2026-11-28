
from pathlib import Path
import json,hashlib
root=Path.cwd();c=root/'paparazzi/models/float_quat_integrate_fi'
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
r=json.loads((c/'cbmc/results.json').read_text());props=json.loads((c/'cbmc/properties.json').read_text());run=json.loads((root/r['run']/'run.json').read_text());inputs={str(Path(x['source']).relative_to(root)):x['sha256']for x in run['inputs']}
m={'schema':'five-cbmc-rocq-map/1','request_sha256':sha(c/'align/request.json'),'backend_manifest_sha256':sha(c/'align/model/compcert-manifest.json'),'verification_method':'traditional-bounded-model-checking','cbmc_run':r['run'],'cbmc_command_id':r['command_id'],'cbmc_json':r['json_stdout'],'cbmc_input_sha256':inputs,'cbmc_recheck':{'mode':'none'},'properties':[{'property_id':p['property'],'cbmc_status':p['status'],'scope':{'source_location':p.get('sourceLocation'),'description':p.get('description'),'input_scope':r['scope']},'rocq_goal':None,'mapping_status':'mapping-gap','proof_status':'not_requested','gaps':['Original property/source association retained; independent per-ID Rocq question deliberately not generated under mode none.']}for p in props],'retained_historical_harness_failure':'cbmc/evidence/initial-properties.json'}
(c/'align/spec-map.json').write_text(json.dumps(m,indent=2)+'\n');(c/'align/report').mkdir(exist_ok=True)
inv={'entry':'float_quat_integrate_fi','internal_functions':['float_quat_integrate_fi'],'external_calls':[],'function_pointers':[],'volatile':[],'assembly':[],'io':[],'domain':'unrestricted machine arguments/memory','full_execution_correspondence':'pending proof stage'}
(c/'align/report/interface-inventory.json').write_text(json.dumps(inv,indent=2)+'\n')
(c/'align/report/report.md').write_text("""# Csyntax/Cexec model: generated and provenance audited

Unchanged prepared C was exported by CompCert clightgen -csyntax into FiveQuatIntegrate; fresh source audit passed. Original arithmetic, binary64/binary32 conversions, cached locals and all raw machine/memory inputs remain. Entry is call-free, without runtime external/world/volatile/I/O/assembly dependencies.

[Source](../model/Source.v), [Execution](../model/Execution.v), [manifest](../model/compcert-manifest.json), [interface inventory](interface-inventory.json), [original property associations](../spec-map.json), [recorded costs](costs.json). All 238 final original CBMC IDs are retained. No per-ID question/recheck was generated. Initial unsupported harness memcpy failures are retained as history.

Generated Precondition/Obligations/Proofs are unproved scaffolding. Safety, termination and full execution correspondence are pending the proof stage. Generation/audit implementation issues found 0, resolved 0, open 0.
""")
