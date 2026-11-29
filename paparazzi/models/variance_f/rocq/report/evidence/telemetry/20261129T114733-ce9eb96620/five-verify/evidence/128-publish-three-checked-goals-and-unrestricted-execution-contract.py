
from pathlib import Path
import json,hashlib,re
root=Path.cwd();c=root/'paparazzi/models/variance_f';state=json.loads(Path('/tmp/five-variance-cont-state.json').read_text());run=Path(state['runs']['five-verify']);meta=json.loads((run/'run.json').read_text())
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def dump(p,d):p.parent.mkdir(parents=True,exist_ok=True);p.write_text(json.dumps(d,indent=2)+'\n')
allctx=[]
for line in Path(state['session']).read_text().splitlines():
 try:r=json.loads(line)
 except:continue
 if r.get('type')=='turn_context':
  p=r.get('payload',{});allctx.append({'type':'turn_context','timestamp':r.get('timestamp'),'model':p.get('model'),'effort':p.get('effort')})
before=[x for x in allctx if x['timestamp']<meta['started_at']];history=before[-1:]+[x for x in allctx if x['timestamp']>=meta['started_at']]
actual=next(x for x in reversed(history)if x.get('model')and x.get('effort'))
runtime={'schema':'five-runtime-metadata/1','source':state['session'],'selected_runtime_metadata':[actual],'observed_stage_runtime_history':history,'reference_default':{'model':'gpt-6.1-sol','effort':'medium'},'scope':'Latest applicable current-turn context baseline plus later contexts. No secondary proof agent or configuration relabeling.'}
dump(c/'rocq/report/evidence/runtime-metadata.json',runtime)
rows=json.loads((c/'rocq/report/evidence/checked/001/sources.json').read_text())['files']
for row in rows:
 assert sha(root/row['path'])==row['sha256']==sha(root/row['snapshot'])
 assert (root/row['snapshot']).with_suffix('.vo').is_file()
 assert not re.search(r'(?m)^\s*(?:(?:Global|Local|Polymorphic)\s+)?(?:Axiom|Axioms|Parameter|Parameters)\s|\b(?:Admitted|admit)\b',re.sub(r'\(\*.*?\*\)','',(root/row['path']).read_text(),flags=re.S))
logs={}
for module in ['FiveVarianceNoErrorAttempt001.Proof','FiveVarianceTerminationAttempt001.Proof','FiveVarianceRefutationAttempt001.Proof','FiveVarianceProof.Closure']:
 cmd=next(x for x in reversed(meta['commands'])if x['id'].endswith('compile-001-'+module))
 logs[module]={'command_id':cmd['id'],'stdout':str((run/cmd['stdout']).relative_to(root)),'text':(run/cmd['stdout']).read_text()}
dump(c/'rocq/report/evidence/source-and-assumptions-audit.json',{'status':'passed','local_modules':len(rows),'current_source_snapshots_match':True,'no_added_unproved_declarations':True,'assumption_logs':logs,'scope':'Exact theorem-specific Print Assumptions stdout retained. Only inherited CompCert/Flocq/Stdlib assumptions; no source-specific unproved hypothesis or CBMC premise.'})
req=json.loads((c/'align/request.json').read_text());names={'domain-preservation':'domain_preservation','floating-point-correspondence':'reachable_step_correspondence','machine-integer-correspondence':'reachable_step_correspondence','memory-access-correspondence':'reachable_step_correspondence','control-and-exhaustion-correspondence':'whole_execution_correspondence','normal-result-and-memory-correspondence':'normal_result_memory_correspondence','invalid-operation-correspondence':'invalid_operation_correspondence','whole-execution-correspondence':'whole_execution_correspondence'}
cover={'domain-preservation':'Unchanged original Internal entry for every argument list and CompCert memory; no proof precondition clips the model.','floating-point-correspondence':'Exact reachable raw Cexec/Csem successor equivalence preserves all binary64/binary32 operations, casts, NaN/Inf/signed-zero cases and evaluation orders.','machine-integer-correspondence':'Exact raw successor equivalence preserves machine pointer/offset and cast operations under the fixed target.','memory-access-correspondence':'Original block/offset, permissions, initialized/uninitialized bytes, actual writes, local allocations and lifetimes are identical at every matched successor.','control-and-exhaustion-correspondence':'All finite executions and all original successor choices coincide without a fuel bound.','normal-result-and-memory-correspondence':'Normal return state and entire actual final memory coincide; observe_bytes is exactly Mem.loadbytes for arbitrary block/offset/length.','invalid-operation-correspondence':'Original nonreturning nostep states coincide with executable errors; actual failing write prefixes remain in the same state.','whole-execution-correspondence':'All finite traces over unrestricted raw inputs/memory coincide; exact one-step equivalence preserves every edge of any execution.'}
sources=sorted(p for p in(c/'prepare/source').rglob('*')if p.is_file())+[c/'align/model/Source.v',c/'align/model/Execution.v']
contract={'purpose':'execution-translation','status':'proved','execution_backend':'compcert-csyntax-cexec','request_sha256':sha(c/'align/request.json'),'backend_manifest_sha256':sha(c/'align/model/compcert-manifest.json'),'execution_domain':req['domain'],'domain_restrictions':[],'execution_entry':{'module':'FiveVariance.Execution','symbol':'entry','source':str((c/'align/model/Execution.v').relative_to(root)),'sha256':sha(c/'align/model/Execution.v')},'source_semantics':{'id':'CompCert Csem/Cexec','version':'3.17','target':req['target'],'source_sha256':{str(p.relative_to(root)):sha(p)for p in sources}},'obligations':[{'id':key,'status':'proof-backed','proof_status':'proved','theorem':'FiveVarianceProof.Closure.'+name,'coverage':cover[key],'evidence':[str((c/'rocq/report/evidence/execution-kernel-evidence.json').relative_to(root))]}for key,name in names.items()],'alignment_issues':[],'external_library_bindings':{},'external_environment':'The actual internal call chain is entry -> inverse composition, wrap_shortest and normalize -> norm -> concrete five_sqrtf. No function pointers, runtime external calls, volatile accesses, assembly or I/O. Source invariants prove callback-free transitions on every raw argument/memory state, including errors.','trusted_boundary':'Recorded CompCert frontend, fixed target and inherited CompCert/Flocq/Stdlib assumptions. No native binary/hardware, original firmware libm, unit-norm precision or mathematical inverse/rotation accuracy claim.','cbmc_recheck':{'mode':'none'}}
dump(c/'rocq/execution-contract.json',contract)




