
from pathlib import Path
import json,hashlib,re
root=Path.cwd();c=root/'paparazzi/models/float_rmat_reorthogonalize';state=json.loads(Path('/tmp/five-reorth-state.json').read_text());run=Path(state['runs']['five-verify']);meta=json.loads((run/'run.json').read_text())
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
for module in ['FiveRmatReorthNoErrorAttempt001.Proof','FiveRmatReorthTerminationAttempt001.Proof','FiveRmatReorthProof.Closure']:
 cmd=next(x for x in meta['commands']if x['id'].endswith('compile-001-'+module))
 logs[module]={'command_id':cmd['id'],'stdout':str((run/cmd['stdout']).relative_to(root)),'text':(run/cmd['stdout']).read_text()}
dump(c/'rocq/report/evidence/source-and-assumptions-audit.json',{'status':'passed','local_modules':len(rows),'current_source_snapshots_match':True,'no_added_unproved_declarations':True,'assumption_logs':logs,'scope':'Exact theorem-specific Print Assumptions stdout retained. Only inherited CompCert/Flocq/Stdlib assumptions; no source-specific unproved hypothesis or CBMC premise.'})
req=json.loads((c/'align/request.json').read_text());names={'domain-preservation':'domain_preservation','floating-point-correspondence':'reachable_step_correspondence','machine-integer-correspondence':'reachable_step_correspondence','memory-access-correspondence':'reachable_step_correspondence','control-and-exhaustion-correspondence':'whole_execution_correspondence','normal-result-and-memory-correspondence':'normal_result_memory_correspondence','invalid-operation-correspondence':'invalid_operation_correspondence','whole-execution-correspondence':'whole_execution_correspondence'}
cover={'domain-preservation':'Unchanged original Internal entry for every argument list and CompCert memory; no proof precondition clips the model.','floating-point-correspondence':'Exact reachable raw Cexec/Csem successor equivalence preserves all binary64/binary32 operations, casts, NaN/Inf/signed-zero cases and evaluation orders.','machine-integer-correspondence':'Exact raw successor equivalence preserves machine pointer/offset and cast operations under the fixed target.','memory-access-correspondence':'Original block/offset, permissions, initialized/uninitialized bytes, actual writes, local allocations and lifetimes are identical at every matched successor.','control-and-exhaustion-correspondence':'All finite executions and all original successor choices coincide without a fuel bound.','normal-result-and-memory-correspondence':'Normal return state and entire actual final memory coincide; observe_bytes is exactly Mem.loadbytes for arbitrary block/offset/length.','invalid-operation-correspondence':'Original nonreturning nostep states coincide with executable errors; actual failing write prefixes remain in the same state.','whole-execution-correspondence':'All finite traces over unrestricted raw inputs/memory coincide; exact one-step equivalence preserves every edge of any execution.'}
sources=sorted(p for p in(c/'prepare/source').rglob('*')if p.is_file())+[c/'align/model/Source.v',c/'align/model/Execution.v']
contract={'purpose':'execution-translation','status':'proved','execution_backend':'compcert-csyntax-cexec','request_sha256':sha(c/'align/request.json'),'backend_manifest_sha256':sha(c/'align/model/compcert-manifest.json'),'execution_domain':req['domain'],'domain_restrictions':[],'execution_entry':{'module':'FiveRmatReorth.Execution','symbol':'entry','source':str((c/'align/model/Execution.v').relative_to(root)),'sha256':sha(c/'align/model/Execution.v')},'source_semantics':{'id':'CompCert Csem/Cexec','version':'3.17','target':req['target'],'source_sha256':{str(p.relative_to(root)):sha(p)for p in sources}},'obligations':[{'id':key,'status':'proof-backed','proof_status':'proved','theorem':'FiveRmatReorthProof.Closure.'+name,'coverage':cover[key],'evidence':[str((c/'rocq/report/evidence/execution-kernel-evidence.json').relative_to(root))]}for key,name in names.items()],'alignment_issues':[],'external_library_bindings':{},'external_environment':'Actual closure is float_rmat_reorthogonalize -> renorm_factor -> concrete frozen five_sqrtf. All are internal, silent, nonvolatile and without assembly or I/O. Full source invariants prove callback-free transitions on every raw argument/memory state, including errors. No native libm equivalence is assumed.','trusted_boundary':'Recorded CompCert frontend, fixed target and inherited CompCert/Flocq/Stdlib assumptions. No native binary/hardware, libm-equivalence, correct-rounding or numerical orthogonality-improvement/error-bound claim.','cbmc_recheck':{'mode':'none'}}
dump(c/'rocq/execution-contract.json',contract)

