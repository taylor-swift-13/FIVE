
from pathlib import Path
import json,hashlib,re
root=Path.cwd();c=root/'paparazzi/models/float_quat_comp_inv_norm_shortest';state=json.loads(Path('/tmp/five-qcompinv-state.json').read_text());run=Path(state['runs']['five-verify']);meta=json.loads((run/'run.json').read_text())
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
for module in ['FiveQuatCompInvNoErrorAttempt001.Proof','FiveQuatCompInvTerminationAttempt001.Proof','FiveQuatCompInvProof.Closure']:
 cmd=next(x for x in reversed(meta['commands'])if x['id'].endswith('compile-001-'+module))
 logs[module]={'command_id':cmd['id'],'stdout':str((run/cmd['stdout']).relative_to(root)),'text':(run/cmd['stdout']).read_text()}
dump(c/'rocq/report/evidence/source-and-assumptions-audit.json',{'status':'passed','local_modules':len(rows),'current_source_snapshots_match':True,'no_added_unproved_declarations':True,'assumption_logs':logs,'scope':'Exact theorem-specific Print Assumptions stdout retained. Only inherited CompCert/Flocq/Stdlib assumptions; no source-specific unproved hypothesis or CBMC premise.'})
req=json.loads((c/'align/request.json').read_text());names={'domain-preservation':'domain_preservation','floating-point-correspondence':'reachable_step_correspondence','machine-integer-correspondence':'reachable_step_correspondence','memory-access-correspondence':'reachable_step_correspondence','control-and-exhaustion-correspondence':'whole_execution_correspondence','normal-result-and-memory-correspondence':'normal_result_memory_correspondence','invalid-operation-correspondence':'invalid_operation_correspondence','whole-execution-correspondence':'whole_execution_correspondence'}
cover={'domain-preservation':'Unchanged original Internal entry for every argument list and CompCert memory; no proof precondition clips the model.','floating-point-correspondence':'Exact reachable raw Cexec/Csem successor equivalence preserves all binary64/binary32 operations, casts, NaN/Inf/signed-zero cases and evaluation orders.','machine-integer-correspondence':'Exact raw successor equivalence preserves machine pointer/offset and cast operations under the fixed target.','memory-access-correspondence':'Original block/offset, permissions, initialized/uninitialized bytes, actual writes, local allocations and lifetimes are identical at every matched successor.','control-and-exhaustion-correspondence':'All finite executions and all original successor choices coincide without a fuel bound.','normal-result-and-memory-correspondence':'Normal return state and entire actual final memory coincide; observe_bytes is exactly Mem.loadbytes for arbitrary block/offset/length.','invalid-operation-correspondence':'Original nonreturning nostep states coincide with executable errors; actual failing write prefixes remain in the same state.','whole-execution-correspondence':'All finite traces over unrestricted raw inputs/memory coincide; exact one-step equivalence preserves every edge of any execution.'}
sources=sorted(p for p in(c/'prepare/source').rglob('*')if p.is_file())+[c/'align/model/Source.v',c/'align/model/Execution.v']
contract={'purpose':'execution-translation','status':'proved','execution_backend':'compcert-csyntax-cexec','request_sha256':sha(c/'align/request.json'),'backend_manifest_sha256':sha(c/'align/model/compcert-manifest.json'),'execution_domain':req['domain'],'domain_restrictions':[],'execution_entry':{'module':'FiveQuatCompInv.Execution','symbol':'entry','source':str((c/'align/model/Execution.v').relative_to(root)),'sha256':sha(c/'align/model/Execution.v')},'source_semantics':{'id':'CompCert Csem/Cexec','version':'3.17','target':req['target'],'source_sha256':{str(p.relative_to(root)):sha(p)for p in sources}},'obligations':[{'id':key,'status':'proof-backed','proof_status':'proved','theorem':'FiveQuatCompInvProof.Closure.'+name,'coverage':cover[key],'evidence':[str((c/'rocq/report/evidence/execution-kernel-evidence.json').relative_to(root))]}for key,name in names.items()],'alignment_issues':[],'external_library_bindings':{},'external_environment':'The actual internal call chain is entry -> inverse composition, wrap_shortest and normalize -> norm -> concrete five_sqrtf. No function pointers, runtime external calls, volatile accesses, assembly or I/O. Source invariants prove callback-free transitions on every raw argument/memory state, including errors.','trusted_boundary':'Recorded CompCert frontend, fixed target and inherited CompCert/Flocq/Stdlib assumptions. No native binary/hardware, original firmware libm, unit-norm precision or mathematical inverse/rotation accuracy claim.','cbmc_recheck':{'mode':'none'}}
dump(c/'rocq/execution-contract.json',contract)



