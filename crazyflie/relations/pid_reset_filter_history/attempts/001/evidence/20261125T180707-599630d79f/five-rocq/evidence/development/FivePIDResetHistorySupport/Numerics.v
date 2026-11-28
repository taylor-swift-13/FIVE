From Stdlib Require Import List ZArith Reals Lia Lra FunctionalExtensionality.
From compcert Require Import Integers Floats Values.
From FivePIDSupport Require Import Contract Roundoff.
From FiveLPSupport Require Import Contract.
Require FiveLPRealSupport.Witness.
From FivePIDResetHistorySupport Require Import Contract.
Import ListNotations.
Local Open Scope Z_scope.
Lemma float_bits_injective:forall a b,Float32.to_bits a=Float32.to_bits b->a=b.
Proof. intros a b EQ;rewrite<-(Float32.of_to_bits a),<-(Float32.of_to_bits b);rewrite EQ;reflexivity. Qed.
Lemma zero_is_bounded:forall A,(0<=A)%R->Bounded Float32.zero A.
Proof. intros A A0;split;[exact zero_finite|rewrite zero_real,Rabs_R0;exact A0]. Qed.
Lemma one_real:(real32(f32 1065353216)=1)%R.
Proof. change((8388608*/8388608=1)%R);field. Qed.
Lemma one_is_bounded:forall A,(1<=A)%R->Bounded(f32 1065353216)A.
Proof. intros A A1;split;[vm_compute;reflexivity|rewrite one_real,Rabs_pos_eq;lra]. Qed.
Lemma initial_domain:forall history,P.Domain(initial history)Float32.zero.
Proof. intro history;unfold P.Domain;split;[apply zero_is_bounded;lra|split;[apply zero_is_bounded;lra|split;[apply zero_is_bounded;lra|split]]].
 - intros j J;destruct J as[<-|[<-|[<-|[<-|BAD]]]];try contradiction;first[apply zero_is_bounded;lra|apply one_is_bounded;lra].
 - split;[reflexivity|split;[reflexivity|split;[reflexivity|split]]].
 + intros j J;do 23(destruct j as[|j];[destruct history;vm_compute;reflexivity|]);lia.
 + apply zero_is_bounded;lra. Qed.
Lemma initial_coefficient:forall history j,(j<5)%nat->F.filter_view(initial history)j=FiveLPRealSupport.Witness.seed j.
Proof. intros history j J;do 5(destruct j as[|j];[reflexivity|]);lia. Qed.
Lemma initial_coefficients:forall history,Coefficients(F.filter_view(initial history)).
Proof. intro history;pose proof(proj1(FiveLPRealSupport.Witness.seed_admissible(fun _=>Float32.zero)ltac:(intro k;apply zero_is_bounded;lra)))as CO.
 unfold Coefficients in CO|-*;destruct CO as[A[B[C[D[E FIN]]]]].
 destruct A as[A1 A2];destruct B as[B1 B2];destruct C as[C1 C2];destruct D as[D1 D2];destruct E as[E1 E2];repeat split;try assumption.
 intros j J;rewrite(initial_coefficient history j J);apply FIN;exact J. Qed.
Theorem initial_fdomain:forall history,F.FDomain(initial history)Float32.zero.
Proof. intro history;split;[apply initial_domain|split;[apply initial_coefficients|split]].
 - destruct history;[apply one_is_bounded;lra|apply zero_is_bounded;lra].
 - apply zero_is_bounded;lra. Qed.
Theorem output_exact:forall history,F.filtered_output(initial history)Float32.zero=if history then expected else Float32.zero.
Proof. destruct history;apply float_bits_injective;vm_compute;reflexivity. Qed.
Theorem updated_exact:forall history j,F.filtered_updated(initial history)Float32.zero j=after history j.
Proof. intros history j;destruct history;do 23(destruct j as[|j];[apply float_bits_injective;vm_compute;reflexivity|]);reflexivity. Qed.
Lemma updated_snapshot:forall history,F.filtered_updated(initial history)Float32.zero=after history.
Proof. intro history;apply functional_extensionality;apply updated_exact. Qed.
Lemma zero_word:Float32.to_bits Float32.zero=Int.zero.
Proof. vm_compute;reflexivity. Qed.
Lemma expected_word:Float32.to_bits expected=Int.repr 1049825792.
Proof. vm_compute;reflexivity. Qed.
Lemma expected_nonzero:Float32.zero<>expected.
Proof. intro EQ;apply(f_equal Float32.to_bits)in EQ;vm_compute in EQ;discriminate. Qed.
Print Assumptions initial_fdomain.
Print Assumptions output_exact.
Print Assumptions updated_exact.
