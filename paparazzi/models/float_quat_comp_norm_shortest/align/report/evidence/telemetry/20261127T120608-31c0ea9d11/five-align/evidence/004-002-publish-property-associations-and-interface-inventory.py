
from pathlib import Path
import json,hashlib,re
root=Path.cwd();c=root/'paparazzi/models/float_quat_comp_norm_shortest'
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
res=json.loads((c/'cbmc/results.json').read_text());props=json.loads((c/'cbmc/properties.json').read_text())
inputs={}
run=json.loads((root/res['run']/'run.json').read_text())
for row in run['inputs']:
 p=Path(row['source'])
 if p.suffix in('.c','.h','.json'):inputs[str(p.relative_to(root))]=row['sha256']
mapping={'schema':'five-cbmc-rocq-map/1','request_sha256':sha(c/'align/request.json'),'backend_manifest_sha256':sha(c/'align/model/compcert-manifest.json'),'verification_method':'traditional-bounded-model-checking','cbmc_run':res['run'],'cbmc_command_id':res['command_id'],'cbmc_json':res['json_stdout'],'cbmc_input_sha256':inputs,'cbmc_recheck':{'mode':'none'},'properties':[{'property_id':p['property'],'cbmc_status':p['status'],'scope':{'source_location':p.get('sourceLocation'),'description':p.get('description'),'input_scope':res['scope'],'observation':'Original UB/memory/frame assertion under its recorded harness and bounds.'},'rocq_goal':None,'mapping_status':'mapping-gap','proof_status':'not_requested','gaps':['Original source/property association retained. Independent per-ID Rocq question/proposition is intentionally not generated because generate excludes recheck.']}for p in props]}
(c/'align/spec-map.json').write_text(json.dumps(mapping,indent=2)+'\n')
inventory={'entry':'float_quat_comp_norm_shortest','internal_functions':['float_quat_comp_norm_shortest','float_quat_comp','float_quat_wrap_shortest','float_quat_normalize','float_quat_norm','five_sqrtf'],'reachable_external_calls':[],'function_pointers':[],'volatile_accesses':[],'inline_assembly':[],'io':[],'binding':'sqrtf explicitly replaced by the actual frozen included five_sqrtf C; no original libm equivalence claim','full_execution_correspondence':'pending five-verify','input_domain':'Unrestricted model arguments/memory; no proof precondition enforced by Execution.'}
(c/'align/report/interface-inventory.json').parent.mkdir(exist_ok=True);(c/'align/report/interface-inventory.json').write_text(json.dumps(inventory,indent=2)+'\n')
(c/'align/report/report.md').write_text(f"""# CompCert model: generated and provenance audited

The original prepared six-function closure was exported by CompCert 3.17 clightgen -csyntax into FiveQuatComp.Source; Execution wraps original Cexec and retains unrestricted machine arguments/memory and all successors. Fresh source audit passed. Generated parameterized Precondition, Obligations and Proofs remain scaffolding; program properties and full execution correspondence are pending the proof stage.

[Model](../model/Source.v) · [Execution](../model/Execution.v) · [Manifest](../model/compcert-manifest.json) · [Interface inventory](interface-inventory.json) · [Property associations](../spec-map.json) · [Recorded costs](costs.json).

All {len(props)} original CBMC IDs and source locations are retained. Per-ID Rocq goals remain explicit mapping gaps because the user excluded recheck question generation. This is not a reproof. Reachable user externals, callbacks, volatile I/O and assembly: none after the explicit concrete software sqrt binding. Original libm/IEEE accuracy correspondence is not claimed.

Generation/audit implementation issues found 0, resolved 0, open 0. Semantic proof obligations are separate and pending; no arithmetic/type/AST normalization or input clipping was used.
""")
print('Original IDs retained:',len(props))
