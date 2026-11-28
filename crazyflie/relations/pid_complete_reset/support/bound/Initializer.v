From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Errors Maps Integers Floats AST Values Memory Memdata Events Ctypes Cop Csyntax Csyntaxdefs Csem Cexec.
From PprzTrigRelationSupport Require Import Total.
From PprzTrigInitSupport Require Import Control.
From FiveGuidanceAllOrder Require Import PureDenotation AtomicDenotation.
From FivePIDSupport Require Import Contract Bits Memory Atomic.
From FivePIDCompleteResetBound Require Import Spec.
Import ListNotations.
Local Open Scope Z_scope.
Local Opaque FE.ge.
Definition lp_type:=Tstruct FS.__93 noattr.
Definition lp_pointer_type:=tptr lp_type.
Definition lp_pointer:expr:=Evalof(Evar FS._lpfData lp_pointer_type)lp_pointer_type.
Definition lp_object:expr:=Evalof(Ederef lp_pointer lp_type)lp_type.
Definition delay_field(first:bool):expr:=Efield lp_object(if first then FS._delay_element_1 else FS._delay_element_2)tfloat.
Definition delay_assign(first:bool):expr:=Eassign(delay_field first)(Eval(Vsingle Float32.zero)tfloat)tfloat.
Fixpoint tail(n:nat)(s:statement):statement:=match n,s with O,_=>s|S k,Ssequence _ more=>tail k more|_,_=>Sskip end.
Definition delay_suffix:=tail 8(fn_body FS.f_lpf2pSetCutoffFreq).
Lemma delay_source:delay_suffix=Ssequence(Sdo(delay_assign true))(Sdo(delay_assign false)).
Proof. reflexivity. Qed.
Lemma lp_composite:exists co,(genv_cenv FE.ge)!FS.__93=Some co/\
 field_offset FE.ge FS._delay_element_1(co_members co)=OK(20,Full)/\field_offset FE.ge FS._delay_element_2(co_members co)=OK(24,Full).
Proof. eexists;repeat split;vm_compute;reflexivity. Qed.
Lemma pointer_value:forall e m bp b p,e!FS._lpfData=Some(bp,lp_pointer_type)->Mem.load Mptr m bp 0=Some(Vptr b p)->
 pure_rval FE.ge e m lp_pointer=Some(Vptr b p).
Proof.
 intros e m bp b p LOOK LOAD;unfold lp_pointer;eapply pure_read;[reflexivity|eapply pure_var;exact LOOK|].
 cbv[Cexec.do_deref_loc lp_pointer_type tptr noattr access_mode type_is_volatile attr_of_type attr_volatile Mem.loadv];rewrite Ptrofs.unsigned_zero,zle_true by(change(8<=18446744073709551616);lia);rewrite LOAD;reflexivity.
Qed.
Lemma object_value:forall e m bp b p,e!FS._lpfData=Some(bp,lp_pointer_type)->Mem.load Mptr m bp 0=Some(Vptr b p)->
 pure_rval FE.ge e m lp_object=Some(Vptr b p).
Proof. intros;unfold lp_object;eapply pure_read;[reflexivity| |reflexivity];apply pure_deref;eapply pointer_value;eauto. Qed.
Lemma field_value:forall e m bp b p first,e!FS._lpfData=Some(bp,lp_pointer_type)->Mem.load Mptr m bp 0=Some(Vptr b p)->
 pure_lval FE.ge e m(delay_field first)=Some(b,Ptrofs.add p(Ptrofs.repr(if first then 20 else 24)),Full).
Proof.
 intros e m bp b p first LOOK LOAD;destruct lp_composite as[co[CO[A B]]];unfold delay_field;eapply pure_field;[eapply object_value;eauto|reflexivity|exact CO|destruct first;assumption].
Qed.
Lemma field_position:forall (p:ptrofs)(first:bool),base p+28<=Ptrofs.max_unsigned->
 Ptrofs.unsigned(Ptrofs.add p(Ptrofs.repr(if first then 20 else 24)))=base p+(if first then 20 else 24).
Proof.
 intros p first HI;pose proof(Ptrofs.unsigned_range p)as RG;unfold base in *;change(Ptrofs.max_unsigned)with 18446744073709551615 in *.
 destruct first;rewrite Ptrofs.add_unsigned.
 - rewrite(Ptrofs.unsigned_repr 20 ltac:(change(0<=20<=18446744073709551615);lia));apply Ptrofs.unsigned_repr;change(0<=Ptrofs.unsigned p+20<=18446744073709551615);lia.
 - rewrite(Ptrofs.unsigned_repr 24 ltac:(change(0<=24<=18446744073709551615);lia));apply Ptrofs.unsigned_repr;change(0<=Ptrofs.unsigned p+24<=18446744073709551615);lia.
