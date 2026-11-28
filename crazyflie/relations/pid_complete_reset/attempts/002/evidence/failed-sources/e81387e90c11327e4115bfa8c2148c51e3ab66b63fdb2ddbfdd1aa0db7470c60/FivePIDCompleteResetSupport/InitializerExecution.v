From Stdlib Require Import List ZArith Lia FunctionalExtensionality.
From compcert Require Import Coqlib Errors Maps Integers Floats AST Values Memory Events Globalenvs Ctypes Cop Csyntax Csyntaxdefs Csem Cexec Cstrategy.
From PprzTrigRelationSupport Require Import Total.
From PprzTrigInitSupport Require Import Control.
From FiveGuidanceAllOrder Require Import PureDenotation AtomicDenotation.
From FiveStabEulerSupport Require Import CallPrefix.
From FivePIDSupport Require Import Contract Bits Memory Atomic CallMemory.
From FiveLPSupport Require Import Contract Memory.
From FivePIDCompleteReset Require Import Spec.
From FivePIDCompleteResetSupport Require Import Initializer MathContext MathAssign InitializerMath InitializerLocals InitializerBody.
Require FivePIDCompleteResetAttempt001.Proof.
Import ListNotations.
Local Open Scope Z_scope.
Local Opaque FE.ge.
Lemma cosine_total:forall sample cutoff T C m base Q,MathInterface sample cutoff T C->
 Total.total FE.ge Q(Returnstate(Vsingle(cosine C))base m)->
 Total.total FE.ge Q(Callstate cosine_fd[Vsingle(Float32.div pi32 four32)]base m).
Proof. intros;eapply FivePIDCompleteResetAttempt001.Proof.external_call_totality with(name:="cosf"%string)(sample:=sample)(cutoff:=cutoff)(T:=T)(C:=C);[exact H|right;auto|exact H0]. Qed.
Definition tangent_block:block:=match Genv.find_symbol FE.ge FS._tanf with Some b=>b|None=>1%positive end.
Definition tangent_fd:Csyntax.fundef:=External(math_external "tanf"%string)[tfloat]tfloat cc_default.
Lemma tangent_symbol:Genv.find_symbol FE.ge FS._tanf=Some tangent_block.
Proof. vm_compute;reflexivity. Qed.
Lemma tangent_function:Genv.find_funct FE.ge(Vptr tangent_block Ptrofs.zero)=Some tangent_fd.
Proof. vm_compute;reflexivity. Qed.
Definition tangent_argument:=Ebinop Odiv(Eval(Vsingle pi32)tfloat)(local_float FS._fr)tfloat.
Definition tangent_call:=Ecall(Evalof(Evar FS._tanf cosine_type)cosine_type)(Econs tangent_argument Enil)tfloat.
Lemma tangent_source:rhs 1%nat=tangent_call.
Proof. reflexivity. Qed.
Lemma tangent_pure_call:forall e m bf sample cutoff,e!FS._tanf=None->e!FS._fr=Some(bf,tfloat)->
 Mem.load Mfloat32 m bf 0=Some(Vsingle(Float32.div sample cutoff))->
 CallPrefix.pure_call FE.ge e m tangent_call tangent_fd[Vsingle(angle sample cutoff)]tfloat.
Proof.
 intros e m bf sample cutoff GLOBAL LOOK LOAD.
 assert(FUN:PureDenotation.pure_rval FE.ge e m(Evalof(Evar FS._tanf cosine_type)cosine_type)=Some(Vptr tangent_block Ptrofs.zero)).
 { eapply pure_read;[reflexivity| |reflexivity];cbn[PureDenotation.pure_lval];rewrite GLOBAL,tangent_symbol;reflexivity. }
 assert(ARG:PureDenotation.pure_rval FE.ge e m tangent_argument=Some(Vsingle(angle sample cutoff))).
 { unfold tangent_argument,angle;eapply float_binop;[reflexivity|reflexivity|reflexivity|eapply local_value;[exact LOOK|exact LOAD]|reflexivity]. }
 exists(Evalof(Evar FS._tanf cosine_type)cosine_type),(Econs tangent_argument Enil),(Vptr tangent_block Ptrofs.zero),(Econs(Eval(Vsingle(angle sample cutoff))tfloat)Enil).
 split;[reflexivity|];split;[reflexivity|];split;[reflexivity|];split;[exact FUN|];split.
 - change(match PureDenotation.pure_rval FE.ge e m tangent_argument with Some v=>Some(Econs(Eval v tfloat)Enil)|None=>None end=Some(Econs(Eval(Vsingle(angle sample cutoff))tfloat)Enil));rewrite ARG;reflexivity.
 - eapply red_call with(tyargs:=[tfloat])(tyres:=tfloat)(cconv:=cc_default);[exact tangent_function|repeat constructor;reflexivity|reflexivity|reflexivity].
Qed.
Lemma tangent_total:forall sample cutoff T C m base Q,MathInterface sample cutoff T C->
 Total.total FE.ge Q(Returnstate(Vsingle(ohm T sample cutoff))base m)->
 Total.total FE.ge Q(Callstate tangent_fd[Vsingle(angle sample cutoff)]base m).
