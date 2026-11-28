From Stdlib Require Import List ZArith Lia Reals Lra.
From compcert Require Import Coqlib Errors Maps Integers Floats AST Values Memory Memdata Events Globalenvs Ctypes Cop Csyntax Csyntaxdefs Csem Cexec Cstrategy Smallstep.
From PprzTrigRelationSupport Require Import Total PureEval.
From PprzTrigInitSupport Require Import Control SideEffects.
From FiveGuidanceAllOrder Require Import PureDenotation AtomicDenotation.
From FiveStabEulerSupport Require Import CallPrefix.
From FivePIDSupport Require Import Contract Bits BitsCalls BitExpressions Selectors CallMemory Constrain FloatClass Roundoff Memory Locals Atomic CallAssign.
From FiveCrazyfliePID Require Import Source Execution.
Import ListNotations.
Local Open Scope Z_scope.
Definition field_read(j:nat):expr:=Evalof(pid_field j)tfloat.
Definition local_float(id:ident):expr:=Evalof(Evar id tfloat)tfloat.
Definition enable_read:expr:=Evalof(Efield pid_object Source._enableDFilter tbool)tbool.
Lemma float_deref_at:forall m b p v,
 Mem.load Mfloat32 m b(Ptrofs.unsigned p)=Some(Vsingle v)->
 Cexec.do_deref_loc Execution.ge PureDenotation.quiet_world tfloat m b p Full=Some(PureDenotation.quiet_world,E0,Vsingle v).
Proof.
 intros;cbv[Cexec.do_deref_loc tfloat noattr access_mode type_is_volatile attr_of_type attr_volatile Mem.loadv].
 rewrite zle_true by(change(4<=18446744073709551616);lia);rewrite H;reflexivity.
Qed.
Lemma bool_deref_at:forall m b p v,
 Mem.load Mbool m b(Ptrofs.unsigned p)=Some(Vint v)->
 Cexec.do_deref_loc Execution.ge PureDenotation.quiet_world tbool m b p Full=Some(PureDenotation.quiet_world,E0,Vint v).
Proof.
 intros;cbv[Cexec.do_deref_loc tbool noattr access_mode type_is_volatile attr_of_type attr_volatile Mem.loadv].
 rewrite zle_true by(change(1<=18446744073709551616);lia);rewrite H;reflexivity.
Qed.
Lemma field_read_value:forall e m bp b p s j,
 e!Source._pid=Some(bp,pid_pointer_type)->Mem.load Mptr m bp 0=Some(Vptr b p)->PidMemory m b p s->(j<16)%nat->
 PureDenotation.pure_rval Execution.ge e m(field_read j)=Some(Vsingle(s j)).
Proof.
 intros e m bp b p s j LOOK LOAD MEM J;unfold field_read;eapply pure_read.
 - reflexivity.
 - eapply pid_field_lvalue;eauto.
 - apply float_deref_at;rewrite(pid_field_pointer m b p s j MEM ltac:(lia));eapply pid_load;eauto.
Qed.
Lemma local_float_value:forall e m id bb v,e!id=Some(bb,tfloat)->Mem.load Mfloat32 m bb 0=Some(Vsingle v)->
 PureDenotation.pure_rval Execution.ge e m(local_float id)=Some(Vsingle v).
Proof. intros;unfold local_float;eapply pure_read;[reflexivity|eapply pure_var;exact H|apply float_deref_at;rewrite Ptrofs.unsigned_zero;exact H0]. Qed.
Lemma local_yaw_value:forall e m byaw,
 e!Source._isYawAngle=Some(byaw,tbool)->Mem.load Mbool m byaw 0=Some(Vint Int.zero)->
 PureDenotation.pure_rval Execution.ge e m(Evalof(Evar Source._isYawAngle tbool)tbool)=Some(Vint Int.zero).
Proof. intros;eapply pure_read;[reflexivity|eapply pure_var;exact H|apply bool_deref_at;rewrite Ptrofs.unsigned_zero;exact H0]. Qed.
Lemma pid_any_pointer:forall m b p s off,PidMemory m b p s->0<=off<=92->
 Ptrofs.unsigned(Ptrofs.add p(Ptrofs.repr off))=base p+off.
Proof.
 intros m b p s off MEM RANGE;destruct(pid_offset _ _ _ _ MEM)as[LO HI].
 rewrite Ptrofs.add_unsigned,(Ptrofs.unsigned_repr off ltac:(change(0<=off<=18446744073709551615);lia));apply Ptrofs.unsigned_repr;unfold base in *;lia.
Qed.
Lemma pid_enable_composite:exists co,(genv_cenv Execution.ge)!Source.__98=Some co/\field_offset Execution.ge Source._enableDFilter(co_members co)=OK(92,Full).
Proof. eexists;split;vm_compute;reflexivity. Qed.
Lemma enable_read_value:forall e m bp b p s,
 e!Source._pid=Some(bp,pid_pointer_type)->Mem.load Mptr m bp 0=Some(Vptr b p)->PidMemory m b p s->
 PureDenotation.pure_rval Execution.ge e m enable_read=Some(Vint Int.zero).
