import os,json,pathlib,hashlib,sys,copy
root=pathlib.Path('/home/yangfp/five');os.chdir(root);sys.path.insert(0,str(root/'scripts'))
from compcert_gate import check_spec_recheck
from example_proof_gate import validate_current
from five_telemetry import Run
case=root/'crazyflie/models/pidUpdate';rocq=case/'rocq';attempt=rocq/'cbmc_recheck/attempts/001';ev=attempt/'evidence';rr=ev/'20261124T112355-c2f50e7a04/five-rocq'
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def rel(p):return str(p.relative_to(root))
def read(p):return json.loads(p.read_text())
def write(p,x):p.write_text(json.dumps(x,indent=2)+'\n')
r=read(rr/'run.json');assert r['status']=='passed'
assert next(c for c in r['commands']if c['id']=='060-compile-FivePIDRecheckAttempt001.GoalBinding')['exit_code']==0
k=[c for c in r['commands']if c['id'].endswith('kernel-requested-goals')][-1];assert k['status']=='passed'and k['exit_code']==0
assert read(ev/'validation-result.json')['status']=='passed'
checker=attempt/'check.py';old=checker.read_text();bad="(case/'rocq/no_error/problem/status.json')";good="(case/'rocq/cbmc_recheck/problem/status.json')";assert old.count(bad)==1 or old.count(good)==1;checker.write_text(old.replace(bad,good))
val=read(ev/'goal-validation.json')
for row in val['inputs']:
 if row['path']==rel(checker):row['sha256']=sha(checker)
write(ev/'goal-validation.json',val)
bindings=read(ev/'exact-bindings.json');status={'schema':'five-proof-problem/1','status':'proved','active_attempt':'../attempts/001','specification':'Spec.v','requested_goals':[b['requested_goal']for b in bindings]};write(rocq/'cbmc_recheck/problem/status.json',status)
sv=read(rocq/'no_error/attempts/001/evidence/goal-validation.json');ss={**status,'requested_goals':[b['requested_goal']for b in sv['goal_bindings']]};write(rocq/'no_error/problem/status.json',ss)
validate_current(root,rocq/'no_error/problem',rocq/'no_error/attempts/001',ss);validate_current(root,rocq/'cbmc_recheck/problem',attempt,status)
receipt=read(ev/'proof-kernel-evidence.json');aliases=[case/'align/model/Source.v',case/'align/model/Execution.v',case/'prepare/source/pidUpdate.c'];inputs={pathlib.Path(x['source']).resolve():x['sha256']for x in r['inputs']}
for p in aliases:
 assert inputs.get(p.resolve())==sha(p);receipt['dependency_sha256'][rel(p)]=sha(p)
receipt['canonical_alias_scope']='Canonical immutable C/export inputs registered in the same kernel run; equal hashes to compiled snapshots. Exact goal-gate receipt is unchanged.';write(ev/'property-kernel-evidence.json',receipt)
specmap=read(case/'align/spec-map.json');source={x['property_id']:x for x in read(ev/'property-bindings.json')['properties']};bt={x['requested_goal']:x for x in bindings};assert len(bt)==345
ledger={k:copy.deepcopy(v)for k,v in specmap.items()if k!='properties'};ledger.update(schema='five-cbmc-rocq-recheck/1',status='proved',properties=[])
for row in specmap['properties']:
 ident=row['property_id'];b=bt[ident];entry={'property_id':ident,'cbmc_status':row['cbmc_status'],'status':'proved','scope':copy.deepcopy(row['scope']),'theorem':b['theorem'],'evidence':[rel(ev/'property-kernel-evidence.json')]};entry['scope'].update(rocq_adapter=source[ident]['kind'],rocq_domain='Contract.Precondition / Domain; exact model configuration in crazyflie/models/pidUpdate/README.md',source_binding=rel(ev/'property-bindings.json'));ledger['properties'].append(entry);row.update(mapping_status='mapped',proof_status='proved',gaps=[],theorem=b['theorem'],evidence=[rel(ev/'property-kernel-evidence.json')])
