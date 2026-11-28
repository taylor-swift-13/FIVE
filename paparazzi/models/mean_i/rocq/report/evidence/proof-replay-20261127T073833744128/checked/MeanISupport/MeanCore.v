From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Maps Integers Floats AST Values Memory Events Ctypes Cop Csyntax Csyntaxdefs Csem Cexec Cstrategy.
From FiveGuidanceAllOrder Require Import PureSyntax PureDenotation AtomicDenotation.
From FiveGuidanceAllocation Require Import StackAllocation.
From FiveGuidanceEntry Require Import FunctionAllocation StackCleanup.
From FivePaparazziUpdateMedianFilterFSupport Require Import Certified ControlRules InternalCall.
From PaparazziMeanI Require Import Source Execution.
Import ListNotations.
Local Open Scope Z_scope.

Definition F:=Source.f_mean_i.
Definition Vars:=fn_params F++fn_vars F.
Definition PtrTy:=tptr tint.
Definition Local(id:ident)(ty:type):=Evalof(Evar id ty)ty.
Definition P:=Local Source._array PtrTy.
Definition N:=Local Source._n_elements tuint.
Definition I:=Local Source._i tuint.
Definition S:=Local Source._sum tfloat.
Definition Lit(z:Z):expr:=(Eval(Vint(Int.repr z))tint).
Definition ZeroTest:=Ebinop Oeq N(Lit 0)tint.
Definition SumInit:=Sdo(Eassign(Evar Source._sum tfloat)(Eval(Vsingle Float32.zero)tfloat)tfloat).
Definition Init:=Sdo(Eassign(Evar Source._i tuint)(Lit 0)tuint).
Definition Test:=Ebinop Olt I N tint.
Definition Inc:=Sdo(Epostincr Incr(Evar Source._i tuint)tuint).
Definition Read:=Evalof(Ederef(Ebinop Oadd P I PtrTy)tint)tint.
Definition Add:=Sdo(Eassignop Oadd(Evar Source._sum tfloat)(Ecast Read tfloat)tfloat tfloat).
Definition Loop:=Sfor Init Test Inc Add.
Definition Ret:=Ecast(Ebinop Odiv S N tfloat)tint.
Lemma body_shape:fn_body F=Ssequence(Sifthenelse ZeroTest(Sreturn(Some(Lit 0)))Sskip)
 (Ssequence SumInit(Ssequence Loop(Sreturn(Some Ret)))).
Proof. reflexivity. Qed.
Lemma variables_shape:Vars=[(Source._array,PtrTy);(Source._n_elements,tuint);(Source._sum,tfloat);(Source._i,tuint)].
Proof. reflexivity. Qed.
Lemma vars_distinct:NoDup(map fst Vars).
Proof. rewrite variables_shape;cbn;repeat(apply NoDup_cons;[vm_compute;intuition congruence|]);constructor. Qed.
Lemma vars_norepet:list_norepet(var_names(fn_params F)++var_names(fn_vars F)).
Proof. change(list_norepet[Source._array;Source._n_elements;Source._sum;Source._i]);repeat(apply list_norepet_cons;[vm_compute;intuition congruence|]);constructor. Qed.

Record Frame(old:mem)(e:env)(m:mem)(bp bn bs bi:block):Prop:={
 fp:e!Source._array=Some(bp,PtrTy);
 fn:e!Source._n_elements=Some(bn,tuint);
 fs:e!Source._sum=Some(bs,tfloat);
 fi:e!Source._i=Some(bi,tuint);
 fsep:env_separated e;
 ffresh:forall id bx ty,e!id=Some(bx,ty)->~Mem.valid_block old bx;
 ffree:forall id bx ty,e!id=Some(bx,ty)->Mem.range_perm m bx 0(sizeof ge ty)Cur Freeable;
 fload:forall ch bx z,Mem.valid_block old bx->Mem.load ch m bx z=Mem.load ch old bx z
}.
Lemma frame_store:forall old e m bp bn bs bi ch bx z v mf id ty,
 Frame old e m bp bn bs bi ->e!id=Some(bx,ty)->Mem.store ch m bx z v=Some mf ->
 Frame old e mf bp bn bs bi.
