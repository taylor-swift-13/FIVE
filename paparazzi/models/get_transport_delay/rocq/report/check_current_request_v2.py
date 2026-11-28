#!/usr/bin/env python3
"""Read-only acceptance of the exact current request and active proof receipts."""
from pathlib import Path
import sys,json,hashlib,importlib.util
r=Path(__file__).resolve().parents[5]
sys.path.insert(0,str(r/'scripts'))
spec=importlib.util.spec_from_file_location('five_artifact_validator',r/'scripts/check-example-artifacts.py')
module=importlib.util.module_from_spec(spec);spec.loader.exec_module(module)
v=module.Validator(r,['ultra'])
c=r/'paparazzi/models/get_transport_delay'
handoffs=[]
for stage in ['prepare','cbmc','align','rocq']:
 d=c/stage
 v.links(d/'report/report.md');v.costs(d/'report/costs.json')
 h=v.read(d/'handoff.json')
 v.require(h.get('schema')=='five-stage-handoff/1','handoff schema: '+stage)
 v.bound(c,h.get('outputs',[]));handoffs.append(h)
v.execution_model(c)
for n,outcome in [('no_error','refuted'),('termination','proved')]:
 p=c/'rocq'/n/'problem'
 v.proof_problem(p);v.problem_only(p)
 st=v.read(p/'status.json')
 v.require(st.get('status')==outcome and st.get('active_attempt')=='../attempts/002' and st.get('specification_version')==2,'current original-domain outcome/version/pointer: '+n)
 text=(p/'Spec.v').read_text()
 primary=text.split('Definition Goal : Prop :=',1)[-1].split('.',1)[0]
 # Exact statement adequacy is separately reviewed; the deterministic kernel certificate
 # checks the actual fully qualified Goal type, including the primary input predicate.
 v.require('Inputs.initialized_precondition' in text.split('Definition SafeGoal')[0],'primary original initialized domain: '+n)
 hist=p/'history/20261127-safe-scope-v1'
 old=v.read(hist/'preservation.json')
 v.bound(hist,old.get('files',[]))
 v.require('Inputs.safe_precondition' in (hist/'Spec.v').read_text(),'historical safe scope retained: '+n)
from compcert_gate import recheck_policy
request=v.read(c/'prepare/verification-request-20261127.json')
policy=recheck_policy(request,handoffs[2],handoffs[3])
v.require(policy=={'mode':'none'},'current independent recheck policy')
v.require(request['generate']==['no_error','termination'] and request['prove']==['no_error','termination'] and request['relation'] is None,'exact requested goal scope')
v.require(not(c/'rocq/cbmc_recheck').exists() and not(c/'rocq/spec-recheck.json').exists(),'no independent recheck artifacts')
v.require(hashlib.sha256((c/'prepare/source/get_transport_delay.c').read_bytes()).hexdigest()=='f2f62f474ff5ada414b06c33fbba85761f2caa11e897616672da2a1f6d9fdc00','unchanged original C')
audit=v.read(c/'rocq/report/evidence/native-cbmc-reuse-audit.json')
v.require((audit['ordinary_properties'],audit['ordinary_success'],audit['ordinary_failure'])==(25,24,1),'original native CBMC counts')
v.require(hashlib.sha256((r/audit['raw_json']).read_bytes()).hexdigest()==audit['raw_sha256'],'original native CBMC raw binding')
for check in audit['caller_checks']:
 v.require(hashlib.sha256((r/check['raw_json']).read_bytes()).hexdigest()==check['raw_sha256'],'caller raw binding '+check['name'])
 v.require(hashlib.sha256((c/check['harness']).read_bytes()).hexdigest()==check['harness_sha256'],'caller original source binding '+check['name'])
v.links(c/'README.md')
print(json.dumps({'schema':'five-current-request-acceptance/1','status':'failed' if v.errors else 'passed','scope':'Explicit current request; every current stage handoff hash and cost schema; exact active original-domain proof/refutation kernel/source/certificate bindings; original native CBMC retained; historical safe statements preserved. This gate only reads existing evidence and does not execute a CBMC recheck.','policy':policy,'active_attempts':sorted(set(str(p.relative_to(r)) for p in v.active)),'errors':v.errors},indent=2))
sys.exit(bool(v.errors))
