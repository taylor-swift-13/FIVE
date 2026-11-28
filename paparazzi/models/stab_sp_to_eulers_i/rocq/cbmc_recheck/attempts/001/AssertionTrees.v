From Stdlib Require Import List ZArith Lia Bool.
From compcert Require Import Coqlib Errors Maps AST Integers Values Memory Events Globalenvs Ctypes Cop Csyntax Csyntaxdefs Csem Cexec Cstrategy Smallstep.
From PprzTrigRelationSupport Require Import PlainCore PureEval PureProgress Total.
From PidTotalTiltSupport Require Import AttitudeEntry.
From StabCbmcAttempt001 Require Import ObserverExpressions RecheckArithmetic ByteCopy BoolTree.
Import ListNotations.
Open Scope Z_scope.
Local Opaque X.ge P.prog.
Definition lower_test(a:expr):expr:=Ebinop Oge a(Eunop Oneg(Eval(Vint(Int.repr 2858))tint)tint)tint.
Definition upper_test(a:expr):expr:=Ebinop Ole a(Eval(Vint(Int.repr 2858))tint)tint.
Lemma original_assertion_4_shape:original_assertion_expr 4=Eseqand(lower_test(euler_read H._output H._phi))(upper_test(euler_read H._output H._phi))tint.
Proof. reflexivity. Qed.
Lemma original_assertion_5_shape:original_assertion_expr 5=Eseqand(lower_test(euler_read H._output H._theta))(upper_test(euler_read H._output H._theta))tint.
Proof. reflexivity. Qed.
Lemma lower_cmp_true z :command_bound z->Int.cmp Cge(Int.repr z)(Int.neg(Int.repr 2858))=true.
Proof.
 intros B;rewrite Int.neg_repr;unfold Int.cmp,Int.lt.
 rewrite(Int.signed_repr z)by(apply bounded_i32;exact B).
 change(negb(if zlt z(-2858)then true else false)=true).
 rewrite zlt_false;[reflexivity|unfold command_bound in B;lia].
Qed.
Lemma upper_cmp_true z :command_bound z->Int.cmp Cle(Int.repr z)(Int.repr 2858)=true.
Proof.
 intros B;unfold Int.cmp,Int.lt.
 rewrite(Int.signed_repr z)by(apply bounded_i32;exact B).
 change(negb(if zlt 2858 z then true else false)=true).
 rewrite zlt_false;[reflexivity|unfold command_bound in B;lia].
Qed.
Lemma bounded_tree e m a z :simple a=true->typeof a=tint->pure_rval X.ge e m a=Some(Vint(Int.repr z))->command_bound z->
 TrueTree X.ge e m(Eseqand(lower_test a)(upper_test a)tint).
Proof.
 intros SA TY EV B;apply tree_and;apply tree_pure;try(unfold lower_test,upper_test;cbn[simple];rewrite SA;reflexivity);try reflexivity.
 - unfold lower_test;eapply pure_binary_value with(va:=Vint(Int.repr z))(vb:=Vint(Int.neg(Int.repr 2858)));[exact EV|reflexivity|].
   rewrite TY;change(Some(Val.of_bool(Int.cmp Cge(Int.repr z)(Int.neg(Int.repr 2858))))=Some(Vint Int.one)).
   rewrite lower_cmp_true by exact B;reflexivity.
 - unfold upper_test;eapply pure_binary_value with(va:=Vint(Int.repr z))(vb:=Vint(Int.repr 2858));[exact EV|reflexivity|].
   rewrite TY;change(Some(Val.of_bool(Int.cmp Cle(Int.repr z)(Int.repr 2858)))=Some(Vint Int.one)).
   rewrite upper_cmp_true by exact B;reflexivity.
Qed.
Theorem assertion_4_tree e m bo y:e!H._output=Some(bo,eu_ty)->Mem.load Mint32 m bo 0=Some(Vint(roll_bits y))->command_bound y->
 TrueTree X.ge e m(original_assertion_expr 4).
Proof.
 intros LOOK LOAD B;rewrite original_assertion_4_shape.
 apply bounded_tree with(z:=roll_z y);try reflexivity;[|apply roll_bounded;exact B].
 rewrite <-roll_bits_exact by exact B;eapply euler_phi_value;eauto.
Qed.
Theorem assertion_5_tree e m bo x:e!H._output=Some(bo,eu_ty)->Mem.load Mint32 m bo 4=Some(Vint(pitch_bits x))->command_bound x->
 TrueTree X.ge e m(original_assertion_expr 5).
Proof.
 intros LOOK LOAD B;rewrite original_assertion_5_shape.
 apply bounded_tree with(z:=pitch_z x);try reflexivity;[|apply pitch_bounded;exact B].
 rewrite <-pitch_bits_exact by exact B;eapply euler_theta_value;eauto.
Qed.
Lemma int_equality_tree e m a b va: simple a=true->simple b=true->typeof a=tint->typeof b=tint->
 pure_rval X.ge e m a=Some(Vint va)->pure_rval X.ge e m b=Some(Vint va)->TrueTree X.ge e m(Ebinop Oeq a b tint).
Proof.
 intros SA SB TA TB A B;apply tree_pure;try(cbn[simple];rewrite SA,SB;reflexivity);try reflexivity.
 eapply pure_binary_value with(va:=Vint va)(vb:=Vint va);[exact A|exact B|].
 rewrite TA,TB;change(Some(Val.of_bool(Int.eq va va))=Some(Vint Int.one));rewrite Int.eq_true;reflexivity.
