From Stdlib Require Import Bool List ZArith Lia.
From compcert Require Import Coqlib Maps Integers Floats AST Values Memory Memdata Events Globalenvs Ctypes Cop Csyntax Csyntaxdefs Csem Cstrategy Smallstep.
From FiveMatInv3Case Require Import MatrixMemory.
From FivePprzFloatMatInv2d Require Import Source Execution.
From FiveInv2Case Require Import RecheckSupport.
From FiveMatrixInplaceSupport Require Import Contract Memory Copy.
Import ListNotations.
Local Open Scope Z_scope.
Lemma p4_unsigned:Ptrofs.unsigned p4=4.
Proof. vm_compute;reflexivity. Qed.
Lemma output_word:forall alias i,0<=i<4->Float32.to_bits(output alias i)=Int.repr(nth(Z.to_nat i)(words alias)0).
Proof. intros alias i I;assert(i=0\/i=1\/i=2\/i=3)by lia;destruct H as[-> | [-> | [-> | ->]]];destruct alias;vm_compute;reflexivity. Qed.
Lemma input_word:forall i,0<=i<4->Float32.to_bits(input i)=Int.repr(nth(Z.to_nat i)[1073741824;0;0;1082130432]0).
Proof. intros i I;assert(i=0\/i=1\/i=2\/i=3)by lia;destruct H as[-> | [-> | [-> | ->]]];vm_compute;reflexivity. Qed.
Lemma post_range:forall alias m mf bo po b lo hi perm,Post alias m mf bo po->Mem.range_perm m b lo hi Cur perm->Mem.range_perm mf b lo hi Cur perm.
Proof. intros alias m mf bo po b lo hi perm[_[_[_[_[AC _]]]]]RP z Z.
 assert(VB:Mem.valid_block m b)by(eapply Mem.perm_valid_block;apply RP;exact Z).
 assert(VA:Mem.valid_access m Mint8unsigned b z perm).
 { split;[intros off O;apply RP;cbn[size_chunk]in O;lia|change(1|z);exists z;lia]. }
 destruct(AC Mint8unsigned b z perm VB VA)as[AP _];apply AP;cbn[size_chunk];lia. Qed.
Lemma post_reads_other:forall alias m mf bo po b p f,Post alias m mf bo po->b<>bo->Reads m b p 4 f->Reads mf b p 4 f.
Proof. intros alias m mf bo po b p f[_[_[FR _]]]NE RD;destruct RD as[AL[NW LOAD]];repeat split;auto;intros i I.
 eapply frame_load_kept;[exact FR|eapply reads_valid with(p:=p)(n:=4)(f:=f);[lia|repeat split;eauto]|left;exact NE|apply LOAD;exact I]. Qed.
Lemma post_pre_copy:forall alias m mf bo po src p dst,Post alias m mf bo po->CopyPre m src p dst->CopyPre mf src p dst.
Proof. intros alias m mf bo po src p dst POST[NE[NW[RD WR]]];split;[exact NE|];split;[exact NW|];split;eapply post_range;eauto. Qed.
Lemma post_cells:forall alias m mf bo po,Post alias m mf bo po->forall i,0<=i<4->Mem.loadbytes mf bo(Ptrofs.unsigned po+4*i)4=Some(encode_val Mfloat32(Vsingle(output alias i))).
Proof. intros alias m mf bo po[_[_[_[_[_ BY]]]]]i I.
 destruct(Mem.alloc Mem.empty 0 16)as[ma br]eqn:AL.
 assert(W:WriteRegion ma br Ptrofs.zero 4).
 { unfold WriteRegion;rewrite Ptrofs.unsigned_zero;split;[exists 0;lia|];split;[change(16<=18446744073709551616);lia|].
 intros z Z;eapply Mem.perm_implies;[eapply Mem.perm_alloc_2;[exact AL|exact Z]|constructor]. }
 destruct(writes_exist(outputs alias)ma br Ptrofs.zero 4 W(output_bounds alias))as[mr WR].
 pose proof(written_bytes alias ma br Ptrofs.zero mr WR)as REF;rewrite Ptrofs.unsigned_zero in REF.
 pose proof(same_bytes_cell_at mf bo(Ptrofs.unsigned po)mr br 0(encoded alias)(4*i)BY REF ltac:(lia)ltac:(lia))as EQ.
 rewrite EQ;replace(0+4*i)with(Ptrofs.unsigned Ptrofs.zero+4*i)by(rewrite Ptrofs.unsigned_zero;lia);eapply written_cells;eauto. Qed.
