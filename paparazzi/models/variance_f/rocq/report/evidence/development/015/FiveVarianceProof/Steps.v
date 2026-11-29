From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Maps Integers Floats AST Values Memory Events Ctypes Cop Csyntax Csyntaxdefs Csem Cexec Cstrategy.
From FiveGuidanceAllOrder Require Import PureDenotation AtomicDenotation.
From PprzTrigRelationSupport Require Import Total.
From PprzTrigInitSupport Require Import Control.
From FiveVarianceProof Require Import Domain Memory Syntax Atomic Increment Expr.
Import ListNotations. Local Open Scope Z_scope.
Lemma assign_eval:forall e m mf id slot ty ch rhs v,
 e!id=Some(slot,ty)->access_mode ty=By_value ch->type_is_volatile ty=false->
 pure_rval QE.ge e m rhs=Some v->sem_cast v(typeof rhs)ty m=Some v->
 Mem.store ch m slot 0 v=Some mf->
 atomic_eval QE.ge e m(Eassign(Evar id ty)rhs ty)=Some(v,mf).
Proof.
 intros e m mf id slot ty ch rhs v LOOK MODE NV RV CAST ST.
 cbn[atomic_eval pure_lval];rewrite !dec_eq_true,LOOK;repeat rewrite dec_eq_true;rewrite RV.
 unfold commit;cbn[typeof];rewrite CAST.
 assert(A:Cexec.do_assign_loc QE.ge PureDenotation.quiet_world ty m slot Ptrofs.zero Full v=Some(PureDenotation.quiet_world,E0,mf,v)).
 { apply Cexec.do_assign_loc_complete;[|constructor];eapply assign_loc_value;[exact MODE|exact NV|].
   unfold Mem.storev;rewrite Ptrofs.unsigned_zero,zle_true;[exact ST|change(size_chunk ch<=18446744073709551616);destruct ch;cbn;lia]. }
 rewrite A;reflexivity.
Qed.
Theorem init_sum_total:forall old e m rr id Q f k,
 Context old e m DS rr->Lookups e->In id sums->
 (forall mf,Context old e mf DS(PTree.set id(Vsingle Float32.zero)rr)->Total.total QE.ge Q(State f Sskip k e mf))->
 Total.total QE.ge Q(State f(InitSum id)k e m).
Proof.
 intros old e m rr id Q f k C ENV ID END.
 assert(DECL:In(id,tfloat)DS)by(destruct ID as[EQ|[EQ|[EQ|BAD]]];try contradiction;subst id;vm_compute;intuition congruence).
 destruct(ENV id tfloat DECL)as[slot LOOK].
 destruct(store_context old e m DS rr id slot tfloat Mfloat32(Vsingle Float32.zero)C LOOK eq_refl eq_refl eq_refl)as[mf[ST CT]].
 unfold InitSum;apply Control.do_total;eapply Atomic.atomic_do_prefix_total with(v:=Vsingle Float32.zero)(mf:=mf).
 - reflexivity.
 - eapply assign_eval;[exact LOOK|reflexivity|reflexivity|reflexivity|reflexivity|exact ST].
 - apply END;exact CT.
Qed.
Theorem init_i_total:forall old e m rr Q f k,
 Context old e m DS rr->Lookups e->
 (forall mf,Context old e mf DS(PTree.set QS._i(Vint(Int.repr 0))rr)->Total.total QE.ge Q(State f Sskip k e mf))->
 Total.total QE.ge Q(State f InitI k e m).
Proof.
 intros old e m rr Q f k C ENV END.
 destruct(ENV QS._i tuint ltac:(vm_compute;intuition congruence))as[slot LOOK].
 destruct(store_context old e m DS rr QS._i slot tuint Mint32(Vint(Int.repr 0))C LOOK eq_refl eq_refl eq_refl)as[mf[ST CT]].
 unfold InitI;apply Control.do_total;eapply Atomic.atomic_do_prefix_total with(v:=Vint(Int.repr 0))(mf:=mf).
 - reflexivity.
 - eapply assign_eval;[exact LOOK|reflexivity|reflexivity|reflexivity|reflexivity|exact ST].
 - apply END;exact CT.
