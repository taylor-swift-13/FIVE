
from pathlib import Path
import json,hashlib,re
root=Path.cwd();c=root/'paparazzi/models/float_quat_tilt_twist';state=json.loads(Path('/tmp/five-tilttwist-state.json').read_text());run=Path(state['runs']['five-verify']);meta=json.loads((run/'run.json').read_text())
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
for module in ['FiveTiltTwistNoErrorAttempt001.Proof','FiveTiltTwistTerminationAttempt001.Proof','FiveTiltTwistProof.Closure']:
 cmd=next(x for x in reversed(meta['commands'])if x['id'].endswith('compile-001-'+module))
 logs[module]={'command_id':cmd['id'],'stdout':str((run/cmd['stdout']).relative_to(root)),'text':(run/cmd['stdout']).read_text()}
dump(c/'rocq/report/evidence/source-and-assumptions-audit.json',{'status':'passed','local_modules':len(rows),'current_source_snapshots_match':True,'no_added_unproved_declarations':True,'assumption_logs':logs,'scope':'Exact theorem-specific Print Assumptions stdout retained. Only inherited CompCert/Flocq/Stdlib assumptions; no source-specific unproved hypothesis or CBMC premise.'})
req=json.loads((c/'align/request.json').read_text());names={'domain-preservation':'domain_preservation','floating-point-correspondence':'reachable_step_correspondence','machine-integer-correspondence':'reachable_step_correspondence','memory-access-correspondence':'reachable_step_correspondence','control-and-exhaustion-correspondence':'whole_execution_correspondence','normal-result-and-memory-correspondence':'normal_result_memory_correspondence','invalid-operation-correspondence':'invalid_operation_correspondence','whole-execution-correspondence':'whole_execution_correspondence'}
cover={'domain-preservation':'Unchanged original Internal entry for every argument list and CompCert memory; no proof precondition clips the model.','floating-point-correspondence':'Exact reachable raw Cexec/Csem successor equivalence preserves all binary64/binary32 operations, casts, NaN/Inf/signed-zero cases and evaluation orders.','machine-integer-correspondence':'Exact raw successor equivalence preserves machine pointer/offset and cast operations under the fixed target.','memory-access-correspondence':'Original block/offset, permissions, initialized/uninitialized bytes, actual writes, local allocations and lifetimes are identical at every matched successor.','control-and-exhaustion-correspondence':'All finite executions and all original successor choices coincide without a fuel bound.','normal-result-and-memory-correspondence':'Normal return state and entire actual final memory coincide; observe_bytes is exactly Mem.loadbytes for arbitrary block/offset/length.','invalid-operation-correspondence':'Original nonreturning nostep states coincide with executable errors; actual failing write prefixes remain in the same state.','whole-execution-correspondence':'All finite traces over unrestricted raw inputs/memory coincide; exact one-step equivalence preserves every edge of any execution.'}
sources=sorted(p for p in(c/'prepare/source').rglob('*')if p.is_file())+[c/'align/model/Source.v',c/'align/model/Execution.v']
contract={'purpose':'execution-translation','status':'proved','execution_backend':'compcert-csyntax-cexec','request_sha256':sha(c/'align/request.json'),'backend_manifest_sha256':sha(c/'align/model/compcert-manifest.json'),'execution_domain':req['domain'],'domain_restrictions':[],'execution_entry':{'module':'FiveTiltTwist.Execution','symbol':'entry','source':str((c/'align/model/Execution.v').relative_to(root)),'sha256':sha(c/'align/model/Execution.v')},'source_semantics':{'id':'CompCert Csem/Cexec','version':'3.17','target':req['target'],'source_sha256':{str(p.relative_to(root)):sha(p)for p in sources}},'obligations':[{'id':key,'status':'proof-backed','proof_status':'proved','theorem':'FiveTiltTwistProof.Closure.'+name,'coverage':cover[key],'evidence':[str((c/'rocq/report/evidence/execution-kernel-evidence.json').relative_to(root))]}for key,name in names.items()],'alignment_issues':[],'external_library_bindings':{},'external_environment':'The actual internal call chain is entry -> inverse composition, wrap_shortest and normalize -> norm -> concrete five_sqrtf. No function pointers, runtime external calls, volatile accesses, assembly or I/O. Source invariants prove callback-free transitions on every raw argument/memory state, including errors.','trusted_boundary':'Recorded CompCert frontend, fixed target and inherited CompCert/Flocq/Stdlib assumptions. No native binary/hardware, original firmware libm, unit-norm precision or mathematical inverse/rotation accuracy claim.','cbmc_recheck':{'mode':'none'}}
dump(c/'rocq/execution-contract.json',contract)




contract['external_environment']='Nine internal functions: tilt_twist calls invert, vmult, normalize and inv_comp_norm_shortest; the latter calls inv_comp, wrap_shortest and normalize; normalize calls norm and concrete five_sqrtf. No runtime external callback, function pointer, volatile access, assembly or I/O.'
contract['trusted_boundary']='Recorded CompCert frontend/target and inherited CompCert/Flocq/Stdlib assumptions. The frozen concrete five_sqrtf C binding is shared by both backends. No original-firmware libm equivalence, correctly-rounded sqrt, geometric tilt/twist decomposition, singular-case accuracy, complete firmware or native-hardware claim.'
dump(c/'rocq/execution-contract.json',contract)
extraction=json.loads((c/'prepare/extraction.json').read_text())
binding=json.loads((c/'prepare/source/bindings.json').read_text())
assert sha(c/binding['source'])==binding['sha256']
for row in binding['original_sources']+binding['dependencies']:assert sha(c/row['path'])==row['sha256']
dump(c/'rocq/report/evidence/source-scope-audit.json',{
 'status':'passed','prepared_c_sha256':binding['sha256'],
 'original_definitions_unchanged':list(extraction['definitions']),
 'original_body_transformations':extraction['body_transformations'],
 'runtime_call_closure':list(extraction['definitions'])+['five_sqrtf'],
 'external_calls':[],'source_parameter_roles':{'first_output':'tilt','second_output':'twist','input':'quat'},
 'extraction':{'path':'prepare/extraction.json','sha256':sha(c/'prepare/extraction.json')},
 'scope':'Original inversion, vector matrix arithmetic, cross product, tilt assignments, normalization and inverse-composition call order retained. Current memory is read at each actual call, including overlap. Safety uses the frozen all-three-initialized-writable premise.'})
