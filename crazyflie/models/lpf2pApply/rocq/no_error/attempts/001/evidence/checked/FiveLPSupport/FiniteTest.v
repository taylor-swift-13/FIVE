From Stdlib Require Import List ZArith String.
From compcert Require Import Coqlib Errors Maps Integers Floats AST Values Memory Events Globalenvs Ctypes Cop Csyntax Csyntaxdefs Csem Cexec Smallstep.
From PprzTrigRelationSupport Require Import Total.
From PprzTrigInitSupport Require Import Control SideEffects.
From FivePIDSupport Require Import Contract Bits FloatClass.
From FiveLPSupport Require Import Bits BitsCalls.
From FiveCrazyflieLPF2P Require Import Source Execution.
Import ListNotations.
Definition bit_type:=Tfunction[tfloat]tuint cc_default.
Definition bit_block:block:=match Genv.find_symbol FiveCrazyflieLPF2P.Execution.ge FiveCrazyflieLPF2P.Source.___FLOAT_BITS with Some b=>b|None=>1%positive end.
Lemma bit_symbol:Genv.find_symbol FiveCrazyflieLPF2P.Execution.ge FiveCrazyflieLPF2P.Source.___FLOAT_BITS=Some bit_block.
Proof. vm_compute;reflexivity. Qed.
Lemma bit_function:Genv.find_funct FiveCrazyflieLPF2P.Execution.ge(Vptr bit_block Ptrofs.zero)=Some(Internal FiveCrazyflieLPF2P.Source.f___FLOAT_BITS).
Proof. vm_compute;reflexivity. Qed.
Lemma bit_signature:type_of_fundef(Internal FiveCrazyflieLPF2P.Source.f___FLOAT_BITS)=bit_type.
Proof. reflexivity. Qed.
Lemma bit_address:forall m,Cexec.do_deref_loc FiveCrazyflieLPF2P.Execution.ge Control.quiet(Tfunction[tfloat]tuint cc_default)m bit_block Ptrofs.zero Full=Some(Control.quiet,E0,Vptr bit_block Ptrofs.zero).
Proof. reflexivity. Qed.
Local Opaque FiveCrazyflieLPF2P.Execution.ge.
Definition bit_call(id:ident):expr:=Ecall(Evalof(Evar FiveCrazyflieLPF2P.Source.___FLOAT_BITS bit_type)bit_type)
 (Econs(Evalof(Evar id tfloat)tfloat)Enil)tuint.
Definition finite_test(id:ident):expr:=Eunop Onotbool(Ebinop Olt(Ebinop Oand(bit_call id)(Eval(Vint(Int.repr 2147483647))tint)tuint)
 (Eval(Vint(Int.repr 2139095040))tint)tint)tint.
Definition finite_value(x:float32):val:=Vint Int.zero.
Lemma finite_cmp_true:forall x,finite32 x->Int.cmpu Clt(Int.and(Float32.to_bits x)(Int.repr 2147483647))(Int.repr 2139095040)=true.
Proof.
 intros x F;pose proof(finite_mask_bits x F)as B;unfold Int.cmpu;cbn;unfold Int.ltu;
 rewrite Int.unsigned_repr by(change(0<=2139095040<=4294967295)%Z;lia);rewrite zlt_true by lia;reflexivity.
Qed.
Lemma loaded_valid:forall ch m b ofs v,Mem.load ch m b ofs=Some v->Mem.valid_block m b.
Proof.
 intros ch m b ofs v L;eapply Mem.valid_access_valid_block;eapply Mem.valid_access_implies;[eapply Mem.load_valid_access;exact L|constructor].
Qed.
Lemma float_deref:forall m b x,Mem.load Mfloat32 m b 0=Some(Vsingle x)->
 Cexec.do_deref_loc FiveCrazyflieLPF2P.Execution.ge Control.quiet tfloat m b Ptrofs.zero Full=Some(Control.quiet,E0,Vsingle x).
Proof.
 intros;cbv[Cexec.do_deref_loc tfloat noattr access_mode type_is_volatile attr_of_type attr_volatile Mem.loadv].
 rewrite Ptrofs.unsigned_zero,zle_true by(change(4<=18446744073709551616);lia);rewrite H;reflexivity.
Qed.
Lemma finite_test_total:forall f e m k id b x Q,
 finite32 x->
 e!id=Some(b,tfloat)->e!FiveCrazyflieLPF2P.Source.___FLOAT_BITS=None->
 Mem.load Mfloat32 m b 0=Some(Vsingle x)->
 (forall mf,OldFrame m mf->Total.total FiveCrazyflieLPF2P.Execution.ge Q(ExprState f(Eval(finite_value x)tint)k e mf))->
 Total.total FiveCrazyflieLPF2P.Execution.ge Q(ExprState f(finite_test id)k e m).
