
from pathlib import Path
d=Path('paparazzi/models/float_rmat_reorthogonalize/rocq/support')
(d/'Expressions.v').write_text(r"""From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Maps Integers Floats AST Values Memory Events Ctypes Cop Csyntax Csyntaxdefs Csem Cexec Cstrategy.
From PprzTrigRelationSupport Require Import Total PureEval.
From PprzTrigInitSupport Require Import Control.
From FiveGuidanceAllOrder Require Import AtomicDenotation.
From FiveRmatReorthProof Require Import Memory Matrix Locals Cells State Atomic.
Import ListNotations. Local Open Scope Z_scope.
Module QS:=FiveRmatReorth.Source.
Module QE:=FiveRmatReorth.Execution.
Lemma binary:forall e m op a b ty va vb,
 pure_rval QE.ge e m a=Some va->pure_rval QE.ge e m b=Some vb->
 pure_rval QE.ge e m(Ebinop op a b ty)=sem_binary_operation QE.ge op va(typeof a)vb(typeof b)m.
Proof. intros;cbn[pure_rval];fold(pure_rval QE.ge e m);rewrite H,H0;reflexivity. Qed.
Inductive Formula(ready:list Key):expr->Prop:=
| form_key:forall k,Valid k->In k ready->Formula ready(Cells.read k)
| form_matrix:forall i,(i<9)%nat->Formula ready(Evalof(cell i)tfloat)
| form_bin:forall op a b,In op[Oadd;Osub;Omul;Odiv]->Formula ready a->Formula ready b->Formula ready(Ebinop op a b tfloat).
Lemma formula_type:forall ready a,Formula ready a->typeof a=tfloat.
Proof. intros ready a F;destruct F;try reflexivity;unfold Cells.read;reflexivity. Qed.
Lemma formula_simple:forall ready a,Formula ready a->simple a=true.
Proof.
 intros ready a F;induction F;try reflexivity.
 - unfold Cells.read;cbn[simple];rewrite slot_simple;reflexivity.
 - cbn[simple];rewrite IHF1,IHF2;reflexivity.
Qed.
Lemma formula_eval:forall original e bp mb mp m ready a,
 Live original e bp mb mp m ready->Formula ready a->
 exists x,pure_rval QE.ge e m a=Some(Vsingle x).
Proof.
 intros original e bp mb mp m ready a L F;induction F.
 - destruct(lv_ready L k H0)as[b[x[LOOK LOAD]]];exists x;eapply key_read;eauto.
 - destruct(m_read _ _ _ (lv_matrix L)i H)as[x LD];exists x;eapply matrix_read;eauto using lv_look,lv_ptr,m_bound,lv_matrix.
 - destruct IHF1 as[x X];destruct IHF2 as[y Y].
   destruct H as[EQ|[EQ|[EQ|[EQ|BAD]]]];try contradiction;subst op.
   all:eexists;rewrite binary with(va:=Vsingle x)(vb:=Vsingle y);try eassumption;rewrite(formula_type _ _ F1),(formula_type _ _ F2);reflexivity.
Qed.
Inductive RHS(ready:list Key):expr->type->Prop:=
| rhs_float:forall a,Formula ready a->RHS ready a tfloat
| rhs_negative_scale:forall bits a,Formula ready a->
 RHS ready(Ebinop Omul(Eunop Oneg(Eval(Vfloat(Float.of_bits(Int64.repr bits)))tdouble)tdouble)a tdouble)tdouble.
Inductive ScalarValue:type->val->Prop:=
| scalar_single:forall x,ScalarValue tfloat(Vsingle x)
| scalar_double:forall x,ScalarValue tdouble(Vfloat x).
Lemma rhs_type:forall ready a ty,RHS ready a ty->typeof a=ty.
Proof. intros ready a ty R;destruct R;[eapply formula_type;eassumption|reflexivity]. Qed.
Lemma rhs_simple:forall ready a ty,RHS ready a ty->simple a=true.
Proof. intros ready a ty R;destruct R;[eapply formula_simple;eassumption|cbn[simple];rewrite(formula_simple _ _ H);reflexivity]. Qed.
Lemma rhs_eval:forall original e bp mb mp m ready a ty,
 Live original e bp mb mp m ready->RHS ready a ty->
 exists v,ScalarValue ty v/\pure_rval QE.ge e m a=Some v.
Proof.
 intros original e bp mb mp m ready a ty L R;destruct R.
 - destruct(formula_eval _ _ _ _ _ _ _ _ L H)as[x X];exists(Vsingle x);split;[constructor|exact X].
 - destruct(formula_eval _ _ _ _ _ _ _ _ L H)as[x X].
   exists(Vfloat(Float.mul(Float.neg(Float.of_bits(Int64.repr bits)))(Float.of_single x)));split;[constructor|].
   rewrite binary with(va:=Vfloat(Float.neg(Float.of_bits(Int64.repr bits))))(vb:=Vsingle x);try reflexivity;[rewrite(formula_type _ _ H);reflexivity|exact X].
Qed.
Lemma scalar_cast:forall ty v,ScalarValue ty v->exists x,forall m,sem_cast v ty tfloat m=Some(Vsingle x).
Proof. intros ty v V;destruct V;[exists x|exists(Float32.of_double x)];reflexivity. Qed.
Lemma key_small:forall k,Valid k->0<=key_offset k<=8.
Proof. intros[id i][[IN ZERO]|[IN I]];unfold key_offset;cbn[fst snd]in *;subst;lia. Qed.
Theorem local_assignment_total:forall original e bp mb mp m ready k rhs ty Q cont,
 Live original e bp mb mp m ready->Valid k->RHS ready rhs ty->
 (forall mf,Live original e bp mb mp mf(k::ready)->
 Total.total QE.ge Q(State QS.f_float_rmat_reorthogonalize Sskip cont e mf))->
 Total.total QE.ge Q(State QS.f_float_rmat_reorthogonalize(Sdo(Eassign(slot k)rhs tfloat))cont e m).
Proof.
 intros original e bp mb mp m ready k rhs ty Q cont L VK R END.
 destruct(lv_has L k VK)as[b LOOK].
 destruct(rhs_eval _ _ _ _ _ _ _ _ _ L R)as[v[SV RV]].
 destruct(scalar_cast _ _ SV)as[x CAST].
 destruct(Mem.valid_access_store m Mfloat32 b(key_offset k)(Vsingle x)(key_access original e m ds k b(lv_locals L)LOOK VK))as[mf ST].
 pose proof(key_location e m k b LOOK VK)as LV.
 change(PureDenotation.pure_lval QE.ge e m(slot k)=Some(b,Ptrofs.repr(key_offset k),Full))in LV.
 change(PureDenotation.pure_rval QE.ge e m rhs=Some v)in RV.
 apply Control.do_total;eapply Atomic.atomic_do_prefix_total with(v:=Vsingle x)(mf:=mf).
 - cbn[atomic_expr];rewrite slot_simple,(rhs_simple _ _ _ R),slot_type;reflexivity.
 - unfold atomic_eval;rewrite slot_type,dec_eq_true,LV,RV.
   unfold commit;rewrite(rhs_type _ _ _ R),CAST.
   cbv[Cexec.do_assign_loc tfloat noattr access_mode type_is_volatile attr_of_type attr_volatile Mem.storev].
   rewrite Ptrofs.unsigned_repr by(pose proof(key_small k VK);change(0<=key_offset k<=18446744073709551615);lia).
   rewrite zle_true;[rewrite ST;reflexivity|pose proof(key_small k VK);change(key_offset k+4<=18446744073709551616);lia].
 - apply END;eapply live_local_store;eauto.
Qed.
Theorem matrix_assignment_total:forall original e bp mb mp m ready i rhs ty Q cont,
 Live original e bp mb mp m ready->(i<9)%nat->RHS ready rhs ty->
 (forall mf,Live original e bp mb mp mf ready->
 Total.total QE.ge Q(State QS.f_float_rmat_reorthogonalize Sskip cont e mf))->
 Total.total QE.ge Q(State QS.f_float_rmat_reorthogonalize(Sdo(Eassign(cell i)rhs tfloat))cont e m).
Proof.
 intros original e bp mb mp m ready i rhs ty Q cont L I R END.
 destruct(rhs_eval _ _ _ _ _ _ _ _ _ L R)as[v[SV RV]];destruct(scalar_cast _ _ SV)as[x CAST].
 pose proof(matrix_cell_location _ _ _ _ _ _ (lv_look L)(lv_ptr L)I)as LV.
 destruct(Mem.valid_access_store m Mfloat32 mb(offset mp i)(Vsingle x)(lv_write L i I))as[mf ST].
 apply Control.do_total;eapply Atomic.atomic_do_prefix_total with(v:=Vsingle x)(mf:=mf).
 - cbn[atomic_expr];rewrite(rhs_simple _ _ _ R);reflexivity.
 - cbn[atomic_eval typeof];rewrite dec_eq_true.
   change(PureDenotation.pure_lval QE.ge e m(cell i)=Some(mb,Ptrofs.add mp(Ptrofs.repr(4*Z.of_nat i)),Full))in LV.
   change(PureDenotation.pure_rval QE.ge e m rhs=Some v)in RV.
   rewrite LV,RV;unfold commit;rewrite(rhs_type _ _ _ R),CAST.
   change((match Cexec.do_assign_loc QE.ge PureDenotation.quiet_world tfloat m mb
    (Ptrofs.add mp(Ptrofs.repr(4*Z.of_nat i)))Full(Vsingle x)with
    |Some(_,_,mm,v)=>Some(v,mm)|None=>None end)=Some(Vsingle x,mf)).
   cbv[Cexec.do_assign_loc tfloat noattr access_mode type_is_volatile attr_of_type attr_volatile Mem.storev].
   rewrite matrix_unsigned by(eauto using m_bound,lv_matrix).
   rewrite zle_true;[rewrite ST;reflexivity|].
   cbn[size_chunk];unfold offset;pose proof(m_bound _ _ _ (lv_matrix L));lia.
 - apply END;eapply live_matrix_store;eauto.
Qed.
""")
