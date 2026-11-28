from pathlib import Path
import json,sys,os
r=Path('/home/yangfp/five');sys.path.insert(0,str(r/'scripts'))
from five_telemetry import Run,dump,sha
from example_proof_gate import validate_current
from compcert_gate import check_spec_recheck
rel=r/'crazyflie/relations/pid_filtered_real_roundoff';a=rel/'attempts/001';case=r/'crazyflie/models/pidUpdate'
status=json.loads((rel/'problem/status.json').read_text());bindings=json.loads((a/'evidence/exact-bindings.json').read_text());assert status['status']=='proved' and len(status['requested_goals'])==354 and status['requested_goals']==[x['requested_goal']for x in bindings]
validate_current(r,rel/'problem',a,status)
run=Run(Path('/tmp/pid-filtered-current-run').read_text().strip());meta=run.read('run.json');assert meta['status']=='passed'
assert meta['commands'][-1]['status']=='passed' and meta['commands'][-1]['exit_code']==0 and meta['commands'][-1]['id'].endswith('kernel-requested-goals')
proof=json.loads((a/'evidence/proof-kernel-evidence.json').read_text());index=json.loads((a/'inputs.json').read_text());registered={str(Path(x['source']).resolve()):x.get('sha256')for x in meta['inputs']}
manifest0=json.loads((case/'align/model/compcert-manifest.json').read_text()); canonical={x['path']:x['sha256']for x in[manifest0['source'],manifest0['files']['Source.v'],manifest0['files']['Execution.v']]}
raw0=json.loads((a/'evidence/filtered-cbmc-properties.json').read_text()); bm=json.loads((r/raw0['run']/'run.json').read_text()); original_c=manifest0['source']['path']
assert raw0['input_sha256'][original_c]==canonical[original_c] and any(Path(x['source']).resolve()==(r/original_c).resolve() and x.get('sha256')==canonical[original_c]for x in bm['inputs'])
canonical_rocq={k:v for k,v in canonical.items()if k!=original_c}
for i,(name,h)in enumerate(canonical_rocq.items()):
 p=r/name;assert sha(p)==h,name
 if registered.get(str(p.resolve()))!=h:
  assert name==original_c or any(x.get('sha256')==h for x in run.read('run.json')['inputs']),('no checked model content alias',name)
  run.capture(p,'canonical-property-alias-'+str(i),'inputs')
evidence={**proof,'theorems':[x['theorem']for x in bindings[7:]],'dependency_sha256':{**proof['dependency_sha256'],**canonical_rocq},'provenance_inputs':{'original_c':{'kind':'frozen-c-provenance-not-rocq-compilation','path':original_c,'sha256':canonical[original_c],'backend_manifest':str((case/'align/model/compcert-manifest.json').relative_to(r)),'backend_manifest_sha256':sha(case/'align/model/compcert-manifest.json'),'cbmc_run':raw0['run'],'cbmc_command_id':raw0['command_id'],'binding':'Verified current C SHA equals pinned manifest.source and actual CBMC input snapshot; registered after kernel solely as source provenance.'}},'canonical_alias_scope':'Canonical Source/Execution paths are registered in the same kernel run after SHA equality to actual compiled snapshots. The original C is a provenance input verified against both pinned backend manifest and actual CBMC input snapshot; C was not compiled by Rocq. Harness/request/scope are bound by the separate actual CBMC ledger, not claimed as compiled kernel dependencies. Original proof/goal receipts and all theorem statements remain unchanged.'}
dump(a/'evidence/property-kernel-evidence.json',evidence)
raw=json.loads((a/'evidence/filtered-cbmc-properties.json').read_text());mapping=json.loads((a/'evidence/property-bindings.json').read_text());assert len(raw['properties'])==len(mapping['properties'])==347
manifest=json.loads((case/'align/model/compcert-manifest.json').read_text());execbind={x['path']:x['sha256']for x in[manifest['files']['Source.v'],manifest['files']['Execution.v']]}
ledger={'schema':'five-cbmc-rocq-recheck/1','status':'proved','request_sha256':raw['request_sha256'],'backend_manifest_sha256':sha(case/'align/model/compcert-manifest.json'),'verification_method':'traditional-bounded-model-checking','cbmc_run':raw['run'],'cbmc_command_id':raw['command_id'],'cbmc_json':raw['raw_json'],'cbmc_input_sha256':raw['input_sha256'],'model_reuse':'Original unrestricted immutable pidUpdate model, new true-filter harness and347-ID request; no reuse of the old false-filter scope.','properties':[]}
for p,m in zip(raw['properties'],mapping['properties']):
 assert p['property']==m['property_id'] and p['status']=='SUCCESS'
 ledger['properties'].append({'property_id':p['property'],'cbmc_status':p['status'],'status':'proved','theorem':m['theorem'],'scope':{'preconditions':str((a/'evidence/filtered-cbmc-scope.json').relative_to(r)),'location':p['sourceLocation'],'observation':p['description'],'calls':1,'unwind':128,'memory':'Initialized112-byte wrapper,96-byte PidObject at8, true flag; exact ten-float dirty-byte frame including nestedLP writes84/88','rocq_domain':'Contract.Precondition/FDomain current delaysS; raw harness subset initialB, as explicit in Spec.Assertion5/11. Configuration crazyflie/models/lpf2pApply/README.md#model-configuration','rocq_adapter':m['adapter'],'source_binding':str((a/'evidence/property-bindings.json').relative_to(r)),'meaning':m['meaning']},'evidence':[str((a/'evidence/property-kernel-evidence.json').relative_to(r))]})
ledgerp=a/'evidence/spec-recheck.json';dump(ledgerp,ledger)
result=check_spec_recheck(r,ledgerp,raw['request_sha256'],sha(case/'align/model/compcert-manifest.json'),manifest['source']['path'],execbind);assert result['proved']==347 and result['refuted']==0;dump(a/'evidence/ledger-validation.json',result)
run.render()
assert sha(rel/'problem/Spec.v')=='8c530bf0957b54802642a2f05940f47a2cfa924ed289739cff1f33784f0cff82'
print('Actualproved354; all347 scoped ledger entries passed; kernel',proof['command_id'])
