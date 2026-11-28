from pathlib import Path
import json, hashlib, shutil
r=Path('/home/yangfp/five'); c=r/'paparazzi/models/get_transport_delay'
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
checks=[]
for stage in ['prepare','cbmc','align']:
 h=json.loads((c/stage/'handoff.json').read_text())
 for o in h['outputs']:
  q=c/o['path']; assert q.is_file() and sha(q)==o['sha256'], (stage,o['path'])
 assert h['cbmc_recheck']=={'mode':'none'}
 checks.append({'stage':stage,'handoff_sha256':sha(c/stage/'handoff.json'),'outputs_verified':len(h['outputs'])})
assert not (c/'rocq/cbmc_recheck').exists()
req=json.loads((c/'prepare/verification-request-20261127.json').read_text())
assert req['generate']==['no_error','termination'] and req['prove']==['no_error','termination']
(c/'rocq/report/evidence').mkdir(exist_ok=True)
(c/'rocq/report/evidence/version2-input-audit.json').write_text(json.dumps({'schema':'five-input-audit/1','checks':checks,'current_request':'prepare/verification-request-20261127.json','source_and_model_reused':True},indent=2)+'\n')
for name, goal in [('no_error','no_error_goal'),('termination','termination_goal')]:
 p=c/'rocq'/name/'problem'; hist=p/'history/20261127-safe-scope-v1'
 hist.mkdir(parents=True,exist_ok=False)
 originals=[]
 for f in ['Spec.v','report.md','status.json']:
  shutil.copy2(p/f,hist/f); originals.append({'path':f,'sha256':sha(hist/f)})
 (hist/'preservation.json').write_text(json.dumps({'schema':'five-problem-history/1','version':1,'reason':'Version 1 explicitly selected a stricter safe subdomain; version 2 restores original initialized API input scope. Attempt 001 and receipts remain unmodified.','files':originals},indent=2)+'\n')
 spec='From FivePaparazziGetTransportDelay.proof Require Import Obligations.\nFrom FivePaparazziGetTransportDelaySupport Require Import Inputs.\n\n'
 spec+='(** Version 2: the original initialized API state domain, including d=20,w=0. *)\nDefinition Goal : Prop :=\n  FivePaparazziGetTransportDelay.proof.Obligations.'+goal+' Inputs.initialized_precondition.\n\n'
 spec+='(** Supplementary sufficient safe domain; no source repair or model restriction. *)\nDefinition SafeGoal : Prop :=\n  FivePaparazziGetTransportDelay.proof.Obligations.'+goal+' Inputs.safe_precondition.\n\nDefinition OriginalGoal : Prop := Goal.\n'
 (p/'Spec.v').write_text(spec)
 meaning=('Every state reachable through any original CompCert Csem execution is able to step or is a normal final return. Refuting this proposition requires an admitted entry and a reachable nonfinal state with no successor.' if name=='no_error' else 'The reverse full original CompCert Csem successor relation is accessible (Acc) at each admitted entry. This excludes infinite execution, including every successor and evaluation order. Accessibility allows a finite execution to go wrong; it does not imply normal return. Normal return additionally needs no-error on the same input.')
 report=f'''# get_transport_delay: {name}, specification version 2

The primary Goal uses Inputs.initialized_precondition. {meaning}

The sole argument is a pointer to a readable TransportDelay in CompCert memory. Its delay_samples is an arbitrary integer from 0 through 20 inclusive, write_index an arbitrary integer from 0 through 19, and each of the 20 buffer cells loads an arbitrary CompCert binary32 value, including NaN and infinity. The pointer extent for the 84-byte struct cannot wrap. The exact input predicate records two Mint8unsigned loads and 20 Mfloat32 loads. The unchanged getter is called once. These constructible data conditions do not assume execution safety and do not exclude delay_samples=20,write_index=0.

The pinned public initializer clamps any input delay above 20 to 20 and sets write_index to 0. Update preserves the stored delay and cycles the write index through 0..19. Original-C caller reachability is supported by the separately retained traditional CBMC checks on the verbatim header. This getter-only Csem model does not claim an independently proved initializer/update correspondence or whole-firmware invariant.

SafeGoal is supplementary: it additionally requires write_index!=0 or delay_samples!=20. For all maintained write indices, delay_samples<=19 is a uniform sufficient safe restriction and is stable under update. A state with delay_samples=20 needs write_index!=0 at every getter call. This is disclosed as a narrower sufficient domain, not added to primary Goal. OriginalGoal is an alias of primary Goal for compatibility.

The target is frozen CompCert 3.17 Csem/Cexec, x86-64 Linux standard ABI, little endian, binary32 with the pinned CompCert Floats/Archi semantics. Entry is Callstate (Internal Source.f_get_transport_delay) args Kstop m and global environment is Csem.globalenv Source.prog. There are no executed external calls. Source and model hashes are verified in the stage handoffs; original-C CBMC results are not assumptions of this proposition. No functional relation or independent CBMC recheck is requested.

Version 1, its then-current status and report are preserved in [history](history/20261127-safe-scope-v1/Spec.v); historical attempt 001 is unmodified and applies to that narrower statement. Version 2 is explicit and starts pending with no active attempt. Authoring is jointly measured once for both version-2 questions by repository-relative paparazzi/models/get_transport_delay/rocq/runs/20261127T090530-3270ba1e5f/five-problem. Actual actor configuration is gpt-6.1-sol with ultra reasoning, supported by the runtime receipt. Requested generation and proof scope is exactly no_error and termination; cbmc_recheck mode is none.
'''
 (p/'report.md').write_text(report)
 (p/'status.json').write_text(json.dumps({'schema':'five-proof-problem/1','status':'pending','active_attempt':None,'specification':'Spec.v','requested_goals':['Goal'],'specification_version':2},indent=2)+'\n')
print('Verified reused transitive inputs; preserved version 1 and froze exactly two version-2 questions.')