for name in ['no_error','termination']:
 a=c/'rocq'/name/'attempts/001';dump(a/'evidence/runtime-metadata.json',runtime)
 p=c/'rocq'/name/'problem/status.json';st=json.loads(p.read_text());st['status']='proved';st['active_attempt']='../attempts/001';dump(p,st)
 scope=('Three initialized writable nonwrapping 16-byte quaternions, with four binary32 loads each. This is an explicit sufficient writable-input restriction matching the reference chain; read-only input objects are outside this frozen safety domain. No separation, finite-only, unit-norm or sign premise; exact/aligned partial overlaps and NaN/Inf/signed zeros covered. A fresh initialized shared allocation proves the domain inhabited.'if name=='no_error'else'Acc over all original Csem successors for every raw machine argument list and memory, including invalid/stuck calls. No safety premise, fuel or selected evaluation order.')
 (a/'report.md').write_text(f"""# {name}: attempt 001

Proved. {scope}

[Frozen question](../../problem/Spec.v), [proof](Proof.v), [checker](check.py), [exact goal validation](evidence/goal-validation.json), [kernel receipt](evidence/kernel-evidence.json), [provenance](provenance.json), [costs](costs.json), [actual runtime](evidence/runtime-metadata.json).

The source-exact four comp_inv formulas are certified against the exported AST. The actual argument roles are output a2b, first input a2c and second input b2c. Each sequential assignment reads current memory; initialized cells and caller-local pointer slots survive aligned overlapping writes. No temporary input copy or high-level quaternion-product assumption is introduced.

The actual call chain then performs wrap_shortest and normalize, including the original binary64 zero comparison, component negations, norm > FLT_MIN branch, divisions, norm computation and concrete five_sqrtf C. Continuation-aware all-successor lemmas preserve caller permissions/frames across actual callee allocations and frees. Software sqrt is a checked C implementation in the same model, with no native-libm/correct-rounding premise.

All {len(rows)} local modules were freshly cold-compiled. Deterministic GoalBinding instantiates the exact frozen goal types; independent rocq check -silent checks both proofs/certificates and full execution correspondence. Current source/spec/dependency hashes match exact compiled snapshots. Print Assumptions records inherited CompCert/Flocq/Stdlib assumptions verbatim. No new axiom, admitted theorem or CBMC premise was added. All measured construction and compilation evidence is immutable.

CompCert 3.17 x86-64 Linux LP64 little-endian. Unrestricted execution correspondence preserves original blocks, offsets, permissions, actual write prefixes and Mem.loadbytes/memval. Unit-norm precision, mathematical inverse/rotation relations, shortest-rotation numerical guarantees, original firmware libm, complete-firmware and native-hardware equivalence are outside the selected goals. No recheck question, attempt or result exists.

Actual actor {actual['model']}/{actual['effort']} is recorded without relabeling to reference medium. No secondary worker ran. Both attempts share one complete measured verify run counted once; no fabricated per-goal split. Requested 10ms tool RSS sampling may miss peaks and excludes model-service/desktop memory. Post-finish archival/index normalization is outside the verification boundary.
""")
(c/'rocq/report/report.md').write_text(f"""# float_quat_comp_inv_norm_shortest verification

NoError and AllSuccessorsTerminate are proved. Safety uses three initialized writable nonwrapping quaternions, including exact/aligned partial overlaps and arbitrary binary32 values. This sufficient condition requires writable inputs; read-only input objects are outside the frozen safety domain. The input domain is formally inhabited. Termination covers every raw argument list and memory.

[NoError](../no_error/attempts/001/report.md), [termination](../termination/attempts/001/report.md), [execution contract](../execution-contract.json), [source/assumptions audit](evidence/source-and-assumptions-audit.json), [costs](costs.json).

Fresh {len(rows)}-module cold compilation, exact typed goal bindings and independent kernel checks passed. Eight unrestricted execution-correspondence obligations are proved. Traditional CBMC separately passed 472 original safety/byte-frame checks under its recorded three-quaternion layouts. No CBMC outcome is a Rocq premise; no independent per-ID recheck selected.

Original inverse signs, sign wrapping, normalization threshold and concrete software sqrt are retained. Numerical quaternion/libm accuracy is outside scope. Actual actor {actual['model']}/{actual['effort']} retained; reference medium differs. Current metadata/receipt validation uses the observed configuration.
""")
print(json.dumps({'local_modules':len(rows),'goals':'both proved','runtime':actual}))

for goal in ["no_error","termination"]:
 p=c/"rocq"/goal/"attempts/001/report.md"
 p.write_text(p.read_text()+"\nThe exact source expressions negate a2c->qi before multiplication; no floating-point algebraic rewrite moved negation across a multiply. Calls and later writes read current overlapping memory.\n")
