From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Errors Maps Integers Floats AST Values Memory Memdata Events Ctypes Cop Csyntax Csyntaxdefs Csem Cexec.
From FiveGuidanceAllOrder Require Import PureDenotation AtomicDenotation CallfreeExecution.
From FivePIDSupport Require Import Contract Bits Memory.
From FivePIDResetSupport Require Import Contract Memory Locals.
Import ListNotations.
Local Open Scope Z_scope.
Definition zero_assignment(j:nat):expr:=Eassign(pid_field j)(Eval(Vint Int.zero)tint)tfloat.
Definition actual_assignment:expr:=Eassign(pid_field 2%nat)(Evalof(Evar RS._actual tfloat)tfloat)tfloat.
Lemma body_syntax:fn_body RS.f_pidReset=Ssequence(Sdo(zero_assignment 1%nat))(Ssequence(Sdo actual_assignment)(Ssequence(Sdo(zero_assignment 3%nat))(Sdo(zero_assignment 4%nat)))).
Proof. reflexivity. Qed.
Lemma zero_cast:forall m,sem_cast(Vint Int.zero)tint tfloat m=Some(Vsingle Float32.zero).
Proof. reflexivity. Qed.
Lemma assignment_value:forall e m lhs rhs bb pos rv v mf,
 typeof lhs=tfloat->pure_lval RE.ge e m lhs=Some(bb,pos,Full)->pure_rval RE.ge e m rhs=Some rv->
 sem_cast rv(typeof rhs)tfloat m=Some(Vsingle v)->Ptrofs.unsigned pos+4<=Ptrofs.modulus->
 Mem.store Mfloat32 m bb(Ptrofs.unsigned pos)(Vsingle v)=Some mf->
 atomic_eval RE.ge e m(Eassign lhs rhs tfloat)=Some(Vsingle v,mf).
Proof. intros e m lhs rhs bb pos rv v mf TL LL RR CAST BD ST;cbn[atomic_eval];rewrite TL,dec_eq_true,LL,RR;unfold commit;rewrite CAST;
 cbv[Cexec.do_assign_loc tfloat noattr access_mode type_is_volatile attr_of_type attr_volatile Mem.storev];rewrite zle_true by exact BD;rewrite ST;reflexivity. Qed.
Lemma zero_evaluates:forall original e m bp bx b p x j mf,ResetMemory m b p->ResetLocals original e m bp bx b p x->(j<16)%nat->
 Mem.store Mfloat32 m b(base p+float_offset j)(Vsingle Float32.zero)=Some mf->
 atomic_eval RE.ge e m(zero_assignment j)=Some(Vsingle Float32.zero,mf).
Proof. intros original e m bp bx b p x j mf M L J ST;unfold zero_assignment;eapply assignment_value with(bb:=b)(pos:=Ptrofs.add p(Ptrofs.repr(float_offset j)))(rv:=Vint Int.zero);try reflexivity.
 - eapply pid_field_lvalue;[exact(local_p _ _ _ _ _ _ _ _ L)|exact(local_load_p _ _ _ _ _ _ _ _ L)|exact J].
 - rewrite(reset_field_pointer m b p j M J);destruct(reset_offset _ _ _ M);change(base p+float_offset j+4<=18446744073709551616);unfold float_offset;change(base p+96<=18446744073709551615)in H0;lia.
 - rewrite(reset_field_pointer m b p j M J);exact ST.
Qed.
Lemma actual_evaluates:forall original e m bp bx b p x mf,ResetMemory m b p->ResetLocals original e m bp bx b p x->
 Mem.store Mfloat32 m b(base p+8)(Vsingle x)=Some mf->atomic_eval RE.ge e m actual_assignment=Some(Vsingle x,mf).