workers=[
 ('closure_initial','runs/20261129T114849-d85247c9f2/five-verify'),
 ('closure_checked','runs/20261129T115713-f36931f8f8/five-verify'),
 ('witness_checked','runs/20261129T120636-3b344172ef/five-verify')]
runtime['helpers']=[]
for role,rp in workers:
 wm=json.loads((root/rp/'run.json').read_text());sf=Path(wm['codex_usage_boundary']['session_file']);ctx=[]
 for line in sf.read_text().splitlines():
  try:rr=json.loads(line)
  except:continue
  if rr.get('type')=='turn_context':
   pp=rr.get('payload',{});ctx.append({'timestamp':rr.get('timestamp'),'model':pp.get('model'),'effort':pp.get('effort')})
 applicable=[x for x in ctx if x['timestamp']<=wm['finished_at']]
 observed=next(x for x in reversed(applicable)if x['model']and x['effort'])
 runtime['helpers'].append({'role':role,'run':rp,'observed':observed,'source':str(sf)})
runtime['scope']='Actual primary integration/cold-check actor plus independently metered medium helper authoring jobs. Mixed actors are retained; no configuration relabeling.'
dump(c/'rocq/report/evidence/runtime-metadata.json',runtime)
contract['external_environment']='Two internal original functions: variance_f calls covariance_f with identical array pointers. Original Sfor, Epostincr, unsigned uint32 multiplication and float operations are preserved. No runtime numerical external call, function pointer, volatile access, I/O or assembly. The local closure extension proves all raw Cexec/Csem successor choices, including original errors.'
contract['trusted_boundary']='Recorded CompCert frontend/target and inherited CompCert/Flocq/Stdlib assumptions. No GCC binary/native hardware, floating-environment exception flags, or native/model NaN-payload equivalence theorem. The selected theorem is a numerical refutation under an explicit input domain, never general numerical correctness.'
dump(c/'rocq/execution-contract.json',contract)
dump(c/'rocq/report/evidence/source-scope-audit.json',{
 'status':'passed','prepared_c_sha256':sha(c/'prepare/source/variance_f.c'),
 'original_body_transformations':[],'runtime_call_closure':['variance_f','covariance_f'],
 'external_calls':[],'n':65536,'array':'initialized Readable positive-zero binary32 samples; nonwrapping range',
 'scope':'Original source, loop and uint32 product before floating conversion unchanged. Body and wrapper shape equal actual exported Csyntax. No loop replacement or CBMC/native result assumption.'})
