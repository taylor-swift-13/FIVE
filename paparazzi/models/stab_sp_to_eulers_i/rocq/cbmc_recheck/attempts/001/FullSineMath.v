From Stdlib Require Import Bool List ZArith Lia.
From compcert Require Import Coqlib Maps Integers Floats AST Values Memory Events Globalenvs Ctypes Ctypesdefs Cop Csyntax Csem.
From PprzTrigRelationSupport Require Import PlainBody BranchPure PureEval.
From StabCbmcAttempt001 Require Import FullMathGuards FullObservations.
Local Open Scope Z_scope.
Lemma full_float_multiply:forall ge e m l r ty f,
 full_math_guarded ge e m l->full_math_guarded ge e m r->branch_rval ge e m l=Some(Vfloat f)->
 full_math_guarded ge e m(Ebinop Omul l r ty).
Proof.
 intros ge e m l r ty f L R EV;cbn[full_math_guarded];split;[exact L|]. split;[exact R|].
 intros v w VL VR;rewrite EV in VL;inversion VL;subst v;destruct w;exact I.
Qed.
Definition full_source_scale:=match PlainBody.pi_expr with Ecast(Ebinop _ _ scale _) _=>scale|_=>Eval Vundef tint end.
Definition full_source_pi_literal:=match PlainBody.pi_expr with Ecast(Ebinop _ literal _ _) _=>literal|_=>Eval Vundef tint end.
Definition full_source_halfpi_literal:=match PlainBody.halfpi_expr with Ecast(Ebinop _ literal _ _) _=>literal|_=>Eval Vundef tint end.
Lemma full_source_scale_math : forall ge e m,full_math_guarded ge e m full_source_scale.
Proof.
 intros ge e m;change(full_math_guarded ge e m(Ebinop Oshl(Eval(Vint(Int.repr 1))tint)(Eval(Vint(Int.repr 12))tint)tint)).
 eapply full_math_binop;[exact I|exact I|reflexivity|reflexivity|].
 change(0<=1 /\0<=12<32 /\signed32(1*2^12));unfold signed32;cbn;lia.
Qed.
Lemma full_pi_math : forall ge e m,full_math_guarded ge e m PlainBody.pi_expr.
Proof.
 intros ge e m;change(full_math_guarded ge e m(Ebinop Omul full_source_pi_literal full_source_scale(Tfloat F64 noattr))).
 eapply full_float_multiply;[exact I|apply full_source_scale_math|reflexivity].
Qed.
Lemma full_halfpi_math : forall ge e m,full_math_guarded ge e m PlainBody.halfpi_expr.
Proof.
 intros ge e m;change(full_math_guarded ge e m(Ebinop Omul full_source_halfpi_literal full_source_scale(Tfloat F64 noattr))).
 eapply full_float_multiply;[exact I|apply full_source_scale_math|reflexivity].
Qed.
Lemma full_negative_pi_math : forall ge e m,
 full_math_guarded ge e m(Eunop Oneg PlainBody.pi_expr tint) /\
 branch_rval ge e m(Eunop Oneg PlainBody.pi_expr tint)=Some(Vint(Int.repr(-12867))).
Proof.
 intros ge e m;split.
 - eapply full_math_unop;[apply full_pi_math|exact(PlainBody.pi_expr_value ge e m)|]. change(signed32(-12867));unfold signed32;lia.
 - change(match branch_rval ge e m PlainBody.pi_expr with Some v=>sem_unary_operation Oneg v tint m|_=>None end=Some(Vint(Int.repr(-12867)))).
   change(match pure_rval ge e m PlainBody.pi_expr with Some v=>sem_unary_operation Oneg v tint m|_=>None end=Some(Vint(Int.repr(-12867)))).
   rewrite PlainBody.pi_expr_value;reflexivity.
Qed.
Lemma full_negative_halfpi_math : forall ge e m,
 full_math_guarded ge e m(Eunop Oneg PlainBody.halfpi_expr tint) /\
 branch_rval ge e m(Eunop Oneg PlainBody.halfpi_expr tint)=Some(Vint(Int.repr(-6433))).
