From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Maps Integers Floats AST Values Memory Events Globalenvs Ctypes Cop Csyntax Csyntaxdefs Csem Cexec Cstrategy.
From FiveGuidanceAllOrder Require Import PureSyntax PureDenotation.
From FiveGuidanceAllocation Require Import StackAllocation.
From FiveGuidanceEntry Require Import StackCleanup.
From FivePaparazziUpdateMedianFilterF Require Import Source Execution.
From FivePaparazziUpdateMedianFilterFSupport Require Import SourceShape MedianMemory MedianPrefix MedianMemcpy MedianEntry Certified RootCall SortMemory Getter.
Import ListNotations.
Local Open Scope Z_scope.

Definition getter_fn_type:=Tfunction[tptr FilterTy]tfloat cc_default.
Definition getter_fn_expr:=Evalof(Evar Source._get_median_filter_f getter_fn_type)getter_fn_type.
Definition update_return:statement:=
 match fn_body Source.f_update_median_filter_f with
 |Ssequence _(Ssequence _(Ssequence _(Ssequence _ r)))=>r|_=>Sskip end.
Definition getter_call_expr:expr:=match update_return with Sreturn(Some a)=>a|_=>Eval Vundef tvoid end.
Definition getter_block:block:=
 match Genv.find_symbol ge Source._get_median_filter_f with Some b=>b|None=>1%positive end.

Lemma update_return_source:update_return=Sreturn(Some getter_call_expr).
Proof. reflexivity. Qed.
Lemma getter_call_source:getter_call_expr=Ecall getter_fn_expr(Econs filter_value Enil)tfloat.
Proof. reflexivity. Qed.
Lemma update_body_source:fn_body Source.f_update_median_filter_f=
 Ssequence(Sdo SourceShape.RawInsert)(Ssequence(Sdo SourceShape.AdvanceIndex)
 (Ssequence(Sdo MedianMemcpy.memcpy_call)(Ssequence SourceShape.SortLoop update_return))).
Proof. reflexivity. Qed.
Lemma getter_symbol:Genv.find_symbol ge Source._get_median_filter_f=Some getter_block.
Proof. vm_compute;reflexivity. Qed.
Lemma getter_funct:Genv.find_funct ge(Vptr getter_block Ptrofs.zero)=Some(Internal Source.f_get_median_filter_f).
Proof. vm_compute;reflexivity. Qed.

Lemma getter_fn_read:forall e m,
 e!Source._get_median_filter_f=None ->
 pure_rval ge e m getter_fn_expr=Some(Vptr getter_block Ptrofs.zero).
Proof.
 intros e m NO;unfold getter_fn_expr;cbn[pure_rval pure_lval].
 rewrite NO;repeat rewrite dec_eq_true;rewrite getter_symbol;reflexivity.
Qed.

Lemma getter_call_prepared:forall e m bp b ofs,
 e!Source._filter=Some(bp,tptr FilterTy) ->
 e!Source._get_median_filter_f=None ->
 Mem.load Mint64 m bp 0=Some(Vptr b ofs) ->
 prepared ge e m getter_call_expr(Internal Source.f_get_median_filter_f)[Vptr b ofs]tfloat.
Proof.
 intros e m bp b ofs E NO PTR;rewrite getter_call_source.
 eapply prepared_call with(vf:=Vptr getter_block Ptrofs.zero)
 (tys:=[tptr FilterTy])(res:=tfloat)(cc:=cc_default).
 - reflexivity.
 - apply getter_fn_read;exact NO.
 - econstructor;[reflexivity|eapply filter_value_read;eauto|reflexivity|constructor].
 - exact getter_funct.
 - reflexivity.
 - reflexivity.
Qed.

Definition GetterCallContract(e:env)(b:block)(ofs:ptrofs)(n:Z)(bp:block):Prop:=
 forall m k,SortMemory e b ofs n bp m ->
 (forall result:float32,forall mf,SortMemory e b ofs n bp mf ->
  total ge(Returnstate(Vsingle result)k mf)) ->
 total ge(Callstate(Internal Source.f_get_median_filter_f)[Vptr b ofs]k m).

Theorem update_return_total:forall e b ofs n bp bi bj bt m,
 SortContext e b ofs n bp bi bj bt ->
 env_separated e ->
 e!Source._get_median_filter_f=None ->
 SortMemory e b ofs n bp m ->
 total ge(State Source.f_update_median_filter_f update_return Kstop e m).
Proof.
 intros e b ofs n bp bi bj bt m CTX SEP NO SM;rewrite update_return_source.
 eapply total_unique;[right;apply step_return_1| |].
 { intros t other[ES|SS];[inversion ES|inversion SS;subst;reflexivity]. }
 eapply prepared_total.
 - eapply getter_call_prepared;[exact(ctx_filter _ _ _ _ _ _ _ _ CTX)|exact NO|exact(sort_pointer _ _ _ _ _ _ SM)].
 - eapply Getter.getter_call_total;[exact CTX|exact SM|reflexivity|].
   intros result mf RM.
   eapply total_unique;[right;apply step_returnstate| |].
   { intros t other[ES|SS];[inversion ES|inversion SS;subst;reflexivity]. }
   destruct(free_environment ge e mf SEP(sort_free _ _ _ _ _ _ RM))as[mout[FREE _]].
   eapply total_unique.
   + right;eapply step_return_2;[reflexivity|exact FREE].
   + intros t other[ES|SS];[exfalso;eapply value_no_estep;eauto|].
     inversion SS;subst;change(fn_return Source.f_update_median_filter_f)with tfloat in *;
     match goal with CAST:sem_cast(Vsingle result)tfloat tfloat mf=Some ?v|-_=>
       change(Some(Vsingle result)=Some v)in CAST;injection CAST as EQ;subst v end.
     f_equal;congruence.
   + apply total_return.
Qed.
Print Assumptions getter_call_prepared.
Print Assumptions update_return_total.