Qed.

Lemma assignment_value:forall e m bp b p (first:bool) mf,
 e!FS._lpfData=Some(bp,lp_pointer_type)->Mem.load Mptr m bp 0=Some(Vptr b p)->base p+28<=Ptrofs.max_unsigned->
 Mem.store Mfloat32 m b(base p+(if first then 20 else 24))(Vsingle Float32.zero)=Some mf->
 atomic_eval FE.ge e m(delay_assign first)=Some(Vsingle Float32.zero,mf).
Proof.
 intros e m bp b p first mf LOOK LOAD HI STORE;unfold delay_assign;cbn[atomic_eval typeof];rewrite dec_eq_true,(field_value e m bp b p first LOOK LOAD).
 cbn[delay_field typeof].
 cbv[commit PureDenotation.pure_rval sem_cast classify_cast tfloat noattr type_is_volatile attr_of_type attr_volatile Cexec.do_assign_loc access_mode Mem.storev].
 rewrite(field_position p first HI); rewrite zle_true by(change(base p+(if first then 20 else 24)+4<=18446744073709551616);destruct first;change(base p+28<=18446744073709551615)in HI;lia).
 rewrite STORE;reflexivity.
Qed.
Definition Zeroed(m mf:mem)(b:block)(p:ptrofs):Prop:=
 Mem.load Mfloat32 mf b(base p+20)=Some(Vsingle Float32.zero)/\
 Mem.load Mfloat32 mf b(base p+24)=Some(Vsingle Float32.zero)/\
 Mem.loadbytes mf b(base p+20)4=Some(encode_val Mfloat32(Vsingle Float32.zero))/\
 Mem.loadbytes mf b(base p+24)4=Some(encode_val Mfloat32(Vsingle Float32.zero))/\
 Frame m mf b p[20;24].
Definition DelaySuffixGoal:Prop :=forall e m bp b p k Q,
 e!FS._lpfData=Some(bp,lp_pointer_type)->Mem.load Mptr m bp 0=Some(Vptr b p)->b<>bp->base p+28<=Ptrofs.max_unsigned->
 Mem.valid_access m Mfloat32 b(base p+20)Writable->Mem.valid_access m Mfloat32 b(base p+24)Writable->
 (forall mf,Zeroed m mf b p->Total.total FE.ge Q(State FS.f_lpf2pSetCutoffFreq Sskip k e mf))->
 Total.total FE.ge Q(State FS.f_lpf2pSetCutoffFreq delay_suffix k e m).
Theorem actual_delay_suffix:DelaySuffixGoal.
Proof.
 intros e m bp b p k Q LOOK LOAD NE HI W1 W2 END.
 destruct(Mem.valid_access_store m Mfloat32 b(base p+20)(Vsingle Float32.zero)W1)as[m1 S1].
 assert(W2':Mem.valid_access m1 Mfloat32 b(base p+24)Writable)by(eapply Mem.store_valid_access_1;eauto).
 destruct(Mem.valid_access_store m1 Mfloat32 b(base p+24)(Vsingle Float32.zero)W2')as[m2 S2].
 assert(LOAD1:Mem.load Mptr m1 bp 0=Some(Vptr b p))by(erewrite Mem.load_store_other by(exact S1||(left;congruence));exact LOAD).
 assert(POST:Zeroed m m2 b p).
 { unfold Zeroed;split.
 - erewrite Mem.load_store_other by(exact S2||(right;cbn[size_chunk];lia));erewrite Mem.load_store_same by exact S1;reflexivity.
 - split;[erewrite Mem.load_store_same by exact S2;reflexivity|];split.
   + erewrite Mem.loadbytes_store_other by(exact S2||(right;right;cbn[size_chunk];lia));exact(Mem.loadbytes_store_same _ _ _ _ _ _ S1).
   + split;[exact(Mem.loadbytes_store_same _ _ _ _ _ _ S2)|].
     eapply frame_store with(j:=6%nat);[|cbn;auto|exact S2].
     eapply frame_store with(j:=5%nat);[apply frame_refl|cbn;auto|exact S1]. }
 rewrite delay_source;apply Control.sequence_total;apply Control.do_total.
 eapply atomic_do_prefix_total;[reflexivity|exact(assignment_value e m bp b p true m1 LOOK LOAD HI S1)|].
 apply Control.skip_sequence_total;apply Control.do_total.
 eapply atomic_do_prefix_total;[reflexivity|exact(assignment_value e m1 bp b p false m2 LOOK LOAD1 HI S2)|apply END;exact POST].
Qed.
Print Assumptions actual_delay_suffix.