Proof.
 intros old e m bp bn bs bi ch bx z v mf id ty FR LOOK ST;constructor;
 try solve[eapply fp;exact FR|eapply fn;exact FR|eapply fs;exact FR|eapply fi;exact FR|eapply fsep;exact FR|eapply ffresh;exact FR].
 - intros id0 b0 ty0 E ofs RANGE;eapply Mem.perm_store_1;[exact ST|];eapply ffree;eauto.
 - intros ch0 b0 ofs VALID;rewrite(Mem.load_store_other _ _ _ _ _ _ ST ch0 b0 ofs).
   + eapply fload;eauto.
   + left;intro EQ;subst b0;eapply ffresh;eauto.
Qed.
Lemma frame_slot_store:forall old e m bp bn bs bi id bx ty ch v,
 Frame old e m bp bn bs bi ->e!id=Some(bx,ty)->
 sizeof ge ty=size_chunk ch ->(align_chunk ch|0)->
 exists mf,Mem.store ch m bx 0 v=Some mf.
Proof.
 intros old e m bp bn bs bi id bx ty ch v FR LOOK SZ AL.
 assert(VA:Mem.valid_access m ch bx 0 Writable).
 { split;[|exact AL];intros z Z;eapply Mem.perm_implies;[eapply ffree;[exact FR|exact LOOK|rewrite SZ;exact Z]|constructor]. }
 destruct(Mem.valid_access_store m ch bx 0 v VA)as[mf ST];exists mf;exact ST.
Qed.
Lemma separate_slots:forall e id1 id2 b1 b2 ty1 ty2,
 env_separated e->e!id1=Some(b1,ty1)->e!id2=Some(b2,ty2)->id1<>id2->b1<>b2.
Proof. intros e id1 id2 b1 b2 ty1 ty2 SEP E1 E2 NE EQ;subst b2;apply NE;eapply SEP;eauto. Qed.

Theorem allocate_frame:forall old,exists e ma bp bn bs bi,
 alloc_variables ge empty_env old Vars e ma /\ Frame old e ma bp bn bs bi.
Proof.
 intros old;set(e:=fst(Cexec.do_alloc_variables ge empty_env old Vars)).
 set(ma:=snd(Cexec.do_alloc_variables ge empty_env old Vars)).
 assert(A:alloc_variables ge empty_env old Vars e ma)by(apply Cexec.do_alloc_variables_sound).
 assert(ORIGIN:forall id bx ty,e!id=Some(bx,ty)->In(id,ty)Vars)by(intros;eapply allocated_environment_origin;eauto).
 assert(SLOT:forall id ty,In(id,ty)Vars->exists bx,e!id=Some(bx,ty)/\~Mem.valid_block old bx/\Mem.range_perm ma bx 0(sizeof ge ty)Cur Freeable).
 { intros id ty IN;destruct(allocated_variable ge Vars empty_env old id ty vars_distinct IN)as[bx[LOOK[FRESH[VALID FREE]]]];exists bx;auto. }
 destruct(SLOT Source._array PtrTy ltac:(rewrite variables_shape;cbn;auto 8))as[bp[EP _]].
 destruct(SLOT Source._n_elements tuint ltac:(rewrite variables_shape;cbn;auto 8))as[bn[EN _]].
 destruct(SLOT Source._sum tfloat ltac:(rewrite variables_shape;cbn;auto 8))as[bs[ES _]].
 destruct(SLOT Source._i tuint ltac:(rewrite variables_shape;cbn;auto 8))as[bi[EI _]].
 exists e,ma,bp,bn,bs,bi;split;[exact A|];constructor;try assumption.
 - unfold e;apply allocation_env_separated;intros;discriminate.
 - intros id bx ty E;destruct(SLOT id ty(ORIGIN id bx ty E))as[bb[LOOK[FR FREE]]];rewrite E in LOOK;injection LOOK as EQ;subst;exact FR.
 - intros id bx ty E;destruct(SLOT id ty(ORIGIN id bx ty E))as[bb[LOOK[FR FREE]]];rewrite E in LOOK;injection LOOK as EQ;subst;exact FREE.
 - unfold ma;apply allocation_load_frame.
Qed.

Theorem bind_frame:forall old e ma bp bn bs bi p n,
 Frame old e ma bp bn bs bi ->exists m,
 bind_parameters ge e ma(fn_params F)[p;Vint(Int.repr n)]m /\
 Frame old e m bp bn bs bi /\
 Mem.load Mint64 m bp 0=Some(Val.load_result Mint64 p) /\
 Mem.load Mint32 m bn 0=Some(Vint(Int.repr n)).
