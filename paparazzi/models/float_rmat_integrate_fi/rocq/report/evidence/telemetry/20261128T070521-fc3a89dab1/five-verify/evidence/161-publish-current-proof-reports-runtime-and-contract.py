
from pathlib import Path
import json,hashlib,re
root=Path.cwd();c=root/'paparazzi/models/float_rmat_integrate_fi';state=json.loads(Path('/tmp/five-rmat-integrate-state.json').read_text());run=Path(state['runs']['five-verify']);meta=json.loads((run/'run.json').read_text())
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
for module in ['FiveRmatIntegrateNoErrorAttempt001.Proof','FiveRmatIntegrateTerminationAttempt001.Proof','FiveRmatIntegrateProof.Closure','FiveRmatIntegrateProof.Copy']:
 cmd=next(x for x in meta['commands']if x['id'].endswith('compile-001-'+module))
 logs[module]={'command_id':cmd['id'],'stdout':str((run/cmd['stdout']).relative_to(root)),'text':(run/cmd['stdout']).read_text()}
dump(c/'rocq/report/evidence/source-and-assumptions-audit.json',{'status':'passed','local_modules':len(rows),'current_source_snapshots_match':True,'no_added_unproved_declarations':True,'assumption_logs':logs,'scope':'Exact theorem-specific Print Assumptions stdout retained. Only inherited CompCert/Flocq/Stdlib assumptions; no source-specific unproved hypothesis or CBMC premise.'})
req=json.loads((c/'align/request.json').read_text());names={'domain-preservation':'domain_preservation','floating-point-correspondence':'reachable_step_correspondence','machine-integer-correspondence':'reachable_step_correspondence','memory-access-correspondence':'reachable_step_correspondence','control-and-exhaustion-correspondence':'whole_execution_correspondence','normal-result-and-memory-correspondence':'normal_result_memory_correspondence','invalid-operation-correspondence':'invalid_operation_correspondence','whole-execution-correspondence':'whole_execution_correspondence'}
cover={'domain-preservation':'Unchanged original Internal entry for every argument list and CompCert memory; no proof precondition clips the model.','floating-point-correspondence':'Exact reachable raw Cexec/Csem successor equivalence preserves all binary64/binary32 operations, casts, NaN/Inf/signed-zero cases and evaluation orders.','machine-integer-correspondence':'Exact raw successor equivalence preserves machine pointer/offset and cast operations under the fixed target.','memory-access-correspondence':'Original block/offset, permissions, initialized/uninitialized bytes, actual writes, local allocations and lifetimes are identical at every matched successor.','control-and-exhaustion-correspondence':'All finite executions and all original successor choices coincide without a fuel bound.','normal-result-and-memory-correspondence':'Normal return state and entire actual final memory coincide; observe_bytes is exactly Mem.loadbytes for arbitrary block/offset/length.','invalid-operation-correspondence':'Original nonreturning nostep states coincide with executable errors; actual failing write prefixes remain in the same state.','whole-execution-correspondence':'All finite traces over unrestricted raw inputs/memory coincide; exact one-step equivalence preserves every edge of any execution.'}
sources=sorted(p for p in(c/'prepare/source').rglob('*')if p.is_file())+[c/'align/model/Source.v',c/'align/model/Execution.v']
contract={'purpose':'execution-translation','status':'proved','execution_backend':'compcert-csyntax-cexec','request_sha256':sha(c/'align/request.json'),'backend_manifest_sha256':sha(c/'align/model/compcert-manifest.json'),'execution_domain':req['domain'],'domain_restrictions':[],'execution_entry':{'module':'FiveRmatIntegrate.Execution','symbol':'entry','source':str((c/'align/model/Execution.v').relative_to(root)),'sha256':sha(c/'align/model/Execution.v')},'source_semantics':{'id':'CompCert Csem/Cexec','version':'3.17','target':req['target'],'source_sha256':{str(p.relative_to(root)):sha(p)for p in sources}},'obligations':[{'id':key,'status':'proof-backed','proof_status':'proved','theorem':'FiveRmatIntegrateProof.Closure.'+name,'coverage':cover[key],'evidence':[str((c/'rocq/report/evidence/execution-kernel-evidence.json').relative_to(root))]}for key,name in names.items()],'alignment_issues':[],'external_library_bindings':{},'external_environment':'Actual internal closure is float_rmat_integrate_fi -> float_rmat_comp and the concrete case-authored five_memcpy36. No runtime external calls, volatile accesses, assembly or I/O. Source invariants prove callback-free transitions for every raw argument/memory state, including errors. No native libc implementation equivalence is assumed.','trusted_boundary':'Recorded CompCert frontend, fixed target and inherited CompCert/Flocq/Stdlib assumptions. No native binary/hardware, original firmware libc implementation, numerical integration accuracy or orthogonality claim.','cbmc_recheck':{'mode':'none'}}
dump(c/'rocq/execution-contract.json',contract)