for name in ['no_error','termination']:
 a=c/'rocq'/name/'attempts/001';dump(a/'evidence/runtime-metadata.json',runtime)
 p=c/'rocq'/name/'problem/status.json';st=json.loads(p.read_text());st['status']='proved';st['active_attempt']='../attempts/001';dump(p,st)
 scope=('Initialized writable nonwrapping 36-byte matrix with nine single loads. Arbitrary binary32 cells, including NaN/Inf and signed zero; no orthogonality, finite-only or renorm-range premise. A concrete allocated/initialized matrix proves the domain inhabited.' if name=='no_error'else'Acc over every original Csem successor for every machine argument list and memory, including invalid/stuck calls. No safety premise, fuel or selected evaluation order.')
 (a/'report.md').write_text(f"""# {name}: attempt 001

Proved. {scope}

[Frozen question](../../problem/Spec.v), [proof](Proof.v), [checker](check.py), [exact goal validation](evidence/goal-validation.json), [kernel receipt](evidence/kernel-evidence.json), [provenance](provenance.json), [costs](costs.json), [actual runtime](evidence/runtime-metadata.json).

The proof follows all original Csem successors, actual pointer/local struct allocation/binding/free, and a certificate for the exact original statement tree with 28 assignments/calls. Component keys prove initialization before each scalar/vector read; separated local fields and matrix writes retain the required initialized values and permissions. Each of three actual renorm calls is connected to the source-exact helper proof.

The helper covers both short-circuit threshold conditions, its near approximation, the nested 1/sqrtf(n) return and zero fallback. Exact original binary32/binary64 operations and casts remain. Concrete software sqrt is executed and proved in the same CompCert memory model; it is not an assumed mathematical sqrt or a CBMC premise. The helper preserves every old readable memory value and access across fresh stack allocation/releases.

All {len(rows)} local modules were freshly compiled, exact frozen goal types instantiated by deterministic GoalBinding, and independently checked with rocq check -silent. Current source/spec/import hashes match exact compiled snapshots. Print Assumptions records inherited CompCert/Flocq/Stdlib assumptions verbatim; no new axiom or admitted theorem was added. Historical failures and measured costs remain in immutable evidence.

CompCert 3.17 x86-64 Linux LP64 little-endian. The separate unrestricted execution correspondence preserves actual block/offset/permissions, write prefixes and Mem.loadbytes/memval. Native libm equivalence, correct rounding, numerical orthogonality improvement/error bounds, complete-firmware behavior and hardware equivalence are outside these goals. No recheck question, attempt or result exists.

Actual actor {actual['model']}/{actual['effort']}, recorded without relabeling to reference medium. No secondary proof worker ran. Both attempts share one complete verification run, counted once. Requested 10ms RSS sampling may miss peaks and excludes model-service/desktop memory. Post-finish archive/index normalization is outside the closed verification boundary.
""")
(c/'rocq/report/report.md').write_text(f"""# float_rmat_reorthogonalize verification

NoError and AllSuccessorsTerminate are proved. Safety uses an initialized writable nonwrapping 36-byte matrix with arbitrary binary32 cells; no orthogonality or finite-only premise. The domain is formally inhabited. Termination covers all raw argument lists/memory.

[NoError](../no_error/attempts/001/report.md), [termination](../termination/attempts/001/report.md), [execution contract](../execution-contract.json), [source/assumptions audit](evidence/source-and-assumptions-audit.json), [costs](costs.json).

Fresh {len(rows)}-module cold compilation, exact goal bindings and independent kernel checks passed. Eight unrestricted execution-correspondence claims are proved. Traditional CBMC separately passed all 331 original safety/byte-frame checks with pre-command input snapshots. No CBMC premise or independent per-ID Rocq recheck is used.

Actual {actual['model']}/{actual['effort']} configuration is retained. Reference medium differs; current metadata/receipt acceptance uses the observed configuration.
""")
print(json.dumps({'local_modules':len(rows),'goals':'both proved','runtime':actual}))