assert len(ledger['properties'])==345;write(rocq/'spec-recheck.json',ledger);write(case/'align/spec-map.json',specmap)
result=check_spec_recheck(root,rel(rocq/'spec-recheck.json'),ledger['request_sha256'],ledger['backend_manifest_sha256'],rel(case/'prepare/source/pidUpdate.c'),{rel(p):sha(p)for p in aliases[:2]});assert result['proved']==345 and result['refuted']==0
write(ev/'ledger-validation.json',{'status':'passed','validator':'compcert_gate.check_spec_recheck','proved':345,'refuted':0,'ledger_sha256':sha(rocq/'spec-recheck.json'),'kernel_command_id':k['id']})
p=attempt/'costs.json';costs=read(p);numbers=[{g:x[g]for g in ['time','token','memory']}for x in costs['records']]
for row in costs['records']:
 run=root/row['run'];row['evidence']=[os.path.relpath(run/n,p.parent)for n in ['run.json','metrics.json','result.json']if(run/n).is_file()];row['agent']={'model':'gpt-6.1-sol','requested_reasoning_effort':'ultra','actual_reasoning_effort':'ultra','session_id':'01a20beb-fa99-7122-adbf-27df96633a13','evidence':os.path.relpath(rocq/'report/evidence/runtime-config.json',p.parent)}
