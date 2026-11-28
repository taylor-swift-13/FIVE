
from pathlib import Path
import json
c=Path('paparazzi/models/float_quat_comp_norm_shortest')
for name in ['no_error','termination']:(c/'rocq'/name/'problem').mkdir(parents=True)
(c/'rocq/no_error/problem/Spec.v').write_text(r"""From Stdlib Require Import List ZArith.
From compcert Require Import AST Integers Floats Values Memory.
From FiveQuatComp.proof Require Import Obligations.
Import ListNotations. Open Scope Z_scope.
Definition Quaternion(pointer:val)(m:mem):Prop:=
 exists b p(a c d f:float32),pointer=Vptr b p /\
 Ptrofs.unsigned p+16<=Ptrofs.modulus /\
 Mem.range_perm m b(Ptrofs.unsigned p)(Ptrofs.unsigned p+16)Cur Writable /\
 Mem.load Mfloat32 m b(Ptrofs.unsigned p)=Some(Vsingle a) /\
 Mem.load Mfloat32 m b(Ptrofs.unsigned p+4)=Some(Vsingle c) /\
 Mem.load Mfloat32 m b(Ptrofs.unsigned p+8)=Some(Vsingle d) /\
 Mem.load Mfloat32 m b(Ptrofs.unsigned p+12)=Some(Vsingle f).
Definition ValidInputs(args:list val)(m:mem):Prop:=
 exists output left right,args=[output;left;right] /\
 Quaternion output m /\ Quaternion left m /\ Quaternion right m.
Definition NoError:Prop:=FiveQuatComp.proof.Obligations.no_error_goal ValidInputs.
""")
(c/'rocq/termination/problem/Spec.v').write_text(r"""From compcert Require Import Values Memory Csem.
From FiveShared.verification Require Import Obligations.
From FiveQuatComp Require Import Execution.
Definition AllSuccessorsTerminate:Prop:=
 forall args m,Acc(successor Execution.ge)(Execution.entry args m).
""")
for name,goal in [('no_error','NoError'),('termination','AllSuccessorsTerminate')]:
 p=c/'rocq'/name/'problem';status={'schema':'five-proof-problem/1','status':'pending','active_attempt':None,'specification':'Spec.v','requested_goals':[goal]}
 (p/'status.json').write_text(json.dumps(status,indent=2)+'\n')
 desc=("For every argument list containing output, left, right pointers to initialized writable nonwrapping 16-byte quaternion ranges, every state reachable from the original Csem entry can step or is a normal return. All binary32 field values, including NaN/Inf, are allowed. There is no separation assumption: exact alias and aligned partial overlap are allowed. Writable initialized inputs are the explicit proof domain; const does not change the C object representation."
 if name=='no_error'else"For every machine argument list and every CompCert memory, Acc holds over the complete original Csem successor relation. Invalid or stuck calls are included in this termination statement; normal return requires separate safety conditions. No fuel bound or selected evaluation order.")
 (p/'report.md').write_text(f"""# {goal}

{desc}

The model is FiveQuatComp.Execution.entry with unchanged prepared C from [prepare handoff](../../../prepare/handoff.json), fixed source/binding hashes and [alignment handoff](../../../align/handoff.json). CompCert 3.17 x86-64 Linux LP64, little-endian, IEEE binary32 round-to-nearest ties-to-even. Source metadata and all branches remain in the unrestricted execution model.

[Specification](Spec.v) · [Status](status.json) · [Shared authoring costs](../../report/costs.json). Memory observations use original CompCert memval/Mem.loadbytes, permissions and actual sequential writes, not a numeric replacement. No libm/sqrt accuracy, unit-norm correctness, functional quaternion-composition relation or CBMC recheck is requested. Dependencies: actual six-function prepared closure; only concrete software sqrt binding; no user external callback.

This question/report are frozen independently of its proof. Initial status is pending; later proof publication changes only status/active_attempt.
""")
(c/'rocq/report').mkdir();(c/'rocq/report/report.md').write_text('# Proof stage\n\nTwo questions frozen, proofs pending. No recheck question generated.\n')
print('Frozen NoError (overlap allowed) and unrestricted AllSuccessorsTerminate.')
