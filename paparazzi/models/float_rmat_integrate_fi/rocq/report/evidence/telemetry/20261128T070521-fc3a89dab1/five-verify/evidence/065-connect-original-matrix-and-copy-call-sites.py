
from pathlib import Path
import re
d=Path('paparazzi/models/float_rmat_integrate_fi/rocq/support')
p=d/'Locals.v';p.write_text(p.read_text()+r"""
Lemma locals_access:forall original e m mf vars,
 Locals original e m vars->
 (forall ch b z perm,Mem.valid_access m ch b z perm->Mem.valid_access mf ch b z perm)->
 Locals original e mf vars.
Proof.
 intros original e m mf vars L ACCESS;constructor;try exact(loc_sep _ _ _ _ L);try exact(loc_fresh _ _ _ _ L);try exact(loc_none _ _ _ _ L).
 intros id b ty LOOK;eapply range_perm_access_preserved;[exact ACCESS|exact(loc_free _ _ _ _ L id b ty LOOK)].
Qed.
""")
src=Path('paparazzi/models/float_rmat_integrate_fi/align/model/Source.v').read_text()
defs=src.split('Definition global_definitions')[1].split('Definition public_idents')[0]
names=re.findall(r'\(([_A-Za-z0-9]+),\s*G(?:fun|var)',defs)
cb=names.index('_float_rmat_comp')+1;mb=names.index('_five_memcpy36')+1
s=r"""From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Maps Integers Floats AST Values Memory Events Globalenvs Ctypes Cop Csyntax Csyntaxdefs Csem Cexec Cstrategy.
From PprzTrigRelationSupport Require Import Total PureEval.
From PprzTrigInitSupport Require Import Control.
From FiveStabEulerSupport Require Import CallPrefix.
From FiveRmatIntegrateProof Require Import Memory Matrix Rates Locals LocalArray Bind CompBody Copy MainState.
Import ListNotations. Local Open Scope Z_scope.
Module QS:=FiveRmatIntegrate.Source. Module QE:=FiveRmatIntegrate.Execution.
Definition comp_ty:=Tfunction[mptr;mptr;mptr]tvoid cc_default.
Definition comp_rf:=Evalof(Evar QS._float_rmat_comp comp_ty)comp_ty.
Definition addr id:=Eaddrof(Evar id mtype)mptr.
Definition rmread:=Evalof(Evar QS._rm mptr)mptr.
Definition comp_args:=Econs(addr QS._R_tdt)(Econs rmread(Econs(addr QS._exp_omega_dt)Enil)).
Definition comp_call:=Ecall comp_rf comp_args tvoid.
Definition copy_ty:=Tfunction[Copy.voidptr;Copy.voidptr;tulong]Copy.voidptr cc_default.
Definition copy_rf:=Evalof(Evar QS._five_memcpy36 copy_ty)copy_ty.
Definition copy_args:=Econs rmread(Econs(addr QS._R_tdt)(Econs(Esizeof mtype tulong)Enil)).
Definition copy_call:=Ecall copy_rf copy_args Copy.voidptr.
Definition calls:=Ssequence(Sdo comp_call)(Sdo copy_call).
Lemma addr_value:forall e m id b,e!id=Some(b,mtype)->pure_rval QE.ge e m(addr id)=Some(Vptr b Ptrofs.zero).
Proof. intros;cbn[addr pure_rval pure_lval];rewrite H;reflexivity. Qed.
Lemma args_cons:forall e m a rest v values,
 pure_rval QE.ge e m a=Some v->pure_args QE.ge e m rest=Some values->
 pure_args QE.ge e m(Econs a rest)=Some(Econs(Eval v(typeof a))values).
Proof. intros;cbn[pure_args];rewrite H,H0;reflexivity. Qed.
Lemma comp_pure:forall original e sr sw sd exp out rm rp omega wp dt m done,
 Live original e sr sw sd exp out rm rp omega wp dt m done->
 pure_call QE.ge e m comp_call(Internal QS.f_float_rmat_comp)[Vptr out Ptrofs.zero;Vptr rm rp;Vptr exp Ptrofs.zero]tvoid.
Proof.
 intros original e sr sw sd exp out rm rp omega wp dt m done L.
 assert(NONE:e!QS._float_rmat_comp=None)by(apply(loc_none _ _ _ _ (ml_locals L));vm_compute;intuition discriminate).
 exists comp_rf,comp_args,(Vptr COMPBLOCK%positive Ptrofs.zero),
 (Econs(Eval(Vptr out Ptrofs.zero)mptr)(Econs(Eval(Vptr rm rp)mptr)(Econs(Eval(Vptr exp Ptrofs.zero)mptr)Enil))).
 split;[reflexivity|];split;[reflexivity|];split;[reflexivity|];split.
 - cbn[comp_rf pure_rval pure_lval];rewrite NONE;reflexivity.
 - split.
   + unfold comp_args;eapply args_cons;[apply addr_value;exact(ml_outlook L)|].
     eapply args_cons;[eapply matrix_pointer_read;eauto using ml_rmlook,ml_rmptr|].
     eapply args_cons;[apply addr_value;exact(ml_explook L)|reflexivity].
   + eapply red_call with(tyargs:=[mptr;mptr;mptr])(tyres:=tvoid)(cconv:=cc_default);try reflexivity.
     repeat constructor.
Qed.
Lemma copy_pure:forall original e m sr out rm rp,
 Locals original e m Bind.Main.ds->
 e!QS._rm=Some(sr,mptr)->e!QS._R_tdt=Some(out,mtype)->
 Mem.load Mint64 m sr 0=Some(Vptr rm rp)->
 pure_call QE.ge e m copy_call(Internal QS.f_five_memcpy36)[Vptr rm rp;Vptr out Ptrofs.zero;Vlong(Int64.repr 36)]Copy.voidptr.
Proof.
 intros original e m sr out rm rp L LOOK OUT PTR.
 assert(NONE:e!QS._five_memcpy36=None)by(apply(loc_none _ _ _ _ L);vm_compute;intuition discriminate).
 exists copy_rf,copy_args,(Vptr COPYBLOCK%positive Ptrofs.zero),
 (Econs(Eval(Vptr rm rp)mptr)(Econs(Eval(Vptr out Ptrofs.zero)mptr)(Econs(Eval(Vlong(Int64.repr 36))tulong)Enil))).
 split;[reflexivity|];split;[reflexivity|];split;[reflexivity|];split.
 - cbn[copy_rf pure_rval pure_lval];rewrite NONE;reflexivity.
 - split.
   + unfold copy_args;eapply args_cons;[eapply matrix_pointer_read;eauto|].
     eapply args_cons;[apply addr_value;exact OUT|].
     eapply args_cons;reflexivity.
   + eapply red_call with(tyargs:=[Copy.voidptr;Copy.voidptr;tulong])(tyres:=Copy.voidptr)(cconv:=cc_default);try reflexivity.
     repeat constructor.
Qed.
Theorem calls_total:forall original e sr sw sd exp out rm rp omega wp dt m,
 Live original e sr sw sd exp out rm rp omega wp dt m CompBody.completed->
 Mem.range_perm original rm(base rp)(base rp+36)Cur Writable->
 Total.total QE.ge(fun _ _=>True)(State QS.f_float_rmat_integrate_fi calls Kstop e m).
Proof.
 intros original e sr sw sd exp out rm rp omega wp dt m L WR.
 assert(EXP:MMemory m exp Ptrofs.zero).
 { constructor;[change(36<=18446744073709551616);lia|].
   intros i I;unfold offset,base;rewrite Ptrofs.unsigned_zero,Z.add_0_l;apply(ml_done L).
   unfold CompBody.completed;destruct i as[|[|[|[|[|[|[|[|[|i]]]]]]]]];cbn;try lia;auto 15. }
 unfold calls;apply Control.sequence_total;apply Control.do_total.
 eapply pure_call_prefix_total;[apply comp_pure;exact L|].
 eapply CompBody.comp_total.
 - change(36<=18446744073709551616);lia.
 - exact(ml_matrix L).
 - exact EXP.
 - intros i I;unfold offset,base;rewrite Ptrofs.unsigned_zero,Z.add_0_l.
   exact(local_matrix_access _ _ _ _ _ _ (ml_locals L)(ml_outlook L)i I).
 - exact I.
 - intros mc CF CM CW.
   assert(LC:Locals original e mc Bind.Main.ds)by(eapply locals_access;[exact(ml_locals L)|exact(outside_access _ _ _ CF)]).
   assert(RO:sr<>out)by(eapply distinct_local;[exact(ml_locals L)| |exact(ml_rmlook L)|exact(ml_outlook L)];vm_compute;discriminate).
   assert(PTR:Mem.load Mint64 mc sr 0=Some(Vptr rm rp)).
   { rewrite(outside_load _ _ _ CF Mint64 sr 0 RO);[exact(ml_rmptr L)|eapply Mem.load_valid_access;exact(ml_rmptr L)]. }
   assert(WRC:Mem.range_perm mc rm(base rp)(base rp+36)Cur Writable).
   { eapply range_perm_access_preserved;[|exact WR].
     intros;eapply outside_access;[exact CF|eapply frame_access;[exact(ml_frame L)|exact H]]. }
   assert(RDC:Mem.range_perm mc out 0 36 Cur Readable).
   { intros z Z;eapply Mem.perm_implies;[exact(local_matrix_all_perm _ _ _ _ _ _ LC(ml_outlook L)z Z)|constructor]. }
   assert(NE:rm<>out).
   { intro EQ;subst out;exact(loc_fresh _ _ _ _ (ml_locals L)rm(ml_old L)QS._R_tdt mtype(ml_outlook L)). }
   assert(ALIGN:(4|base rp)).
   { destruct(m_read _ _ _ (ml_matrix L)0%nat ltac:(lia))as[x LD].
     pose proof(proj2(Mem.load_valid_access _ _ _ _ _ LD))as A.
     unfold offset in A;replace(4*Z.of_nat 0)with 0 in A by lia;rewrite Z.add_0_r in A;exact A. }
   apply Control.return_to_caller_total;apply Control.do_value_total;apply Control.skip_sequence_total;apply Control.do_total.
   eapply pure_call_prefix_total;[eapply copy_pure;eauto using ml_rmlook,ml_outlook|].
   eapply Copy.copy_total.
   + exact NE.
   + exact ALIGN.
   + exists 0;reflexivity.
   + exact WRC.
   + change(Mem.range_perm mc out 0 36 Cur Readable);exact RDC.
   + intros mf FR.
     assert(LF:Locals original e mf Bind.Main.ds)by(eapply locals_access;[exact LC|exact(outside_access _ _ _ FR)]).
     destruct(free_locals _ _ _ _ LF)as[mout FREE].
     apply Control.return_to_caller_total;apply Control.do_value_total.
     eapply Control.skip_call_total;[exact I|exact FREE|constructor;exact I].
Qed.
Print Assumptions calls_total.
"""
s=s.replace('COMPBLOCK',str(cb)).replace('COPYBLOCK',str(mb))
(d/'MainCalls.v').write_text(s)
print('Function blocks',cb,mb)
