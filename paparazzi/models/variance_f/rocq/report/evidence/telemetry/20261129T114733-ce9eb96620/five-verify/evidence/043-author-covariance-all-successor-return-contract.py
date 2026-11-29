from pathlib import Path
d=Path('paparazzi/models/variance_f/rocq/support')
(d/'Covariance.v').write_text(r'''From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Maps Integers Floats AST Values Memory Events Ctypes Cop Csyntax Csyntaxdefs Csem Cexec Cstrategy.
From FiveGuidanceAllOrder Require Import PureDenotation.
From PprzTrigRelationSupport Require Import Total.
From PprzTrigInitSupport Require Import Control.
From FiveVarianceProof Require Import Domain Memory Syntax Expr Steps Loop.
Import ListNotations. Local Open Scope Z_scope.
Lemma initialize:forall old b p,
 exists e ma m,
 do_alloc_variables QE.ge empty_env old DS=(e,ma)/\
 sem_bind_parameters QE.ge Control.quiet e ma(fn_params F)[Vptr b p;Vptr b p;Vint(Int.repr N)]=Some m/\
 Context old e m DS(arho(Params b p)(PTree.empty val))/\Lookups e.
Proof.
 intros old b p;destruct(allocate DS old ltac:(vm_compute;repeat constructor;cbn;intuition congruence))as[e[ma[AL[C ENV]]]].
 assert(G:Good e(Params b p)).
 { intros id ty ch v IN;destruct IN as[EQ|[EQ|[EQ|BAD]]];try contradiction;inversion EQ;subst;
   repeat split;try reflexivity;apply ENV;vm_compute;intuition congruence. }
 destruct(bind_args(Params b p)old e ma DS(PTree.empty val)C G)as[m[BIND CT]].
 exists e,ma,m;split;[exact AL|];split;[apply sem_bind_parameters_complete;exact BIND|];split;[exact CT|exact ENV].
Qed.
Lemma zero_test:forall old e m b p,
 Context old e m DS(arho(Params b p)(PTree.empty val))->Lookups e->
 pure_rval QE.ge e m Test0=Some(Val.of_bool false).
Proof.
 intros old e m b p C ENV.
 destruct(ENV QS._n_elements tuint ltac:(vm_compute;intuition congruence))as[slot LOOK].
 assert(RN:pure_rval QE.ge e m NN=Some(Vint(Int.repr N))).
 { eapply read_context;[exact C|exact LOOK|reflexivity|reflexivity|reflexivity]. }
 unfold Test0,Lit;change((match pure_rval QE.ge e m NN with Some v=>sem_binary_operation QE.ge Oeq v tuint(Vint(Int.repr 0))tint m|None=>None end)=Some(Val.of_bool false)).
 rewrite RN;reflexivity.
Qed.
Lemma binary_read:forall e m op a b ty va vb,
 pure_rval QE.ge e m a=Some va->pure_rval QE.ge e m b=Some vb->
 pure_rval QE.ge e m(Ebinop op a b ty)=sem_binary_operation QE.ge op va(typeof a)vb(typeof b)m.
Proof.
 intros;change((match pure_rval QE.ge e m a,pure_rval QE.ge e m b with Some v,Some w=>sem_binary_operation QE.ge op v(typeof a)w(typeof b)m|_,_=>None end)=sem_binary_operation QE.ge op va(typeof a)vb(typeof b)m).
 rewrite H,H0;reflexivity.
Qed.
Lemma return_read:forall old e m b p,
 Context old e m DS(rho b p N)->Lookups e->
 pure_rval QE.ge e m Ret=Some(Vsingle ActualResult).
Proof.
 intros old e m b p C ENV.
 assert(RN:pure_rval QE.ge e m NN=Some(Vint(Int.repr N)))by(unfold NN;known).
 assert(X:pure_rval QE.ge e m(Sum QS._sumX)=Some(Vsingle Float32.zero))by(unfold Sum;known).
 assert(Y:pure_rval QE.ge e m(Sum QS._sumY)=Some(Vsingle Float32.zero))by(unfold Sum;known).
 assert(XY:pure_rval QE.ge e m(Sum QS._sumXY)=Some(Vsingle Float32.zero))by(unfold Sum;known).
 assert(D1:pure_rval QE.ge e m(Ebinop Odiv(Sum QS._sumXY)NN tfloat)=Some(Vsingle(Float32.div Float32.zero(Float32.of_intu(Int.repr N))))).
 { rewrite(binary_read _ _ _ _ _ _ _ _ XY RN);reflexivity. }
 assert(M1:pure_rval QE.ge e m(Ebinop Omul(Sum QS._sumX)(Sum QS._sumY)tfloat)=Some(Vsingle(Float32.mul Float32.zero Float32.zero))).
 { rewrite(binary_read _ _ _ _ _ _ _ _ X Y);reflexivity. }
 assert(M2:pure_rval QE.ge e m(Ebinop Omul NN NN tuint)=Some(Vint(Int.mul(Int.repr N)(Int.repr N)))).
 { rewrite(binary_read _ _ _ _ _ _ _ _ RN RN);reflexivity. }
 assert(D2:pure_rval QE.ge e m(Ebinop Odiv(Ebinop Omul(Sum QS._sumX)(Sum QS._sumY)tfloat)(Ebinop Omul NN NN tuint)tfloat)=
 Some(Vsingle(Float32.div(Float32.mul Float32.zero Float32.zero)(Float32.of_intu(Int.mul(Int.repr N)(Int.repr N)))))).
 { rewrite(binary_read _ _ _ _ _ _ _ _ M1 M2);reflexivity. }
 unfold Ret;rewrite(binary_read _ _ _ _ _ _ _ _ D1 D2);reflexivity.
Qed.
Lemma call_cont_id:forall k,is_call_cont k->call_cont k=k.
Proof. destruct k;cbn;intros;try contradiction;reflexivity. Qed.
Theorem body_total:forall old e m b p,
 Context old e m DS(arho(Params b p)(PTree.empty val))->Lookups e->ZeroArray(Vptr b p)old->
 forall Q base,is_call_cont base->
 (forall mf,Frame old mf->Total.total QE.ge Q(Returnstate(Vsingle ActualResult)base mf))->
 Total.total QE.ge Q(State F(fn_body F)base e m).
Proof.
 intros old e m b p C ENV ZA Q base BASE END;rewrite body_shape;apply Control.sequence_total.
 eapply Control.if_pure_total with(v:=Val.of_bool false)(choice:=false).
 - reflexivity.
 - eapply zero_test;eauto.
 - reflexivity.
 - apply Control.skip_sequence_total;apply Control.sequence_total.
   eapply init_sum_total;[exact C|exact ENV|unfold sums;cbn;intuition congruence|].
   intros m1 C1;apply Control.skip_sequence_total;apply Control.sequence_total.
   eapply init_sum_total;[exact C1|exact ENV|unfold sums;cbn;intuition congruence|].
   intros m2 C2;apply Control.skip_sequence_total;apply Control.sequence_total.
   eapply init_sum_total;[exact C2|exact ENV|unfold sums;cbn;intuition congruence|].
   intros m3 C3;apply Control.skip_sequence_total;apply Control.sequence_total.
   eapply loop_total;[exact C3|exact ENV|exact ZA|].
   intros mr CR;apply Control.skip_sequence_total.
   destruct(finish_frame _ _ _ _ _ CR)as[mf[FREE FR]].
   eapply Control.return_pure_total with(v:=Vsingle ActualResult)(res:=Vsingle ActualResult)(mf:=mf).
   + reflexivity.
   + eapply return_read;eauto.
   + reflexivity.
   + exact FREE.
   + rewrite(call_cont_id base BASE);apply END;exact FR.
Qed.
Theorem covariance_total:forall old b p,
 ZeroArray(Vptr b p)old->forall Q base,is_call_cont base->
 (forall mf,Frame old mf->Total.total QE.ge Q(Returnstate(Vsingle ActualResult)base mf))->
 Total.total QE.ge Q(Callstate(Internal F)[Vptr b p;Vptr b p;Vint(Int.repr N)]base old).
Proof.
 intros old b p ZA Q base BASE END.
 destruct(initialize old b p)as[e[ma[m[AL[BIND[C ENV]]]]]].
 eapply Control.internal_function_total with(e:=e)(m1:=ma)(m2:=m).
 - vm_compute;repeat constructor;cbn;intuition congruence.
 - exact AL.
 - exact BIND.
 - eapply body_total;[exact C|exact ENV|exact ZA|exact BASE|exact END].
Qed.
Print Assumptions covariance_total.
''')
print('Typed parameter allocation, source-exact final expression and covariance call contract authored.')
