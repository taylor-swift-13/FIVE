from pathlib import Path
import json,hashlib,shutil
root=Path.cwd();c=root/'paparazzi/models/variance_f';sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
for stage in ['prepare','cbmc','align']:
 for row in json.loads((c/stage/'handoff.json').read_text())['outputs']:assert sha(c/row['path'])==row['sha256']
s=c/'rocq/support';s.mkdir(parents=True)
(s/'Domain.v').write_text("""From Stdlib Require Import List ZArith.
From compcert Require Import Integers Floats Values Memory.
Import ListNotations. Open Scope Z_scope.
Definition N:Z:=65536.
Definition ZeroArray(pointer:val)(m:mem):Prop:=
 exists b p,pointer=Vptr b p /\\ Ptrofs.unsigned p+4*N<=Ptrofs.modulus /\\
 Mem.range_perm m b(Ptrofs.unsigned p)(Ptrofs.unsigned p+4*N)Cur Readable /\\
 (forall i,0<=i<N->Mem.load Mfloat32 m b(Ptrofs.unsigned p+4*i)=Some(Vsingle Float32.zero)).
Definition ValidInputs(args:list val)(m:mem):Prop:=
 exists pointer,args=[pointer;Vint(Int.repr N)]/\\ZeroArray pointer m.
Definition ActualResult:float32:=
 Float32.sub(Float32.div Float32.zero(Float32.of_intu(Int.repr N)))
 (Float32.div(Float32.mul Float32.zero Float32.zero)(Float32.of_intu(Int.mul(Int.repr N)(Int.repr N)))).
Lemma actual_nan:Float32.is_nan ActualResult=true.
Proof. vm_compute;reflexivity. Qed.
Lemma actual_not_zero:ActualResult<>Float32.zero.
Proof. intro EQ;pose proof actual_nan;rewrite EQ in H;vm_compute in H;discriminate. Qed.
""")
goals=[('no_error','NoError'),('termination','AllSuccessorsTerminate'),('zero_variance_refutation','ZeroVarianceRefutation')]
specs={
'no_error':"""From FiveVariance.proof Require Import Obligations.
From FiveVarianceProof Require Import Domain.
Definition NoError:Prop:=FiveVariance.proof.Obligations.no_error_goal ValidInputs.
""",
'termination':"""From Stdlib Require Import List.
From compcert Require Import Csem Values Memory.
From FiveShared.verification Require Import Obligations.
From FiveVariance Require Import Execution.
From FiveVarianceProof Require Import Domain.
Definition AllSuccessorsTerminate:Prop:=
 forall args m,ValidInputs args m->Acc(successor Execution.ge)(Execution.entry args m).
""",
'zero_variance_refutation':"""From Stdlib Require Import List.
From compcert Require Import Floats Values Memory Events Csem Smallstep.
From FiveVariance Require Import Execution.
From FiveVarianceProof Require Import Domain.
Definition ZeroVarianceRefutation:Prop:=
 forall args m,ValidInputs args m->
 (exists trace mf,star Csem.step Execution.ge(Execution.entry args m)trace(Returnstate(Vsingle ActualResult)Kstop mf)) /\\
 (forall trace v mf,star Csem.step Execution.ge(Execution.entry args m)trace(Returnstate v Kstop mf)->
 v=Vsingle ActualResult /\\ Float32.is_nan ActualResult=true /\\ ActualResult<>Float32.zero).
"""}
for name,goal in goals:
 d=c/'rocq'/name/'problem';d.mkdir(parents=True)
 (d/'Spec.v').write_text(specs[name])
 (d/'status.json').write_text(json.dumps({'schema':'five-proof-problem/1','status':'pending','active_attempt':None,'specification':'Spec.v','requested_goals':[goal]},indent=2)+'\n')
 (d/'report.md').write_text(f'# {goal}\n\nFrozen original Csem question for one initialized Readable positive-zero binary32 array with exactly 65536 elements, pointer range nonwrapping. The array may be read-only. The two covariance arguments intentionally alias the same array. No callee-local object is assumed initialized. Safety covers every reachable state; termination covers every successor under this same explicit domain. Refutation requires existence of a normal-return trace and every normal return to equal the actual NaN expression; it is not a vacuous conditional result.\n\nThe denominator uses original uint32 multiplication before float conversion. n=65536 is fixed; larger families and arbitrary-array numerical accuracy are outside this question. No CBMC outcome or native replay is a premise. No recheck selected.\n\n[Spec](Spec.v), [status](status.json), [authoring costs](../../report/costs.json), [original source](../../../prepare/handoff.json), [model](../../../align/handoff.json).\n')
 files=[c/'workflow-request.json',c/'prepare/handoff.json',c/'cbmc/handoff.json',c/'align/handoff.json',s/'Domain.v',d/'Spec.v']
 (d/'provenance.json').write_text(json.dumps({'schema':'five-problem-provenance/1','files':[{'path':str(p.relative_to(root)),'sha256':sha(p)}for p in files]},indent=2)+'\n')
(c/'rocq/report').mkdir(exist_ok=True)
(c/'rocq/report/report.md').write_text('# Frozen variance questions\n\nNoError, conditional all-successor termination and actual NaN/zero-variance refutation frozen. Proofs pending. Exactly n=65536, positive-zero initialized Readable samples. No recheck.\n')
(c/'rocq/report/problem-report.md').write_text('# Frozen domain\n\nExactly 65536 initialized Readable positive-zero binary32 samples, nonwrapping pointer range. Safety, termination and nonvacuous actual-return refutation share this explicit domain. No source changes, no CBMC premise and no recheck. Larger length families discussed in historical preparation are not selected here.\n')
print('Frozen exact-length domain and three independent propositions.')
