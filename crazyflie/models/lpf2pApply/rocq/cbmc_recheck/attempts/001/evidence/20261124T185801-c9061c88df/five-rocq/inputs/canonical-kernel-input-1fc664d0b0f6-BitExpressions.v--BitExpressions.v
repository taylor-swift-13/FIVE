From Stdlib Require Import List ZArith String.
From compcert Require Import Coqlib Errors Maps Integers Floats AST Values Memory Events Globalenvs Ctypes Cop Csyntax Csyntaxdefs Csem Cexec Smallstep.
From PprzTrigRelationSupport Require Import Total.
From PprzTrigInitSupport Require Import Control SideEffects.
From FivePIDSupport Require Import Bits BitsCalls.
From FiveCrazyfliePID Require Import Source Execution.
Import ListNotations.
Definition bit_type:=Tfunction[tfloat]tuint cc_default.
Definition bit_block:block:=match Genv.find_symbol Execution.ge Source.___FLOAT_BITS with Some b=>b|None=>1%positive end.
Lemma bit_symbol:Genv.find_symbol Execution.ge Source.___FLOAT_BITS=Some bit_block.
Proof. vm_compute;reflexivity. Qed.
Lemma bit_function:Genv.find_funct Execution.ge(Vptr bit_block Ptrofs.zero)=Some(Internal Source.f___FLOAT_BITS).
Proof. vm_compute;reflexivity. Qed.
Lemma bit_signature:type_of_fundef(Internal Source.f___FLOAT_BITS)=bit_type.
Proof. reflexivity. Qed.
Lemma bit_address:forall m,Cexec.do_deref_loc Execution.ge Control.quiet(Tfunction[tfloat]tuint cc_default)m bit_block Ptrofs.zero Full=Some(Control.quiet,E0,Vptr bit_block Ptrofs.zero).
Proof. reflexivity. Qed.
Local Opaque Execution.ge.
Definition bit_call(id:ident):expr:=Ecall(Evalof(Evar Source.___FLOAT_BITS bit_type)bit_type)
 (Econs(Evalof(Evar id tfloat)tfloat)Enil)tuint.
Definition nan_test(id:ident):expr:=Ebinop Ogt(Ebinop Oand(bit_call id)(Eval(Vint(Int.repr 2147483647))tint)tuint)
 (Eval(Vint(Int.repr 2139095040))tint)tint.
Definition nan_value(x:float32):val:=Val.of_bool(Int.cmpu Cgt(Int.and(Float32.to_bits x)(Int.repr 2147483647))(Int.repr 2139095040)).
Lemma fmax_first_test:match fn_body Source.f_fmaxf with Ssequence(Sifthenelse a _ _) _=>a|_=>Eval Vundef tint end=nan_test Source._x.
Proof. reflexivity. Qed.
Lemma loaded_valid:forall ch m b ofs v,Mem.load ch m b ofs=Some v->Mem.valid_block m b.
Proof.
 intros ch m b ofs v L;eapply Mem.valid_access_valid_block;eapply Mem.valid_access_implies;[eapply Mem.load_valid_access;exact L|constructor].
Qed.
Lemma float_deref:forall m b x,Mem.load Mfloat32 m b 0=Some(Vsingle x)->
 Cexec.do_deref_loc Execution.ge Control.quiet tfloat m b Ptrofs.zero Full=Some(Control.quiet,E0,Vsingle x).
Proof.
 intros;cbv[Cexec.do_deref_loc tfloat noattr access_mode type_is_volatile attr_of_type attr_volatile Mem.loadv].
 rewrite Ptrofs.unsigned_zero,zle_true by(change(4<=18446744073709551616);lia);rewrite H;reflexivity.
Qed.
Lemma nan_test_total:forall f e m k id b x Q,
 e!id=Some(b,tfloat)->e!Source.___FLOAT_BITS=None->
 Mem.load Mfloat32 m b 0=Some(Vsingle x)->
 (forall mf,OldFrame m mf->Total.total Execution.ge Q(ExprState f(Eval(nan_value x)tint)k e mf))->
 Total.total Execution.ge Q(ExprState f(nan_test id)k e m).
