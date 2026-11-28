
from pathlib import Path
c=Path('paparazzi/models/float_quat_normalize')
p=c/'rocq/support/Closure.v';p.write_text(p.read_text().replace('try discriminate TYPE;\n split;','try discriminate TYPE.\n all: split;'))
(c/'rocq/no_error/attempts/001/Proof.v').write_text(r"""From Stdlib Require Import List ZArith Lia.
From compcert Require Import Integers Floats AST Values Memory.
From FiveQuatNoError Require Import Spec.
From FiveQuatProof Require Import QuatMemory Body.
From PprzTrigRelationSupport Require Import Total.
Import ListNotations.
Local Open Scope Z_scope.
Lemma valid_memory:forall args m,Spec.ValidQuaternion args m->
 exists b p,args=[Vptr b p]/\QMemory m b p.
Proof.
 intros args m[b[p[a[c[d[f[ARGS[BOUND[PERM[A[C[D F]]]]]]]]]]]].
 exists b,p;split;[exact ARGS|];constructor;[exact BOUND| |].
 - intros i I;constructor.
   + intros z RANGE;apply PERM;unfold offset in RANGE.
     destruct i as[|[|[|[|i]]]];cbn[size_chunk]in *;lia.
   + assert(AL:(align_chunk Mfloat32|base p)).
     { exact(proj2(Mem.load_valid_access _ _ _ _ _ A)). }
     destruct AL as[k AL];exists(k+Z.of_nat i);unfold offset;cbn[align_chunk]in *;lia.
 - intros i I;destruct i as[|[|[|[|i]]]];try lia;unfold offset;cbn;unfold base;[exists a|exists c|exists d|exists f];replace(Ptrofs.unsigned p+4*0)with(Ptrofs.unsigned p)by lia;assumption.
Qed.
Theorem no_error:Spec.NoError.
Proof.
 intros args m PRE;destruct(valid_memory args m PRE)as[b[p[EQ QM]]];subst args.
 apply(Total.total_no_error _ (fun _ _=>True)).
 exact(Body.entry_total m b p QM).
Qed.
Print Assumptions no_error.
""")
