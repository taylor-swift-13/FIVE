From Stdlib Require Import List ZArith Lia.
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
 ml_old:Mem.valid_block original rm;
 ml_oldomega:Mem.valid_block original omega
}.
Arguments ml_locals {original e sr sw sd exp out rm rp omega wp dt m done}.
Arguments ml_rmlook {original e sr sw sd exp out rm rp omega wp dt m done}.
Arguments ml_wlook {original e sr sw sd exp out rm rp omega wp dt m done}.
Arguments ml_dtlook {original e sr sw sd exp out rm rp omega wp dt m done}.
Arguments ml_explook {original e sr sw sd exp out rm rp omega wp dt m done}.
Arguments ml_outlook {original e sr sw sd exp out rm rp omega wp dt m done}.
Arguments ml_rmptr {original e sr sw sd exp out rm rp omega wp dt m done}.
Arguments ml_wptr {original e sr sw sd exp out rm rp omega wp dt m done}.
Arguments ml_dt {original e sr sw sd exp out rm rp omega wp dt m done}.
Arguments ml_matrix {original e sr sw sd exp out rm rp omega wp dt m done}.
Arguments ml_rates {original e sr sw sd exp out rm rp omega wp dt m done}.
Arguments ml_write {original e sr sw sd exp out rm rp omega wp dt m done}.
Arguments ml_done {original e sr sw sd exp out rm rp omega wp dt m done}.
Arguments ml_frame {original e sr sw sd exp out rm rp omega wp dt m done}.
Arguments ml_oldomega {original e sr sw sd exp out rm rp omega wp dt m done}.
Arguments ml_old {original e sr sw sd exp out rm rp omega wp dt m done}.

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
 constructor;try solve[exact(ml_rmlook L)|exact(ml_wlook L)|exact(ml_dtlook L)|exact(ml_explook L)|exact(ml_outlook L)|exact(ml_old L)|exact(ml_oldomega L)].
 - eapply locals_store;eauto using ml_locals.
 - rewrite Fstep;[exact(ml_rmptr L)|eapply distinct_local;[exact(ml_locals L)| |exact(ml_rmlook L)|exact(ml_explook L)];vm_compute;discriminate].
 - rewrite Fstep;[exact(ml_wptr L)|eapply distinct_local;[exact(ml_locals L)| |exact(ml_wlook L)|exact(ml_explook L)];vm_compute;discriminate].
 - rewrite Fstep;[exact(ml_dt L)|eapply distinct_local;[exact(ml_locals L)| |exact(ml_dtlook L)|exact(ml_explook L)];vm_compute;discriminate].

 - constructor;[exact(m_bound _ _ _ (ml_matrix L))|].
   intros j J;destruct(m_read _ _ _ (ml_matrix L)j J)as[y LD];exists y.
   rewrite Fstep;[exact LD|intro EQ;subst exp;exact(FRESH(ml_old L))].
 - constructor;[exact(r_bound _ _ _ (ml_rates L))|].
   intros j J;destruct(r_read _ _ _ (ml_rates L)j J)as[y LD];exists y.
   rewrite Fstep;[exact LD|intro EQ;subst exp;exact(FRESH(ml_oldomega L))].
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
 - destruct(r_read _ _ _ RM 0%nat ltac:(lia))as[x RX];eapply access_valid;eapply Mem.load_valid_access;exact RX.
Qed.