Proof.
 intros ge e m;split.
 - eapply full_math_unop;[apply full_halfpi_math|exact(PlainBody.halfpi_expr_value ge e m)|]. change(signed32(-6433));unfold signed32;lia.
 - change(match branch_rval ge e m PlainBody.halfpi_expr with Some v=>sem_unary_operation Oneg v tint m|_=>None end=Some(Vint(Int.repr(-6433)))).
   change(match pure_rval ge e m PlainBody.halfpi_expr with Some v=>sem_unary_operation Oneg v tint m|_=>None end=Some(Vint(Int.repr(-6433)))).
   rewrite PlainBody.halfpi_expr_value;reflexivity.
Qed.
Theorem full_sine_front_math_guards : forall ge local m a,
 -12867<=Int.signed a<=12867 ->Mem.load Mint32 m local 0=Some(Vint a)->
 full_math_guarded ge(angle_env local)m upper_guard /\full_math_guarded ge(angle_env local)m lower_guard /\
 full_math_guarded ge(angle_env local)m fold_guard /\full_math_guarded ge(angle_env local)m fold_negative_guard /\
 full_math_guarded ge(angle_env local)m rhs_positive /\full_math_guarded ge(angle_env local)m rhs_negative.
Proof.
 intros ge local m a RANGE LOAD.
 assert(READ:branch_rval ge(angle_env local)m read_angle=Some(Vint a))by(exact(angle_read ge local m a LOAD)).
 assert(UP:full_math_guarded ge(angle_env local)m upper_guard).
 { change(full_math_guarded ge(angle_env local)m(Ebinop Ogt read_angle pi_expr tint)).
   eapply full_math_binop;[exact I|apply full_pi_math|exact READ|exact(pi_expr_value ge(angle_env local)m)|exact I]. }
 assert(LOW:full_math_guarded ge(angle_env local)m lower_guard).
 { change(full_math_guarded ge(angle_env local)m(Ebinop Olt read_angle(Eunop Oneg pi_expr tint)tint)).
   eapply full_math_binop;[exact I|apply(proj1(full_negative_pi_math ge(angle_env local)m))|exact READ|apply(proj2(full_negative_pi_math ge(angle_env local)m))|exact I]. }
 assert(FOLD:full_math_guarded ge(angle_env local)m fold_guard).
 { change(full_math_guarded ge(angle_env local)m(Ebinop Ogt read_angle halfpi_expr tint)).
   eapply full_math_binop;[exact I|apply full_halfpi_math|exact READ|exact(halfpi_expr_value ge(angle_env local)m)|exact I]. }
 assert(NEG:full_math_guarded ge(angle_env local)m fold_negative_guard).
 { change(full_math_guarded ge(angle_env local)m(Ebinop Olt read_angle(Eunop Oneg halfpi_expr tint)tint)).
   eapply full_math_binop;[exact I|apply(proj1(full_negative_halfpi_math ge(angle_env local)m))|exact READ|apply(proj2(full_negative_halfpi_math ge(angle_env local)m))|exact I]. }
 assert(POSR:full_math_guarded ge(angle_env local)m rhs_positive).
 { change(full_math_guarded ge(angle_env local)m(Ebinop Osub pi_expr read_angle tint)).
   eapply full_math_binop;[apply full_pi_math|exact I|exact(pi_expr_value ge(angle_env local)m)|exact READ|].
   change(signed32(12867-Int.signed a));unfold signed32;lia. }
 assert(NEGR:full_math_guarded ge(angle_env local)m rhs_negative).
 { change(full_math_guarded ge(angle_env local)m(Ebinop Osub(Eunop Oneg pi_expr tint)read_angle tint)).
   eapply full_math_binop;[apply(proj1(full_negative_pi_math ge(angle_env local)m))|exact I|apply(proj2(full_negative_pi_math ge(angle_env local)m))|exact READ|].
   change(signed32(-12867-Int.signed a));unfold signed32;lia. }
 repeat first[assumption|split].
Qed.
Print Assumptions full_sine_front_math_guards.