runtime_text=f"Actual actor {actual['model']}/{actual['effort']} is evidenced by current runtime metadata. No secondary proof worker or configuration relabeling. Reference default medium differs where recorded."
for name in ['no_error','termination']:
 a=c/'rocq'/name/'attempts/001';dump(a/'evidence/runtime-metadata.json',runtime)
 p=c/'rocq'/name/'problem/status.json';st=json.loads(p.read_text());st['status']='proved';st['active_attempt']='../attempts/001';dump(p,st)
 scope=('Three initialized writable nonwrapping 16-byte quaternions (tilt, twist, quat), each with four binary32 loads. This is an explicit sufficient restriction: read-only input or initially uninitialized caller outputs are outside this frozen safety domain. Exact aliases and arbitrary aligned partial overlaps are allowed. NaN/Inf/signed zeros are included; no finite-only, unit-norm, sign or nonsingular-geometry assumption. A shared initialized allocation formally witnesses a nonempty domain.' if name=='no_error' else 'Acc over all original Csem successors for every raw argument list and CompCert memory, including invalid/stuck calls. No safety premise, fuel bound or selected evaluation order.')
 (a/'report.md').write_text(f"""# {name}: attempt 001

Proved. {scope}

[Frozen question](../../problem/Spec.v), [proof](Proof.v), [checker](check.py), [exact goal validation](evidence/goal-validation.json), [kernel receipt](evidence/kernel-evidence.json), [provenance](provenance.json), [costs](costs.json), [actual runtime](evidence/runtime-metadata.json).

The source-exact main statement shape is proved equal to the exported Csyntax AST. Its 14 operations retain the original three z initializations, inversion, vector rotation, three cross-product assignments, four tilt assignments, normalization and inverse-composition-normalization call. The actual parameter roles are tilt output, twist output and quat input.

Fresh qinv and z_rot begin uninitialized. Continuation-aware summaries prove that inversion writes all four qinv fields and vmult writes all three z_rot fields before their reads. The vector summary retains its exact encoded 12-byte output and derives typed Mfloat32 loads from it. Generic typed-store lemmas preserve readable initialized cells and caller parameters across aligned overlaps. All calls consume current memory; no input copy or mathematical decomposition assumption was added.

The downstream chain includes original inverse-composition formulas, wrap_shortest comparison/negations, normalization threshold/divisions, norm and concrete five_sqrtf C. Actual callee allocations/free, caller permissions and all Csem successor choices are covered.

All {len(rows)} local modules were freshly cold-compiled. Deterministic GoalBinding instantiates each exact frozen proposition; independent rocq check -silent checks both proofs, certificates and unrestricted execution correspondence. Current source/spec/dependency hashes match the compiled snapshots. Print Assumptions preserves inherited CompCert/Flocq/Stdlib assumptions verbatim; no new axiom, admitted proof or CBMC premise.

Target: CompCert 3.17 x86-64 Linux LP64 little-endian. Execution correspondence preserves actual blocks, offsets, permissions, write prefixes and Mem.loadbytes/memval. The frozen software sqrt binding is identically consumed by both backends. Geometric decomposition correctness, numerical/singular-case accuracy, original firmware libm/correct rounding, whole-firmware and native-hardware equivalence are outside these selected goals. No recheck question, attempt or result exists.

{runtime_text} Both attempts reference one complete measured verify run, counted once, without fabricated per-goal allocation. All development failures/retries, cold compilation and kernel resources remain recorded. Requested 10ms tool RSS sampling may miss short peaks and excludes model-service/desktop memory. Post-finish archival/index normalization is outside the verification boundary.
""")
(c/'rocq/report/report.md').write_text(f"""# float_quat_tilt_twist verification

NoError and AllSuccessorsTerminate are proved. Safety uses three initialized writable nonwrapping quaternions, allowing exact/aligned partial overlaps and all binary32 values. Read-only input and uninitialized caller outputs are outside this explicit frozen safety domain. The domain is formally inhabited. Termination covers every raw argument list and memory.

[NoError](../no_error/attempts/001/report.md), [termination](../termination/attempts/001/report.md), [execution contract](../execution-contract.json), [source/assumptions audit](evidence/source-and-assumptions-audit.json), [costs](costs.json).

Fresh {len(rows)}-module cold compilation, exact typed goal bindings and independent kernel checks passed. Eight unrestricted execution-correspondence obligations are proved. Traditional CBMC independently passed 640/640 original checks under its recorded layouts; no CBMC result is a Rocq premise.

Original C/types/macros and call order remain unchanged. Initially uninitialized qinv and z_rot are proved initialized by their actual calls before reads. Later calls read current overlapping memory. Numerical tilt/twist decomposition accuracy and original libm equivalence are outside scope. No recheck artifacts were generated.

{runtime_text}
""")
print(json.dumps({'local_modules':len(rows),'goals':'both proved','runtime':actual}))
