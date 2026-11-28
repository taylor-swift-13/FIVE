
from pathlib import Path
r=Path('/home/yangfp/five');sup=r/'paparazzi/models/float_quat_normalize/rocq/support'
s=r"""From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Maps Integers AST Values Memory Events Ctypes Csyntax Csyntaxdefs Csem Cexec.
From FiveGuidanceAllocation Require Import StackAllocation.
From FiveGuidanceEntry Require Import BigstepSupport FunctionAllocation StackCleanup.
From PprzTrigInitSupport Require Import Control.
From FiveQuatProof Require Import QuatMemory.
Import ListNotations.
Local Open Scope Z_scope.
Module QS := FiveQuatNormalize.Source.
Module QE := FiveQuatNormalize.Execution.
Definition decls(extra:bool):list(ident*type):=
 (QS._q,qptr)::(if extra then [(QS._qnorm,tfloat)] else []).
Record Locals(original:mem)(e:env)(m:mem)(vars:list(ident*type)):Prop:={
 loc_sep:env_separated e;
 loc_free:forall id b ty,e!id=Some(b,ty)->Mem.range_perm m b 0(sizeof QE.ge ty)Cur Freeable;
 loc_fresh:forall b,Mem.valid_block original b->forall id ty,e!id=Some(b,ty)->False;
 loc_none:forall id,~In id(map fst vars)->e!id=None
}.
Lemma decls_nodup:forall extra,NoDup(map fst(decls extra)).
Proof. destruct extra;vm_compute;repeat constructor;simpl;intuition discriminate. Qed.
Lemma locals_frame:forall original e m mf vars,Locals original e m vars->Frame m mf->Locals original e mf vars.
Proof.
 intros original e m mf vars L F;constructor.
 - exact(loc_sep _ _ _ _ L).
 - intros id b ty LOOK;eapply range_perm_access_preserved;[exact(frame_access _ _ F)|eapply loc_free;eauto].
 - exact(loc_fresh _ _ _ _ L).
 - exact(loc_none _ _ _ _ L).
Qed.
Lemma locals_store:forall original e m mf vars ch b z v,
 Locals original e m vars->Mem.store ch m b z v=Some mf->Locals original e mf vars.
Proof.
 intros original e m mf vars ch b z v L ST;constructor.
 - exact(loc_sep _ _ _ _ L).
 - intros id bx ty LOOK x R;eapply Mem.perm_store_1;[exact ST|eapply loc_free;eauto].
 - exact(loc_fresh _ _ _ _ L).
 - exact(loc_none _ _ _ _ L).
Qed.
Theorem allocate_locals:forall extra original b p,exists e ma m bp,
 Cexec.do_alloc_variables QE.ge empty_env original(decls extra)=(e,ma) /\
 Cexec.sem_bind_parameters QE.ge Control.quiet e ma[(QS._q,qptr)][Vptr b p]=Some m /\
 e!QS._q=Some(bp,qptr) /\
 Mem.load Mint64 m bp 0=Some(Vptr b p) /\
 Locals original e m(decls extra) /\ Frame original m.
Proof.
 intros extra original b p.
 destruct(Cexec.do_alloc_variables QE.ge empty_env original(decls extra))as[e ma]eqn:AL.
 assert(AV:alloc_variables QE.ge empty_env original(decls extra)e ma).
 { pose proof(Cexec.do_alloc_variables_sound QE.ge(decls extra)empty_env original)as A;rewrite AL in A;exact A. }
 assert(ALL:forall id ty,In(id,ty)(decls extra)->exists bb,e!id=Some(bb,ty)/\~Mem.valid_block original bb/\Mem.range_perm ma bb 0(sizeof QE.ge ty)Cur Freeable).
 { intros id ty IN;destruct(allocated_variable QE.ge(decls extra)empty_env original id ty(decls_nodup extra)IN)as[bb[LOOK[FRESH[VALID PERM]]]].
   rewrite AL in LOOK,PERM;exists bb;auto. }
 destruct(ALL QS._q qptr ltac:(left;reflexivity))as[bp[LOOK[FRESH PERM]]].
 assert(SEP:env_separated e).
 { pose proof(allocation_env_separated QE.ge(decls extra)empty_env original
   ltac:(intros id bb ty E;rewrite PTree.gempty in E;discriminate)
   ltac:(intros id1 id2 bb t1 t2 E;rewrite PTree.gempty in E;discriminate))as X.
   rewrite AL in X;exact X. }
 assert(FREE:forall id bb ty,e!id=Some(bb,ty)->Mem.range_perm ma bb 0(sizeof QE.ge ty)Cur Freeable).
 { intros id bb ty E;pose proof(allocated_environment_origin QE.ge(decls extra)original e ma AV id bb ty E)as IN.
   destruct(ALL id ty IN)as[bb'[E'[F P]]];rewrite E in E';injection E' as B T;subst bb';exact P. }
 assert(FRESHALL:forall bb,Mem.valid_block original bb->forall id ty,e!id=Some(bb,ty)->False).
 { intros bb VB id ty E;pose proof(allocated_environment_origin QE.ge(decls extra)original e ma AV id bb ty E)as IN.
   destruct(ALL id ty IN)as[bb'[E'[F P]]];rewrite E in E';injection E' as B T;subst bb';exact(F VB). }
 assert(ACCESS:Mem.valid_access ma Mint64 bp 0 Writable).
 { constructor.
   - intros z Z;eapply Mem.perm_implies;[apply PERM;change(0<=z<8);cbn[size_chunk]in Z;lia|constructor].
   - exists 0;lia. }
 destruct(Mem.valid_access_store ma Mint64 bp 0(Vptr b p)ACCESS)as[m ST].
 assert(PTR:Mem.load Mint64 m bp 0=Some(Vptr b p)).
 { erewrite Mem.load_store_same by exact ST;reflexivity. }
 assert(FRAME:Frame original m).
 { constructor.
   - intros ch bb z perm VA;eapply Mem.store_valid_access_1;[exact ST|].
     pose proof(allocation_access QE.ge(decls extra)empty_env original ch bb z perm VA)as A;rewrite AL in A;exact A.
   - intros ch bb z VA;erewrite Mem.load_store_other;[|exact ST|left;intro EQ;subst bb;exact(FRESH(access_valid _ _ _ _ _ VA))].
     pose proof(allocation_load_frame QE.ge(decls extra)empty_env original ch bb z(access_valid _ _ _ _ _ VA))as L;rewrite AL in L;exact L. }
 assert(BIND:Cexec.sem_bind_parameters QE.ge Control.quiet e ma[(QS._q,qptr)][Vptr b p]=Some m).
 { cbn[Cexec.sem_bind_parameters];rewrite LOOK,dec_eq_true.
   cbv[Cexec.do_assign_loc qptr noattr access_mode type_is_volatile attr_of_type attr_volatile Mem.storev].
   rewrite Ptrofs.unsigned_zero;rewrite zle_true by(change(8<=18446744073709551616);lia);rewrite ST;reflexivity. }
 exists e,ma,m,bp;split;[reflexivity|];split;[exact BIND|];split;[exact LOOK|];split;[exact PTR|];split;[|exact FRAME].
 constructor;auto.
 - intros id bb ty E z Z;eapply Mem.perm_store_1;[exact ST|apply(FREE id bb ty E);exact Z].
 - intros id NOT;pose proof(allocation_keeps_binding QE.ge(decls extra)empty_env original id NOT)as X.
   rewrite AL in X;cbn[fst]in X;rewrite PTree.gempty in X;exact X.
Qed.
Lemma free_locals:forall original e m vars,Locals original e m vars->exists mf,Mem.free_list m(blocks_of_env QE.ge e)=Some mf.
Proof. intros;destruct(free_environment QE.ge e m(loc_sep _ _ _ _ H)(loc_free _ _ _ _ H))as[mf[FREE REST]];eauto. Qed.
Lemma free_locals_frame:forall original e m vars,Locals original e m vars->Frame original m->
 exists mf,Mem.free_list m(blocks_of_env QE.ge e)=Some mf/\Frame original mf.
Proof.
 intros original e m vars L F.
 destruct(free_environment QE.ge e m(loc_sep _ _ _ _ L)(loc_free _ _ _ _ L))as[mf[FREE[LOAD ACCESS]]].
 exists mf;split;[exact FREE|];constructor.
 - intros ch b z perm VA;apply ACCESS.
   + apply(loc_fresh _ _ _ _ L b(access_valid _ _ _ _ _ VA)).
   + exact(frame_access _ _ F _ _ _ _ VA).
 - intros ch b z VA;rewrite(LOAD ch b z(loc_fresh _ _ _ _ L b(access_valid _ _ _ _ _ VA))).
   exact(frame_load _ _ F _ _ _ VA).
Qed.
Print Assumptions allocate_locals.
"""
(sup/'Locals.v').write_text(s)
# Reuse generic proof devices without importing the unrelated PID program.
a=(r/'crazyflie/models/pidUpdate/rocq/support/Atomic.v').read_text();(sup/'Atomic.v').write_text(a)
a=(r/'crazyflie/models/pidUpdate/rocq/support/CallAssign.v').read_text()
a=a.replace('From FivePIDSupport Require Import Bits Atomic Selectors.','From FiveQuatProof Require Import QuatMemory Atomic.\nLemma same_float_cast:forall x m,sem_cast(Vsingle x)tfloat tfloat m=Some(Vsingle x).\nProof. reflexivity. Qed.')
a=a.replace('OldFrame','QuatMemory.Frame').replace('old_frame_refl','QuatMemory.frame_refl')
(sup/'CallAssign.v').write_text(a)
print('Wrote local-stack allocation/freeing invariants and source-independent call assignment devices.')