Lemma full_load_signed16_range:forall m b ofs x,Mem.load Mint16signed m b ofs=Some(Vint x)-> -32768<=Int.signed x<=32767.
Proof.
 intros m b ofs x LOAD;pose proof(@Mem.load_cast m Mint16signed b ofs(Vint x)LOAD)as CAST.
 change(Vint x=Vint(Int.sign_ext 16 x))in CAST;injection CAST as EQ.
 rewrite EQ;pose proof(Int.sign_ext_range 16 x ltac:(change(0<16<32);lia))as B.
 change(-32768<=Int.signed(Int.sign_ext 16 x)<32768)in B;lia.
Qed.
Lemma full_array_read_math:forall(ge:Csem.genv)local m table idx word,
 Genv.find_symbol ge PprzTrigPlain.Source._pprz_trig_int=Some table ->
 full_math_guarded ge(angle_env local)m idx ->branch_rval ge(angle_env local)m idx=Some(Vint word) ->
 full_math_guarded ge(angle_env local)m(array_read idx).
Proof.
 intros ge local m table idx word SYMBOL MG EV.
 change(full_math_guarded ge(angle_env local)m(Ebinop Oadd table_expr idx(Tpointer tshort noattr))).
 eapply full_math_binop;[exact I|exact MG|exact(table_address ge local m table SYMBOL)|exact EV|exact I].
Qed.
Lemma full_lookup_math_positive:forall(ge:Csem.genv)local m table a,
 Genv.find_symbol ge PprzTrigPlain.Source._pprz_trig_int=Some table ->Mem.load Mint32 m local 0=Some(Vint a) ->
 full_math_guarded ge(angle_env local)m lookup_expr.
Proof. intros;change(full_math_guarded ge(angle_env local)m(array_read read_angle));eapply full_array_read_math;[exact H|exact I|exact(angle_read ge local m a H0)]. Qed.
Lemma full_lookup_math_negative:forall(ge:Csem.genv)local m table a v,
 -6433<=Int.signed a<0 ->Mem.load Mint32 m local 0=Some(Vint a) ->
 Genv.find_symbol ge PprzTrigPlain.Source._pprz_trig_int=Some table ->
 Mem.load Mint16signed m table(2* -Int.signed a)=Some(Vint v) ->
 full_math_guarded ge(angle_env local)m lookup_negative_expr.
Proof.
 intros ge local m table a v RANGE LOAD SYMBOL TABLE.
 assert(IDX:branch_rval ge(angle_env local)m(Eunop Oneg read_angle tint)=Some(Vint(Int.neg a))).
 { change(match pure_rval ge(angle_env local)m read_angle with Some w=>sem_unary_operation Oneg w tint m|_=>None end=Some(Vint(Int.neg a)));rewrite(angle_read ge local m a LOAD);reflexivity. }
 assert(IMG:full_math_guarded ge(angle_env local)m(Eunop Oneg read_angle tint)).
 { eapply full_math_unop;[exact I|exact(angle_read ge local m a LOAD)|]. change(signed32(-Int.signed a));unfold signed32;lia. }
 assert(ARR:branch_rval ge(angle_env local)m(array_read(Eunop Oneg read_angle tint))=Some(Vint v)).
 { change(pure_rval ge(angle_env local)m(array_read(Eunop Oneg read_angle tint))=Some(Vint v)).
   eapply lookup_index_value with(a:=Int.neg a)(table:=table);try reflexivity;try exact IDX;try exact SYMBOL.
   - rewrite neg_signed_small by lia;lia.
   - rewrite neg_signed_small by lia;exact TABLE. }
 pose proof(full_load_signed16_range m table(2* -Int.signed a)v TABLE)as VBOUND.
 change(full_math_guarded ge(angle_env local)m(Eunop Oneg(array_read(Eunop Oneg read_angle tint))tint)).
 eapply full_math_unop;[eapply full_array_read_math;eauto|exact ARR|].
 change(signed32(-Int.signed v));unfold signed32 in *;lia.
Qed.

Print Assumptions full_lookup_math_negative.