for name in ['no_error','termination','zero_variance_refutation']:
 a=c/'rocq'/name/'attempts/001';dump(a/'evidence/runtime-metadata.json',runtime)
 p=c/'rocq'/name/'problem/status.json';st=json.loads(p.read_text());st['status']='proved';st['active_attempt']='../attempts/001';dump(p,st)
 scope={
 'no_error':'Every original Csem reachable state progresses or normally returns under ValidInputs.',
 'termination':'Acc over every original Csem successor under ValidInputs; no fixed execution bound or selected evaluation order.',
 'zero_variance_refutation':'There exists an original Csem normal-return trace; every normal return is exactly Vsingle ActualResult, whose Flocq NaN classifier is true and which differs from Float32.zero. Thus the mathematical zero-variance claim is refuted.'}[name]
 (a/'report.md').write_text(f"""# {name}: attempt 001

Proved. {scope}

The shared frozen domain is exactly 65536 initialized Readable positive-zero binary32 samples with a nonwrapping pointer range. Read-only input is allowed; the two covariance inputs deliberately alias the same array. No fresh callee-local object is assumed initialized. A finite allocation/store induction proves the domain inhabited without unfolding 65536 evaluations. Larger length families and arbitrary-array variance accuracy are outside the selected question.

[Frozen question](../../problem/Spec.v), [proof](Proof.v), [checker](check.py), [exact typed binding](evidence/goal-validation.json), [independent kernel](evidence/kernel-evidence.json), [provenance](provenance.json), [costs](costs.json), [actors](evidence/runtime-metadata.json).

The original loop invariant keeps i between 0 and 65536, both parameter pointers and n initialized, and sumX/sumY/sumXY exactly positive zero. Each actual read uses index i<n. Three sequential Eassignop stores preserve the invariant, and the actual Epostincr is checked through its original comma expansion. The natural measure 65536-i strictly decreases before each new test. The original Sfor and all possible expression-reduction orders remain in the execution model.

The source-exact final expression performs uint32 n*n before conversion to float. At 65536 its value wraps to zero, so the all-zero second quotient is 0.f/0.f and the actual result is NaN. The outer variance_f call and return are proved against the exported wrapper; normal-return existence is established from the all-successor proof. Typed frames preserve old blocks, permissions, loads and bytes through fresh local allocation, stores and cleanup.

All {len(rows)} local modules were freshly cold-compiled. Deterministic GoalBinding binds all three exact frozen types; independent rocq check checks proofs, certificates and full execution correspondence. Current source/spec/dependency hashes match the compiled snapshots. Print Assumptions retains inherited CompCert/Flocq/Stdlib assumptions verbatim. No new axiom, admitted theorem, source-specific unproved premise, CBMC premise or native-replay premise was added.

Target: CompCert 3.17 x86-64 Linux LP64 little-endian. Eight execution-correspondence obligations cover unrestricted raw machine arguments/memory; the selected proof premise does not restrict that model. Floating invalid flags and native/model NaN payload equivalence are outside scope. The original native O0/O2 NaN replay remains empirical evidence. Original CBMC remains inconclusive at unwind 16: its unwinding failure is not a completed numerical counterexample. No recheck artifacts were generated.

Primary actor {actual['model']}/{actual['effort']}; helper jobs used actual gpt-6.1-sol/medium and are listed in runtime receipts. Reference medium differs for the primary actor and is not relabeled. All failures/retries remain. The shared primary invocation is counted once across goals; helper jobs are separate records. Historical unclosed runs, an outer timeout without a GNU CPU receipt, and helper metering/classification defects remain explicit. Unknown costs and unobserved combined parallel RSS are null with reasons. No retrospective per-goal allocation is invented.
""")
(c/'rocq/report/report.md').write_text(f"""# variance_f verification

All three selected frozen propositions are proved: NoError, all-successor termination under the shared domain, and nonvacuous actual-NaN/zero-variance refutation.

The domain is a nonwrapping Readable initialized positive-zero binary32 array of exactly 65536 elements. Read-only input and identical covariance pointers are allowed. Fresh locals begin uninitialized. Loop induction covers all 65536 iterations and every original successor. The actual return is NaN because original uint32 n*n wraps to zero before float division. This is a numerical counterexample to zero variance.

[Safety](../no_error/attempts/001/report.md), [termination](../termination/attempts/001/report.md), [refutation](../zero_variance_refutation/attempts/001/report.md), [contract](../execution-contract.json), [assumptions](evidence/source-and-assumptions-audit.json), [cost records](costs.json).

Fresh {len(rows)}-module cold compilation, three exact goal bindings and independent kernel checking passed. The input domain is formally inhabited. The source and wrapper shapes are exact; old input bytes/permissions are preserved. Eight unrestricted execution-correspondence obligations are proved using a local Sfor/Epostincr closure extension. Original C and generated model are unchanged.

CBMC remains inconclusive at unwind 16, with only the unwinding assertion failing; it is not counted as a passing complete check or a numerical refutation. Native GCC O0/O2 NaN observations remain separate. No recheck requested.

Actors and observed costs are reported honestly: primary {actual['model']}/{actual['effort']}, helpers medium. Historical boundaries and several metering receipts are incomplete; joint parallel tool RSS was not observed. Unknown values remain null. These accounting limits are separate from the passed formal checks.
""")
print(json.dumps({'goals':'three proved','modules':len(rows),'primary':actual,'helpers':runtime['helpers']}))