Lemma encoded_distinct:encoded false<>encoded true.
Proof. vm_compute;discriminate. Qed.
Definition Steps(m:mem)(a b:expr):Prop:=forall C,Csem.context RV RV C->star Csem.step Execution.ge(ExprState Source.f_float_mat_inv_2d(C a)Kstop empty_env m)E0(ExprState Source.f_float_mat_inv_2d(C b)Kstop empty_env m).
Lemma steps_trans:forall m a b c,Steps m a b->Steps m b c->Steps m a c.
Proof. intros m a b c A B C CT;eapply star_trans;[apply A;exact CT|apply B;exact CT|reflexivity]. Qed.
Lemma steps_head:forall m a b,Csem.rred Execution.ge a m E0 b m->Steps m a b.
Proof. intros m a b H C CT;apply star_one;left;eapply step_rred;eauto. Qed.
Lemma steps_lift:forall m a b D,Csem.context RV RV D->Steps m a b->Steps m(D a)(D b).
Proof. intros m a b D DT H C CT;apply(H(fun x=>C(D x)));eapply Cstrategy.context_compose;eauto. Qed.
Lemma steps_simple:forall m a v,eval_simple_rvalue Execution.ge empty_env m a v->Steps m a(Eval v(typeof a)).
Proof. intros m a v H C CT;eapply eval_simple_rvalue_steps;eauto. Qed.
Lemma steps_and_true:forall m a b,typeof a=tint->typeof b=tint->Steps m a(Eval(Vint Int.one)tint)->Steps m b(Eval(Vint Int.one)tint)->Steps m(Eseqand a b tint)(Eval(Vint Int.one)tint).
Proof. intros m a b TA TB A B.
 eapply steps_trans;[eapply steps_lift with(D:=fun x=>Eseqand x b tint);[apply ctx_seqand;constructor|exact A]|].
 eapply steps_trans;[apply steps_head;apply red_seqand_true;reflexivity|].
 eapply steps_trans;[eapply steps_lift with(D:=fun x=>Eparen x type_bool tint);[apply ctx_paren;constructor|exact B]|].
 apply steps_head;apply red_paren;reflexivity. Qed.
Lemma steps_and_last_false:forall m a b,typeof a=tint->typeof b=tint->Steps m a(Eval(Vint Int.one)tint)->Steps m b(Eval(Vint Int.zero)tint)->Steps m(Eseqand a b tint)(Eval(Vint Int.zero)tint).
Proof. intros m a b TA TB A B.
 eapply steps_trans;[eapply steps_lift with(D:=fun x=>Eseqand x b tint);[apply ctx_seqand;constructor|exact A]|].
 eapply steps_trans;[apply steps_head;apply red_seqand_true;reflexivity|].
 eapply steps_trans;[eapply steps_lift with(D:=fun x=>Eparen x type_bool tint);[apply ctx_paren;constructor|exact B]|].
 apply steps_head;apply red_paren;reflexivity. Qed.