Qed.
Definition actual_phi_test:=Ebinop Oeq(euler_read H._actual H._phi)(Eval(Vint(Int.repr 2857))tint)tint.
Definition actual_theta_test:=Ebinop Oeq(euler_read H._actual H._theta)(Eunop Oneg(Eval(Vint(Int.repr 2858))tint)tint)tint.
Definition actual_psi_test:=Ebinop Oeq(euler_read H._actual H._psi)(Eval(Vint Int.zero)tint)tint.
Lemma original_assertion_8_shape:original_assertion_expr 8=Eseqand(Eseqand actual_phi_test actual_theta_test tint)actual_psi_test tint.
Proof. reflexivity. Qed.
Theorem assertion_8_tree e m ba :e!H._actual=Some(ba,eu_ty)->
 Mem.load Mint32 m ba 0=Some(Vint(Int.repr 2857))->Mem.load Mint32 m ba 4=Some(Vint(Int.repr(-2858)))->Mem.load Mint32 m ba 8=Some(Vint Int.zero)->
 TrueTree X.ge e m(original_assertion_expr 8).
Proof.
 intros LOOK PH TH PS;rewrite original_assertion_8_shape;apply tree_and;[apply tree_and|].
 - unfold actual_phi_test;eapply int_equality_tree with(va:=Int.repr 2857);try reflexivity;eapply euler_phi_value;eauto.
 - unfold actual_theta_test;eapply int_equality_tree with(va:=Int.repr(-2858));try reflexivity;eapply euler_theta_value;eauto.
 - unfold actual_psi_test;eapply int_equality_tree with(va:=Int.zero);try reflexivity;eapply euler_psi_value;eauto.
Qed.

Definition word_read(n:Z):expr:=Evalof(Ederef(Ebinop Oadd(Evalof(Evar H._words(tarray tuint 3))(tarray tuint 3))(Eval(Vint(Int.repr n))tint)(tptr tuint))tuint)tuint.
Lemma word_read_value e m bw n v:e!H._words=Some(bw,tarray tuint 3)->(n=0\/n=1\/n=2)->Mem.load Mint32 m bw(4*n)=Some v->
 pure_rval X.ge e m(word_read n)=Some v.
Proof.
 intros LOOK CHOICE LOAD;destruct CHOICE as[N|[N|N]];subst n.
 all:cbn[pure_rval pure_lval word_read];rewrite dec_eq_true,LOOK,dec_eq_true.
 all:cbv beta iota zeta delta[Cexec.do_deref_loc tuint tarray access_mode type_is_volatile attr_of_type attr_volatile noattr].
 all:cbv beta iota zeta delta[sem_binary_operation sem_add classify_add sizeof sem_add_ptr_int].
 all:first[change(match Cexec.do_deref_loc X.ge PureEval.quiet_world tuint m bw(Ptrofs.repr 0)Full with Some(_,_,v)=>Some v|None=>None end=Some v)|change(match Cexec.do_deref_loc X.ge PureEval.quiet_world tuint m bw(Ptrofs.repr 4)Full with Some(_,_,v)=>Some v|None=>None end=Some v)|change(match Cexec.do_deref_loc X.ge PureEval.quiet_world tuint m bw(Ptrofs.repr 8)Full with Some(_,_,v)=>Some v|None=>None end=Some v)].
 all:cbv beta iota zeta delta[Cexec.do_deref_loc tuint access_mode type_is_volatile attr_of_type attr_volatile noattr].
 all:unfold Mem.loadv;rewrite zle_true by(vm_compute;discriminate).
 all:cbn in LOAD|-*.
 all:rewrite Ptrofs.unsigned_repr by(vm_compute;split;discriminate).
 all:rewrite LOAD;reflexivity.
Qed.
Definition word_test(n expected:Z):expr:=Ebinop Oeq(word_read n)(Eval(Vint(Int.repr expected))tuint)tint.
Lemma original_assertion_9_shape:original_assertion_expr 9=Eseqand(Eseqand(word_test 0 2857)(word_test 1(-2858))tint)(word_test 2 0)tint.
Proof. reflexivity. Qed.
Lemma unsigned_word_tree e m bw n v:e!H._words=Some(bw,tarray tuint 3)->(n=0\/n=1\/n=2)->Mem.load Mint32 m bw(4*n)=Some(Vint(Int.repr v))->
 TrueTree X.ge e m(word_test n v).
Proof.
 intros LOOK N LOAD;apply tree_pure;try reflexivity.
 unfold word_test;eapply pure_binary_value with(va:=Vint(Int.repr v))(vb:=Vint(Int.repr v));[eapply word_read_value;eauto|reflexivity|].
 change(Some(Val.of_bool(Int.eq(Int.repr v)(Int.repr v)))=Some(Vint Int.one));rewrite Int.eq_true;reflexivity.
Qed.
Theorem assertion_9_tree e m bw:e!H._words=Some(bw,tarray tuint 3)->Mem.loadbytes m bw 0 12=Some witness_bytes->
 TrueTree X.ge e m(original_assertion_expr 9).
Proof.
 intros LOOK BYTES;destruct(witness_word_loads m bw BYTES)as[A[B C]].
 rewrite original_assertion_9_shape;apply tree_and;[apply tree_and|];apply unsigned_word_tree with(bw:=bw);try exact LOOK;try tauto;try exact A;try exact B;try exact C.
 replace(Int.repr(-2858))with(Int.repr 4294964438).
 - exact B.
 - change(Int.repr(Int.unsigned(Int.repr(-2858)))=Int.repr(-2858));apply Int.repr_unsigned.
Qed.
Print Assumptions assertion_4_tree.
Print Assumptions assertion_5_tree.
Print Assumptions assertion_8_tree.
Print Assumptions assertion_9_tree.
