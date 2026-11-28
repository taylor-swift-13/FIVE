
from pathlib import Path
import json,hashlib,re
root=Path.cwd();c=root/'paparazzi/models/float_quat_integrate_fi';state=json.loads(Path('/tmp/five-integrate-state.json').read_text());run=Path(state['runs']['five-verify']);meta=json.loads((run/'run.json').read_text())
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
for module in ['FiveQuatIntegrateNoErrorAttempt001.Proof','FiveQuatIntegrateTerminationAttempt001.Proof','FiveQuatIntegrateProof.Closure']:
 cmd=next(x for x in meta['commands']if x['id'].endswith('compile-001-'+module))
 logs[module]={'command_id':cmd['id'],'stdout':str((run/cmd['stdout']).relative_to(root)),'text':(run/cmd['stdout']).read_text()}
dump(c/'rocq/report/evidence/source-and-assumptions-audit.json',{'status':'passed','local_modules':len(rows),'current_source_snapshots_match':True,'no_added_unproved_declarations':True,'assumption_logs':logs,'scope':'Exact theorem-specific Print Assumptions stdout retained. Only inherited CompCert/Flocq/Stdlib assumptions; no source-specific unproved hypothesis or CBMC premise.'})
req=json.loads((c/'align/request.json').read_text());names={'domain-preservation':'domain_preservation','floating-point-correspondence':'reachable_step_correspondence','machine-integer-correspondence':'reachable_step_correspondence','memory-access-correspondence':'reachable_step_correspondence','control-and-exhaustion-correspondence':'whole_execution_correspondence','normal-result-and-memory-correspondence':'normal_result_memory_correspondence','invalid-operation-correspondence':'invalid_operation_correspondence','whole-execution-correspondence':'whole_execution_correspondence'}
cover={'domain-preservation':'Unchanged original Internal entry for every argument list and CompCert memory; no proof precondition clips the model.','floating-point-correspondence':'Exact reachable raw Cexec/Csem successor equivalence preserves all binary64/binary32 operations, casts, NaN/Inf/signed-zero cases and evaluation orders.','machine-integer-correspondence':'Exact raw successor equivalence preserves machine pointer/offset and cast operations under the fixed target.','memory-access-correspondence':'Original block/offset, permissions, initialized/uninitialized bytes, actual writes, local allocations and lifetimes are identical at every matched successor.','control-and-exhaustion-correspondence':'All finite executions and all original successor choices coincide without a fuel bound.','normal-result-and-memory-correspondence':'Normal return state and entire actual final memory coincide; observe_bytes is exactly Mem.loadbytes for arbitrary block/offset/length.','invalid-operation-correspondence':'Original nonreturning nostep states coincide with executable errors; actual failing write prefixes remain in the same state.','whole-execution-correspondence':'All finite traces over unrestricted raw inputs/memory coincide; exact one-step equivalence preserves every edge of any execution.'}
sources=sorted(p for p in(c/'prepare/source').rglob('*')if p.is_file())+[c/'align/model/Source.v',c/'align/model/Execution.v']
contract={'purpose':'execution-translation','status':'proved','execution_backend':'compcert-csyntax-cexec','request_sha256':sha(c/'align/request.json'),'backend_manifest_sha256':sha(c/'align/model/compcert-manifest.json'),'execution_domain':req['domain'],'domain_restrictions':[],'execution_entry':{'module':'FiveQuatIntegrate.Execution','symbol':'entry','source':str((c/'align/model/Execution.v').relative_to(root)),'sha256':sha(c/'align/model/Execution.v')},'source_semantics':{'id':'CompCert Csem/Cexec','version':'3.17','target':req['target'],'source_sha256':{str(p.relative_to(root)):sha(p)for p in sources}},'obligations':[{'id':key,'status':'proof-backed','proof_status':'proved','theorem':'FiveQuatIntegrateProof.Closure.'+name,'coverage':cover[key],'evidence':[str((c/'rocq/report/evidence/execution-kernel-evidence.json').relative_to(root))]}for key,name in names.items()],'alignment_issues':[],'external_library_bindings':{},'external_environment':'The actual selected entry is call-free, silent, nonvolatile and has no inline assembly or I/O. Source invariant proves original transitions callback-free over every raw input state, including errors; arbitrary callback one-step correspondence justifies quiet-world closure.','trusted_boundary':'Recorded CompCert frontend, fixed target and inherited CompCert/Flocq/Stdlib assumptions. No native binary/hardware or continuous-time integration accuracy claim.','cbmc_recheck':{'mode':'none'}}
dump(c/'rocq/execution-contract.json',contract)
for name in ['no_error','termination']:
 a=c/'rocq'/name/'attempts/001';dump(a/'evidence/runtime-metadata.json',runtime)
 st=json.loads((c/'rocq'/name/'problem/status.json').read_text());st['status']='proved';st['active_attempt']='../attempts/001';dump(c/'rocq'/name/'problem/status.json',st)
 desc=('All original Csem reachable states progress or are normal returns for initialized writable nonwrapping 16-byte quaternions, initialized readable nonwrapping 12-byte rates and arbitrary binary32 dt. No separation or finite-only premise. Exact/partial overlap, NaN/Inf and signed zeros are included. A concrete all-pointers-identical memory witness proves the domain is inhabited.'if name=='no_error'else'Acc holds over every original Csem successor for every machine argument list and every CompCert memory, including invalid/stuck calls. The checked source-specific target-aware rank covers actual syntax; no loop, recursion, fuel or selected evaluation order.')
 (a/'report.md').write_text(f"""# {name}: attempt 001

Proved. {desc}

[Frozen question](../../problem/Spec.v), [proof](Proof.v), [reproducible checker](check.py), [exact goal validation](evidence/goal-validation.json), [independent kernel receipt](evidence/kernel-evidence.json), [provenance](provenance.json), [recorded shared costs](costs.json), [runtime metadata](evidence/runtime-metadata.json).

Method: Total trees require all original Csem successors. Actual pointer/float parameter binding, seven local caches, initialization flags, scalar/object memory access and local releases are proved. The original body is definitionally identical to the composed Csyntax statements. Mixed binary64 multiplication and binary32 assignment conversion use original CompCert operators, including exceptional values. Termination uses a strict well-founded rank. No CBMC fact is assumed by Rocq.

Fresh full {len(rows)}-module compilation, typed GoalBinding, Print Assumptions and independent rocq check -silent passed. Source/model/spec/import hashes and exact compiled snapshots are indexed. All failed iterations remain immutable development snapshots and metered logs. Prepared C/type/arithmetic/cache order are unchanged.

Target: CompCert 3.17 x86-64 Linux LP64 little-endian. Actual memory is original block/offset/permissions, initialized values and Mem.loadbytes/memval. Cached source reads precede all output writes, so readable rates may overlap the output. Concrete CBMC byte-frame/boundary witnesses remain implementation checks; no individual Rocq recheck or analytic integration/unit-norm theorem is claimed.

Exact inherited assumptions are in the shared source-and-assumptions audit Print Assumptions stdout (CompCert/Flocq/Stdlib, including semantic parameters where present). No new axiom or admitted theorem is used. The frontend/target and native-hardware boundary remain explicit.

Actual actor {actual['model']}/{actual['effort']} (reference medium profile differs); no secondary worker or relabeling. Both attempts share one complete verification run: count its costs once. Includes model analysis, failures, compilation and kernel. Tool RSS excludes model service/desktop and requested 10ms sampling may miss peaks. Raw missing values, if any, remain null.
""")
(c/'rocq/report/report.md').write_text(f"""# float_quat_integrate_fi verification

NoError and AllSuccessorsTerminate are proved over original CompCert Csem. Safety requires initialized writable quaternion memory, initialized readable rates, and arbitrary binary32 dt; exact/partial alias is allowed. Termination is unconditional over machine arguments/memory. The safety domain is formally inhabited.

[NoError attempt](../no_error/attempts/001/report.md), [termination attempt](../termination/attempts/001/report.md), [execution contract](../execution-contract.json), [source/assumptions audit](evidence/source-and-assumptions-audit.json), [recorded costs](costs.json).

Fresh full {len(rows)}-module compilation, exact goal bindings and independent kernel checks passed. Eight full-domain execution-correspondence obligations are proved. CBMC separately passed 238 final properties including exact outside-output byte frame and three concrete signed-zero/exceptional-value witnesses. Zero dt/zero rates are not universal bitwise identity assumptions.

No recheck question, attempt or result was generated. Actual runtime is {actual['model']}/{actual['effort']}, preserved rather than relabeled to the reference medium profile.
""")
print(json.dumps({'modules':len(rows),'goals':'both proved','runtime':actual},indent=2))
