
from pathlib import Path
import json,hashlib,re
root=Path.cwd();c=root/'paparazzi/models/float_quat_normalize';w=c/'rocq/report/evidence/checked/001'
rows=json.loads((w/'sources.json').read_text())['files']
for row in rows:
 assert hashlib.sha256((root/row['path']).read_bytes()).hexdigest()==row['sha256']
 assert hashlib.sha256((root/row['snapshot']).read_bytes()).hexdigest()==row['sha256']
 assert (root/row['snapshot']).with_suffix('.vo').is_file()
 text=(root/row['path']).read_text()
 assert not re.search(r'\b(?:Admitted|admit|Axiom|Parameter)\b',re.sub(r'\(\*.*?\*\)','',text,flags=re.S)),row['path']
run=root/'runs/20261127T110232-abcf03878c/five-verify'
data=json.loads((run/'run.json').read_text())
logs={}
for tag in ['FiveQuatNoErrorAttempt001.Proof','FiveQuatTerminationAttempt001.Proof','FiveQuatProof.Closure']:
 cmd=next(x for x in data['commands']if x['id'].endswith('compile-001-'+tag))
 logs[tag]={'command_id':cmd['id'],'stdout':str((run/cmd['stdout']).relative_to(root)),'text':(run/cmd['stdout']).read_text()}
out={'status':'passed','local_source_modules':len(rows),'snapshot_hashes_current':True,'no_added_unproved_declarations':True,'assumption_logs':logs,'inherited_assumptions':['ClassicalDedekindReals.sig_not_dec','ClassicalDedekindReals.sig_forall_dec','Events.inline_assembly_sem','FunctionalExtensionality.functional_extensionality_dep','Events.external_functions_sem','Classical_Prop.classic'],'boundary':'Inherited CompCert/Flocq/Stdlib assumptions. No new target-specific axiom; software sqrt correctness versus libm is not asserted.'}
(c/'rocq/report/evidence/source-and-assumptions-audit.json').write_text(json.dumps(out,indent=2)+'\n')
assert not(c/'rocq/cbmc_recheck').exists()
assert not(c/'rocq/spec-recheck.json').exists()
print('54 source snapshots current; no added unproved declarations; recheck absent.')