contract['prepared_source_binding']={'original':'memcpy','actual':'five_memcpy36','size':36,'scope':'Aligned disjoint 36-byte matrix objects. The case-authored C helper uses actual struct By_copy assignment and is not a general libc memcpy implementation.','theorem':'FiveRmatIntegrateProof.Copy.copy_operation_exact','evidence':str((c/'rocq/report/evidence/copy-binding-kernel-evidence.json').relative_to(root))}
dump(c/'rocq/execution-contract.json',contract)
for name in ['no_error','termination']:
 a=c/'rocq'/name/'attempts/001';dump(a/'evidence/runtime-metadata.json',runtime)
 p=c/'rocq'/name/'problem/status.json';st=json.loads(p.read_text());st['status']='proved';st['active_attempt']='../attempts/001';dump(p,st)
 scope=('Initialized writable nonwrapping 36-byte matrix, initialized readable nonwrapping 12-byte rates and arbitrary binary32 dt. No separation of rm/omega, finite-only or orthogonality premise. Exact/aligned partial overlaps covered; a shared initialized allocation formally witnesses a nonempty input domain.'if name=='no_error'else'Acc over all original Csem successors for every raw machine argument list and CompCert memory, including invalid/stuck calls. No safety premise, fuel or selected evaluation order.')
 (a/'report.md').write_text(f"""# {name}: attempt 001

Proved. {scope}

[Frozen question](../../problem/Spec.v), [proof](Proof.v), [checker](check.py), [exact goal validation](evidence/goal-validation.json), [kernel receipt](evidence/kernel-evidence.json), [provenance](provenance.json), [costs](costs.json), [actual runtime](evidence/runtime-metadata.json).

The proof follows all original Csem successors. It allocates/binds actual pointer/scalar parameters and both local matrices, proves each of nine initializer writes, calls the original float_rmat_comp, and proves its nine assignments initialize every cell of initially uninitialized R_tdt. A block-frame postcondition preserves caller locals and permissions across the callee's stack allocation/free. All RHS reads use current memory and all expression evaluation orders remain.

The final original memcpy call has the explicitly frozen five_memcpy36 C binding. Copy.copy_operation_exact proves its actual struct assignment copies all 36 memval bytes and satisfies standard CompCert extcall_memcpy_sem 36 4 under aligned disjoint-object permissions. Copy.copy_total connects this operation to the actual helper body and preserves caller accesses across helper allocation/cleanup. The fixed size is the actual sizeof(FloatRMat); the helper ignores its size argument and is not a general libc implementation. Native libc implementation equivalence is not assumed. [Copy kernel receipt](../../../report/evidence/copy-binding-kernel-evidence.json).

All {len(rows)} local modules were freshly cold-compiled, deterministic GoalBinding instantiates both exact frozen goal types, and independent rocq check -silent passed. The copy-binding module also has an explicit independent kernel command. Current source/specification/dependency hashes match exact compiled snapshots. Print Assumptions records inherited CompCert/Flocq/Stdlib assumptions verbatim. No new axiom, admitted theorem or CBMC premise was added. Failed iterations remain immutable.

CompCert 3.17 x86-64 Linux LP64 little-endian. Full execution correspondence preserves original blocks, offsets, permissions, failing write prefixes and Mem.loadbytes/memval on unrestricted raw states. No numerical integration accuracy, orthogonality, original firmware libc, complete-firmware or native-hardware equivalence theorem is claimed. No recheck question, attempt or result exists.

Actual actor {actual['model']}/{actual['effort']} is recorded without relabeling to reference medium. No secondary worker ran. Both attempts share one complete verification run counted once; no fabricated per-goal split. Requested 10ms tool RSS sampling may miss peaks and excludes model-service/desktop memory. Post-finish archival/index normalization is outside the verification boundary.
""")
(c/'rocq/report/report.md').write_text(f"""# float_rmat_integrate_fi verification

NoError and AllSuccessorsTerminate are proved. Safety uses initialized matrix/rates and arbitrary dt, including aligned overlaps and arbitrary binary32 values. The input domain is formally inhabited. Termination covers every raw argument list and memory.

[NoError](../no_error/attempts/001/report.md), [termination](../termination/attempts/001/report.md), [execution contract](../execution-contract.json), [source/assumptions audit](evidence/source-and-assumptions-audit.json), [copy binding kernel](evidence/copy-binding-kernel-evidence.json), [costs](costs.json).

Fresh {len(rows)}-module cold compilation, exact typed goal binding and independent kernel checks passed. Eight unrestricted execution-correspondence obligations are proved. The explicit fixed-size copy helper is proved against actual 36-byte memory-copy semantics. Traditional CBMC separately passed 484 original safety/byte-frame checks under its recorded shared-storage layouts. No CBMC result is a Rocq premise or independent per-ID recheck.

Actual actor {actual['model']}/{actual['effort']} is retained; reference medium differs. Current receipt validation uses the observed configuration.
""")
print(json.dumps({'local_modules':len(rows),'goals':'both proved','runtime':actual}))