Proof. intros;eapply FivePIDCompleteResetAttempt001.Proof.external_call_totality with(name:="tanf"%string)(sample:=sample)(cutoff:=cutoff)(T:=T)(C:=C);[exact H|left;auto|exact H0]. Qed.
Lemma ctx_value:forall original e m loc b p s known id x,InitContext original e m loc b p s known->In id float_ids->known id=Some x->
 PureDenotation.pure_rval FE.ge e m(local_float id)=Some(Vsingle x).
Proof. intros;eapply local_value;[eapply ctx_floats;eauto|eapply ctx_float_load;eauto]. Qed.
Definition final_known(sample cutoff:float32)(T C:float32->float32):Known:=
 put_known(put_known(put_known(initial_known sample cutoff)FS._fr(Float32.div sample cutoff))FS._ohm(ohm T sample cutoff))FS._c(denominator T C sample cutoff).
Definition filter_initialized(s:Snapshot)(sample cutoff:float32)(T C:float32->float32)(j:nat):float32:=match j with
 |0%nat=>a1 T C sample cutoff|1%nat=>a2 T C sample cutoff|2%nat=>b0 T C sample cutoff
 |3%nat=>Float32.mul two32(b0 T C sample cutoff)|4%nat=>b0 T C sample cutoff
 |5%nat=>Float32.zero|6%nat=>Float32.zero|_=>s j end.
Theorem body_total:forall original e m loc b p s sample cutoff T C base Q,
 MathInterface sample cutoff T C->InitContext original e m loc b p s(initial_known sample cutoff)->
 (forall mf,InitContext original e mf loc b p(filter_initialized s sample cutoff T C)(final_known sample cutoff T C)->
 Total.total FE.ge Q(State FS.f_lpf2pSetCutoffFreq Sskip base e mf))->
 Total.total FE.ge Q(State FS.f_lpf2pSetCutoffFreq(fn_body FS.f_lpf2pSetCutoffFreq)base e m).
