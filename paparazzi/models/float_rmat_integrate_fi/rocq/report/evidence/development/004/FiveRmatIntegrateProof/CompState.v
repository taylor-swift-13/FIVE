From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Maps Integers Floats AST Values Memory Events Ctypes Cop Csyntax Csyntaxdefs Csem Cexec.
From FiveRmatIntegrateProof Require Import Memory Matrix Locals.
Import ListNotations. Local Open Scope Z_scope.
Module QS:=FiveRmatIntegrate.Source. Module QE:=FiveRmatIntegrate.Execution.
Definition ds:=fn_params QS.f_float_rmat_comp++fn_vars QS.f_float_rmat_comp.
Definition bindings(ob:block)(op:ptrofs)(ab:block)(ap:ptrofs)(bb:block)(bp:ptrofs):list(ident*block*ptrofs):=
 [(QS._m_a2c,ob,op);(QS._m_a2b,ab,ap);(QS._m_b2c,bb,bp)].
Record Live(original:mem)(e:env)(ob:block)(op:ptrofs)(ab:block)(ap:ptrofs)(bb:block)(bp:ptrofs)(m:mem)(done:list nat):Prop:={
 lv_locals:Locals original e m ds;
 lv_repr:forall id b p,In(id,b,p)(bindings ob op ab ap bb bp)->
 exists slot,e!id=Some(slot,mptr)/\Mem.load Mint64 m slot 0=Some(Vptr b p);
 lv_bound:base op+36<=Ptrofs.modulus;
 lv_am:MMemory m ab ap;
 lv_bm:MMemory m bb bp;
 lv_write:forall i,(i<9)%nat->Mem.valid_access m Mfloat32 ob(offset op i)Writable;
 lv_done:forall i,In i done->exists x,Mem.load Mfloat32 m ob(offset op i)=Some(Vsingle x);
 lv_frame:Outside original m ob;
 lv_old:Mem.valid_block original ob
}.
Arguments lv_locals {original e ob op ab ap bb bp m done}.
Arguments lv_repr {original e ob op ab ap bb bp m done}.
Arguments lv_bound {original e ob op ab ap bb bp m done}.
Arguments lv_am {original e ob op ab ap bb bp m done}.
Arguments lv_bm {original e ob op ab ap bb bp m done}.
Arguments lv_write {original e ob op ab ap bb bp m done}.
Arguments lv_done {original e ob op ab ap bb bp m done}.
Arguments lv_frame {original e ob op ab ap bb bp m done}.
Arguments lv_old {original e ob op ab ap bb bp m done}.
Lemma live_output_store:forall original e ob op ab ap bb bp m mf done i x,
 Live original e ob op ab ap bb bp m done->(i<9)%nat->
 Mem.store Mfloat32 m ob(offset op i)(Vsingle x)=Some mf->
 Live original e ob op ab ap bb bp mf(i::done).
Proof.
 intros original e ob op ab ap bb bp m mf done i x L I ST;constructor.
 - eapply locals_store;eauto using lv_locals.
 - intros id b p IN;destruct(lv_repr L id b p IN)as[slot[LOOK LOAD]];exists slot;split;[exact LOOK|].
   erewrite Mem.load_store_other;[exact LOAD|exact ST|left].
   intro EQ;subst slot;exact(loc_fresh _ _ _ _ (lv_locals L)ob(lv_old L)id mptr LOOK).
 - exact(lv_bound L).
 - eapply m_any_single_store;[exact(lv_am L)|exact(lv_write L i I)|exact ST].
 - eapply m_any_single_store;[exact(lv_bm L)|exact(lv_write L i I)|exact ST].
 - intros;eapply Mem.store_valid_access_1;[exact ST|eapply lv_write;eauto].
 - intros j[EQ|IN];[subst j;exists x;erewrite Mem.load_store_same by exact ST;reflexivity|].
   destruct(Z.eq_dec(offset op j)(offset op i))as[EQ|NE].
   + exists x;rewrite EQ;erewrite Mem.load_store_same by exact ST;reflexivity.
   + destruct(lv_done L j IN)as[y LD];exists y;erewrite Mem.load_store_other;[exact LD|exact ST|right].
     unfold offset in *;cbn[size_chunk];lia.
 - eapply outside_store;[exact(lv_frame L)|exact ST].
 - exact(lv_old L).
Qed.
