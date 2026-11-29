From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Maps Integers Floats AST Values Memory Events Ctypes Cop Csyntax Csem Cexec.
From FiveRmatCompInvProof Require Import Memory Matrix Locals.
Import ListNotations. Local Open Scope Z_scope.
Module QS:=FiveRmatCompInv.Source. Module QE:=FiveRmatCompInv.Execution.
Definition ds:=fn_params QS.f_float_rmat_comp_inv++fn_vars QS.f_float_rmat_comp_inv.
Definition bindings(ob:block)(op:ptrofs)(ab:block)(ap:ptrofs)(bb:block)(bp:ptrofs):list(ident*block*ptrofs):=
 [(QS._m_a2b,ob,op);(QS._m_a2c,ab,ap);(QS._m_b2c,bb,bp)].
Record Live(original:mem)(e:env)(ob:block)(op:ptrofs)(ab:block)(ap:ptrofs)(bb:block)(bp:ptrofs)(m:mem):Prop:={
 lv_locals:Locals original e m ds;
 lv_repr:forall id b p,In(id,b,p)(bindings ob op ab ap bb bp)->
 exists slot,e!id=Some(slot,mptr)/\Mem.load Mint64 m slot 0=Some(Vptr b p);
 lv_om:MMemory m ob op;
 lv_am:MMemory m ab ap;
 lv_bm:MMemory m bb bp;
 lv_write:forall i,(i<9)%nat->Mem.valid_access m Mfloat32 ob(offset op i)Writable;
 lv_old:Mem.valid_block original ob
}.
Arguments lv_locals {original e ob op ab ap bb bp m}.
Arguments lv_repr {original e ob op ab ap bb bp m}.
Arguments lv_om {original e ob op ab ap bb bp m}.
Arguments lv_am {original e ob op ab ap bb bp m}.
Arguments lv_bm {original e ob op ab ap bb bp m}.
Arguments lv_write {original e ob op ab ap bb bp m}.
Arguments lv_old {original e ob op ab ap bb bp m}.
Lemma local_access:forall original e m id b ty ch,
 Locals original e m ds->e!id=Some(b,ty)->sizeof QE.ge ty=size_chunk ch->
 Mem.valid_access m ch b 0 Writable.
Proof.
 intros original e m id b ty ch L LOOK SIZE;constructor;[|exists 0;lia].
 intros z Z;eapply Mem.perm_implies;[eapply(loc_free _ _ _ _ L id b ty LOOK);rewrite SIZE;exact Z|constructor].
Qed.
Lemma live_output_store:forall original e ob op ab ap bb bp m mf i x,
 Live original e ob op ab ap bb bp m->(i<9)%nat->
 Mem.store Mfloat32 m ob(offset op i)(Vsingle x)=Some mf->
 Live original e ob op ab ap bb bp mf.
Proof.
 intros original e ob op ab ap bb bp m mf i x L I ST.
 constructor.
 - eapply locals_store;eauto using lv_locals.
 - intros id b p IN;destruct(lv_repr L id b p IN)as[slot[LOOK LOAD]];exists slot;split;[exact LOOK|].
   erewrite Mem.load_store_other;[exact LOAD|exact ST|left].
   intro EQ;subst slot;exact(loc_fresh _ _ _ _ (lv_locals L)ob(lv_old L)id mptr LOOK).
 - eapply m_any_single_store;[exact(lv_om L)|exact(lv_write L i I)|exact ST].
 - eapply m_any_single_store;[exact(lv_am L)|exact(lv_write L i I)|exact ST].
 - eapply m_any_single_store;[exact(lv_bm L)|exact(lv_write L i I)|exact ST].
 - intros;eapply Mem.store_valid_access_1;[exact ST|eapply lv_write;eauto].
 - exact(lv_old L).
Qed.
Lemma live_matrix:forall original e ob op ab ap bb bp m id b p,
 Live original e ob op ab ap bb bp m->In(id,b,p)(bindings ob op ab ap bb bp)->MMemory m b p.
Proof.
 intros original e ob op ab ap bb bp m id b p L IN.
 destruct IN as[EQ|[EQ|[EQ|BAD]]];try contradiction;inversion EQ;subst;eauto using lv_om,lv_am,lv_bm.
Qed.