Proof. intros original e m bp bx b p x mf M L ST;pose proof(reset_field_pointer m b p 2%nat M ltac:(lia))as OFF;change(Ptrofs.unsigned(Ptrofs.add p(Ptrofs.repr 8))=base p+8)in OFF;unfold actual_assignment;eapply assignment_value with(bb:=b)(pos:=Ptrofs.add p(Ptrofs.repr 8))(rv:=Vsingle x);try reflexivity.
 - eapply pid_field_lvalue;[exact(local_p _ _ _ _ _ _ _ _ L)|exact(local_load_p _ _ _ _ _ _ _ _ L)|lia].
 - eapply actual_value;[exact(local_x _ _ _ _ _ _ _ _ L)|exact(local_load_x _ _ _ _ _ _ _ _ L)].
 - rewrite OFF;destruct(reset_offset _ _ _ M);change(base p+8+4<=18446744073709551616);change(base p+96<=18446744073709551615)in H0;lia.
 - rewrite OFF;exact ST.
Qed.
Theorem four_stores_post:forall m b p x m1 m2 m3 m4,ResetMemory m b p->
 Mem.store Mfloat32 m b(base p+4)(Vsingle Float32.zero)=Some m1->
 Mem.store Mfloat32 m1 b(base p+8)(Vsingle x)=Some m2->
 Mem.store Mfloat32 m2 b(base p+12)(Vsingle Float32.zero)=Some m3->
 Mem.store Mfloat32 m3 b(base p+16)(Vsingle Float32.zero)=Some m4->Post m b p x Vundef m4.
Proof. intros m b p x m1 m2 m3 m4 M S1 S2 S3 S4;pose proof(Mem.loadbytes_store_same _ _ _ _ _ _ S1)as B1;pose proof(Mem.loadbytes_store_same _ _ _ _ _ _ S2)as B2;pose proof(Mem.loadbytes_store_same _ _ _ _ _ _ S3)as B3;pose proof(Mem.loadbytes_store_same _ _ _ _ _ _ S4)as B4;constructor.
 - reflexivity.
 - eapply reset_after_store;[eapply reset_after_store;[eapply reset_after_store;[eapply reset_after_store;[exact M|exact S1]|exact S2]|exact S3]|exact S4].
 - intros j IN;destruct IN as[EQ|[EQ|[EQ|[EQ|BAD]]]];try contradiction;subst j;cbv[reset_value Nat.eq_dec nat_rec nat_rect float_offset];
 repeat first[solve[erewrite Mem.load_store_same by eassumption;reflexivity]|progress(erewrite Mem.load_store_other by(eassumption||(right;cbn[size_chunk];lia)))].
 - intros j IN;destruct IN as[EQ|[EQ|[EQ|[EQ|BAD]]]];try contradiction;subst j;cbv[reset_value Nat.eq_dec nat_rec nat_rect float_offset];
 repeat first[solve[assumption]|progress(erewrite Mem.loadbytes_store_other by(eassumption||(right;right;cbn[size_chunk];lia)))].
 - eapply FivePIDSupport.Memory.frame_store with(j:=4%nat);[|unfold FivePIDResetSupport.Contract.dirty;cbn[float_offset];auto|exact S4].
   eapply FivePIDSupport.Memory.frame_store with(j:=3%nat);[|unfold FivePIDResetSupport.Contract.dirty;cbn[float_offset];auto|exact S3].
   eapply FivePIDSupport.Memory.frame_store with(j:=2%nat);[|unfold FivePIDResetSupport.Contract.dirty;cbn[float_offset];auto|exact S2].
   eapply FivePIDSupport.Memory.frame_store with(j:=1%nat);[apply FivePIDSupport.Memory.frame_refl|unfold FivePIDResetSupport.Contract.dirty;cbn[float_offset];auto|exact S1].
 - intros ch bb z VB OUT;unfold Outside in OUT;
 erewrite Mem.load_store_other by(exact S4||(destruct OUT as[NE|[LO|HI]];[left;exact NE|right;cbn[size_chunk];lia|right;cbn[size_chunk];lia]));
 erewrite Mem.load_store_other by(exact S3||(destruct OUT as[NE|[LO|HI]];[left;exact NE|right;cbn[size_chunk];lia|right;cbn[size_chunk];lia]));
 erewrite Mem.load_store_other by(exact S2||(destruct OUT as[NE|[LO|HI]];[left;exact NE|right;cbn[size_chunk];lia|right;cbn[size_chunk];lia]));
 erewrite Mem.load_store_other by(exact S1||(destruct OUT as[NE|[LO|HI]];[left;exact NE|right;cbn[size_chunk];lia|right;cbn[size_chunk];lia]));reflexivity.
 - intros bb VB;eapply Mem.store_valid_block_1;[exact S4|];eapply Mem.store_valid_block_1;[exact S3|];eapply Mem.store_valid_block_1;[exact S2|];eapply Mem.store_valid_block_1;[exact S1|exact VB].
 - intros ch bb z perm VA;eapply Mem.store_valid_access_1;[exact S4|];eapply Mem.store_valid_access_1;[exact S3|];eapply Mem.store_valid_access_1;[exact S2|];eapply Mem.store_valid_access_1;[exact S1|exact VA].
