from pathlib import Path
import json,sys,subprocess,collections
r=Path('/home/yangfp/five');sys.path.insert(0,str(r/'scripts'))
from five_telemetry import sha
from compcert_gate import check_spec_recheck
from example_proof_gate import validate_current
base=r/'crazyflie/relations/pid_reset_filter_history';a=base/'attempts/001';rel=lambda p:str(Path(p).relative_to(r));dump=lambda p,x:p.write_text(json.dumps(x,indent=2)+'\n')
actual=json.loads((base/'problem/status.json').read_text());bindings=json.loads((a/'evidence/exact-bindings.json').read_text())['bindings'];assert actual['status']=='proved'and len(actual['requested_goals'])==470 and actual['requested_goals']==[x['requested_goal']for x in bindings];validate_current(r,base/'problem',a,actual)
raw=json.loads((a/'evidence/cbmc-properties.json').read_text());props=raw['properties'];propbindings=json.loads((a/'evidence/property-bindings.json').read_text());assert len(props)==len(propbindings)==460 and [x['property']for x in props]==[x['requested_goal']for x in propbindings];assert sum(x['status']=='FAILURE'for x in props)==1
req=json.loads((a/'evidence/inputs/request.json').read_text());assert sha(a/'evidence/inputs/request.json')==raw['request_sha256']
for name,hv in req['source_input_sha256'].items():assert sha(r/name)==hv
receipt=json.loads((a/'evidence/kernel-evidence.json').read_text());v=json.loads((a/'evidence/goal-validation.json').read_text());run=json.loads((r/receipt['run']/'run.json').read_text());assert run['status']=='passed'
aliases={};links=[]
for case in ['pidReset','pidUpdate']:
 for name in ['Source.v','Execution.v']:
  path=r/'crazyflie/models'/case/'align/model'/name;src=rel(path);hv=sha(path);snapshot=next(x['snapshot']for x in v['inputs']if x['path']==src);assert receipt['dependency_sha256'][snapshot]==hv
  assert any(x['source']==str(path)and x['sha256']==hv for x in run['inputs'])
  aliases[src]=hv;links.append({'canonical':src,'sha256':hv,'actual_compiled_snapshot':snapshot,'meaning':'Canonical model identity input captured before independent kernel; same bytes as actual compiled Source/Execution. Not a new canonical-path compilation claim.'})
property_receipt=a/'evidence/property-kernel-evidence.json';dump(property_receipt,{**receipt,'dependency_sha256':{**receipt['dependency_sha256'],**aliases},'canonical_model_aliases':links})
replay=a/'evidence/counterexample-replay.json';d=json.loads(replay.read_text());assert d['actual_trace_steps']==1392 and d['memory_prefix']['actual_source_write_count']==30;d['rocq']={'status':'proved','exact_goals':470,'kernel_evidence':rel(a/'evidence/kernel-evidence.json'),'goal_validation':rel(a/'evidence/goal-validation.json'),'nonvacuity':'Actual12 allocations+2packet stores from every starting memory','driver':'Four real calls, newReset ge twice then originalPID ge twice, with exact original callA/storeA/callB/storeB order and8 CompCert memcpy observers','full_main_extraction_claimed':False};dump(replay,d)
ledger={'schema':'five-cbmc-rocq-recheck/1','status':'proved','verification_method':'traditional-bounded-model-checking','request_sha256':raw['request_sha256'],'backend_manifest_sha256':req['models'][1]['sha256'],'model_manifests':req['models'],'cbmc_run':raw['run'],'cbmc_command_id':raw['command_id'],'cbmc_json':raw['raw_stdout'],'cbmc_input_sha256':req['source_input_sha256'],'properties':[]}
for p,b in zip(props,propbindings):
 status='proved'if p['status']=='SUCCESS'else'refuted';row={'property_id':p['property'],'cbmc_status':p['status'],'status':status,'scope':{'preconditions':rel(a/'evidence/inputs/scope.json'),'source_location':p['sourceLocation'],'observation':p['description'],'rocq_adapter':b['definition'],'adapter_meaning':b['meaning'],'source_binding':rel(a/'evidence/property-bindings.json'),'canonical_spec':rel(base/'problem/Spec.v'),'memory':'Two initialized112-byte packets,96-byte PID at8;12 distinct caller buffers;8 actual memcpy,4 actual Csem calls and2 actual return stores; all15 stage ranges; exact bits/frame','source_semantics':'Reset calls use newReset ge; update/actualLP calls use immutable oldPID ge. Actual bytes/loads bridge the distinct composite tags; whole environments are never equated. No full-main extracted execution claim.','scope_of_math':'Every actual PID and LP reachable floating operation has finite-result guard; original PID div denominators nonzero. Scope retains all52 current math IDs, including2divzero.'},'theorem':b['theorem'],'evidence':[rel(property_receipt)]}
 if status=='refuted':row['counterexample_replay']=rel(replay)
 ledger['properties'].append(row)
path=a/'evidence/spec-recheck.json';dump(path,ledger)
checked=check_spec_recheck(r,rel(path),raw['request_sha256'],req['models'][1]['sha256'],'crazyflie/models/pidUpdate/prepare/source/pidUpdate.c',aliases);assert checked['proved']==459 and checked['refuted']==1
dump(a/'evidence/ledger-validation.json',{'status':'passed','gate':'compcert_gate.check_spec_recheck','proved':459,'refuted':1,'actual_trace_steps':1392,'execution_bindings':aliases,'result':checked})
actuals=[]
for folder,count in [(r/'crazyflie/models/pidReset/rocq/no_error',4),(r/'crazyflie/models/pidReset/rocq/termination',1),(r/'crazyflie/models/pidReset/rocq/cbmc_recheck',72),(base,470)]:
 status=json.loads((folder/'problem/status.json').read_text());assert status['status']=='proved'and len(status['requested_goals'])==count;validate_current(r,folder/'problem',folder/'attempts/001',status);actuals.append({'problem':rel(folder/'problem'),'actual_status':status,'validate_current':'passed'})
dump(a/'evidence/actual-status-validation.json',{'status':'passed','actual_status_files':actuals,'total_typed_goals':547,'new_scoped_ledger':{'proved':459,'refuted':1},'standalone_reset_ledger':{'proved':72,'refuted':0}})
runpath=r/receipt['run'];audit=subprocess.run([sys.executable,str(r/'scripts/audit-costs.py'),'--run',str(runpath)],capture_output=True,text=True);(a/'evidence/rocq-cost-audit.txt').write_text(audit.stdout+audit.stderr)
print('canonical470 current; actual4JSON4/1/72/470; scoped460ledger459proved/1refuted; trace1392; cost audit',audit.returncode)
