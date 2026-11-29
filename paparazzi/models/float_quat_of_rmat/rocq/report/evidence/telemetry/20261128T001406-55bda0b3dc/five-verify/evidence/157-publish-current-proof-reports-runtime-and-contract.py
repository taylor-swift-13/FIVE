
from pathlib import Path
import json,hashlib,re
root=Path.cwd();c=root/'paparazzi/models/float_quat_of_rmat';state=json.loads(Path('/tmp/five-ofrmat-state.json').read_text());run=Path(state['runs']['five-verify']);meta=json.loads((run/'run.json').read_text())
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
for module in ['FiveQuatOfRmatNoErrorAttempt001.Proof','FiveQuatOfRmatTerminationAttempt001.Proof','FiveQuatOfRmatProof.Closure']:
 cmd=next(x for x in meta['commands']if x['id'].endswith('compile-001-'+module))
 logs[module]={'command_id':cmd['id'],'stdout':str((run/cmd['stdout']).relative_to(root)),'text':(run/cmd['stdout']).read_text()}
dump(c/'rocq/report/evidence/source-and-assumptions-audit.json',{'status':'passed','local_modules':len(rows),'current_source_snapshots_match':True,'no_added_unproved_declarations':True,'assumption_logs':logs,'scope':'Exact theorem-specific Print Assumptions stdout retained. Only inherited CompCert/Flocq/Stdlib assumptions; no source-specific unproved hypothesis or CBMC premise.'})
req=json.loads((c/'align/request.json').read_text());names={'domain-preservation':'domain_preservation','floating-point-correspondence':'reachable_step_correspondence','machine-integer-correspondence':'reachable_step_correspondence','memory-access-correspondence':'reachable_step_correspondence','control-and-exhaustion-correspondence':'whole_execution_correspondence','normal-result-and-memory-correspondence':'normal_result_memory_correspondence','invalid-operation-correspondence':'invalid_operation_correspondence','whole-execution-correspondence':'whole_execution_correspondence'}
cover={'domain-preservation':'Unchanged original Internal entry for every argument list and CompCert memory; no proof precondition clips the model.','floating-point-correspondence':'Exact reachable raw Cexec/Csem successor equivalence preserves all binary64/binary32 operations, casts, NaN/Inf/signed-zero cases and evaluation orders.','machine-integer-correspondence':'Exact raw successor equivalence preserves machine pointer/offset and cast operations under the fixed target.','memory-access-correspondence':'Original block/offset, permissions, initialized/uninitialized bytes, actual writes, local allocations and lifetimes are identical at every matched successor.','control-and-exhaustion-correspondence':'All finite executions and all original successor choices coincide without a fuel bound.','normal-result-and-memory-correspondence':'Normal return state and entire actual final memory coincide; observe_bytes is exactly Mem.loadbytes for arbitrary block/offset/length.','invalid-operation-correspondence':'Original nonreturning nostep states coincide with executable errors; actual failing write prefixes remain in the same state.','whole-execution-correspondence':'All finite traces over unrestricted raw inputs/memory coincide; exact one-step equivalence preserves every edge of any execution.'}
sources=sorted(p for p in(c/'prepare/source').rglob('*')if p.is_file())+[c/'align/model/Source.v',c/'align/model/Execution.v']
contract={'purpose':'execution-translation','status':'proved','execution_backend':'compcert-csyntax-cexec','request_sha256':sha(c/'align/request.json'),'backend_manifest_sha256':sha(c/'align/model/compcert-manifest.json'),'execution_domain':req['domain'],'domain_restrictions':[],'execution_entry':{'module':'FiveQuatOfRmat.Execution','symbol':'entry','source':str((c/'align/model/Execution.v').relative_to(root)),'sha256':sha(c/'align/model/Execution.v')},'source_semantics':{'id':'CompCert Csem/Cexec','version':'3.17','target':req['target'],'source_sha256':{str(p.relative_to(root)):sha(p)for p in sources}},'obligations':[{'id':key,'status':'proof-backed','proof_status':'proved','theorem':'FiveQuatOfRmatProof.Closure.'+name,'coverage':cover[key],'evidence':[str((c/'rocq/report/evidence/execution-kernel-evidence.json').relative_to(root))]}for key,name in names.items()],'alignment_issues':[],'external_library_bindings':{},'external_environment':'The actual closure is float_quat_of_rmat -> concrete frozen five_sqrtf. Both are internal, silent, nonvolatile and without assembly or I/O. Full source invariants prove callback-free transitions on every raw input/memory state, including errors. No native libm equivalence is assumed.','trusted_boundary':'Recorded CompCert frontend, fixed target and inherited CompCert/Flocq/Stdlib assumptions. No native binary/hardware, libm-equivalence, correct-rounding or numerical unit-norm/round-trip accuracy claim.','cbmc_recheck':{'mode':'none'}}
dump(c/'rocq/execution-contract.json',contract)