Proof.
 intros;destruct pid_enable_composite as[co[CO OFF]];unfold enable_read;eapply pure_read;[reflexivity| |].
 - eapply pure_field;[eapply pid_object_value;eauto|reflexivity|exact CO|exact OFF].
 - apply bool_deref_at;rewrite(pid_any_pointer _ _ _ _ 92 H1 ltac:(lia));exact(pid_enable _ _ _ _ H1).
Qed.
Lemma pure_float_binop:forall e m op a c x y z,
 typeof a=tfloat->typeof c=tfloat->PureDenotation.pure_rval Execution.ge e m a=Some(Vsingle x)->PureDenotation.pure_rval Execution.ge e m c=Some(Vsingle y)->
 sem_binary_operation Execution.ge op(Vsingle x)tfloat(Vsingle y)tfloat m=Some(Vsingle z)->
 PureDenotation.pure_rval Execution.ge e m(Ebinop op a c tfloat)=Some(Vsingle z).
Proof. intros;change(match PureDenotation.pure_rval Execution.ge e m a,PureDenotation.pure_rval Execution.ge e m c with Some v,Some w=>sem_binary_operation Execution.ge op v(typeof a)w(typeof c)m|_,_=>None end=Some(Vsingle z));rewrite H,H0,H1,H2;exact H3. Qed.
Lemma pure_float_neg:forall e m a x,
 typeof a=tfloat->PureDenotation.pure_rval Execution.ge e m a=Some(Vsingle x)->
 PureDenotation.pure_rval Execution.ge e m(Eunop Oneg a tfloat)=Some(Vsingle(Float32.neg x)).
Proof. intros;change(match PureDenotation.pure_rval Execution.ge e m a with Some v=>sem_unary_operation Oneg v(typeof a)m|_=>None end=Some(Vsingle(Float32.neg x)));rewrite H,H0;reflexivity. Qed.
Lemma float_add:forall x y m,sem_binary_operation Execution.ge Oadd(Vsingle x)tfloat(Vsingle y)tfloat m=Some(Vsingle(Float32.add x y)). Proof. reflexivity. Qed.
Lemma float_sub:forall x y m,sem_binary_operation Execution.ge Osub(Vsingle x)tfloat(Vsingle y)tfloat m=Some(Vsingle(Float32.sub x y)). Proof. reflexivity. Qed.
Lemma float_mul:forall x y m,sem_binary_operation Execution.ge Omul(Vsingle x)tfloat(Vsingle y)tfloat m=Some(Vsingle(Float32.mul x y)). Proof. reflexivity. Qed.
Lemma float_div:forall x y m,sem_binary_operation Execution.ge Odiv(Vsingle x)tfloat(Vsingle y)tfloat m=Some(Vsingle(Float32.div x y)). Proof. reflexivity. Qed.
Lemma float_store_exec:forall m b p v mf,
 Mem.store Mfloat32 m b(Ptrofs.unsigned p)(Vsingle v)=Some mf->
 Cexec.do_assign_loc Execution.ge PureDenotation.quiet_world tfloat m b p Full(Vsingle v)=Some(PureDenotation.quiet_world,E0,mf,Vsingle v).
Proof.
 intros;cbv[Cexec.do_assign_loc tfloat noattr access_mode type_is_volatile attr_of_type attr_volatile Mem.storev].
 rewrite zle_true by(change(4<=18446744073709551616);lia);rewrite H;reflexivity.
Qed.
Lemma assign_float_eval:forall e m lhs rhs b p v mf,
 typeof lhs=tfloat->typeof rhs=tfloat->PureDenotation.pure_lval Execution.ge e m lhs=Some(b,p,Full)->PureDenotation.pure_rval Execution.ge e m rhs=Some(Vsingle v)->
 Mem.store Mfloat32 m b(Ptrofs.unsigned p)(Vsingle v)=Some mf->
 atomic_eval Execution.ge e m(Eassign lhs rhs tfloat)=Some(Vsingle v,mf).
Proof.
 intros;unfold atomic_eval;rewrite H,dec_eq_true,H1,H2;unfold commit;rewrite H0,same_float_cast,float_store_exec by exact H3;reflexivity.
Qed.
Lemma assignop_float_eval:forall e m op lhs rhs b p x y z mf,
 typeof lhs=tfloat->typeof rhs=tfloat->PureDenotation.pure_lval Execution.ge e m lhs=Some(b,p,Full)->PureDenotation.pure_rval Execution.ge e m rhs=Some(Vsingle y)->
 Mem.load Mfloat32 m b(Ptrofs.unsigned p)=Some(Vsingle x)->sem_binary_operation Execution.ge op(Vsingle x)tfloat(Vsingle y)tfloat m=Some(Vsingle z)->
 Mem.store Mfloat32 m b(Ptrofs.unsigned p)(Vsingle z)=Some mf->
 atomic_eval Execution.ge e m(Eassignop op lhs rhs tfloat tfloat)=Some(Vsingle z,mf).
Proof.
 intros;unfold atomic_eval;rewrite H,dec_eq_true,H1,H2,(float_deref_at _ _ _ _ H3),H0,H4;unfold commit;rewrite same_float_cast,float_store_exec by exact H5;reflexivity.
Qed.
Print Assumptions field_read_value.
Print Assumptions assignop_float_eval.