Lemma cell_value:forall m b i w,0<=i<4->Mem.load Mint32 m b(4*i)=Some(Vint w)->eval_simple_rvalue Execution.ge empty_env m(Cell b i)(Vint w).
Proof. intros m b i w I LD;unfold Cell;eapply esr_rvalof with(b:=b)(ofs:=Ptrofs.repr(4*i))(bf:=Full).
 - apply esl_deref;eapply esr_binop;[constructor|constructor|];assert(i=0\/i=1\/i=2\/i=3)by lia;destruct H as[-> | [-> | [-> | ->]]];reflexivity.
 - reflexivity.
 - reflexivity.
 - eapply deref_loc_value;[reflexivity|reflexivity|];unfold Mem.loadv;rewrite Ptrofs.unsigned_repr by(change Ptrofs.max_unsigned with 18446744073709551615;lia);rewrite zle_true;[exact LD|change(size_chunk Mint32)with 4;change Ptrofs.modulus with 18446744073709551616;lia]. Qed.
Lemma word_eq_true:forall m b i w,0<=i<4->Mem.load Mint32 m b(4*i)=Some(Vint(Int.repr w))->Steps m(WordEq b i w)(Eval(Vint Int.one)tint).
Proof. intros m b i w I LD;apply steps_simple;unfold WordEq;eapply esr_binop with(v1:=Vint(Int.repr w))(v2:=Vint(Int.repr w));[apply cell_value;[exact I|exact LD]|constructor|].
 change(Some(Val.of_bool(Int.eq(Int.repr w)(Int.repr w)))=Some(Vint Int.one));rewrite Int.eq_true;reflexivity. Qed.
Lemma word_assertion:forall m b ws,WordLoads m b ws->Reduces m(WordAssertion b ws)(Vint Int.one).
Proof. intros m b ws LOAD;change(Steps m(WordAssertion b ws)(Eval(Vint Int.one)tint));unfold WordAssertion;cbn[fold_left].
 repeat first[eapply steps_and_true;[reflexivity|reflexivity| |]|apply word_eq_true;[lia|apply LOAD;lia]]. Qed.
Lemma pair_eq_compute:forall m b c i x y result,0<=i<4->Mem.load Mint32 m b(4*i)=Some(Vint x)->Mem.load Mint32 m c(4*i)=Some(Vint y)->Int.eq x y=result->Steps m(PairEq b c i)(Eval(Vint(if result then Int.one else Int.zero))tint).
Proof. intros m b c i x y result I X Y EQ;apply steps_simple;unfold PairEq;eapply esr_binop with(v1:=Vint x)(v2:=Vint y);[apply cell_value;assumption|apply cell_value;assumption|].
 change(Some(Val.of_bool(Int.eq x y))=Some(Vint(if result then Int.one else Int.zero)));rewrite EQ;destruct result;reflexivity. Qed.
Lemma pair_assertion_false:forall m b c,WordLoads m b(words false)->WordLoads m c(words true)->Reduces m(PairAssertion b c)(Vint Int.zero).
Proof. intros m b c B C;change(Steps m(PairAssertion b c)(Eval(Vint Int.zero)tint));unfold PairAssertion;cbn[fold_left].
 eapply steps_and_last_false;[reflexivity|reflexivity| |].
 - repeat first[eapply steps_and_true;[reflexivity|reflexivity| |]|eapply pair_eq_compute with(result:=true);[lia|apply B;lia|apply C;lia|vm_compute;reflexivity]].
 - eapply pair_eq_compute with(result:=false);[lia|apply B;lia|apply C;lia|vm_compute;reflexivity]. Qed.

Lemma post_write:forall alias m mf bo po b p,Post alias m mf bo po->WriteRegion m b p 4->WriteRegion mf b p 4.
Proof. intros alias m mf bo po b p POST[AL[NW RP]];repeat split;auto;eapply post_range;eauto. Qed.
Lemma post_valid:forall alias m mf bo po,Post alias m mf bo po->forall b,Mem.valid_block m b->Mem.valid_block mf b.
Proof. intros alias m mf bo po[_[_[_[V _]]]];exact V. Qed.
Lemma post_bytes_other:forall alias m mf bo po b z n,Post alias m mf bo po->Mem.valid_block m b->b<>bo->Mem.loadbytes mf b z n=Mem.loadbytes m b z n.
Proof. intros alias m mf bo po b z n[_[_[FR _]]]V NE;apply FR;[exact V|left;exact NE]. Qed.
