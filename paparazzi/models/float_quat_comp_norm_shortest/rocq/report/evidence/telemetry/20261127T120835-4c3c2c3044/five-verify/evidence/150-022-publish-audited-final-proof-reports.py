
from pathlib import Path
import json,hashlib,re
root=Path.cwd();c=root/'paparazzi/models/float_quat_comp_norm_shortest';old=root/'paparazzi/models/float_quat_normalize'
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def dump(p,d):p.parent.mkdir(parents=True,exist_ok=True);p.write_text(json.dumps(d,indent=2)+'\n')
state=json.loads(Path('/tmp/five-quat-comp-state.json').read_text());run=Path(state['runs']['five-verify']);meta=json.loads((run/'run.json').read_text())
history=[]
for line in Path(state['session']).read_text().splitlines():
 try:r=json.loads(line)
 except:continue
 if r.get('type')=='turn_context':
  p=r.get('payload',{});history.append({'type':'turn_context','timestamp':r.get('timestamp'),'model':p.get('model'),'effort':p.get('effort')})
baseline=[x for x in history if x['timestamp']<meta['started_at']]
history=baseline[-1:]+[x for x in history if x['timestamp']>=meta['started_at']]
actual=next(x for x in reversed(history)if x.get('model')and x.get('effort'))
runtime={'schema':'five-runtime-metadata/1','source':state['session'],'selected_runtime_metadata':[actual],'observed_stage_runtime_history':history,'observed_efforts':list(dict.fromkeys(x['effort']for x in history)),'reference_default':{'model':'gpt-6.1-sol','effort':'medium'},'scope':'Observed current actor. No secondary proof worker was launched; no runtime relabeling. Configuration equality to reference medium is separate from evidence/format acceptance.'}
dump(c/'rocq/report/evidence/runtime-metadata.json',runtime)
rows=json.loads((c/'rocq/report/evidence/checked/001/sources.json').read_text())['files']
for row in rows:
 assert sha(root/row['path'])==row['sha256']==sha(root/row['snapshot'])
 assert (root/row['snapshot']).with_suffix('.vo').is_file()
 assert not re.search(r'(?m)^\s*(?:(?:Global|Local|Polymorphic)\s+)?(?:Axiom|Axioms|Parameter|Parameters)\s|\b(?:Admitted|admit)\b',re.sub(r'\(\*.*?\*\)','',(root/row['path']).read_text(),flags=re.S))
logs={}
for module in ['FiveQuatCompNoErrorAttempt001.Proof','FiveQuatCompTerminationAttempt001.Proof','FiveQuatCompProof.Closure']:
 cmd=next(x for x in meta['commands']if x['id'].endswith('compile-001-'+module))
 logs[module]={'command_id':cmd['id'],'stdout':str((run/cmd['stdout']).relative_to(root)),'text':(run/cmd['stdout']).read_text()}
dump(c/'rocq/report/evidence/source-and-assumptions-audit.json',{'status':'passed','local_modules':len(rows),'current_source_snapshots_match':True,'no_added_unproved_declarations':True,'assumption_logs':logs,'inherited_assumptions':['ClassicalDedekindReals.sig_not_dec','ClassicalDedekindReals.sig_forall_dec','Classical_Prop.classic','FunctionalExtensionality.functional_extensionality_dep','Events.external_functions_sem','Events.inline_assembly_sem'],'scope':'Inherited CompCert/Flocq/Stdlib assumptions; exact theorem-specific Print Assumptions stdout retained; no target-specific axiom or assumed square-root correctness.'})
req=json.loads((c/'align/request.json').read_text())
contract=json.loads((old/'rocq/execution-contract.json').read_text())
contract['request_sha256']=sha(c/'align/request.json');contract['backend_manifest_sha256']=sha(c/'align/model/compcert-manifest.json')
contract['execution_domain']=req['domain'];contract['execution_entry']={'module':'FiveQuatComp.Execution','symbol':'entry','source':str((c/'align/model/Execution.v').relative_to(root)),'sha256':sha(c/'align/model/Execution.v')}
contract['source_semantics']['target']=req['target'];sources=sorted(p for p in(c/'prepare/source').rglob('*')if p.is_file())+[c/'align/model/Source.v',c/'align/model/Execution.v']
contract['source_semantics']['source_sha256']={str(p.relative_to(root)):sha(p)for p in sources}
for row in contract['obligations']:
 row['theorem']=row['theorem'].replace('FiveQuatProof','FiveQuatCompProof');row['evidence']=[str((c/'rocq/report/evidence/execution-kernel-evidence.json').relative_to(root))]
