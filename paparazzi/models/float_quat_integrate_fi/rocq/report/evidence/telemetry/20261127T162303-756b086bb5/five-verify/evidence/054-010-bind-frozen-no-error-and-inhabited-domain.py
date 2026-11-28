
from pathlib import Path
c=Path('paparazzi/models/float_quat_integrate_fi');old=Path('paparazzi/models/float_quat_comp_norm_shortest')
src=(old/'rocq/no_error/attempts/001/Proof.v').read_text()
memory=src[src.index('Lemma valid_memory:'):src.index('Theorem no_error:')]
witness=src[src.index('Theorem single_inhabited:'):src.index('Theorem domain_inhabited:')]
head=r"""From Stdlib Require Import List ZArith Lia.
From compcert Require Import Integers Floats AST Values Memory.
From FiveQuatIntegrateNoError Require Import Spec.
From FiveQuatIntegrateProof Require Import Memory Rates Body.
From PprzTrigRelationSupport Require Import Total.
Import ListNotations. Local Open Scope Z_scope.
"""
rates=r"""Lemma rates_memory:forall pointer m,Spec.Rates pointer m->
 exists b p,pointer=Vptr b p/\RMemory m b p.
Proof.
 intros pointer m[b[p[a[c[d[EQ[BOUND[PERM[A[C D]]]]]]]]]].
 exists b,p;split;[exact EQ|];constructor;[exact BOUND|].
 intros i I;destruct i as[|[|[|i]]];try lia;unfold offset;cbn;unfold base;[exists a|exists c|exists d];cbn;try rewrite Z.add_0_r;assumption.
Qed.
Theorem no_error:Spec.NoError.
Proof.
 intros args m[q[w[dt[EQ[Q R]]]]].
 destruct(valid_memory q m Q)as[qb[qp[QEQ QM]]].
 destruct(rates_memory w m R)as[wb[wp[WEQ RM]]].
 subst args q w;apply(Total.total_no_error _ (fun _ _=>True)).
 exact(Body.entry_total m qb qp wb wp dt QM RM).
Qed.
Print Assumptions no_error.
"""
tail=r"""Lemma quaternion_as_rates:forall pointer m,Spec.Quaternion pointer m->Spec.Rates pointer m.
Proof.
 intros pointer m[b[p[a[c[d[f[EQ[BOUND[PERM[A[C[D F]]]]]]]]]]]].
 exists b,p,a,c,d;split;[exact EQ|];split;[lia|];split.
 - intros z RANGE;eapply Mem.perm_implies;[apply PERM;lia|constructor].
 - repeat split;assumption.
Qed.
Theorem domain_inhabited:exists args m,Spec.ValidInputs args m.
Proof.
 destruct single_inhabited as[q[m Q]];exists[q;q;Vsingle Float32.zero],m.
 exists q,q,Float32.zero;split;[reflexivity|];split;[exact Q|apply quaternion_as_rates;exact Q].
Qed.
Print Assumptions domain_inhabited.
"""
(c/'rocq/no_error/attempts/001/Proof.v').write_text(head+memory+rates+witness+tail)
