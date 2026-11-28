from pathlib import Path
import json,sys,importlib.util,re
r=Path('/home/yangfp/five');sys.path.insert(0,str(r/'scripts'))
from five_telemetry import sha
from example_proof_gate import validate_current
from compcert_gate import check_spec_recheck
s=importlib.util.spec_from_file_location('example_validator',r/'scripts/check-example-artifacts.py');m=importlib.util.module_from_spec(s);s.loader.exec_module(m)
case=r/'crazyflie/models/pidReset';relation=r/'crazyflie/relations/pid_reset_filter_history';a=relation/'attempts/001'
v=m.Validator(r,['ultra']);v.case(case);v.proof_problem(relation/'problem');assert not v.errors,v.errors
actual=[]
for folder,count in [(case/'rocq/no_error',4),(case/'rocq/termination',1),(case/'rocq/cbmc_recheck',72),(relation,470)]:
 d=json.loads((folder/'problem/status.json').read_text());assert d['status']=='proved'and len(d['requested_goals'])==count;validate_current(r,folder/'problem',folder/'attempts/001',d);actual.append({'problem':str((folder/'problem').relative_to(r)),'status':'proved','goals':count})
raw=json.loads((a/'evidence/cbmc-properties.json').read_text());ledger=json.loads((a/'evidence/spec-recheck.json').read_text());req=json.loads((a/'evidence/inputs/request.json').read_text());e=json.loads((a/'evidence/property-kernel-evidence.json').read_text());aliases={x['canonical']:x['sha256']for x in e['canonical_model_aliases']};gate=check_spec_recheck(r,str((a/'evidence/spec-recheck.json').relative_to(r)),raw['request_sha256'],req['models'][1]['sha256'],'crazyflie/models/pidUpdate/prepare/source/pidUpdate.c',aliases);assert gate['proved']==459 and gate['refuted']==1
assert [x['requested_goal']for x in json.loads((a/'evidence/exact-bindings.json').read_text())['bindings']][10:]==[x['property']for x in raw['properties']]
base=json.loads((r/'runs/20261125T174053-4bb3079e51/five-verify/immutable-baseline.json').read_text());changed=[p for p,h in base.items()if sha(r/p)!=h];assert not changed,changed
# Nested Rocq comments stripped; active proof sources only, never historical archives.
def strip_comments(text):
 out=[];i=0;depth=0
 while i<len(text):
  if text[i:i+2]=='(*':depth+=1;i+=2
  elif depth and text[i:i+2]=='*)':depth-=1;i+=2
  else:
   if not depth:out.append(text[i])
   i+=1
 return ''.join(out)
files=list((case/'rocq/support').glob('*.v'))+list((relation/'support').glob('*.v'))+[case/'rocq/no_error/attempts/001/Proof.v',case/'rocq/termination/attempts/001/Proof.v',case/'rocq/cbmc_recheck/attempts/001/Proof.v',a/'Proof.v']
for p in files:assert not re.search(r'\b(?:Admitted|admit|Axiom|Axioms|Parameter)\b',strip_comments(p.read_text())),str(p)
assert sha(relation/'problem/Spec.v')=='d35f10a84ba9d1c33434d84dc9032a1760e4edb3c8a544857a9fda05cca17084'
assert sha(relation/'support/Contract.v')=='75fcd84c9c1217c68bf5d727f42a2b4210e894c69c8e01e2d2b8b1a1541b75a9'
result={'status':'passed','validator_errors':v.errors,'actual_statuses':actual,'typed_goals':547,'relation_actual_ids':460,'relation_proved':459,'relation_refuted':1,'standalone_reset_actual_ids':72,'old_baseline_files_unchanged':len(base),'active_rocq_files_without_new_escape':len(files),'frozen_spec_sha256':sha(relation/'problem/Spec.v'),'kernel':'487-independent-kernel-all470-reset-history'}
(a/'evidence/final-acceptance.json').write_text(json.dumps(result,indent=2)+'\n');print(json.dumps(result,indent=2))