Proof.
 intros old e ma bp bn bs bi p n FR.
 destruct(frame_slot_store old e ma bp bn bs bi Source._array bp PtrTy Mint64 p FR(fp _ _ _ _ _ _ _ FR)eq_refl ltac:(exists 0;reflexivity))as[mp SP].
 assert(FP:Frame old e mp bp bn bs bi)by(eapply frame_store;eauto using fp).
 destruct(frame_slot_store old e mp bp bn bs bi Source._n_elements bn tuint Mint32(Vint(Int.repr n)) FP(fn _ _ _ _ _ _ _ FP)eq_refl ltac:(exists 0;reflexivity))as[m SN].
 exists m;split.
 - change(bind_parameters ge e ma[(Source._array,PtrTy);(Source._n_elements,tuint)][p;Vint(Int.repr n)]m).
   eapply bind_parameters_cons with(m1:=mp);[exact(fp _ _ _ _ _ _ _ FR)| |].
   + eapply assign_loc_value;[reflexivity|reflexivity|];unfold Mem.storev;rewrite Ptrofs.unsigned_zero,zle_true;[exact SP|change(8<=18446744073709551616);lia].
   + eapply bind_parameters_cons with(m1:=m);[exact(fn _ _ _ _ _ _ _ FR)| |constructor].
     eapply assign_loc_value;[reflexivity|reflexivity|];unfold Mem.storev;rewrite Ptrofs.unsigned_zero,zle_true;[exact SN|change(4<=18446744073709551616);lia].
 - split;[eapply frame_store;eauto using fn|];split.
   + rewrite(Mem.load_store_other _ _ _ _ _ _ SN Mint64 bp 0).
     * exact(Mem.load_store_same _ _ _ _ _ _ SP).
     * left;eapply separate_slots;[exact(fsep _ _ _ _ _ _ _ FR)|exact(fp _ _ _ _ _ _ _ FR)|exact(fn _ _ _ _ _ _ _ FR)|discriminate].
   + exact(Mem.load_store_same _ _ _ _ _ _ SN).
Qed.

Lemma local_read:forall e m id bx ty ch v,
 e!id=Some(bx,ty)->access_mode ty=By_value ch->type_is_volatile ty=false->
 Mem.load ch m bx 0=Some v ->pure_rval ge e m(Local id ty)=Some v.
Proof.
 intros e m id bx ty ch v E MODE NV LD;unfold Local;cbn[pure_rval pure_lval];rewrite E;repeat rewrite dec_eq_true.
 assert(D:Cexec.do_deref_loc ge PureDenotation.quiet_world ty m bx Ptrofs.zero Full=Some(PureDenotation.quiet_world,E0,v)).
 { apply Cexec.do_deref_loc_complete;[|constructor];eapply deref_loc_value;[exact MODE|exact NV|].
   unfold Mem.loadv;rewrite Ptrofs.unsigned_zero,zle_true;[exact LD|change(size_chunk ch<=18446744073709551616);destruct ch;cbn;lia]. }
 rewrite D;reflexivity.
Qed.

Lemma local_assignment:forall e m mf id bx ty ch rhs v,
 e!id=Some(bx,ty)->access_mode ty=By_value ch->type_is_volatile ty=false->
 pure_rval ge e m rhs=Some v ->sem_cast v(typeof rhs)ty m=Some v ->
 Mem.store ch m bx 0 v=Some mf ->
 atomic_eval ge e m(Eassign(Evar id ty)rhs ty)=Some(v,mf).
Proof.
 intros e m mf id bx ty ch rhs v E MODE NV RHS CAST ST.
 cbn[atomic_eval pure_lval];rewrite !dec_eq_true,E;repeat rewrite dec_eq_true;rewrite RHS.
 unfold commit;cbn[typeof];rewrite CAST.
 assert(A:Cexec.do_assign_loc ge PureDenotation.quiet_world ty m bx Ptrofs.zero Full v=Some(PureDenotation.quiet_world,E0,mf,v)).
 { apply Cexec.do_assign_loc_complete;[|constructor];eapply assign_loc_value;[exact MODE|exact NV|].
   unfold Mem.storev;rewrite Ptrofs.unsigned_zero,zle_true;[exact ST|change(size_chunk ch<=18446744073709551616);destruct ch;cbn;lia]. }
 rewrite A;reflexivity.
Qed.
Print Assumptions bind_frame.