Proof.
 intros original e m loc b p s sample cutoff T C base Q MI START END.
 let known CTX id x:=eapply ctx_value;[exact CTX|cbn[float_ids];auto 10|cbn[put_known initial_known peq];reflexivity] in
 let rec evaluate CTX:=first[reflexivity|
 lazymatch goal with
 | |-PureDenotation.pure_rval _ _ _ (Evalof(Evar ?id tfloat)tfloat)=Some(Vsingle ?x)=>known CTX id x
 | |-PureDenotation.pure_rval _ _ _ (Evalof(Efield _ ?id tfloat)tfloat)=Some(Vsingle _)=>
 let field_index:=lazymatch id with FS._a1=>constr:(0%nat)|FS._a2=>constr:(1%nat)|FS._b0=>constr:(2%nat)|FS._b1=>constr:(3%nat)|FS._b2=>constr:(4%nat)|FS._delay_element_1=>constr:(5%nat)|FS._delay_element_2=>constr:(6%nat)end in
 pose proof(lp_value _ _ _ _ _ _ _ _ field_index CTX ltac:(lia))as READ;cbv[put Nat.eq_dec nat_rec nat_rect]in READ;exact READ
 end|
 eapply float_binop;[reflexivity|reflexivity|evaluate CTX|evaluate CTX|reflexivity]] in
 let rec run CTX:=lazymatch goal with
 | |-Total.total _ _ (State _ (Ssequence _ _) _ _ _)=>apply Control.sequence_total;run CTX
 | |-Total.total _ _ (State _ Sskip(Kseq _ _) _ _)=>apply Control.skip_sequence_total;run CTX
 | |-Total.total _ _ (State _ (Sdo(Eassign(Evar FS._fr _) ?rhs _)) _ _ _)=>
 idtac "SOURCE FR";eapply pure_local_assignment with(id:=FS._fr)(x:=Float32.div sample cutoff);[exact CTX|cbn[float_ids];auto 10|reflexivity|reflexivity|evaluate CTX|let mf:=fresh "mf"in let NEW:=fresh "LIVE"in intros mf NEW;run NEW]
 | |-Total.total _ _ (State _ (Sdo(Eassign(Evar FS._ohm _) ?a _)) _ _ _)=>
 idtac "SOURCE OHM";eapply math_local_assignment with(id:=FS._ohm)(rhs:=rhs 1%nat)(norm:=Eval(Vsingle(ohm T sample cutoff))tfloat)(x:=ohm T sample cutoff)(fd:=tangent_fd)(args:=[Vsingle(angle sample cutoff)])(result:=ohm T sample cutoff);
 [exact CTX|cbn[float_ids];auto 10|apply MathContext.pending_call;rewrite tangent_source;apply tangent_pure_call with(bf:=loc FS._fr);[exact(ctx_tan _ _ _ _ _ _ _ _ CTX)|apply(ctx_floats _ _ _ _ _ _ _ _ CTX);cbn[float_ids];auto 10|apply(ctx_float_load _ _ _ _ _ _ _ _ CTX);[cbn[float_ids];auto 10|change(Some(Float32.div sample cutoff)=Some(Float32.div sample cutoff));reflexivity]]|reflexivity|reflexivity|intros;apply tangent_total with(sample:=sample)(cutoff:=cutoff)(T:=T)(C:=C);assumption|let mf:=fresh "mf"in let NEW:=fresh "LIVE"in intros mf NEW;run NEW]
 | |-Total.total _ _ (State _ (Sdo(Eassign(Evar FS._c _) ?a _)) _ _ _)=>
 idtac "SOURCE C";eapply math_local_assignment with(id:=FS._c)(rhs:=rhs 2%nat)(norm:=erase(rhs 2%nat)(cosine C))(x:=denominator T C sample cutoff)(fd:=cosine_fd)(args:=[Vsingle(Float32.div pi32 four32)])(result:=cosine C);
 [exact CTX|cbn[float_ids];auto 10|apply c_pending;exact(ctx_cos _ _ _ _ _ _ _ _ CTX)|reflexivity|eapply c_value with(bo:=loc FS._ohm);[apply(ctx_floats _ _ _ _ _ _ _ _ CTX);cbn[float_ids];auto 10|apply(ctx_float_load _ _ _ _ _ _ _ _ CTX);[cbn[float_ids];auto 10|change(Some(ohm T sample cutoff)=Some(ohm T sample cutoff));reflexivity]]|intros;apply cosine_total with(sample:=sample)(cutoff:=cutoff)(T:=T)(C:=C);assumption|let mf:=fresh "mf"in let NEW:=fresh "LIVE"in intros mf NEW;run NEW]
 | |-Total.total _ _ (State _ (Sdo(Eassign(Efield _ FS._a2 _) ?a _)) _ _ _)=>
 idtac "SOURCE A2";eapply math_field_assignment with(j:=1%nat)(rhs:=rhs 7%nat)(norm:=erase(rhs 7%nat)(cosine C))(x:=a2 T C sample cutoff)(fd:=cosine_fd)(args:=[Vsingle(Float32.div pi32 four32)])(result:=cosine C);
 [exact CTX|lia|apply a2_pending;exact(ctx_cos _ _ _ _ _ _ _ _ CTX)|reflexivity|eapply a2_value with(bo:=loc FS._ohm)(bc:=loc FS._c);[apply(ctx_floats _ _ _ _ _ _ _ _ CTX);cbn[float_ids];auto 10|apply(ctx_floats _ _ _ _ _ _ _ _ CTX);cbn[float_ids];auto 10|apply(ctx_float_load _ _ _ _ _ _ _ _ CTX);[cbn[float_ids];auto 10|change(Some(ohm T sample cutoff)=Some(ohm T sample cutoff));reflexivity]|apply(ctx_float_load _ _ _ _ _ _ _ _ CTX);[cbn[float_ids];auto 10|change(Some(denominator T C sample cutoff)=Some(denominator T C sample cutoff));reflexivity]]|intros;apply cosine_total with(sample:=sample)(cutoff:=cutoff)(T:=T)(C:=C);assumption|let mf:=fresh "mf"in let NEW:=fresh "LIVE"in intros mf NEW;run NEW]
 | |-Total.total _ _ (State _ (Sdo(Eassign(Efield _ ?id _) ?a _)) _ _ _)=>
 idtac "SOURCE FIELD" id;let field_index:=lazymatch id with FS._b0=>constr:(2%nat)|FS._b1=>constr:(3%nat)|FS._b2=>constr:(4%nat)|FS._a1=>constr:(0%nat)|FS._delay_element_1=>constr:(5%nat)|FS._delay_element_2=>constr:(6%nat)end in
 let expected:=lazymatch id with FS._b0=>constr:(b0 T C sample cutoff)|FS._b1=>constr:(Float32.mul two32(b0 T C sample cutoff))|FS._b2=>constr:(b0 T C sample cutoff)|FS._a1=>constr:(a1 T C sample cutoff)|_=>constr:(Float32.zero)end in
 eapply pure_field_assignment with(j:=field_index)(x:=expected);[exact CTX|lia|reflexivity|reflexivity|cbv[b0 a1];evaluate CTX|let mf:=fresh "mf"in let NEW:=fresh "LIVE"in intros mf NEW;run NEW]
 | |-Total.total _ _ (State _ Sskip _ _ _)=>
 idtac "SOURCE END";apply END;change(InitContext original e _ loc b p(filter_initialized s sample cutoff T C)(final_known sample cutoff T C));
 lazymatch type of CTX with InitContext _ _ ?mm _ _ _ ?ss ?kk=>
 assert(EQ:ss=filter_initialized s sample cutoff T C)by(apply functional_extensionality;intro j;do 7(destruct j as[|j];[reflexivity|]);reflexivity);rewrite<-EQ;exact CTX end
 end in
 cbn[FS.f_lpf2pSetCutoffFreq fn_body];run START.
Qed.
Print Assumptions body_total.
