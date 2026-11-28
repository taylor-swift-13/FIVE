from pathlib import Path
import json,sys,importlib.util
r=Path('/home/yangfp/five');sys.path.insert(0,str(r/'scripts'))
from five_telemetry import sha
from example_proof_gate import validate_current
from compcert_gate import check_spec_recheck
lp=r/'crazyflie/models/lpf2pApply';fr=r/'crazyflie/relations/pid_filtered_real_roundoff';checks=[]
for p,n in [(lp/'rocq/no_error/problem',3),(lp/'rocq/termination/problem',1),(lp/'rocq/cbmc_recheck/problem',98),(r/'crazyflie/relations/lpf2p_real_roundoff/problem',3),(fr/'problem',354)]:
 s=json.loads((p/'status.json').read_text());assert s['status']=='proved'and len(s['requested_goals'])==n and s['active_attempt']=='../attempts/001',(str(p),s)
 validate_current(r,p,p.parent/'attempts/001',s);checks.append({'problem':str(p.relative_to(r)),'status':s['status'],'goals':n})
a=fr/'attempts/001';raw=json.loads((a/'evidence/filtered-cbmc-properties.json').read_text());bindings=json.loads((a/'evidence/exact-bindings.json').read_text());assert len(raw['properties'])==347 and len(set(x['property']for x in raw['properties']))==347
assert [x['requested_goal']for x in bindings[7:]]==[x['property']for x in raw['properties']]
m=json.loads((r/'crazyflie/models/pidUpdate/align/model/compcert-manifest.json').read_text());eb={x['path']:x['sha256']for x in[m['files']['Source.v'],m['files']['Execution.v']]}
lg=check_spec_recheck(r,a/'evidence/spec-recheck.json',raw['request_sha256'],sha(r/'crazyflie/models/pidUpdate/align/model/compcert-manifest.json'),m['source']['path'],eb);assert lg['proved']==347 and lg['refuted']==0
frozen={'crazyflie/models/pidUpdate/prepare/source/pidUpdate.c':'9e535e6fbdfef924a2d1cbb9794d31ac37b4e24c8a877c1600d4ac5f82b662bf','crazyflie/models/pidUpdate/align/model/Source.v':'e428703759c5fb3fcf0abedc44920d27aca6da9a18b499308c97fb50f34a7ef5','crazyflie/models/pidUpdate/align/model/Execution.v':'ff5faf1c33b64ca9a740ce8f836377cde37db136a3a34d99fa0981a6f5f7ce7e','crazyflie/relations/pid_filtered_real_roundoff/problem/Spec.v':'8c530bf0957b54802642a2f05940f47a2cfa924ed289739cff1f33784f0cff82'}
for path,h in frozen.items():assert sha(r/path)==h,path
spec=importlib.util.spec_from_file_location('artifact_validation',r/'scripts/check-example-artifacts.py');mod=importlib.util.module_from_spec(spec);spec.loader.exec_module(mod);v=mod.Validator(r,['ultra']);v.case(lp);v.proof_problem(r/'crazyflie/relations/lpf2p_real_roundoff/problem');v.proof_problem(fr/'problem')
result={'status':'failed'if v.errors else'passed','actual_status_checks':checks,'new_cbmc_ids':{'standalone':98,'filtered':347},'filtered_ledger':{'proved':lg['proved'],'refuted':lg['refuted']},'frozen_sha256':frozen,'artifact_errors':v.errors,'scope':'Actual JSON status/count/readback plus unchanged exact gates, all raw property IDs, original model/frozen problem hashes and examples-format metadata; no repeat of already completed independent kernels.'}
(r/'crazyflie/report/evidence/final-validation.json').write_text(json.dumps(result,indent=2)+'\n');print(json.dumps(result,indent=2));assert not v.errors