for name in ['no_error','termination']:
 a=c/'rocq'/name/'attempts/001';dump(a/'evidence/runtime-metadata.json',runtime)
 p=c/'rocq'/name/'problem/status.json';status=json.loads(p.read_text());status['status']='proved';status['active_attempt']='../attempts/001';dump(p,status)
 scope=('Initialized writable nonwrapping 16-byte output quaternion and initialized readable nonwrapping 36-byte input matrix; no separation, finite-only, orthogonality or positive-trace premise. Output initialization is an explicit sufficient proof restriction. Aligned partial overlaps and all-pointer-identical inputs are allowed, and the latter have a concrete formal witness.' if name=='no_error'else'Acc over every original Csem successor for every machine argument list and every memory, including invalid/stuck inputs. No safety precondition, fuel or selected evaluation order.')
 (a/'report.md').write_text(f"""# {name}: attempt 001

Proved. {scope}

[Frozen question](../../problem/Spec.v), [proof](Proof.v), [checker](check.py), [exact goal validation](evidence/goal-validation.json), [kernel receipt](evidence/kernel-evidence.json), [provenance](provenance.json), [costs](costs.json), [actual runtime](evidence/runtime-metadata.json).

The proof covers all original Csem successors: actual two-pointer/local allocation/binding/free, matrix array addressing, short-circuit conjunction, all four branches, concrete software sqrt, exact mixed-precision operations and four sequential output writes. Matrix fields are read from current memory after each write; overlap effects are preserved. The composed body is definitionally identical to the automatically exported AST.

All {len(rows)} local modules were freshly compiled, both frozen goal types were instantiated by deterministic GoalBinding, and an independent rocq check -silent passed. Current original source/spec/import hashes and exact compiled snapshots match. Failed development iterations and costs remain in immutable evidence. No added axiom, admitted theorem or CBMC premise is used; theorem-specific inherited CompCert/Flocq/Stdlib assumptions are retained verbatim in the shared audit.

Target: CompCert 3.17 x86-64 Linux LP64 little-endian. Actual Mem.loadbytes/memval, permissions and write prefixes are preserved by the separate unrestricted execution correspondence. The selected sqrt binding is concrete repository C. Numerical unit norm, matrix/quaternion round-trip, native libm/correct-rounding and hardware equivalence are outside these goals. No recheck question, attempt or result was generated.

Actual actor {actual['model']}/{actual['effort']}, preserved without relabeling to the reference medium default. No secondary proof worker ran. Both attempts reference the same complete verify run; count it once. Requested 10ms RSS sampling may miss peaks and excludes model-server/desktop memory. Post-finish archive/index normalization is outside the closed verification boundary.
""")
(c/'rocq/report/report.md').write_text(f"""# float_quat_of_rmat verification

NoError and AllSuccessorsTerminate are proved. Safety uses initialized writable output quaternion and readable input matrix with arbitrary floating values and arbitrary aligned overlap; no orthogonality or finite-only premise. The same-pointer domain is formally inhabited. Termination covers all raw machine arguments and memories.

[NoError](../no_error/attempts/001/report.md), [termination](../termination/attempts/001/report.md), [execution contract](../execution-contract.json), [source/assumptions audit](evidence/source-and-assumptions-audit.json), [costs](costs.json).

Fresh {len(rows)}-module cold compilation, exact goal bindings and independent kernel checks passed. Eight unrestricted-domain execution-correspondence obligations are proved. Traditional CBMC separately passed all 716 original properties with pre-command input snapshots. No CBMC premise or Rocq per-ID recheck is used.

Actual runtime {actual['model']}/{actual['effort']} is recorded. Reference default medium differs; current metadata/receipt checking uses the observed configuration.
""")
print(json.dumps({'local_modules':len(rows),'goals':'both proved','runtime':actual}))