contract['obligations'][1]['coverage']='Exact reachable raw Cexec/Csem successor equivalence preserves all binary32 composition/normalization, binary64 promotion in the sign test, helper operations and all NaN/Inf/evaluation-order cases.'
dump(c/'rocq/execution-contract.json',contract)
for name in ['no_error','termination']:
 a=c/'rocq'/name/'attempts/001';dump(a/'evidence/runtime-metadata.json',runtime)
 status=json.loads((c/'rocq'/name/'problem/status.json').read_text());status['status']='proved';status['active_attempt']='../attempts/001';dump(c/'rocq'/name/'problem/status.json',status)
 desc=('Every original Csem reachable state progresses or is a normal return when output and both source pointers address initialized writable nonwrapping 16-byte quaternion ranges. No separation assumption: exact alias, all arguments identical, and aligned partial overlap are covered. Every field is arbitrary binary32 including NaN/Inf. domain_inhabited constructs an actual all-arguments-identical memory witness.'if name=='no_error'else'For every machine argument list and every CompCert memory, Acc covers every possible original Csem successor. The checked target-block rank covers comp_norm_shortest -> comp/wrap/normalize -> norm -> concrete software sqrt. Invalid/stuck calls terminate too; normal return under the valid object domain follows from the separate NoError theorem.')
 (a/'report.md').write_text(f"""# {name}: attempt 001

Proved. {desc}

[Exact frozen specification](../../problem/Spec.v) · [Proof](Proof.v) · [Reproducible checker](check.py) · [Current exact goal validation](evidence/goal-validation.json) · [Independent kernel receipt](evidence/kernel-evidence.json) · [Input provenance](provenance.json) · [Shared recorded costs](costs.json) · [Actual runtime](evidence/runtime-metadata.json).

Method: all-successor Total trees over original Csem, actual pointer allocation/binding/free, source-identical arithmetic and function-body shape lemmas, original mixed binary32/binary64 sign comparison, generic aligned float-store preservation for overlapping initialized quaternion ranges, and continuation-aware composition of the three original calls. Termination is a strict target-aware well-founded rank. No selected execution strategy, finite sample or fuel bound substitutes for the requested goals.

Fresh full {len(rows)}-module compilation, exact typed GoalBinding, Print Assumptions and independent rocq check -silent passed. Failed development iterations are retained with their immutable source snapshots and metered commands. The prepared C, headers and explicit concrete software sqrt binding are unchanged across stages. Source/spec/import hashes and compiled snapshot paths are in provenance and the checked source index.

Target: CompCert 3.17 x86-64 Linux LP64, little-endian, IEEE binary32 round-to-nearest ties-to-even. Memory is original CompCert blocks/offsets, permissions, memval and Mem.loadbytes. The auxiliary Except frame preserves all old accesses, initialized writable quaternion regions, and loads in other blocks; it does not claim numerical values in the output block remain unchanged. Exact Cexec/Csem correspondence preserves the entire actual state, including write prefixes and byte observations. No library/native-hardware equivalence, unit norm, composition-accuracy relation or CBMC recheck was requested or proved.

Inherited assumptions: ClassicalDedekindReals.sig_not_dec, ClassicalDedekindReals.sig_forall_dec, Classical_Prop.classic, FunctionalExtensionality.functional_extensionality_dep, and original CompCert Events.external_functions_sem/inline_assembly_sem. Exact theorem-specific lists are in the shared source-and-assumptions audit. No new unproved declaration is used.

Actual actor {actual['model']}/{actual['effort']} (reference default medium differs). No secondary worker or relabeling. Cost values cover one shared verification run, including analysis, failed iterations, compilation and independent kernel checks; count that run once across both attempts. Launched-tool CPU/RSS exclude model-service/desktop memory and may miss short sampled peaks.
""")
(c/'rocq/report/report.md').write_text(f"""# float_quat_comp_norm_shortest verification

NoError and AllSuccessorsTerminate are proved over original Csem. NoError permits exact and partial alias among three initialized writable quaternion ranges and arbitrary IEEE values. Termination is unconditional on arguments/memory. The input domain is formally inhabited even with all three pointers identical.

[NoError attempt](../no_error/attempts/001/report.md) · [Termination attempt](../termination/attempts/001/report.md) · [Execution contract](../execution-contract.json) · [Source/assumptions audit](evidence/source-and-assumptions-audit.json) · [Recorded costs](costs.json).

Fresh full {len(rows)}-module compilation, exact typed goal binding and independent kernel checks passed. Eight unrestricted-domain execution-correspondence obligations are proved. CBMC separately passed 318 original properties under its recorded four-slot alias harness; this is not per-ID Rocq rechecking. No recheck problem, attempt or spec-recheck.json was generated.

Original selected C definitions/linkage/arithmetic and the concrete software sqrt bytes are unchanged. Original libm equivalence, numerical unit-norm and quaternion-composition accuracy were not requested or proved. The current runtime is {actual['model']}/{actual['effort']}; its difference from the reference medium profile is explicitly retained.
""")
print(json.dumps({'source_modules':len(rows),'runtime':actual,'goals':['NoError proved','AllSuccessorsTerminate proved'],'execution_obligations':8},indent=2))