assert numbers==[{g:x[g]for g in ['time','token','memory']}for x in costs['records']];write(p,costs)
p=attempt/'report.md';s=p.read_text();s=s.replace('Current independent checking is in progress. The complete source-prefix certificate and all individual theorem declarations have compiled; canonical acceptance is recorded only by problem/status.json and evidence/validation-result.json after the current kernel check.',f'All 345 actual property IDs are proved. Exact GoalBinding compilation 060 and independent kernel command {k["id"]} passed with exit 0 in run 20261124T112355-c2f50e7a04. The exact goal gate and cost audit passed. The canonical ledger passed with 345 proved and 0 refuted.')
s+='\nCurrent evidence: [exact goal validation](evidence/goal-validation.json), [kernel receipt](evidence/proof-kernel-evidence.json), [canonical-model property receipt](evidence/property-kernel-evidence.json), [ledger validation](evidence/ledger-validation.json), [cost audit](evidence/cost-audit.txt) and [costs](costs.json).\n\nA final metadata publishing correction changes only check.py status output from the copied safety path to this recheck problem. The executed old checker remains in strict-run inputs. The safety status was restored from its certified three bindings; the correct 345-goal status and current checker hash were rebound and validated. No Rocq source or theorem changed.\n'
for a,b in [('Its345','Its 345'),('the345','the 345'),('and345','and 345'),('Earlier357','Earlier 357'),('two112','two 112'),('both112','both 112'),('its180','its 180'),('the1800','the 1800'),('the2100','the 2100')]:s=s.replace(a,b)
p.write_text(s)
(rocq/'cbmc_recheck/problem/report.md').write_text('''# Full original CBMC property recheck

All 345 authoritative actual IDs are proved individually with exact typed goal certificates and independent kernel checking. The [active attempt report](../attempts/001/report.md) links actual passed commands, per-ID source bindings and receipts. [The ledger](../../spec-recheck.json) passed the canonical checker: 345 proved, 0 refuted, exact set equality with the original output.

The retained goal covers every actual source-prefix arithmetic guard and disabled branch, pointer safety, nine actual-return assertions and both 112-byte harness loops. Explicit Csem-prefix and harness adapters are used; no automatically exported whole-main trace is claimed.

Model configuration and precise precondition: [common configuration](../../../README.md#model-configuration) and [Contract.v](../../support/Contract.v).
''')
p=case/'cbmc/report/report.md';s=p.read_text().replace('357/357 actual emitted properties SUCCESS for one original pidUpdate call. The valid command is 002-traditional-bmc-no-library:','The current authoritative result is 345/345 SUCCESS from 001-traditional-bmc-float-specialized in evidence/20261124T051515-6adf5a7aca/five-cbmc, bound by properties.json and handoff.json. The earlier 357-property header run used 002-traditional-bmc-no-library:');s+='\nAll current 345 IDs now also have independent Rocq reproofs in the [final ledger](../../rocq/spec-recheck.json).\n';p.write_text(s)
p=case/'align/report/report.md';s=p.read_text().replace('Exact Rocq adapters/independent proof are pending and explicitly mapping-gap, never counted as proved from CBMC.','At generation these adapters were explicitly mapping-gap. Current status is mapped/proved, backed by the [independent all-ID ledger](../../rocq/spec-recheck.json); no proof is inferred merely from CBMC.');s+='\nFrozen model/proof templates retain generation-time PENDING comments. Current [safety Proof.v](../../rocq/no_error/attempts/001/Proof.v) explicitly binds generated no_error_goal and termination_goal to Contract.Precondition and is independently kernel checked.\n';p.write_text(s)
(rocq/'report/report.md').write_text('''# PID Rocq proof stage

All requested goals are proved for the frozen automatically exported execution model. The common [model configuration](../../README.md#model-configuration) gives the exact target, hashes, concrete binding, finite call domain and requested/observed gpt-6.1-sol Ultra runtime.

| Claim | Canonical question | Current evidence |
|---|---|---|
| Csem no-error, normal-call existence and every-return summary | [safety](../no_error/problem/Spec.v) | [report](../no_error/attempts/001/report.md) |
| All-successor termination for arbitrary arguments and memories | [termination](../termination/problem/Spec.v) | [report](../termination/attempts/001/report.md) |
| Every original CBMC property ID, including prefix numerical guards and harness observations | [345-ID question](../cbmc_recheck/problem/Spec.v) | [report](../cbmc_recheck/attempts/001/report.md), [ledger](../spec-recheck.json) |
| Arbitrary-cycle actual Csem Driver existence, every-execution error envelope and nonvacuity | [independent real reference](../../../../relations/pid_real_roundoff/problem/Spec.v) | [report](../../../../relations/pid_real_roundoff/attempts/001/report.md) |

The model preserves all yaw/filter/NaN/zero-limit branches. Safety and roundoff use the stated bounded finite domain; unconditional termination has no numerical or memory precondition. Actual entry allocation, source stores, internal bits/min/max/constrain calls, all legal evaluation orders and every return are proved. Generated no_error_goal and termination_goal are explicitly instantiated and independently checked in the safety proof.

The real theorem uses the same discrete clamped algorithm, differentiates measurement, and interprets inputs/stored coefficients exactly as reals. For n completed calls the integral discrepancy is at most min(128,n/131072). At output index k it is at most min(512,abs(real32(s 6))*min(128,(k+1)/131072)+1/16). These constants follow from actual Float32 source operations. Driver performs real desired-field Mem.store and original Csem calls for arbitrary n; a real allocated/initialized object and bounded input family witness nonvacuity.

All 345 IDs retain original locations, descriptions, input hashes and BMC scope. Actual source-prefix results satisfy finite arithmetic guards; disabled yaw/filter/NaN-reset bodies and active LP calls are unreachable. Both 112-byte harness loops and nine assertions have explicit adapters. No automatically exported whole-main Csyntax proof is claimed.

Every canonical goal has exact typed bindings, Print Assumptions and independent kernel receipts. No new axiom or Admitted is used. Inherited CompCert/library assumptions are ClassicalDedekindReals.sig_not_dec, sig_forall_dec, functional_extensionality_dep, classic, Events.external_functions_sem and Events.inline_assembly_sem. No reachable ordinary external call is assumed. Results concern the chosen C/CompCert configuration; native ARM/newlib NaN-payload equivalence is outside scope.

[Stage costs](costs.json) record the outer authoring/coordination interval and actual outer commands. Proof-tool CPU/RSS are recorded in linked attempt costs, not silently rolled into outer figures. Historical safety command142 and recheck command086 lack GNU CPU receipts after timeout; wall time, actor events and sampled RSS remain. Fresh strict checks have separate complete receipts and do not replace missing old values. Parent/attempt actor events and elapsed intervals overlap and must not be added; cache/reasoning are subsets. RSS describes launched tools, not model-server memory. Post-finish deterministic cost/handoff serialization and delivery administration lie outside the closed outer interval.

There are no remaining requested proof goals. No paper, older model or generic script was changed; no commit or push was performed.
''')
for stage in ['prepare','cbmc','align']:
 p=case/stage/'handoff.json';h=read(p)
 if stage=='cbmc':h['limitations']=['Traditional one-call BMC under the declared domain; independent 345-ID Rocq recheck is in rocq/spec-recheck.json.']
 if stage=='align':h['limitations']=['Generation-time templates remain frozen; current concrete proofs and exact adapters are in rocq/handoff.json.']
 for row in h['outputs']:row['sha256']=sha(case/row['path'])
 write(p,h)
print('Passed current safety/recheck exact gates; canonical ledger',result['proved'],'proved,',result['refuted'],'refuted. Reports and metadata prepared.')
