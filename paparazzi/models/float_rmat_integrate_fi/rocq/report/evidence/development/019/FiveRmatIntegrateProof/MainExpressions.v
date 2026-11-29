From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Maps Integers Floats AST Values Memory Events Ctypes Cop Csyntax Csyntaxdefs Csem Cexec Cstrategy.
From PprzTrigRelationSupport Require Import Total PureEval.
From PprzTrigInitSupport Require Import Control.
From FiveGuidanceSoftwareProof Require Import LocalMemory.
From FiveGuidanceAllOrder Require Import AtomicDenotation.
From FiveRmatIntegrateProof Require Import Memory Matrix Rates Locals LocalArray Bind MainState Atomic.
Import ListNotations. Local Open Scope Z_scope.
Module QS:=FiveRmatIntegrate.Source. Module QE:=FiveRmatIntegrate.Execution.
Definition dt_read:=Evalof(Evar QS._dt tfloat)tfloat.
Definition product(neg:bool)(i:nat):=Ebinop Omul(if neg then Eunop Oneg dt_read tfloat else dt_read)(Evalof(rate_field i)tfloat)tfloat.
Definition rhs(i:nat):expr:=match i with
 |0%nat|4%nat|8%nat=>Eval(Vfloat(Float.of_bits(Int64.repr 4607182418800017408)))tdouble
 |1%nat=>product false 2|2%nat=>product true 1|3%nat=>product true 2
 |5%nat=>product false 0|6%nat=>product false 1|_=>product true 0 end.
Lemma binary:forall e m op a b va vb,
 pure_rval QE.ge e m a=Some va->pure_rval QE.ge e m b=Some vb->
 pure_rval QE.ge e m(Ebinop op a b tfloat)=sem_binary_operation QE.ge op va(typeof a)vb(typeof b)m.
Proof. intros;cbn[pure_rval];fold(pure_rval QE.ge e m);rewrite H,H0;reflexivity. Qed.
Lemma product_eval:forall original e sr sw sd exp out rm rp omega wp dt m done neg i,
 Live original e sr sw sd exp out rm rp omega wp dt m done->(i<3)%nat->
 exists x,pure_rval QE.ge e m(product neg i)=Some(Vsingle x).
Proof.
 intros original e sr sw sd exp out rm rp omega wp dt m done neg i L I.
 assert(D:pure_rval QE.ge e m dt_read=Some(Vsingle dt)).
 { eapply LocalMemory.read_scalar_local with(b:=sd)(ch:=Mfloat32);eauto using ml_dtlook,ml_dt;reflexivity. }
 destruct(r_read _ _ _ (ml_rates L)i I)as[x LD].
 assert(R:pure_rval QE.ge e m(Evalof(rate_field i)tfloat)=Some(Vsingle x)).
 { eapply rates_read;eauto using ml_wlook,ml_wptr,r_bound,ml_rates. }

 destruct neg;unfold product.
 - exists(Float32.mul(Float32.neg dt)x).
   rewrite binary with(va:=Vsingle(Float32.neg dt))(vb:=Vsingle x);try exact R;try reflexivity.
   cbn[pure_rval];fold(pure_rval QE.ge e m);rewrite D;reflexivity.
 - exists(Float32.mul dt x).
   rewrite binary with(va:=Vsingle dt)(vb:=Vsingle x);try exact D;try exact R;reflexivity.

Qed.
Lemma rhs_eval:forall original e sr sw sd exp out rm rp omega wp dt m done i,
 Live original e sr sw sd exp out rm rp omega wp dt m done->(i<9)%nat->
 exists v x,pure_rval QE.ge e m(rhs i)=Some v/\sem_cast v(typeof(rhs i))tfloat m=Some(Vsingle x).
Proof.

 intros original e sr sw sd exp out rm rp omega wp dt m done i L I.
 assert(P:forall neg j,(j<3)%nat->exists v x,pure_rval QE.ge e m(product neg j)=Some v/\sem_cast v(typeof(product neg j))tfloat m=Some(Vsingle x)).
 { intros neg j J;destruct(product_eval original e sr sw sd exp out rm rp omega wp dt m done neg j L J)as[x X].
   exists(Vsingle x),x;split;[exact X|reflexivity]. }
 destruct i as[|[|[|[|[|[|[|[|[|i]]]]]]]]];try lia;cbn[rhs].
 all:first[repeat eexists;reflexivity|apply P;lia].
Qed.
Theorem assignment_total:forall original e sr sw sd exp out rm rp omega wp dt m done i Q k,
 Live original e sr sw sd exp out rm rp omega wp dt m done->(i<9)%nat->
 (forall mf,Live original e sr sw sd exp out rm rp omega wp dt mf(i::done)->
 Total.total QE.ge Q(State QS.f_float_rmat_integrate_fi Sskip k e mf))->
 Total.total QE.ge Q(State QS.f_float_rmat_integrate_fi(Sdo(Eassign(local_cell QS._exp_omega_dt i)(rhs i)tfloat))k e m).
Proof.
 intros original e sr sw sd exp out rm rp omega wp dt m done i Q k L I END.
 destruct(rhs_eval _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ L I)as[v[x[RV CAST]]].
 destruct(Mem.valid_access_store m Mfloat32 exp(4*Z.of_nat i)(Vsingle x)(local_matrix_access _ _ _ _ _ _ (ml_locals L)(ml_explook L)i I))as[mf ST].
 pose proof(local_cell_location e m QS._exp_omega_dt exp i (ml_explook L)I)as LV.
 apply Control.do_total;eapply Atomic.atomic_do_prefix_total with(v:=Vsingle x)(mf:=mf).
 - destruct i as[|[|[|[|[|[|[|[|[|i]]]]]]]]];try lia;reflexivity.
 - cbn[atomic_eval typeof];rewrite dec_eq_true.
   change(PureDenotation.pure_lval QE.ge e m(local_cell QS._exp_omega_dt i)=Some(exp,Ptrofs.repr(4*Z.of_nat i),Full))in LV.
   change(PureDenotation.pure_rval QE.ge e m(rhs i)=Some v)in RV.
   rewrite LV,RV;unfold commit.
   change((match sem_cast v(typeof(rhs i))tfloat m with
    |Some vc=>match Cexec.do_assign_loc QE.ge PureDenotation.quiet_world tfloat m exp(Ptrofs.repr(4*Z.of_nat i))Full vc with
    |Some(_,_,mm,vv)=>Some(vv,mm)|None=>None end|None=>None end)=Some(Vsingle x,mf)).
   rewrite CAST.
   cbv[Cexec.do_assign_loc tfloat noattr access_mode type_is_volatile attr_of_type attr_volatile Mem.storev].
   rewrite Ptrofs.unsigned_repr by(change(0<=4*Z.of_nat i<=18446744073709551615);lia).
   rewrite zle_true;[rewrite ST;reflexivity|change(4*Z.of_nat i+4<=18446744073709551616);lia].
 - apply END;eapply live_store;eauto.
Qed.
