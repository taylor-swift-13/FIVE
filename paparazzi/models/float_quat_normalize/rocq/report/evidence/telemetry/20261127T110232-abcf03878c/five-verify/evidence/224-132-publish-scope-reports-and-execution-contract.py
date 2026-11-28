
from pathlib import Path
import json,hashlib
root=Path.cwd();c=root/'paparazzi/models/float_quat_normalize'
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def dump(p,x):p.parent.mkdir(parents=True,exist_ok=True);p.write_text(json.dumps(x,indent=2)+'\n')
session=Path('/mnt/c/Users/50635/.codex/sessions/2026/11/27/rollout-2026-11-27T18-08-33-01a21c7a-676c-73d3-b5b3-577bb31b5d59.jsonl')
selected=[]
for line in session.read_text().splitlines():
 try:r=json.loads(line)
 except:continue
 if r.get('type')=='turn_context':
  p=r.get('payload',{});selected.append({'type':'turn_context','timestamp':r.get('timestamp'),'model':p.get('model'),'effort':p.get('effort'),'thread_id':'01a21c7a-676c-73d3-b5b3-577bb31b5d59'})
actual=next(x for x in reversed(selected)if x.get('model')and x.get('effort'))
runtime={'schema':'five-runtime-metadata/1','source':str(session),'selected_runtime_metadata':[actual],'scope':'Observed current actor configuration. No secondary proof worker was launched. Gold reference default medium differs from this actual runtime; no historical relabeling.','reference_default':{'model':'gpt-6.1-sol','effort':'medium'}}
dump(c/'rocq/report/evidence/runtime-metadata.json',runtime)
request=json.loads((c/'align/request.json').read_text())
names={'domain-preservation':'domain_preservation','floating-point-correspondence':'reachable_step_correspondence','machine-integer-correspondence':'reachable_step_correspondence','memory-access-correspondence':'reachable_step_correspondence','control-and-exhaustion-correspondence':'whole_execution_correspondence','normal-result-and-memory-correspondence':'normal_result_memory_correspondence','invalid-operation-correspondence':'invalid_operation_correspondence','whole-execution-correspondence':'whole_execution_correspondence'}
cover={
'domain-preservation':'All argument lists and all CompCert memory states retain the unchanged original Internal entry. Safety preconditions do not constrain the execution model.',
'floating-point-correspondence':'Exact reachable raw Cexec/Csem successor equivalence preserves all binary32 and helper operations, including NaN/Inf and every evaluation order.',
'machine-integer-correspondence':'The same raw successor equivalence preserves the software helper integer, union bit, cast and pointer operations under the fixed x86-64 target.',
'memory-access-correspondence':'Identical original block/offset, permission, lifetime, load/store and error states on every reachable transition.',
'control-and-exhaustion-correspondence':'All finite traces and successors coincide without fuel, including helper calls and returns.',
'normal-result-and-memory-correspondence':'Normal return value and final memory coincide; observe_bytes is exactly Mem.loadbytes on the same memory for arbitrary block/offset/length. No numeric relation replaces memval observations.',
'invalid-operation-correspondence':'Non-returning states with no source successor coincide with no executable successor. The actual state and failed-write prefix are identical.',
'whole-execution-correspondence':'All original finite executions coincide over unrestricted arguments and memory; exact one-step equivalence covers each edge of any infinite execution.'}
sources=sorted(p for p in(c/'prepare/source').rglob('*')if p.is_file())+[c/'align/model/Source.v',c/'align/model/Execution.v']
contract={'purpose':'execution-translation','status':'proved','execution_backend':'compcert-csyntax-cexec','request_sha256':sha(c/'align/request.json'),'backend_manifest_sha256':sha(c/'align/model/compcert-manifest.json'),'execution_domain':request['domain'],'domain_restrictions':[],'execution_entry':{'module':'FiveQuatNormalize.Execution','symbol':'entry','source':str((c/'align/model/Execution.v').relative_to(root)),'sha256':sha(c/'align/model/Execution.v')},'source_semantics':{'id':'CompCert Csem/Cexec','version':'3.17','target':request['target'],'source_sha256':{str(p.relative_to(root)):sha(p)for p in sources}},'obligations':[{'id':key,'status':'proof-backed','proof_status':'proved','theorem':'FiveQuatProof.Closure.'+name,'coverage':cover[key],'evidence':[str((c/'rocq/report/evidence/execution-kernel-evidence.json').relative_to(root))]}for key,name in names.items()],'alignment_issues':[],'external_library_bindings':{},'external_environment':'Prepared sqrtf is the concrete included five_sqrtf implementation. No reachable user callback, volatile I/O, inline assembly or external library call. SourceClosure permits only executable CompCert builtins in its type-compatible global overapproximation. Exact correspondence holds for arbitrary callback arguments, so quiet-world closure removes no source transition.','trusted_boundary':'Recorded CompCert frontend and inherited CompCert/Flocq/Stdlib assumptions. No original libm equivalence, numerical unit-norm property, or native compiler/hardware equivalence is asserted.','cbmc_recheck':{'mode':'none'}}
dump(c/'rocq/execution-contract.json',contract)
for name in ['no_error','termination']:
 a=c/'rocq'/name/'attempts/001';dump(a/'evidence/runtime-metadata.json',runtime)
 target='FiveQuatNoError.Spec.NoError'if name=='no_error'else'FiveQuatTermination.Spec.AllSuccessorsTerminate'
 details=("For an initialized writable 16-byte FloatQuat object with nonwrapping offsets, every state reachable by original Csem can step or is a normal function return. All four fields are arbitrary binary32 including NaN/Inf. The proof allocates/binds/frees actual local memory, evaluates the concrete software helper, and composes all-order expression/assignment proof trees. domain_inhabited constructs a concrete zero quaternion memory witness."if name=='no_error'else"For every machine argument list and every CompCert memory, Acc holds over every possible original Csem successor. The target-aware rank uses actual global function blocks and strict budgets across normalize -> norm -> software sqrt. Invalid or stuck calls terminate too; normal return for valid object inputs follows separately from NoError.")
 text=f"""# {name}: attempt 001

Proved {target}. {details}

Frozen [specification](../../problem/Spec.v), [proof](Proof.v), [reproducible checker](check.py), [exact goal validation](evidence/goal-validation.json), [independent kernel receipt](evidence/kernel-evidence.json), [input provenance](provenance.json), [runtime receipt](evidence/runtime-metadata.json), [recorded shared costs](costs.json).

Target: CompCert 3.17, x86-64 Linux LP64, little-endian, IEEE binary32 round-to-nearest ties-to-even. Entry/model namespace FiveQuatNormalize. Source/spec/import hashes are bound in provenance and the cold-build source index. Prepared C and explicit software sqrt binding are unchanged. Model byte observations use actual Mem.loadbytes/memval under the target representation. No assertion recheck or numerical normalization accuracy is claimed.

Method: fresh full 54-module compilation, exact typed GoalBinding and independent rocq check -silent. Development failures remain in immutable snapshots and raw command logs. The shared source-and-assumptions audit records theorem-specific stdout paths.

Inherited assumptions: ClassicalDedekindReals.sig_not_dec, ClassicalDedekindReals.sig_forall_dec, Classical_Prop.classic, FunctionalExtensionality.functional_extensionality_dep; source-semantic theorems also inherit Events.external_functions_sem and Events.inline_assembly_sem. Exact theorem-specific lists are retained in Print Assumptions stdout. No new target axiom or admit is used.

Actual actor: {actual['model']} / {actual['effort']}. Reference default: gpt-6.1-sol / medium. The observed runtime is not relabeled and no secondary agent ran. Proof/evidence format follows the model reference; default runtime-profile equality is reported separately from theorem acceptance.

Costs belong to one shared verification run, counted once across both attempts. Includes analysis, failures, compilation and kernel checking. Model-server memory is unobserved; GNU CPU and sampled tool-tree RSS cover launched proof tools. See costs.json for numbers, scope and audit.
"""
 (a/'report.md').write_text(text)