Qed.
Lemma sum_zero_eval:forall e m mf id slot rhs,
 e!id=Some(slot,tfloat)->Mem.load Mfloat32 m slot 0=Some(Vsingle Float32.zero)->
 pure_rval QE.ge e m rhs=Some(Vsingle Float32.zero)->typeof rhs=tfloat->
 Mem.store Mfloat32 m slot 0(Vsingle Float32.zero)=Some mf->
 atomic_eval QE.ge e m(Eassignop Oadd(Evar id tfloat)rhs tfloat tfloat)=Some(Vsingle Float32.zero,mf).
Proof.
 intros e m mf id slot rhs LOOK LD RV TY ST;cbn[atomic_eval pure_lval];rewrite LOOK;repeat rewrite dec_eq_true.
 change((match pure_rval QE.ge e m rhs with Some vr=>match Cexec.do_deref_loc QE.ge PureDenotation.quiet_world tfloat m slot Ptrofs.zero Full with
 Some(_,_,vl)=>match sem_binary_operation QE.ge Oadd vl tfloat vr(typeof rhs)m with Some vo=>commit QE.ge m tfloat(slot,Ptrofs.zero,Full)vo tfloat|_=>None end|_=>None end|_=>None end)=Some(Vsingle Float32.zero,mf)).
 assert(D:Cexec.do_deref_loc QE.ge PureDenotation.quiet_world tfloat m slot Ptrofs.zero Full=Some(PureDenotation.quiet_world,E0,Vsingle Float32.zero)).
 { apply Cexec.do_deref_loc_complete;[|constructor];eapply deref_loc_value;[reflexivity|reflexivity|].
   unfold Mem.loadv;rewrite Ptrofs.unsigned_zero,zle_true;[exact LD|change(4<=18446744073709551616);lia]. }
 rewrite RV,D,TY.
 change(commit QE.ge m tfloat(slot,Ptrofs.zero,Full)(Vsingle(Float32.add Float32.zero Float32.zero))tfloat=Some(Vsingle Float32.zero,mf)).
 rewrite zero_sum.
 assert(A:Cexec.do_assign_loc QE.ge PureDenotation.quiet_world tfloat m slot Ptrofs.zero Full(Vsingle Float32.zero)=Some(PureDenotation.quiet_world,E0,mf,Vsingle Float32.zero)).
 { apply Cexec.do_assign_loc_complete;[|constructor];eapply assign_loc_value;[reflexivity|reflexivity|].
   unfold Mem.storev;rewrite Ptrofs.unsigned_zero,zle_true;[exact ST|change(4<=18446744073709551616);lia]. }
 unfold commit;change((match Cexec.do_assign_loc QE.ge PureDenotation.quiet_world tfloat m slot Ptrofs.zero Full(Vsingle Float32.zero)with
 Some(_,_,mm,v)=>Some(v,mm)|None=>None end)=Some(Vsingle Float32.zero,mf));rewrite A;reflexivity.
Qed.
Theorem sum_zero_total:forall old e m b p i id rhs Q f k,
 Context old e m DS(rho b p i)->Lookups e->In id sums->
 simple rhs=true->typeof rhs=tfloat->pure_rval QE.ge e m rhs=Some(Vsingle Float32.zero)->
 (forall mf,Context old e mf DS(rho b p i)->Total.total QE.ge Q(State f Sskip k e mf))->
 Total.total QE.ge Q(State f(Sdo(Eassignop Oadd(Evar id tfloat)rhs tfloat tfloat))k e m).
