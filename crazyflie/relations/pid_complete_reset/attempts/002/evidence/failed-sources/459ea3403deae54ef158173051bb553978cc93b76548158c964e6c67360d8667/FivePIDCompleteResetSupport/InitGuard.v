From Stdlib Require Import List ZArith Lia Bool.
From compcert Require Import Coqlib Maps Integers Floats AST Values Memory Events Ctypes Cop Csyntax Csyntaxdefs Csem Cexec Cstrategy.
From PprzTrigRelationSupport Require Import Total.
From PprzTrigInitSupport Require Import Control SideEffects.
From FivePIDSupport Require Import Contract Bits BitExpressions.
From FiveLPSupport Require Import Contract.
From FivePIDCompleteReset Require Import Spec.
From FivePIDCompleteResetSupport Require Import Initializer InitializerMath.
Import ListNotations.
Local Open Scope Z_scope.
Local Opaque FE.ge.
Definition init_guard:expr:=match fn_body FS.f_lpf2pInit with Ssequence(Sifthenelse cond _ _) _=>cond|_=>Eval Vundef tint end.
Definition null_expr(done:bool):expr:=if done then Eval(Vlong Int64.zero)(tptr tvoid)else Ecast(Eval(Vint Int.zero)tint)(tptr tvoid).
Definition cutoff_compare(bc:block)(cutoff:float32)(r:ReadStage):expr:=Ebinop Ole(read_expr FS._cutoff_freq tfloat bc(Vsingle cutoff)r)(Eval(Vsingle Float32.zero)tfloat)tint.
Inductive GuardStage:=GLeft(r:ReadStage)(n:bool)|GLeftFalse|GRight(r:ReadStage)|GRightFalse|GDone.
Definition guard_cost(st:GuardStage):nat:=match st with GLeft r n=>6+read_cost r+(if n then 0 else 1)|GLeftFalse=>5|GRight r=>2+read_cost r|GRightFalse=>1|GDone=>0 end.
Definition guard_res(bp bc b:block)(p:ptrofs)(cutoff:float32)(st:GuardStage):expr:=match st with
 |GLeft r n=>Eseqor(Ebinop Oeq(read_expr FS._lpfData Initializer.lp_pointer_type bp(Vptr b p)r)(null_expr n)tint)(cutoff_compare bc cutoff RName)tint
 |GLeftFalse=>Eseqor(Eval(Vint Int.zero)tint)(cutoff_compare bc cutoff RName)tint
 |GRight r=>Eparen(cutoff_compare bc cutoff r)type_bool tint
 |GRightFalse=>Eparen(Eval(Vint Int.zero)tint)type_bool tint
 |GDone=>Eval(Vint Int.zero)tint end.
Lemma pointer_compare:forall m b p s,LPMemory m b p s->
 sem_binary_operation FE.ge Oeq(Vptr b p)Initializer.lp_pointer_type(Vlong Int64.zero)(tptr tvoid)m=Some(Vint Int.zero).
Proof.
 intros m b p s MEM.
 assert(VP:Mem.valid_pointer m b(base p)=true).
 { apply Mem.valid_pointer_nonempty_perm;pose proof(lp_write _ _ _ _ MEM 0%nat ltac:(lia))as[R A].
   replace(base p+float_offset 0%nat)with(base p)in R by(reflexivity||unfold float_offset;lia).
   eapply Mem.perm_implies;[apply R;cbn[size_chunk];lia|constructor]. }
 cbv[sem_binary_operation sem_cmp classify_cmp cmp_ptr Initializer.lp_pointer_type tptr Archi.ptr64 Val.cmplu_bool].
 unfold FivePIDSupport.Contract.base in VP. rewrite VP;reflexivity.
Qed.
Lemma cutoff_false:forall m cutoff,Float32.cmp Cle cutoff Float32.zero=false->
 sem_binary_operation FE.ge Ole(Vsingle cutoff)tfloat(Vsingle Float32.zero)tfloat m=Some(Vint Int.zero).
Proof. intros;change(Some(Val.of_bool(Float32.cmp Cle cutoff Float32.zero))=Some(Vint Int.zero));rewrite H;reflexivity. Qed.
Theorem guard_total:forall f e m k bp bc b p s cutoff Q,
 e!FS._lpfData=Some(bp,Initializer.lp_pointer_type)->e!FS._cutoff_freq=Some(bc,tfloat)->
 Mem.load Mptr m bp 0=Some(Vptr b p)->Mem.load Mfloat32 m bc 0=Some(Vsingle cutoff)->
 LPMemory m b p s->Float32.cmp Cle cutoff Float32.zero=false->
 Total.total FE.ge Q(ExprState f(Eval(Vint Int.zero)tint)k e m)->
 Total.total FE.ge Q(ExprState f init_guard k e m).
