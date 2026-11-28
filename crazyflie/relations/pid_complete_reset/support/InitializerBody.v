From Stdlib Require Import List ZArith Lia FunctionalExtensionality.
From compcert Require Import Coqlib Errors Maps Integers Floats AST Values Memory Events Globalenvs Ctypes Cop Csyntax Csyntaxdefs Csem Cexec Cstrategy.
From PprzTrigRelationSupport Require Import Total.
From PprzTrigInitSupport Require Import Control.
From FiveGuidanceAllOrder Require Import PureDenotation AtomicDenotation.
From FivePIDSupport Require Import Contract Bits Memory Atomic CallMemory.
From FiveLPSupport Require Import Contract Memory.
From FivePIDCompleteReset Require Import Spec.
From FivePIDCompleteResetSupport Require Import Initializer MathContext MathAssign InitializerMath InitializerLocals.
Import ListNotations.
Local Open Scope Z_scope.
Local Opaque FE.ge.
Definition lp_fields:list ident:=[FS._a1;FS._a2;FS._b0;FS._b1;FS._b2;FS._delay_element_1;FS._delay_element_2].
Definition lp_field(j:nat):expr:=Efield Initializer.lp_object(nth j lp_fields FS._a1)tfloat.
Lemma lp_geometry:exists co,(genv_cenv FE.ge)!FS.__93=Some co/\forall j,(j<7)%nat->field_offset FE.ge(nth j lp_fields FS._a1)(co_members co)=OK(float_offset j,Full).
Proof. eexists;split;[vm_compute;reflexivity|intros j J;do 7(destruct j as[|j];[vm_compute;reflexivity|]);lia]. Qed.
Lemma lp_lvalue:forall original e m loc b p s known j,InitContext original e m loc b p s known->(j<7)%nat->
 PureDenotation.pure_lval FE.ge e m(lp_field j)=Some(b,Ptrofs.add p(Ptrofs.repr(float_offset j)),Full).
Proof.
 intros original e m loc b p s known j C J;destruct lp_geometry as[co[CO OFF]];unfold lp_field;eapply pure_field.
 - eapply Initializer.object_value;[exact(ctx_pointer _ _ _ _ _ _ _ _ C)|exact(ctx_pointer_load _ _ _ _ _ _ _ _ C)].
 - reflexivity.
 - exact CO.
 - apply OFF;exact J.
Qed.
Lemma lp_value:forall original e m loc b p s known j,InitContext original e m loc b p s known->(j<7)%nat->
 PureDenotation.pure_rval FE.ge e m(Evalof(lp_field j)tfloat)=Some(Vsingle(s j)).
Proof.
 intros original e m loc b p s known j C J;eapply pure_read;[reflexivity|eapply lp_lvalue;eauto|].
 cbv[Cexec.do_deref_loc tfloat noattr access_mode type_is_volatile attr_of_type attr_volatile Mem.loadv].
 rewrite(lp_field_pointer m b p s j(ctx_object _ _ _ _ _ _ _ _ C)J);rewrite zle_true.
 - rewrite(lp_load _ _ _ _ (ctx_object _ _ _ _ _ _ _ _ C)j J);reflexivity.
 - destruct(lp_offset _ _ _ _ (ctx_object _ _ _ _ _ _ _ _ C))as[LO HI];change(base p+28<=18446744073709551615)in HI;change(base p+float_offset j+4<=18446744073709551616);unfold float_offset;lia.
Qed.
Lemma local_slot:forall original e m loc b p s known id,InitContext original e m loc b p s known->In id float_ids->
 MathAssign.Slot FE.ge e m(loc id)Ptrofs.zero(Evar id tfloat).
Proof. intros original e m loc b p s known id C ID;split;[reflexivity|];split;[reflexivity|];eapply pure_var;apply(ctx_floats _ _ _ _ _ _ _ _ C);exact ID. Qed.
Lemma lp_slot:forall original e m loc b p s known j,InitContext original e m loc b p s known->(j<7)%nat->
 MathAssign.Slot FE.ge e m b(Ptrofs.add p(Ptrofs.repr(float_offset j)))(lp_field j).
Proof. intros;split;[reflexivity|];split;[reflexivity|];eapply lp_lvalue;eauto. Qed.
Theorem pure_local_assignment:forall original e m loc b p s known id rhs x f k Q,
 InitContext original e m loc b p s known->In id float_ids->simple rhs=true->typeof rhs=tfloat->
 PureDenotation.pure_rval FE.ge e m rhs=Some(Vsingle x)->
 (forall mf,InitContext original e mf loc b p s(put_known known id x)->Total.total FE.ge Q(State f Sskip k e mf))->
 Total.total FE.ge Q(State f(Sdo(Eassign(Evar id tfloat)rhs tfloat))k e m).
Proof.
 intros original e m loc b p s known id rhs x f k Q C ID SI TY VALUE END.
 destruct(local_store _ _ _ _ _ _ _ _ id x C ID)as[mf[ST NEW]].
 apply Control.do_total;eapply atomic_do_prefix_total.
 - cbn[atomic_expr];rewrite SI;reflexivity.
 - eapply MathAssign.erased_assignment;[eapply local_slot;eauto|exact TY|exact VALUE|rewrite Ptrofs.unsigned_zero;change(4<=18446744073709551616);lia|rewrite Ptrofs.unsigned_zero;exact ST].
 - apply END;exact NEW.
