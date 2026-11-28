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
for i,(name,h)in enumerate(index['dependency_sha256'].items()):
 p=r/name;assert sha(p)==h,name
 if registered.get(str(p.resolve()))!=h:
  assert any(x.get('sha256')==h for x in run.read('run.json')['inputs']),('no checked content alias',name)
  run.capture(p,'canonical-property-alias-'+str(i),'inputs')
evidence={**proof,'theorems':[x['theorem']for x in bindings[7:]],'dependency_sha256':{**proof['dependency_sha256'],**index['dependency_sha256']},'canonical_alias_scope':'Canonical paths registered in the same actual kernel run only after SHA equality to captured compiled/extra source snapshots. No C/Rocq source or checked statement was changed; original proof and goal receipts remain.'}
dump(a/'evidence/property-kernel-evidence.json',evidence)
raw=json.loads((a/'evidence/filtered-cbmc-properties.json').read_text());mapping=json.loads((a/'evidence/property-bindings.json').read_text());assert len(raw['properties'])==len(mapping['properties'])==347
manifest=json.loads((case/'align/model/compcert-manifest.json').read_text());execbind={x['path']:x['sha256']for x in[manifest['source'],manifest['files']['Source.v'],manifest['files']['Execution.v']]}
ledger={'schema':'five-cbmc-rocq-recheck/1','status':'proved','request_sha256':raw['request_sha256'],'backend_manifest_sha256':sha(case/'align/model/compcert-manifest.json'),'verification_method':'traditional-bounded-model-checking','cbmc_run':raw['run'],'cbmc_command_id':raw['command_id'],'cbmc_json':raw['raw_json'],'cbmc_input_sha256':raw['input_sha256'],'model_reuse':'Original unrestricted immutable pidUpdate model, new true-filter harness and347-ID request; no reuse of the old false-filter scope.','properties':[]}
for p,m in zip(raw['properties'],mapping['properties']):
 assert p['property']==m['property_id'] and p['status']=='SUCCESS'
 ledger['properties'].append({'property_id':p['property'],'cbmc_status':p['status'],'status':'proved','theorem':m['theorem'],'scope':{'preconditions':str((a/'evidence/filtered-cbmc-scope.json').relative_to(r)),'location':p['sourceLocation'],'observation':p['description'],'calls':1,'unwind':128,'memory':'Initialized112-byte wrapper,96-byte PidObject at8, true flag; exact ten-float dirty-byte frame including nestedLP writes84/88','rocq_domain':'Contract.Precondition/FDomain current delaysS; raw harness subset initialB, as explicit in Spec.Assertion5/11. Configuration crazyflie/models/lpf2pApply/README.md#model-configuration','rocq_adapter':m['adapter'],'source_binding':str((a/'evidence/property-bindings.json').relative_to(r)),'meaning':m['meaning']},'evidence':[str((a/'evidence/property-kernel-evidence.json').relative_to(r))]})
ledgerp=a/'evidence/spec-recheck.json';dump(ledgerp,ledger)
result=check_spec_recheck(r,ledgerp,raw['request_sha256'],sha(case/'align/model/compcert-manifest.json'),manifest['source']['path'],execbind);assert result['proved']==347 and result['refuted']==0;dump(a/'evidence/ledger-validation.json',result)
run.render()
assert sha(rel/'problem/Spec.v')=='8c530bf0957b54802642a2f05940f47a2cfa924ed289739cff1f33784f0cff82'
print('Actualproved354; all347 scoped ledger entries passed; kernel',proof['command_id'])
