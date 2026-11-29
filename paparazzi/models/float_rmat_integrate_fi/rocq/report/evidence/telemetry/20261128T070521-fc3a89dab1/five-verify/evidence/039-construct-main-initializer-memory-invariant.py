
from pathlib import Path
d=Path('paparazzi/models/float_rmat_integrate_fi/rocq/support')
s=r"""From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Maps Integers Floats AST Values Memory Events Ctypes Cop Csyntax Csyntaxdefs Csem Cexec.
From FiveRmatIntegrateProof Require Import Memory Matrix Rates Locals LocalArray Bind.
Import ListNotations. Local Open Scope Z_scope.
Module QS:=FiveRmatIntegrate.Source. Module QE:=FiveRmatIntegrate.Execution.
Record Live(original:mem)(e:env)(sr sw sd exp out rm:block)(rp:ptrofs)(omega:block)(wp:ptrofs)(dt:float32)(m:mem)(done:list nat):Prop:={
 ml_locals:Locals original e m Bind.Main.ds;
 ml_rmlook:e!QS._rm=Some(sr,mptr);
 ml_wlook:e!QS._omega=Some(sw,rptr);
 ml_dtlook:e!QS._dt=Some(sd,tfloat);
 ml_explook:e!QS._exp_omega_dt=Some(exp,mtype);
 ml_outlook:e!QS._R_tdt=Some(out,mtype);
 ml_rmptr:Mem.load Mint64 m sr 0=Some(Vptr rm rp);
 ml_wptr:Mem.load Mint64 m sw 0=Some(Vptr omega wp);
 ml_dt:Mem.load Mfloat32 m sd 0=Some(Vsingle dt);
 ml_matrix:MMemory m rm rp;
 ml_rates:RMemory m omega wp;
 ml_write:forall i,(i<9)%nat->Mem.valid_access m Mfloat32 rm(offset rp i)Writable;
 ml_done:forall i,In i done->exists x,Mem.load Mfloat32 m exp(4*Z.of_nat i)=Some(Vsingle x);
 ml_frame:Frame original m;
 ml_old:Mem.valid_block original rm
}.
"""
fields=['locals','rmlook','wlook','dtlook','explook','outlook','rmptr','wptr','dt','matrix','rates','write','done','frame','old']
for f in fields:s+='Arguments ml_'+f+' {original e sr sw sd exp out rm rp omega wp dt m done}.\n'
s+=r"""
Lemma distinct_local:forall original e m id1 id2 b1 b2 t1 t2,
 Locals original e m Bind.Main.ds->id1<>id2->
 e!id1=Some(b1,t1)->e!id2=Some(b2,t2)->b1<>b2.
Proof. intros original e m id1 id2 b1 b2 t1 t2 L NE A B EQ;subst b2;apply NE;eapply loc_sep;eauto. Qed.
Lemma live_store:forall original e sr sw sd exp out rm rp omega wp dt m mf done i x,
 Live original e sr sw sd exp out rm rp omega wp dt m done->(i<9)%nat->
 Mem.store Mfloat32 m exp(4*Z.of_nat i)(Vsingle x)=Some mf->
 Live original e sr sw sd exp out rm rp omega wp dt mf(i::done).
Proof.
 intros original e sr sw sd exp out rm rp omega wp dt m mf done i x L I ST.
 assert(FRESH:~Mem.valid_block original exp).
 { intro VB;exact(loc_fresh _ _ _ _ (ml_locals L)exp VB QS._exp_omega_dt mtype(ml_explook L)). }
 assert(FM:Frame original mf)by(eapply frame_fresh_store;[exact(ml_frame L)|exact FRESH|exact ST]).
 assert(Fstep:forall ch b z, b<>exp->Mem.load ch mf b z=Mem.load ch m b z).
 { intros;erewrite Mem.load_store_other;[reflexivity|exact ST|left;exact H]. }
 constructor;try solve[exact(ml_rmlook L)|exact(ml_wlook L)|exact(ml_dtlook L)|exact(ml_explook L)|exact(ml_outlook L)|exact(ml_old L)].
 - eapply locals_store;eauto using ml_locals.
 - rewrite Fstep;[exact(ml_rmptr L)|eapply distinct_local;[exact(ml_locals L)| |exact(ml_rmlook L)|exact(ml_explook L)];vm_compute;discriminate].
 - rewrite Fstep;[exact(ml_wptr L)|eapply distinct_local;[exact(ml_locals L)| |exact(ml_wlook L)|exact(ml_explook L)];vm_compute;discriminate].
 - rewrite Fstep;[exact(ml_dt L)|eapply distinct_local;[exact(ml_locals L)| |exact(ml_dtlook L)|exact(ml_explook L)];vm_compute;discriminate].
 - eapply m_after_frame;[|exact(ml_matrix L)]. constructor.
   + intros;eapply Mem.store_valid_access_1;eauto.
   + intros;apply Fstep;intro EQ;subst b;apply FRESH;eapply access_valid;eauto.
 - eapply r_after_frame;[|exact(ml_rates L)]. constructor.
   + intros;eapply Mem.store_valid_access_1;eauto.
   + intros;apply Fstep;intro EQ;subst b;apply FRESH;eapply access_valid;eauto.
 - intros j J;eapply Mem.store_valid_access_1;[exact ST|exact(ml_write L j J)].
 - intros j[EQ|IN];[subst j;exists x;erewrite Mem.load_store_same by exact ST;reflexivity|].
   destruct(Nat.eq_dec j i)as[EQ|NE];[subst j;exists x;erewrite Mem.load_store_same by exact ST;reflexivity|].
   destruct(ml_done L j IN)as[y LD];exists y;erewrite Mem.load_store_other;[exact LD|exact ST|right].
   cbn[size_chunk];lia.
 - exact FM.
Qed.
Theorem initialize:forall original rm rp omega wp dt,
 MMemory original rm rp->RMemory original omega wp->
 (forall i,(i<9)%nat->Mem.valid_access original Mfloat32 rm(offset rp i)Writable)->
 exists e ma m sr sw sd exp out,
 do_alloc_variables QE.ge empty_env original Bind.Main.ds=(e,ma)/\
 sem_bind_parameters QE.ge PprzTrigInitSupport.Control.quiet e ma(fn_params QS.f_float_rmat_integrate_fi)[Vptr rm rp;Vptr omega wp;Vsingle dt]=Some m/\
 Live original e sr sw sd exp out rm rp omega wp dt m[].
Proof.
 intros original rm rp omega wp dt MM RM WRITE.
 destruct(Bind.Main.initialize original rm rp omega wp dt)as[e[ma[m[sr[sw[sd[AL[BIND[L[F[ALL[LR[LW[LD[PR[PW PD]]]]]]]]]]]]]]]].
 destruct(ALL QS._exp_omega_dt mtype ltac:(vm_compute;auto 10))as[exp LE].
 destruct(ALL QS._R_tdt mtype ltac:(vm_compute;auto 10))as[out LO].
 exists e,ma,m,sr,sw,sd,exp,out;split;[exact AL|];split;[exact BIND|].
 constructor;try assumption.
 - eapply m_after_frame;eauto.
 - eapply r_after_frame;eauto.
 - intros;eapply frame_access;[exact F|apply WRITE;assumption].
 - intros i BAD;contradiction.
 - exact(access_valid _ _ _ _ _(WRITE 0%nat ltac:(lia))).
Qed.
"""
(d/'MainState.v').write_text(s)
s=r"""From Stdlib Require Import List ZArith Lia.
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
 destruct neg;unfold product;cbn[pure_rval];fold(pure_rval QE.ge e m);rewrite D,R;cbn[typeof];eexists;reflexivity.
Qed.
Lemma rhs_eval:forall original e sr sw sd exp out rm rp omega wp dt m done i,
 Live original e sr sw sd exp out rm rp omega wp dt m done->(i<9)%nat->
 exists v x,pure_rval QE.ge e m(rhs i)=Some v/\sem_cast v(typeof(rhs i))tfloat m=Some(Vsingle x).
Proof.
 intros original e sr sw sd exp out rm rp omega wp dt m done i L I.
 destruct i as[|[|[|[|[|[|[|[|[|i]]]]]]]]];try lia;cbn[rhs].
 all:try solve[repeat eexists;reflexivity].
 all:destruct(product_eval _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ L ltac:(lia))as[x X];exists(Vsingle x),x;split;[exact X|reflexivity].
Qed.
Theorem assignment_total:forall original e sr sw sd exp out rm rp omega wp dt m done i Q k,
 Live original e sr sw sd exp out rm rp omega wp dt m done->(i<9)%nat->
 (forall mf,Live original e sr sw sd exp out rm rp omega wp dt mf(i::done)->
 Total.total QE.ge Q(State QS.f_float_rmat_integrate_fi Sskip k e mf))->
 Total.total QE.ge Q(State QS.f_float_rmat_integrate_fi(Sdo(Eassign(local_cell QS._exp_omega_dt i)(rhs i)tfloat))k e m).
Proof.
 intros original e sr sw sd exp out rm rp omega wp dt m done i Q k L I END.
 destruct(rhs_eval _ _ _ _ _ _ _ _ _ _ _ _ _ _ L I)as[v[x[RV CAST]]].
 destruct(Mem.valid_access_store m Mfloat32 exp(4*Z.of_nat i)(Vsingle x)(local_matrix_access _ _ _ _ _ _ (ml_locals L)(ml_explook L)i I))as[mf ST].
 pose proof(local_cell_location _ _ _ _ _ (ml_explook L)I)as LV.
 apply Control.do_total;eapply Atomic.atomic_do_prefix_total with(v:=Vsingle x)(mf:=mf).
 - destruct i as[|[|[|[|[|[|[|[|[|i]]]]]]]]];try lia;reflexivity.
 - cbn[atomic_eval typeof];rewrite dec_eq_true.
   change(PureDenotation.pure_lval QE.ge e m(local_cell QS._exp_omega_dt i)=Some(exp,Ptrofs.repr(4*Z.of_nat i),Full))in LV.
   change(PureDenotation.pure_rval QE.ge e m(rhs i)=Some v)in RV.
   rewrite LV,RV;unfold commit;rewrite CAST.
   cbv[Cexec.do_assign_loc tfloat noattr access_mode type_is_volatile attr_of_type attr_volatile Mem.storev].
   rewrite Ptrofs.unsigned_repr by(change(0<=4*Z.of_nat i<=18446744073709551615);lia).
   rewrite zle_true;[rewrite ST;reflexivity|change(4*Z.of_nat i+4<=18446744073709551616);lia].
 - apply END;eapply live_store;eauto.
Qed.
"""
(d/'MainExpressions.v').write_text(s)
print('Main initializer state and all nine local assignments authored.')