result={'scope':'generate/prove exactly no_error and termination','goals':{'no_error':'proved','termination':'proved'},'execution_correspondence':'proved','cbmc_recheck':'not_requested','recheck_question_generated':False,'source_changed_after_prepare':False,'runtime':actual}
dump(c/'rocq/report/evidence/verification-result.json',result)
(c/'rocq/report/report.md').write_text("""# float_quat_normalize verification

NoError and AllSuccessorsTerminate are proved over original CompCert Csem. NoError assumes an initialized writable quaternion object; termination covers all argument lists and memories. All binary32 inputs are retained. The input domain is formally inhabited.

[NoError attempt](../no_error/attempts/001/report.md) · [Termination attempt](../termination/attempts/001/report.md) · [Execution contract](../execution-contract.json) · [Source/assumptions audit](evidence/source-and-assumptions-audit.json) · [Recorded costs](costs.json)

Fresh full compilation, exact goal bindings and independent kernel checking passed. All eight execution-correspondence obligations are proved over the unrestricted model domain. Source hashes and actual compiled dependency snapshots are bound. [Actual runtime](evidence/runtime-metadata.json) is ultra, differing from the reference default medium.

Original libm/sqrtf equivalence and numerical unit-quaternion accuracy were not requested or proved. CBMC independently passed its 77 original checks. Recheck problems, attempts and spec-recheck.json were not generated. Per-property associations in align/spec-map.json are not Rocq reproofs.

Development failures and final checks are retained. A nested-recorder index finding was resolved before run finish using independently preserved original raw command records; the overlapping wrapper is excluded from aggregate tool costs. The verification telemetry retains the finding and original records.
""")
print(json.dumps({'actual_runtime':actual,'execution_obligations':8,'goals':result['goals']},indent=2))