Qed.
Theorem body_evaluates:forall original e m bp bx b p x,ResetMemory m b p->ResetLocals original e m bp bx b p x->Mem.valid_block original b->
 exists m1 m2 m3 m4,
 Mem.store Mfloat32 m b(base p+4)(Vsingle Float32.zero)=Some m1/\
 Mem.store Mfloat32 m1 b(base p+8)(Vsingle x)=Some m2/\
 Mem.store Mfloat32 m2 b(base p+12)(Vsingle Float32.zero)=Some m3/\
 Mem.store Mfloat32 m3 b(base p+16)(Vsingle Float32.zero)=Some m4/\
 stmt_eval RE.ge e tvoid(fn_body RS.f_pidReset)m=Some(Nnormal,m4)/\Post m b p x Vundef m4/\ResetLocals original e m4 bp bx b p x.
Proof. intros original e m bp bx b p x M L VB.
 destruct(Mem.valid_access_store m Mfloat32 b(base p+4)(Vsingle Float32.zero)(reset_access m b p 1%nat M ltac:(lia)))as[m1 S1].
 assert(M1:ResetMemory m1 b p)by(eapply reset_after_store;eauto).
 assert(L1:ResetLocals original e m1 bp bx b p x)by(eapply locals_after_store;eauto).
 destruct(Mem.valid_access_store m1 Mfloat32 b(base p+8)(Vsingle x)(reset_access m1 b p 2%nat M1 ltac:(lia)))as[m2 S2].
 assert(M2:ResetMemory m2 b p)by(eapply reset_after_store;eauto).
 assert(L2:ResetLocals original e m2 bp bx b p x)by(eapply locals_after_store;eauto).
 destruct(Mem.valid_access_store m2 Mfloat32 b(base p+12)(Vsingle Float32.zero)(reset_access m2 b p 3%nat M2 ltac:(lia)))as[m3 S3].
 assert(M3:ResetMemory m3 b p)by(eapply reset_after_store;eauto).
 assert(L3:ResetLocals original e m3 bp bx b p x)by(eapply locals_after_store;eauto).
 destruct(Mem.valid_access_store m3 Mfloat32 b(base p+16)(Vsingle Float32.zero)(reset_access m3 b p 4%nat M3 ltac:(lia)))as[m4 S4].
 exists m1,m2,m3,m4;split;[exact S1|split;[exact S2|split;[exact S3|split;[exact S4|]]]];split.
 - rewrite body_syntax;cbn[stmt_eval];rewrite(zero_evaluates original e m bp bx b p x 1%nat m1 M L ltac:(lia)S1);
 rewrite(actual_evaluates original e m1 bp bx b p x m2 M1 L1 S2);
 rewrite(zero_evaluates original e m2 bp bx b p x 3%nat m3 M2 L2 ltac:(lia)S3);
 rewrite(zero_evaluates original e m3 bp bx b p x 4%nat m4 M3 L3 ltac:(lia)S4);reflexivity.
 - split;[eapply four_stores_post;eauto|eapply locals_after_store;eauto].
Qed.
Print Assumptions body_evaluates.