Proof.
 intros f e m k id b x Q LOOK GLOBAL LD END.
 pose proof(old_frame_refl m)as FRAME.
 pose proof(float_deref m b x LD)as ARG.
 let rec reduce := repeat(progress(
 cbn[nan_test bit_call bit_type Cexec.do_step Cexec.step_expr Cexec.step_exprlist
 Cexec.is_val Cexec.is_loc Cexec.is_val_list Cexec.incontext Cexec.incontext2 Cexec.topred
 Cexec.ret Cexec.expr_final_state List.map List.app fst snd Cexec.sem_cast_arguments classify_fun typeof tfloat tint tuint noattr
 sem_binary_operation sem_and sem_binarith classify_binarith sem_cmp classify_cmp sem_cast classify_cast cast_int_int];
 rewrite ?LOOK,?GLOBAL,?bit_symbol,?bit_function,?bit_signature,?bit_address,?ARG,?dec_eq_true)) in
 let rec reduce_in IN := repeat(progress(
 cbn[nan_test bit_call bit_type Cexec.do_step Cexec.step_expr Cexec.step_exprlist
 Cexec.is_val Cexec.is_loc Cexec.is_val_list Cexec.incontext Cexec.incontext2 Cexec.topred
 Cexec.ret Cexec.expr_final_state List.map List.app fst snd Cexec.sem_cast_arguments classify_fun typeof tfloat tint tuint noattr
 sem_binary_operation sem_and sem_binarith classify_binarith sem_cmp classify_cmp sem_cast classify_cast cast_int_int]in IN;
 rewrite ?LOOK,?GLOBAL,?bit_symbol,?bit_function,?bit_signature,?bit_address,?ARG,?dec_eq_true in IN)) in
 let rec dag frame := first[
 solve[apply END;exact frame]|
 solve[eapply Total.pure_prefix_total with(v:=nan_value x);[reflexivity|reflexivity|apply END;exact frame]]|
 match goal with|-Total.total _ _ (Returnstate _ (Kcall _ _ _ _ _) _) =>
 apply Control.return_to_caller_total;dag frame end|
 match goal with|-Total.total _ _ (Callstate(Internal Source.f___FLOAT_BITS)[Vsingle ?z]?base ?cur)=>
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
Print Assumptions nan_test_total.

Definition sign_test(id:ident):expr:=Ecast(Ebinop Oshr(bit_call id)(Eval(Vint(Int.repr 31))tint)tuint)tint.
Definition sign_bits(x:float32):int:=Int.shru(Float32.to_bits x)(Int.repr 31).
Lemma shift_eval:forall m n,sem_binary_operation Execution.ge Oshr(Vint n)tuint(Vint(Int.repr 31))tint m=Some(Vint(Int.shru n(Int.repr 31))).
Proof. reflexivity. Qed.
Lemma shr_value:forall n,sem_shr(Vint n)tuint(Vint(Int.repr 31))tint=Some(Vint(Int.shru n(Int.repr 31))).
Proof. reflexivity. Qed.
Lemma int_cast_eval:forall m n,sem_cast(Vint n)tuint tint m=Some(Vint n).
Proof. reflexivity. Qed.
Lemma sign_test_total:forall f e m k id b x Q,
 e!id=Some(b,tfloat)->e!Source.___FLOAT_BITS=None->
 Mem.load Mfloat32 m b 0=Some(Vsingle x)->
 (forall mf,OldFrame m mf->Total.total Execution.ge Q(ExprState f(Eval(Vint(sign_bits x))tint)k e mf))->
 Total.total Execution.ge Q(ExprState f(sign_test id)k e m).
Proof.
 intros f e m k id b x Q LOOK GLOBAL LD END.
 pose proof(old_frame_refl m)as FRAME.
 pose proof(float_deref m b x LD)as ARG.
 let rec reduce := repeat(progress(
 cbn[sign_test nan_test bit_call bit_type Cexec.do_step Cexec.step_expr Cexec.step_exprlist
 Cexec.is_val Cexec.is_loc Cexec.is_val_list Cexec.incontext Cexec.incontext2 Cexec.topred
 Cexec.ret Cexec.expr_final_state List.map List.app fst snd Cexec.sem_cast_arguments classify_fun typeof tfloat tint tuint noattr
 sem_binary_operation sem_and sem_binarith classify_binarith sem_cmp classify_cmp sem_cast classify_cast cast_int_int];
 rewrite ?LOOK,?GLOBAL,?bit_symbol,?bit_function,?bit_signature,?bit_address,?shift_eval,?shr_value,?int_cast_eval,?ARG,?dec_eq_true)) in
 let rec reduce_in IN := repeat(progress(
 cbn[sign_test nan_test bit_call bit_type Cexec.do_step Cexec.step_expr Cexec.step_exprlist
 Cexec.is_val Cexec.is_loc Cexec.is_val_list Cexec.incontext Cexec.incontext2 Cexec.topred
 Cexec.ret Cexec.expr_final_state List.map List.app fst snd Cexec.sem_cast_arguments classify_fun typeof tfloat tint tuint noattr
 sem_binary_operation sem_and sem_binarith classify_binarith sem_cmp classify_cmp sem_cast classify_cast cast_int_int]in IN;
 rewrite ?LOOK,?GLOBAL,?bit_symbol,?bit_function,?bit_signature,?bit_address,?shift_eval,?shr_value,?int_cast_eval,?ARG,?dec_eq_true in IN)) in
 let rec dag frame := first[
 solve[apply END;exact frame]|
 solve[eapply Total.pure_prefix_total with(v:=Vint(sign_bits x));[reflexivity|reflexivity|apply END;exact frame]]|
 match goal with|-Total.total _ _ (Returnstate _ (Kcall _ _ _ _ _) _) =>
 apply Control.return_to_caller_total;dag frame end|
 match goal with|-Total.total _ _ (Callstate(Internal Source.f___FLOAT_BITS)[Vsingle ?z]?base ?cur)=>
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
Print Assumptions sign_test_total.

Definition sign_compare(a b:ident):expr:=Ebinop One(sign_test a)(sign_test b)tint.
Definition sign_compare_value(x y:float32):val:=Val.of_bool(Int.cmp Cne(sign_bits x)(sign_bits y)).
Lemma compare_eval:forall m a b,sem_binary_operation Execution.ge One(Vint a)tint(Vint b)tint m=Some(Val.of_bool(Int.cmp Cne a b)).
Proof. reflexivity. Qed.

Inductive ReadStage:=RName|RLocation|RValue.
Inductive SignStage:=BeforeSign(ReadFunction ReadArgument:ReadStage)|AfterBits|AfterShift|SignDone.
Definition read_cost(s:ReadStage):nat:=match s with RName=>2|RLocation=>1|RValue=>0 end.
Definition sign_cost(s:SignStage):nat:=match s with BeforeSign f a=>3+read_cost f+read_cost a|AfterBits=>2|AfterShift=>1|SignDone=>0 end.
Definition read_expr(id:ident)(ty:type)(b:block)(v:val)(s:ReadStage):expr:=match s with
 |RName=>Evalof(Evar id ty)ty|RLocation=>Evalof(Eloc b Ptrofs.zero Full ty)ty|RValue=>Eval v ty end.
Definition sign_res(id:ident)(b:block)(x:float32)(s:SignStage):expr:=match s with
 |BeforeSign rf ra=>Ecast(Ebinop Oshr
 (Ecall(read_expr Source.___FLOAT_BITS bit_type bit_block(Vptr bit_block Ptrofs.zero)rf)
 (Econs(read_expr id tfloat b(Vsingle x)ra)Enil)tuint)(Eval(Vint(Int.repr 31))tint)tuint)tint
 |AfterBits=>Ecast(Ebinop Oshr(Eval(Vint(Float32.to_bits x))tuint)(Eval(Vint(Int.repr 31))tint)tuint)tint
 |AfterShift=>Ecast(Eval(Vint(sign_bits x))tuint)tint
 |SignDone=>Eval(Vint(sign_bits x))tint end.
Definition pair_cost(ss:SignStage*SignStage):nat:=sign_cost(fst ss)+sign_cost(snd ss).
Definition stages:list SignStage:=[BeforeSign RName RName;BeforeSign RName RLocation;BeforeSign RName RValue;
 BeforeSign RLocation RName;BeforeSign RLocation RLocation;BeforeSign RLocation RValue;
 BeforeSign RValue RName;BeforeSign RValue RLocation;BeforeSign RValue RValue;AfterBits;AfterShift;SignDone].
Lemma sign_compare_res_total:forall f e original k id1 b1 x id2 b2 y Q,
 e!id1=Some(b1,tfloat)->e!id2=Some(b2,tfloat)->e!Source.___FLOAT_BITS=None->
 (forall mf,OldFrame original mf->Total.total Execution.ge Q(ExprState f(Eval(sign_compare_value x y)tint)k e mf))->
 forall ss m,Mem.load Mfloat32 m b1 0=Some(Vsingle x)->Mem.load Mfloat32 m b2 0=Some(Vsingle y)->
 OldFrame original m->Total.total Execution.ge Q
 (ExprState f(Ebinop One(sign_res id1 b1 x(fst ss))(sign_res id2 b2 y(snd ss))tint)k e m).
Proof.
 intros f e original k id1 b1 x id2 b2 y Q LOOK1 LOOK2 GLOBAL END.
 apply(well_founded_induction(well_founded_ltof _ pair_cost)(fun ss=>forall m,
 Mem.load Mfloat32 m b1 0=Some(Vsingle x)->Mem.load Mfloat32 m b2 0=Some(Vsingle y)->OldFrame original m->
 Total.total Execution.ge Q(ExprState f(Ebinop One(sign_res id1 b1 x(fst ss))(sign_res id2 b2 y(snd ss))tint)k e m))).
 intros[s1 s2]IH m LX LY FRAME;cbn[fst snd].
 destruct s1 as[rf1 ra1| | |];destruct s2 as[rf2 ra2| | |];
 try destruct rf1;try destruct ra1;try destruct rf2;try destruct ra2.
 all:pose proof(float_deref m b1 x LX)as ARGX;pose proof(float_deref m b2 y LY)as ARGY.
 all:let rec reduce := repeat(progress(
 cbn[sign_res read_expr bit_type Cexec.do_step Cexec.step_expr Cexec.step_exprlist
 Cexec.is_val Cexec.is_loc Cexec.is_val_list Cexec.incontext Cexec.incontext2 Cexec.topred
 Cexec.ret Cexec.expr_final_state List.map List.app fst snd Cexec.sem_cast_arguments classify_fun typeof tfloat tint tuint noattr
 sem_binary_operation sem_and sem_binarith classify_binarith sem_cmp classify_cmp sem_cast classify_cast cast_int_int];
 rewrite ?LOOK1,?LOOK2,?GLOBAL,?bit_symbol,?bit_function,?bit_signature,?bit_address,?shift_eval,?shr_value,?int_cast_eval,?compare_eval,?ARGX,?ARGY,?dec_eq_true)) in
 let rec reduce_in IN := repeat(progress(
 cbn[sign_res read_expr bit_type Cexec.do_step Cexec.step_expr Cexec.step_exprlist
 Cexec.is_val Cexec.is_loc Cexec.is_val_list Cexec.incontext Cexec.incontext2 Cexec.topred
 Cexec.ret Cexec.expr_final_state List.map List.app fst snd Cexec.sem_cast_arguments classify_fun typeof tfloat tint tuint noattr
 sem_binary_operation sem_and sem_binarith classify_binarith sem_cmp classify_cmp sem_cast classify_cast cast_int_int]in IN;
 rewrite ?LOOK1,?LOOK2,?GLOBAL,?bit_symbol,?bit_function,?bit_signature,?bit_address,?shift_eval,?shr_value,?int_cast_eval,?compare_eval,?ARGX,?ARGY,?dec_eq_true in IN)) in
 let read_stage a:=lazymatch a with
 |Evalof(Evar _ _) _=>constr:(RName)
 |Evalof(Eloc _ _ _ _) _=>constr:(RLocation)
 |Eval _ _=>constr:(RValue)end in
 let sign_stage a:=lazymatch a with
 |Eval _ _=>constr:(SignDone)
 |Ecast(Eval _ _) _=>constr:(AfterShift)
 |Ecast(Ebinop Oshr(Eval _ _) _ _) _=>constr:(AfterBits)
 |Ecast(Ebinop Oshr(Ecall ?rf(Econs ?ra Enil)_) _ _) _=>
 let sf:=read_stage rf in let sa:=read_stage ra in constr:(BeforeSign sf sa)end in
 let useIH frame:=lazymatch goal with|-Total.total _ _ (ExprState _ (Ebinop One ?aa ?bb _) _ _ _) =>
 let ss1:=sign_stage aa in let ss2:=sign_stage bb in
 eapply(IH(ss1,ss2));[unfold ltof;cbv[pair_cost sign_cost read_cost fst snd Nat.add];lia|exact LX|exact LY|exact frame]end in
 first[solve[eapply Total.pure_prefix_total with(v:=sign_compare_value x y);[reflexivity|reflexivity|apply END;exact FRAME]]|
 eapply quiet_successors_total;[
 reflexivity|
 reduce;repeat eexists;cbn[Cexec.expr_final_state];left;reflexivity|
 let IN:=fresh "IN"in intros rule trace next IN;reduce_in IN;
 cbn in IN;repeat match goal with H:_\/_|-_=>destruct H end;try contradiction;
 match goal with H:TR _ _ _=TR _ _ _|-_=>inversion H;subst;clear H end;
 first[useIH FRAME|
 eapply bits_total_cont;[exact I|];
 let freshmem:=fresh "mf"in let NEW:=fresh "BITFRAME"in intros freshmem NEW;
 let LOADX:=fresh "LOADX"in assert(LOADX:Mem.load Mfloat32 freshmem b1 0=Some(Vsingle x))by
 (rewrite(old_load _ _ NEW Mfloat32 b1 0(loaded_valid _ _ _ _ _ LX));exact LX);
 let LOADY:=fresh "LOADY"in assert(LOADY:Mem.load Mfloat32 freshmem b2 0=Some(Vsingle y))by
 (rewrite(old_load _ _ NEW Mfloat32 b2 0(loaded_valid _ _ _ _ _ LY));exact LY);
 clear LX LY ARGX ARGY;rename LOADX into LX;rename LOADY into LY;
 let F:=fresh "FRAME"in pose proof(old_frame_trans _ _ _ FRAME NEW)as F;
 apply Control.return_to_caller_total;useIH F]]].
Qed.
Theorem sign_compare_total:forall f e m k id1 b1 x id2 b2 y Q,
 e!id1=Some(b1,tfloat)->e!id2=Some(b2,tfloat)->e!Source.___FLOAT_BITS=None->
 Mem.load Mfloat32 m b1 0=Some(Vsingle x)->Mem.load Mfloat32 m b2 0=Some(Vsingle y)->
 (forall mf,OldFrame m mf->Total.total Execution.ge Q(ExprState f(Eval(sign_compare_value x y)tint)k e mf))->
 Total.total Execution.ge Q(ExprState f(sign_compare id1 id2)k e m).
Proof.
 intros f e m k id1 b1 x id2 b2 y Q L1 L2 G LX LY END.
 change(Total.total Execution.ge Q(ExprState f
 (Ebinop One(sign_res id1 b1 x(BeforeSign RName RName))(sign_res id2 b2 y(BeforeSign RName RName))tint)k e m)).
 eapply(sign_compare_res_total f e m k id1 b1 x id2 b2 y Q L1 L2 G END
 (BeforeSign RName RName,BeforeSign RName RName)m LX LY(old_frame_refl m)).
Qed.
Print Assumptions sign_compare_total.