Proof.
 intros old e m b p i id rhs Q f k C ENV ID SIMPLE TY RV END.
 assert(DECL:In(id,tfloat)DS)by(destruct ID as[EQ|[EQ|[EQ|BAD]]];try contradiction;subst id;vm_compute;intuition congruence).
 assert(VAL:(rho b p i)!id=Some(Vsingle Float32.zero)).
 { destruct ID as[EQ|[EQ|[EQ|BAD]]];try contradiction;subst id;reflexivity. }
 destruct(ENV id tfloat DECL)as[slot LOOK].
 destruct(store_context old e m DS(rho b p i)id slot tfloat Mfloat32(Vsingle Float32.zero)C LOOK eq_refl eq_refl eq_refl)as[mf[ST CT]].
 rewrite(set_same _ _ _ _ VAL)in CT.
 apply Control.do_total;eapply Atomic.atomic_do_prefix_total with(v:=Vsingle Float32.zero)(mf:=mf).
 - cbn[atomic_expr];rewrite SIMPLE;reflexivity.
 - eapply sum_zero_eval;[exact LOOK|exact(ctx_rep _ _ _ _ _ C id slot tfloat(Vsingle Float32.zero)LOOK VAL)|exact RV|exact TY|exact ST].
 - apply END;exact CT.
Qed.
Theorem body_total:forall old e m b p i Q f k,
 Context old e m DS(rho b p i)->Lookups e->ZeroArray(Vptr b p)old->0<=i<N->
 (forall mf,Context old e mf DS(rho b p i)->Total.total QE.ge Q(State f Sskip k e mf))->
 Total.total QE.ge Q(State f LoopBody k e m).
Proof.
 intros old e m b p i Q f k C ENV ZA B END.
 unfold LoopBody,AX,AY,AXY;apply Control.sequence_total.
 eapply sum_zero_total;[exact C|exact ENV|unfold sums;cbn[In];intuition congruence|reflexivity|reflexivity|eapply known_array;eauto;cbn[In];intuition congruence|].
 intros m1 C1;apply Control.skip_sequence_total;apply Control.sequence_total.
 eapply sum_zero_total;[exact C1|exact ENV|unfold sums;cbn[In];intuition congruence|reflexivity|reflexivity|eapply known_array;eauto;cbn[In];intuition congruence|].
 intros m2 C2;apply Control.skip_sequence_total.
 eapply sum_zero_total;[exact C2|exact ENV|unfold sums;cbn[In];intuition congruence|reflexivity|reflexivity| |exact END].
 apply product_read;[eapply known_array;eauto;cbn[In];intuition congruence|eapply known_array;eauto;cbn[In];intuition congruence].
Qed.
Theorem increment_total:forall old e m b p i Q f k,
 Context old e m DS(rho b p i)->Lookups e->0<=i<N->
 (forall mf,Context old e mf DS(rho b p(i+1))->Total.total QE.ge Q(State f Sskip k e mf))->
 Total.total QE.ge Q(State f Inc k e m).
Proof.
 intros old e m b p i Q f k C ENV B END.
 destruct(ENV QS._i tuint ltac:(vm_compute;intuition congruence))as[slot LOOK].
 assert(LD:Mem.load Mint32 m slot 0=Some(Vint(Int.repr i)))by(eapply(ctx_rep _ _ _ _ _ C QS._i slot tuint(Vint(Int.repr i)));[exact LOOK|reflexivity]).
 destruct(store_context old e m DS(rho b p i)QS._i slot tuint Mint32(Vint(Int.add(Int.repr i)Int.one))C LOOK eq_refl eq_refl eq_refl)as[mf[ST CT]].
 assert(EQ:Int.add(Int.repr i)Int.one=Int.repr(i+1)).
 { rewrite Int.add_unsigned,small_unsigned by lia;reflexivity. }
 assert(RHO:PTree.set QS._i(Vint(Int.add(Int.repr i)Int.one))(rho b p i)=rho b p(i+1)).
 { rewrite EQ;unfold rho;rewrite set_twice;reflexivity. }
 rewrite RHO in CT;unfold Inc;apply Control.do_total;eapply local_postincrement_certificate;[exact LOOK|exact LD|exact ST|].
 apply Control.do_value_total;apply END;exact CT.
Qed.
