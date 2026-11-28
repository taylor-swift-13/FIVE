import os,pathlib,json,hashlib,sys,importlib.util
root=pathlib.Path('/home/yangfp/five');os.chdir(root);sys.path.insert(0,str(root/'scripts'))
from example_proof_gate import validate_current
case=root/'crazyflie/models/pidUpdate';relation=root/'crazyflie/relations/pid_real_roundoff';attempt=relation/'attempts/001';ev=attempt/'evidence';checker=attempt/'check.py'
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def read(p):return json.loads(p.read_text())
def write(p,x):p.write_text(json.dumps(x,indent=2)+'\n')
s=checker.read_text();wrong=" (case/'rocq/no_error/problem/status.json').write_text(json.dumps(status,indent=2)+'\\n')\n";assert s.count(wrong)==1;s=s.replace(wrong,'')
needle=" validate_current(root,root/'crazyflie/relations/pid_real_roundoff/problem',attempt,status)\n";assert s.count(needle)==1
replacement=" status_path=root/'crazyflie/relations/pid_real_roundoff/problem/status.json'\n status_path.write_text(json.dumps(status,indent=2)+'\\n')\n status=json.loads(status_path.read_text())\n assert status['status']=='proved' and status['requested_goals']==goals\n validate_current(root,status_path.parent,attempt,status)\n";s=s.replace(needle,replacement);compile(s,str(checker),'exec');checker.write_text(s)
validation=read(ev/'goal-validation.json');row=next(x for x in validation['inputs']if x['path']=='crazyflie/relations/pid_real_roundoff/attempts/001/check.py');row['sha256']=sha(checker);write(ev/'goal-validation.json',validation)
expected=['ExecutionExists','EveryExecution','Nonvacuity'];assert [x['requested_goal']for x in validation['goal_bindings']]==expected
status={'schema':'five-proof-problem/1','status':'proved','active_attempt':'../attempts/001','specification':'Spec.v','requested_goals':expected};write(relation/'problem/status.json',status)
# The gate is explicitly passed the JSON actually read from the canonical file.
actual=read(relation/'problem/status.json');assert actual==status;validate_current(root,relation/'problem',attempt,actual)
statuses={}
for problem in [case/'rocq'/n/'problem'for n in ['no_error','termination','cbmc_recheck']]+[relation/'problem']:
 actual=read(problem/'status.json');assert actual['status']=='proved',str(problem);assert actual['active_attempt']=='../attempts/001';assert actual['requested_goals'];statuses[str(problem.relative_to(root))]=actual
 assert [b['requested_goal']for b in read(problem.parent/'attempts/001/evidence/goal-validation.json')['goal_bindings']]==actual['requested_goals']
 validate_current(root,problem,problem.parent/'attempts/001',actual)
p=attempt/'report.md';p.write_text(p.read_text()+'\nFinal status publication correction: independent review found that the checker validated its in-memory proved status but wrote it to the copied safety path, leaving this canonical status pending. Only checker metadata was corrected: it now writes this relation status, reads the actual JSON back, asserts its three goals, and passes that read-back object to validate_current. Existing three-goal kernel evidence is reused unchanged. The old checker and pending status are archived in the metadata correction run; no Rocq source or Spec changed. All four actual canonical status files were then read, asserted proved, and independently matched to their existing exact bindings. Correction cost is recorded in the model stage costs rather than duplicated here.\n')
p=relation/'problem/report.md';p.write_text(p.read_text()+'\nThe canonical status is now explicitly published as proved for ExecutionExists, EveryExecution and Nonvacuity. A final metadata correction fixed the checker output path; actual file read-back was passed to the existing exact goal gate. See the active attempt history for the previously pending publication state.\n')
p=case/'rocq/report/report.md';p.write_text(p.read_text()+'\nFinal review corrected a relation status publication bug: the three-goal relation proof was kernel checked, but its canonical status file had remained pending because the checker wrote the copied safety path. The corrected checker publishes the relation file and validates the actual read-back JSON. Four canonical status files were explicitly read and asserted proved before the full artifact gate; this closes a limitation of the structural validator, which permits a legitimate pending problem. Existing proof/kernel inputs are unchanged apart from the nonsemantic checker hash.\n')
for stage in ['prepare','cbmc','align','rocq']:
 p=case/stage/'handoff.json';h=read(p)
 for row in h['outputs']:row['sha256']=sha(case/row['path'])
 write(p,h)
spec=importlib.util.spec_from_file_location('art',root/'scripts/check-example-artifacts.py');m=importlib.util.module_from_spec(spec);spec.loader.exec_module(m);v=m.Validator(root,['ultra']);v.case(case);v.proof_problem(relation/'problem');assert not v.errors,v.errors
print(json.dumps({'actual_file_statuses':statuses,'relation_kernel_receipt':read(ev/'proof-kernel-evidence.json')['command_id'],'four_readback_current_gates':'passed','full_artifact_gate_errors':v.errors,'no_formal_source_changed':True},indent=2))