Proof.
 intros f e m k bp bc b p s cutoff Q PL CL PD CD OBJECT POS END.
 assert(PDEREF:Cexec.do_deref_loc FE.ge Control.quiet Initializer.lp_pointer_type m bp Ptrofs.zero Full=Some(Control.quiet,E0,Vptr b p)).
 { cbv[Cexec.do_deref_loc Initializer.lp_pointer_type tptr noattr access_mode type_is_volatile attr_of_type attr_volatile Mem.loadv];rewrite Ptrofs.unsigned_zero,zle_true by(change(8<=18446744073709551616);lia);rewrite PD;reflexivity. }
 assert(CDEREF:Cexec.do_deref_loc FE.ge Control.quiet tfloat m bc Ptrofs.zero Full=Some(Control.quiet,E0,Vsingle cutoff)).
 { cbv[Cexec.do_deref_loc tfloat noattr access_mode type_is_volatile attr_of_type attr_volatile Mem.loadv];rewrite Ptrofs.unsigned_zero,zle_true by(change(4<=18446744073709551616);lia);rewrite CD;reflexivity. }
 pose proof(pointer_compare m b p s OBJECT)as PCMP;pose proof(cutoff_false m cutoff POS)as CCMP.
 assert(NULLCAST:sem_cast(Vint Int.zero)tint(tptr tvoid)m=Some(Vlong Int64.zero))by reflexivity.
 assert(BOOLCAST:sem_cast(Vint Int.zero)tint type_bool m=Some(Vint Int.zero))by reflexivity.
 assert(OUTCAST:sem_cast(Vint Int.zero)type_bool tint m=Some(Vint Int.zero))by reflexivity.
 assert(BV0:bool_val(Vint Int.zero)tint m=Some false)by reflexivity.
 assert(ALL:forall st,Total.total FE.ge Q(ExprState f(guard_res bp bc b p cutoff st)k e m)).
 { apply(well_founded_induction(well_founded_ltof _ guard_cost));intros st IH;destruct st as[r n| |r| |];try destruct r;try destruct n.
   all:match goal with|-Total.total _ _ (ExprState _ (guard_res _ _ _ _ _ ?state) _ _ _)=>idtac "GUARD CASE" state end.
   all:let rec reduce:=repeat(progress(cbn[guard_res null_expr cutoff_compare read_expr Cexec.do_step Cexec.step_expr Cexec.step_exprlist Cexec.is_val Cexec.is_loc Cexec.is_val_list Cexec.incontext Cexec.incontext2 Cexec.topred Cexec.ret Cexec.expr_final_state List.map List.app fst snd typeof tfloat tint tbool tptr noattr sem_cast classify_cast typeconv type_bool];rewrite ?PL,?CL,?PDEREF,?CDEREF,?PCMP,?CCMP,?NULLCAST,?BOOLCAST,?OUTCAST,?BV0,?dec_eq_true))in
   let rec reduce_in IN:=repeat(progress(cbn[guard_res null_expr cutoff_compare read_expr Cexec.do_step Cexec.step_expr Cexec.step_exprlist Cexec.is_val Cexec.is_loc Cexec.is_val_list Cexec.incontext Cexec.incontext2 Cexec.topred Cexec.ret Cexec.expr_final_state List.map List.app fst snd typeof tfloat tint tbool tptr noattr sem_cast classify_cast typeconv type_bool]in IN;rewrite ?PL,?CL,?PDEREF,?CDEREF,?PCMP,?CCMP,?NULLCAST,?BOOLCAST,?OUTCAST,?BV0,?dec_eq_true in IN))in
   let stage a:=lazymatch a with Evalof(Evar _ _) _=>constr:(RName)|Evalof(Eloc _ _ _ _) _=>constr:(RLocation)|Eval _ _=>constr:(RValue)end in
   let useIH:=match goal with|-Total.total _ _ ?nextstate=>idtac "GUARD NEXT" nextstate end;lazymatch goal with|-Total.total _ _ (ExprState _ ?a _ _ _)=>
     let next:=lazymatch a with
     |Eseqor(Ebinop Oeq ?rp ?np _) _ _=>let rr:=stage rp in let nn:=lazymatch np with Eval _ _=>constr:(true)|_=>constr:(false)end in constr:(GLeft rr nn)
     |Eseqor(Eval _ _) _ _=>constr:(GLeftFalse)
     |Eparen(cutoff_compare _ _ ?rr) _ _=>constr:(GRight rr)
     |Eparen(Ebinop Ole ?rc _ _) _ _=>let rr:=stage rc in constr:(GRight rr)
     |Eparen(Eval _ _) _ _=>constr:(GRightFalse)
     |Eval _ _=>constr:(GDone)end in idtac "GUARD TAG" next;apply(IH next);idtac "GUARD APPLIED";match goal with|-?bound=>idtac "GUARD BOUND" bound end;unfold ltof;cbv[guard_cost read_cost Nat.add];lia;idtac "GUARD CLOSED" end in
   match goal with|-Total.total _ _ (ExprState _ (guard_res _ _ _ _ _ ?state) _ _ _)=>idtac "GUARD PROCESS" state end;tryif (exact END) then idtac else (eapply quiet_successors_total;[reflexivity|reduce;repeat eexists;cbn[Cexec.expr_final_state];left;reflexivity|intros rule tr next IN;reduce_in IN;cbn in IN;repeat match goal with H:_\/_|-_=>destruct H end;try contradiction;match goal with H:TR _ _ _=TR _ _ _|-_=>inversion H;subst;clear H|_=>match goal with|-?badgoal=>idtac "GUARD BAD GOAL" badgoal end;match goal with badhyp:?badtype|-_=>idtac "GUARD BAD HYP" badtype end;fail end;useIH]). }
 exact(ALL(GLeft RName false)).
Qed.
Print Assumptions guard_total.
