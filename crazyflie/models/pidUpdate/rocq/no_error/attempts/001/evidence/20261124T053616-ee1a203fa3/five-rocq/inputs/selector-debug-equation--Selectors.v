From Stdlib Require Import List ZArith Bool.
From compcert Require Import Coqlib Maps Integers Floats AST Values Memory Events Globalenvs Ctypes Cop Csyntax Csyntaxdefs Csem Cexec.
From PprzTrigRelationSupport Require Import Total.
From PprzTrigInitSupport Require Import Control SideEffects.
From FivePIDSupport Require Import Bits BitsCalls BitExpressions.
From FiveCrazyfliePID Require Import Source Execution.
Import ListNotations.
Definition float_read(id:ident):expr:=Evalof(Evar id tfloat)tfloat.
Definition sign_select(id it iff:ident):expr:=Econdition(sign_test id)(float_read it)(float_read iff)tfloat.
Definition sign_select_value(x vt vf:float32):val:=Vsingle(if Int.eq(sign_bits x)Int.zero then vf else vt).
Lemma same_float_cast:forall x m,sem_cast(Vsingle x)tfloat tfloat m=Some(Vsingle x).
Proof. reflexivity. Qed.
Lemma same_int_cast:forall x m,sem_cast(Vint x)tint tint m=Some(Vint x).
Proof. reflexivity. Qed.
Lemma bool_of_bool:forall b m,bool_val(Val.of_bool b)tint m=Some b.
Proof. intros b m;destruct b;reflexivity. Qed.
Theorem sign_select_total:forall f e m k id b x it bt vt iff bf vf Q,
 e!id=Some(b,tfloat)->e!it=Some(bt,tfloat)->e!iff=Some(bf,tfloat)->e!Source.___FLOAT_BITS=None->
 Mem.load Mfloat32 m b 0=Some(Vsingle x)->Mem.load Mfloat32 m bt 0=Some(Vsingle vt)->Mem.load Mfloat32 m bf 0=Some(Vsingle vf)->
 (forall mf,OldFrame m mf->Total.total Execution.ge Q(ExprState f(Eval(sign_select_value x vt vf)tfloat)k e mf))->
 Total.total Execution.ge Q(ExprState f(sign_select id it iff)k e m).
Proof.
 intros f e m k id b x it bt vt iff bf vf Q LOOK LOOKT LOOKF GLOBAL LD LT LF END.
 destruct(Int.eq(sign_bits x)Int.zero)eqn:SZ;
 unfold sign_bits in SZ;unfold sign_select_value,sign_bits in END;rewrite SZ in END;
 pose proof(old_frame_refl m)as FRAME;
 pose proof(float_deref m b x LD)as ARG;
 pose proof(float_deref m bt vt LT)as ARGT;
 pose proof(float_deref m bf vf LF)as ARGF.
 all:let rec reduce := repeat(progress(
 cbn[sign_select float_read sign_test bit_call bit_type Cexec.do_step Cexec.step_expr Cexec.step_exprlist
 Cexec.is_val Cexec.is_loc Cexec.is_val_list Cexec.incontext Cexec.incontext2 Cexec.topred
 Cexec.ret Cexec.expr_final_state List.map List.app fst snd Cexec.sem_cast_arguments classify_fun typeof tfloat tint tuint noattr
 sem_binary_operation bool_val];
 rewrite ?LOOK,?LOOKT,?LOOKF,?GLOBAL,?bit_symbol,?bit_function,?bit_signature,?bit_address,
 ?shift_eval,?shr_value,?same_float_cast,?same_int_cast,?int_cast_eval,?ARG,?ARGT,?ARGF,?SZ,?dec_eq_true)) in
 let rec reduce_in IN := repeat(progress(
 cbn[sign_select float_read sign_test bit_call bit_type Cexec.do_step Cexec.step_expr Cexec.step_exprlist
 Cexec.is_val Cexec.is_loc Cexec.is_val_list Cexec.incontext Cexec.incontext2 Cexec.topred
 Cexec.ret Cexec.expr_final_state List.map List.app fst snd Cexec.sem_cast_arguments classify_fun typeof tfloat tint tuint noattr
 sem_binary_operation bool_val]in IN;
 rewrite ?LOOK,?LOOKT,?LOOKF,?GLOBAL,?bit_symbol,?bit_function,?bit_signature,?bit_address,
 ?shift_eval,?shr_value,?same_float_cast,?same_int_cast,?int_cast_eval,?ARG,?ARGT,?ARGF,?SZ,?dec_eq_true in IN)) in
 let rec dag frame := first[
 solve[apply END;exact frame]|
 match goal with|-Total.total _ _ (Returnstate _ (Kcall _ _ _ _ _) _) =>apply Control.return_to_caller_total;dag frame end|
 match goal with|-Total.total _ _ (Callstate(Internal Source.f___FLOAT_BITS)[Vsingle ?z]?base ?cur)=>
 eapply bits_total_cont;[exact I|];let freshmem:=fresh "mf"in let NEW:=fresh "BITFRAME"in intros freshmem NEW;
 let LOAD:=fresh "LOAD"in assert(LOAD:Mem.load Mfloat32 freshmem b 0=Some(Vsingle x))by(rewrite(old_load _ _ NEW Mfloat32 b 0(loaded_valid _ _ _ _ _ LD));exact LD);
 let LOADT:=fresh "LOADT"in assert(LOADT:Mem.load Mfloat32 freshmem bt 0=Some(Vsingle vt))by(rewrite(old_load _ _ NEW Mfloat32 bt 0(loaded_valid _ _ _ _ _ LT));exact LT);
 let LOADF:=fresh "LOADF"in assert(LOADF:Mem.load Mfloat32 freshmem bf 0=Some(Vsingle vf))by(rewrite(old_load _ _ NEW Mfloat32 bf 0(loaded_valid _ _ _ _ _ LF));exact LF);
 clear LD LT LF ARG ARGT ARGF;rename LOAD into LD;rename LOADT into LT;rename LOADF into LF;
 pose proof(float_deref freshmem b x LD)as ARG;pose proof(float_deref freshmem bt vt LT)as ARGT;pose proof(float_deref freshmem bf vf LF)as ARGF;
 let F:=fresh "FRAME"in pose proof(old_frame_trans _ _ _ frame NEW)as F;dag F end|
 eapply quiet_successors_total;[reflexivity|
 reduce;repeat eexists;cbn[Cexec.expr_final_state];left;reflexivity|
 let IN:=fresh "IN"in intros rule trace next IN;reduce_in IN;
 cbn in IN;repeat match goal with H:_\/_|-_=>destruct H end;try contradiction;
 match goal with H:TR _ _ _=TR _ _ _|-_=>inversion H;subst;clear H end;dag frame]|match goal with|-?G=>idtac "STUCK" G;match type of SZ with?T=>idtac "SZ" T end end]
 in dag FRAME.
Qed.
Print Assumptions sign_select_total.