Proof.
 intros f e m k id b x Q FIN LOOK GLOBAL LD END.
 pose proof(finite_cmp_true x FIN)as CMP.
 pose proof(old_frame_refl m)as FRAME.
 pose proof(float_deref m b x LD)as ARG.
 let rec reduce := repeat(progress(
 cbn[finite_test bit_call bit_type Cexec.do_step Cexec.step_expr Cexec.step_exprlist
 Cexec.is_val Cexec.is_loc Cexec.is_val_list Cexec.incontext Cexec.incontext2 Cexec.topred
 Cexec.ret Cexec.expr_final_state List.map List.app fst snd Cexec.sem_cast_arguments classify_fun typeof tfloat tint tuint noattr
 sem_unary_operation sem_notbool bool_val classify_bool sem_binary_operation sem_and sem_binarith classify_binarith sem_cmp classify_cmp sem_cast classify_cast cast_int_int];
 rewrite ?LOOK,?GLOBAL,?bit_symbol,?bit_function,?bit_signature,?bit_address,?ARG,?CMP,?dec_eq_true)) in
 let rec reduce_in IN := repeat(progress(
 cbn[finite_test bit_call bit_type Cexec.do_step Cexec.step_expr Cexec.step_exprlist
 Cexec.is_val Cexec.is_loc Cexec.is_val_list Cexec.incontext Cexec.incontext2 Cexec.topred
 Cexec.ret Cexec.expr_final_state List.map List.app fst snd Cexec.sem_cast_arguments classify_fun typeof tfloat tint tuint noattr
 sem_unary_operation sem_notbool bool_val classify_bool sem_binary_operation sem_and sem_binarith classify_binarith sem_cmp classify_cmp sem_cast classify_cast cast_int_int]in IN;
 rewrite ?LOOK,?GLOBAL,?bit_symbol,?bit_function,?bit_signature,?bit_address,?ARG,?CMP,?dec_eq_true in IN)) in
 let rec dag frame := first[
match goal with|-Total.total _ _ (ExprState _ (Eunop Onotbool(Ebinop Olt(Ebinop Oand(Eval _ _) _ _) _ _) _) _ _ _)=>
 eapply Total.pure_prefix_total with(v:=Vint Int.zero);[reflexivity|
 change(sem_notbool(Val.of_bool(Int.cmpu Clt(Int.and(Float32.to_bits x)(Int.repr 2147483647))(Int.repr 2139095040)))tint Mem.empty=Some(Vint Int.zero));rewrite CMP;reflexivity|apply END;exact frame]end|
 solve[apply END;exact frame]|
 solve[eapply Total.pure_prefix_total with(v:=finite_value x);[reflexivity|cbn[PureEval.pure_rval finite_value typeof tfloat tint tuint noattr sem_unary_operation sem_notbool bool_val classify_bool sem_binary_operation sem_and sem_binarith classify_binarith sem_cmp classify_cmp sem_cast classify_cast cast_int_int];rewrite ?CMP;reflexivity|apply END;exact frame]]|
 match goal with|-Total.total _ _ (Returnstate _ (Kcall _ _ _ _ _) _) =>
 apply Control.return_to_caller_total;dag frame end|
 match goal with|-Total.total _ _ (Callstate(Internal FiveCrazyflieLPF2P.Source.f___FLOAT_BITS)[Vsingle ?z]?base ?cur)=>
 eapply bits_total_cont;[exact I|];
 let freshmem:=fresh "mf"in let NEW:=fresh "BITFRAME"in intros freshmem NEW;
 let LOAD:=fresh "LOAD"in assert(LOAD:Mem.load Mfloat32 freshmem b 0=Some(Vsingle x))by
 (rewrite(old_load _ _ NEW Mfloat32 b 0(loaded_valid _ _ _ _ _ LD));exact LD);
 clear LD ARG;rename LOAD into LD;
 pose proof(float_deref freshmem b x LD)as ARG;
 let F:=fresh "FRAME"in pose proof(old_frame_trans _ _ _ frame NEW)as F;dag F end|
 eapply quiet_successors_total;[
 reflexivity|
 reduce;repeat eexists;cbn[Cexec.expr_final_state];left;reflexivity|
 let IN:=fresh "IN"in intros rule trace next IN;reduce_in IN;
 cbn in IN;repeat match goal with H:_\/_|-_=>destruct H end;try contradiction;
 match goal with H:TR _ _ _=TR _ _ _|-_=>inversion H;subst;clear H end;dag frame]]
 in dag FRAME.
Qed.
Print Assumptions finite_test_total.