Qed.
Theorem pure_field_assignment:forall original e m loc b p s known j rhs x f k Q,
 InitContext original e m loc b p s known->(j<7)%nat->simple rhs=true->typeof rhs=tfloat->
 PureDenotation.pure_rval FE.ge e m rhs=Some(Vsingle x)->
 (forall mf,InitContext original e mf loc b p(put s j x)known->Total.total FE.ge Q(State f Sskip k e mf))->
 Total.total FE.ge Q(State f(Sdo(Eassign(lp_field j)rhs tfloat))k e m).
Proof.
 intros original e m loc b p s known j rhs x f k Q C J SI TY VALUE END.
 destruct(lp_store m b p s j x J(ctx_object _ _ _ _ _ _ _ _ C))as[mf[ST MEM]].
 pose proof(object_store_context _ _ _ _ _ _ _ _ _ _ _ _ _ C ST MEM ltac:(unfold float_offset;cbn[size_chunk];lia))as NEW.
 apply Control.do_total;eapply atomic_do_prefix_total.
 - cbn[atomic_expr lp_field Initializer.lp_object Initializer.lp_pointer];rewrite SI;reflexivity.
 - eapply MathAssign.erased_assignment;[eapply lp_slot;eauto|exact TY|exact VALUE| |].
   + rewrite(lp_field_pointer m b p s j(ctx_object _ _ _ _ _ _ _ _ C)J);destruct(lp_offset _ _ _ _ (ctx_object _ _ _ _ _ _ _ _ C))as[LO HI];change(base p+28<=18446744073709551615)in HI;change(base p+float_offset j+4<=18446744073709551616);unfold float_offset;lia.
   + rewrite(lp_field_pointer m b p s j(ctx_object _ _ _ _ _ _ _ _ C)J);exact ST.
 - apply END;exact NEW.
Qed.
Theorem math_local_assignment:forall original e m loc b p s known id rhs norm x fd args result f k Q,
 InitContext original e m loc b p s known->In id float_ids->MathContext.pending FE.ge e m fd args result rhs norm->
 typeof norm=tfloat->PureDenotation.pure_rval FE.ge e m norm=Some(Vsingle x)->
 (forall base,Total.total FE.ge Q(Returnstate(Vsingle result)base m)->Total.total FE.ge Q(Callstate fd args base m))->
 (forall mf,InitContext original e mf loc b p s(put_known known id x)->Total.total FE.ge Q(State f Sskip k e mf))->
 Total.total FE.ge Q(State f(Sdo(Eassign(Evar id tfloat)rhs tfloat))k e m).
Proof.
 intros original e m loc b p s known id rhs norm x fd args result f k Q C ID PN TY VALUE CALL END.
 destruct(local_store _ _ _ _ _ _ _ _ id x C ID)as[mf[ST NEW]].
 apply Control.do_total;eapply MathAssign.marked_assignment_total with(b:=loc id)(p:=Ptrofs.zero)(fd:=fd)(args:=args)(res:=result)(value:=x)(ms:=mf).
 - exists(Evar id tfloat),rhs,norm;split;[reflexivity|];split;[eapply local_slot;eauto|];exact(conj PN(conj TY VALUE)).
 - rewrite Ptrofs.unsigned_zero;change(4<=18446744073709551616);lia.
 - rewrite Ptrofs.unsigned_zero;exact ST.
 - exact CALL.
 - apply END;exact NEW.
Qed.
Theorem math_field_assignment:forall original e m loc b p s known j rhs norm x fd args result f k Q,
 InitContext original e m loc b p s known->(j<7)%nat->MathContext.pending FE.ge e m fd args result rhs norm->
 typeof norm=tfloat->PureDenotation.pure_rval FE.ge e m norm=Some(Vsingle x)->
 (forall base,Total.total FE.ge Q(Returnstate(Vsingle result)base m)->Total.total FE.ge Q(Callstate fd args base m))->
 (forall mf,InitContext original e mf loc b p(put s j x)known->Total.total FE.ge Q(State f Sskip k e mf))->
 Total.total FE.ge Q(State f(Sdo(Eassign(lp_field j)rhs tfloat))k e m).
Proof.
 intros original e m loc b p s known j rhs norm x fd args result f k Q C J PN TY VALUE CALL END.
 destruct(lp_store m b p s j x J(ctx_object _ _ _ _ _ _ _ _ C))as[mf[ST MEM]].
 pose proof(object_store_context _ _ _ _ _ _ _ _ _ _ _ _ _ C ST MEM ltac:(unfold float_offset;cbn[size_chunk];lia))as NEW.
 apply Control.do_total;eapply MathAssign.marked_assignment_total with(b:=b)(p:=Ptrofs.add p(Ptrofs.repr(float_offset j)))(fd:=fd)(args:=args)(res:=result)(value:=x)(ms:=mf).
 - exists(lp_field j),rhs,norm;split;[reflexivity|];split;[eapply lp_slot;eauto|];exact(conj PN(conj TY VALUE)).
 - rewrite(lp_field_pointer m b p s j(ctx_object _ _ _ _ _ _ _ _ C)J);destruct(lp_offset _ _ _ _ (ctx_object _ _ _ _ _ _ _ _ C))as[LO HI];change(base p+28<=18446744073709551615)in HI;change(base p+float_offset j+4<=18446744073709551616);unfold float_offset;lia.
 - rewrite(lp_field_pointer m b p s j(ctx_object _ _ _ _ _ _ _ _ C)J);exact ST.
 - exact CALL.
 - apply END;exact NEW.
Qed.
