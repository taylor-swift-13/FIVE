
from pathlib import Path
d=Path('paparazzi/models/float_rmat_integrate_fi/rocq/support')
p=d/'Memory.v';p.write_text(p.read_text()+r"""
Lemma outside_storebytes:forall original m mf changed z bytes,
 Frame original m->Mem.storebytes m changed z bytes=Some mf->Outside original mf changed.
Proof.
 intros original m mf changed z bytes F ST;constructor;intros.
 - eapply Mem.storebytes_valid_access_1;[exact ST|eapply frame_access;eauto].
 - erewrite Mem.load_storebytes_other;[eapply frame_load;eauto|exact ST|left;exact H].
Qed.
""")
s=r"""From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Maps Integers Floats AST Values Memory Events Globalenvs Ctypes Cop Csyntax Csyntaxdefs Csem Cexec Cstrategy.
From PprzTrigRelationSupport Require Import Total PureEval.
From PprzTrigInitSupport Require Import Control.
From FiveGuidanceSoftwareProof Require Import LocalMemory.
From FiveGuidanceAllOrder Require Import AtomicDenotation.
From FiveGuidanceEntry Require Import StackCleanup BigstepSupport.
From FiveRmatIntegrateProof Require Import Memory Matrix Locals Bind Atomic.
Import ListNotations. Local Open Scope Z_scope.
Module QS:=FiveRmatIntegrate.Source. Module QE:=FiveRmatIntegrate.Execution.
Definition voidptr:=tptr tvoid.
Definition read_ptr id:=Evalof(Evar id voidptr)voidptr.
Definition copy_lhs:=Ederef(Ecast(read_ptr QS._dst)mptr)mtype.
Definition copy_rhs:=Evalof(Ederef(Ecast(read_ptr QS._src)mptr)mtype)mtype.
Definition copy_expr:=Eassign copy_lhs copy_rhs mtype.
Definition ignored_size:=Ecast(Evalof(Evar QS._size tulong)tulong)tvoid.
Lemma ptr_value:forall e m id slot b p,
 e!id=Some(slot,voidptr)->Mem.load Mint64 m slot 0=Some(Vptr b p)->
 pure_rval QE.ge e m(read_ptr id)=Some(Vptr b p).
Proof. intros;eapply LocalMemory.read_scalar_local with(b:=slot)(ch:=Mint64);eauto;reflexivity. Qed.
Theorem copy_operation_exact:forall m db dp sb sp,
 db<>sb->(4|base dp)->(4|base sp)->
 Mem.range_perm m db(base dp)(base dp+36)Cur Writable->
 Mem.range_perm m sb(base sp)(base sp+36)Cur Readable->
 exists mf bytes,
 Mem.loadbytes m sb(base sp)36=Some bytes/\length bytes=36%nat/\
 Mem.storebytes m db(base dp)bytes=Some mf/\
 assign_loc QE.ge mtype m db dp Full(Vptr sb sp)E0 mf(Vptr sb sp)/\
 extcall_memcpy_sem 36 4 QE.ge[Vptr db dp;Vptr sb sp]m E0 Vundef mf/\
 Mem.loadbytes mf db(base dp)36=Some bytes.
Proof.
 intros m db dp sb sp NE AD AS WR RD.
 destruct(Mem.range_perm_loadbytes m sb(base sp)36 RD)as[bytes READ].
 pose proof(Mem.loadbytes_length _ _ _ _ _ READ)as LEN;change(length bytes=36%nat)in LEN.
 assert(W:Mem.range_perm m db(base dp)(base dp+Z.of_nat(length bytes))Cur Writable)by(rewrite LEN;exact WR).
 destruct(Mem.range_perm_storebytes _ _ _ _ W)as[mf ST].
 exists mf,bytes;repeat split;try assumption.
 - eapply assign_loc_copy;try reflexivity;try exact AD;try exact AS;try exact READ;try exact ST;left;congruence.
 - econstructor;try exact READ;try exact ST;try(left;reflexivity);try lia;try(exists 9;reflexivity);try assumption;left;congruence.
 - pose proof(Mem.loadbytes_storebytes_same _ _ _ _ _ ST)as EQ;rewrite LEN in EQ;exact EQ.
Qed.
Theorem copy_total:forall original db dp sb sp size,
 db<>sb->(4|base dp)->(4|base sp)->
 Mem.range_perm original db(base dp)(base dp+36)Cur Writable->
 Mem.range_perm original sb(base sp)(base sp+36)Cur Readable->
 forall Q k,
 (forall mf,Outside original mf db->Total.total QE.ge Q(Returnstate(Vptr db dp)(call_cont k)mf))->
 Total.total QE.ge Q(Callstate(Internal QS.f_five_memcpy36)[Vptr db dp;Vptr sb sp;Vlong size]k original).
Proof.
 intros original db dp sb sp size NE AD AS WR RD Q k END.
 destruct(Bind.Copy.initialize original db dp sb sp size)as[e[ma[m[sd[ss[sn[AL[BIND[L[F[ALL[LD[LS[LN[PD[PS PN]]]]]]]]]]]]]]]].
 assert(OLD:Mem.valid_block original db).
 { eapply Mem.valid_block; eauto. }
 assert(OLD':Mem.valid_block original db).
 { eapply Mem.perm_valid_block;apply WR;pose proof(Ptrofs.unsigned_range dp);unfold base;lia. }
 assert(NLOCAL:forall id b ty,e!id=Some(b,ty)->b<>db).
 { intros id b ty LOOK EQ;subst b;exact(loc_fresh _ _ _ _ L db OLD' id ty LOOK). }
 assert(WM:Mem.range_perm m db(base dp)(base dp+36)Cur Writable).
 { eapply range_perm_access_preserved;[exact(frame_access _ _ F)|exact WR]. }
 assert(RM:Mem.range_perm m sb(base sp)(base sp+36)Cur Readable).
 { eapply range_perm_access_preserved;[exact(frame_access _ _ F)|exact RD]. }
 destruct(copy_operation_exact m db dp sb sp NE AD AS WM RM)as[mm[bytes[READ[LEN[ST[ASSIGN[EXT BYTES]]]]]]].
 assert(D:pure_rval QE.ge e m(read_ptr QS._dst)=Some(Vptr db dp))by(eapply ptr_value;eauto).
 assert(S:pure_rval QE.ge e m(read_ptr QS._src)=Some(Vptr sb sp))by(eapply ptr_value;eauto).
 assert(LV:pure_lval QE.ge e m copy_lhs=Some(db,dp,Full)).
 { unfold copy_lhs;cbn[pure_lval pure_rval];fold(pure_rval QE.ge e m);rewrite D;reflexivity. }
 assert(RV:pure_rval QE.ge e m copy_rhs=Some(Vptr sb sp)).
 { unfold copy_rhs;cbn[pure_lval pure_rval];fold(pure_rval QE.ge e m);rewrite S;reflexivity. }
 assert(LM:Locals original e mm Bind.Copy.ds).
 { constructor;try exact(loc_sep _ _ _ _ L);try exact(loc_fresh _ _ _ _ L);try exact(loc_none _ _ _ _ L).
   intros id b ty LOOK z Z;eapply Mem.perm_storebytes_1;[exact ST|exact(loc_free _ _ _ _ L id b ty LOOK z Z)]. }
 assert(FM:Outside original mm db)by(eapply outside_storebytes;eauto).
 destruct(free_environment QE.ge e mm(loc_sep _ _ _ _ LM)(loc_free _ _ _ _ LM))as[mf[FREE[LOAD ACCESS]]].
 assert(FINAL:Outside original mf db).
 { constructor;intros.
   - apply ACCESS;[intros id ty LOOK;eapply loc_fresh;[exact L|eapply access_valid;exact H|exact LOOK]|eapply outside_access;[exact FM|exact H]].
   - rewrite(LOAD ch b z ltac:(intros id ty LOOK;eapply loc_fresh;[exact L|eapply access_valid;exact H0|exact LOOK])).
     exact(outside_load _ _ _ FM ch b z H H0). }
 assert(PD':Mem.load Mint64 mm sd 0=Some(Vptr db dp)).
 { erewrite Mem.load_storebytes_other;[exact PD|exact ST|left;exact(NLOCAL QS._dst sd voidptr LD)]. }
 eapply Control.internal_function_total with(e:=e)(m1:=ma)(m2:=m).
 - vm_compute;repeat constructor;simpl;intuition discriminate.
 - exact AL.
 - exact BIND.
 - change(Total.total QE.ge Q(State QS.f_five_memcpy36(Ssequence(Sdo ignored_size)(Ssequence(Sdo copy_expr)(Sreturn(Some(read_ptr QS._dst)))))k e m)).
   apply Control.sequence_total;apply Control.do_total.
   eapply Total.pure_prefix_total with(v:=Vundef);[reflexivity| |].
   + unfold ignored_size;cbn[pure_rval pure_lval];rewrite LN;cbn.
     unfold Mem.loadv;rewrite Ptrofs.unsigned_zero,zle_true by(change(8<=18446744073709551616);lia);rewrite PN;reflexivity.
   + apply Control.do_value_total;apply Control.skip_sequence_total;apply Control.sequence_total;apply Control.do_total.
     eapply Atomic.atomic_do_prefix_total with(v:=Vptr sb sp)(mf:=mm).
     * reflexivity.
     * unfold copy_expr;cbn[atomic_eval typeof];rewrite dec_eq_true.
       change(PureDenotation.pure_lval QE.ge e m copy_lhs=Some(db,dp,Full))in LV.
       change(PureDenotation.pure_rval QE.ge e m copy_rhs=Some(Vptr sb sp))in RV.
       change((match PureDenotation.pure_lval QE.ge e m copy_lhs,PureDenotation.pure_rval QE.ge e m copy_rhs with
        |Some loc,Some v=>commit QE.ge m mtype loc v mtype|_,_=>None end)=Some(Vptr sb sp,mm)).
       rewrite LV,RV;unfold commit;cbn[sem_cast classify_cast].
       rewrite(Cexec.do_assign_loc_complete QE.ge PureDenotation.quiet_world _ _ _ _ _ _ PureDenotation.quiet_world E0 _ _ ASSIGN(Events.possible_trace_nil _)).
       reflexivity.
     * apply Control.skip_sequence_total;eapply Control.return_pure_total with(v:=Vptr db dp)(res:=Vptr db dp)(mf:=mf).
       -- reflexivity.
       -- eapply ptr_value;[exact LD|exact PD'].
       -- reflexivity.
       -- exact FREE.
       -- apply END;exact FINAL.
Qed.
Print Assumptions copy_operation_exact.
Print Assumptions copy_total.
"""
s=s.replace(' assert(OLD:Mem.valid_block original db).\n { eapply Mem.valid_block; eauto. }\n','')
(d/'Copy.v').write_text(s)
