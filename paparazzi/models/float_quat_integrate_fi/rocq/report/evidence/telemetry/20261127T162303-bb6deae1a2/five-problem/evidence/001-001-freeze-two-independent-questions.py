
from pathlib import Path
import json
c=Path('paparazzi/models/float_quat_integrate_fi')
for name in ['no_error','termination']:(c/'rocq'/name/'problem').mkdir(parents=True)
(c/'rocq/no_error/problem/Spec.v').write_text(r"""From Stdlib Require Import List ZArith.
From compcert Require Import AST Integers Floats Values Memory.
From FiveQuatIntegrate.proof Require Import Obligations.
Import ListNotations. Open Scope Z_scope.
Definition Quaternion(v:val)(m:mem):Prop:=exists b p(a c d f:float32),
 v=Vptr b p /\ Ptrofs.unsigned p+16<=Ptrofs.modulus /\
 Mem.range_perm m b(Ptrofs.unsigned p)(Ptrofs.unsigned p+16)Cur Writable /\
 Mem.load Mfloat32 m b(Ptrofs.unsigned p)=Some(Vsingle a) /\
 Mem.load Mfloat32 m b(Ptrofs.unsigned p+4)=Some(Vsingle c) /\
 Mem.load Mfloat32 m b(Ptrofs.unsigned p+8)=Some(Vsingle d) /\
 Mem.load Mfloat32 m b(Ptrofs.unsigned p+12)=Some(Vsingle f).
Definition Rates(v:val)(m:mem):Prop:=exists b p(a c d:float32),
 v=Vptr b p /\ Ptrofs.unsigned p+12<=Ptrofs.modulus /\
 Mem.range_perm m b(Ptrofs.unsigned p)(Ptrofs.unsigned p+12)Cur Readable /\
 Mem.load Mfloat32 m b(Ptrofs.unsigned p)=Some(Vsingle a) /\
 Mem.load Mfloat32 m b(Ptrofs.unsigned p+4)=Some(Vsingle c) /\
 Mem.load Mfloat32 m b(Ptrofs.unsigned p+8)=Some(Vsingle d).
Definition ValidInputs(args:list val)(m:mem):Prop:=exists q w dt,
 args=[q;w;Vsingle dt]/\Quaternion q m/\Rates w m.
Definition NoError:Prop:=FiveQuatIntegrate.proof.Obligations.no_error_goal ValidInputs.
""")
(c/'rocq/termination/problem/Spec.v').write_text(r"""From compcert Require Import Values Memory Csem.
From FiveShared.verification Require Import Obligations.
From FiveQuatIntegrate Require Import Execution.
Definition AllSuccessorsTerminate:Prop:=forall args m,
 Acc(successor Execution.ge)(Execution.entry args m).
""")
for name,goal in [('no_error','NoError'),('termination','AllSuccessorsTerminate')]:
 d=c/'rocq'/name/'problem';(d/'status.json').write_text(json.dumps({'schema':'five-proof-problem/1','status':'pending','active_attempt':None,'specification':'Spec.v','requested_goals':[goal]},indent=2)+'\n')
 scope=('Every original Csem reachable state progresses or is a normal return under an initialized writable nonwrapping 16-byte quaternion, initialized readable nonwrapping 12-byte rates, and an arbitrary binary32 dt. All field values including NaN/Inf and signed zero are allowed. Exact/partial alias is permitted; no separation or zero-step identity assumption.'
 if name=='no_error'else'Acc over every original Csem successor for every machine argument list and every CompCert memory. Includes invalid/stuck calls; normal return requires separate safety. No fuel or selected evaluation order.')
 (d/'report.md').write_text(f"""# {goal}

{scope}

[Specification](Spec.v), [status](status.json), [prepare handoff](../../../prepare/handoff.json), [align handoff](../../../align/handoff.json), [shared authoring costs](../../report/costs.json). Source/target/model hashes are frozen. CompCert 3.17 x86-64 Linux LP64 little-endian, fixed IEEE binary32/binary64 operations. Model domain is unrestricted; proof preconditions do not clip Execution.

Memory uses original block/offset, permissions, initialization and Mem.loadbytes/memval. No continuous-time integration accuracy, unit norm, zero-dt identity or CBMC recheck is requested as a Rocq goal. Concrete CBMC witnesses remain implementation evidence. This question/report are frozen independently; publication changes only status/active_attempt.
""")
(c/'rocq/report').mkdir();(c/'rocq/report/report.md').write_text('# Proof stage\n\nTwo questions authored; proofs pending. No recheck generated.\n')
