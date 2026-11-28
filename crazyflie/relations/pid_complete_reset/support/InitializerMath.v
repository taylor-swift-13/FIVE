From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Maps Integers Floats AST Values Memory Events Globalenvs Ctypes Cop Csyntax Csyntaxdefs Csem Cexec Cstrategy.
From PprzTrigRelationSupport Require Import Total.
From FiveGuidanceAllOrder Require Import PureDenotation.
From FiveStabEulerSupport Require Import CallPrefix.
From FivePIDSupport Require Import Bits Memory.
From FivePIDCompleteReset Require Import Spec.
From FivePIDCompleteResetSupport Require Import MathContext MathAssign Initializer.
Import ListNotations.
Local Opaque FE.ge.
Definition cosine_type:=Tfunction[tfloat]tfloat cc_default.
Definition cosine_block:block:=match Genv.find_symbol FE.ge FS._cosf with Some b=>b|None=>1%positive end.
Lemma cosine_symbol:Genv.find_symbol FE.ge FS._cosf=Some cosine_block.
Proof. vm_compute;reflexivity. Qed.
Definition cosine_fd:Csyntax.fundef:=External(math_external "cosf"%string)[tfloat]tfloat cc_default.
Lemma cosine_function:Genv.find_funct FE.ge(Vptr cosine_block Ptrofs.zero)=Some cosine_fd.
Proof. vm_compute;reflexivity. Qed.
Definition cosine_argument:expr:=Ebinop Odiv(Eval(Vsingle pi32)tfloat)(Eval(Vsingle four32)tfloat)tfloat.
Definition cosine_call:expr:=Ecall(Evalof(Evar FS._cosf cosine_type)cosine_type)(Econs cosine_argument Enil)tfloat.
Lemma cosine_pure_call:forall e m,e!FS._cosf=None->
 CallPrefix.pure_call FE.ge e m cosine_call cosine_fd[Vsingle(Float32.div pi32 four32)]tfloat.
Proof.
 intros e m GLOBAL.
 assert(FUN:PureDenotation.pure_rval FE.ge e m(Evalof(Evar FS._cosf cosine_type)cosine_type)=Some(Vptr cosine_block Ptrofs.zero)).
 { eapply pure_read;[reflexivity| |reflexivity];cbn[PureDenotation.pure_lval];rewrite GLOBAL,cosine_symbol;reflexivity. }
 exists(Evalof(Evar FS._cosf cosine_type)cosine_type),(Econs cosine_argument Enil),(Vptr cosine_block Ptrofs.zero),(Econs(Eval(Vsingle(Float32.div pi32 four32))tfloat)Enil).
 split;[reflexivity|];split;[reflexivity|];split;[reflexivity|];split;[exact FUN|];split;[reflexivity|].
 eapply red_call with(tyargs:=[tfloat])(tyres:=tfloat)(cconv:=cc_default);[exact cosine_function|repeat constructor;reflexivity|reflexivity|reflexivity].
Qed.
Definition local_float(id:ident):expr:=Evalof(Evar id tfloat)tfloat.
Lemma local_value:forall e m id bb v,e!id=Some(bb,tfloat)->Mem.load Mfloat32 m bb 0=Some(Vsingle v)->
 PureDenotation.pure_rval FE.ge e m(local_float id)=Some(Vsingle v).
Proof.
 intros e m id bb v LOOK LOAD;unfold local_float;eapply pure_read;[reflexivity|eapply pure_var;exact LOOK|].
 cbv[Cexec.do_deref_loc tfloat noattr access_mode type_is_volatile attr_of_type attr_volatile Mem.loadv];rewrite Ptrofs.unsigned_zero,zle_true by(change(4<=18446744073709551616);lia);rewrite LOAD;reflexivity.
Qed.
Lemma float_binop:forall e m op a b x y z,typeof a=tfloat->typeof b=tfloat->
 PureDenotation.pure_rval FE.ge e m a=Some(Vsingle x)->PureDenotation.pure_rval FE.ge e m b=Some(Vsingle y)->
 sem_binary_operation FE.ge op(Vsingle x)tfloat(Vsingle y)tfloat m=Some(Vsingle z)->
 PureDenotation.pure_rval FE.ge e m(Ebinop op a b tfloat)=Some(Vsingle z).
Proof. intros;change(match PureDenotation.pure_rval FE.ge e m a,PureDenotation.pure_rval FE.ge e m b with Some v,Some w=>sem_binary_operation FE.ge op v(typeof a)w(typeof b)m|_,_=>None end=Some(Vsingle z));rewrite H,H0,H1,H2;exact H3. Qed.
Definition head(n:nat):statement:=match Initializer.tail n(fn_body FS.f_lpf2pSetCutoffFreq)with Ssequence first _=>first|other=>other end.
Definition rhs(n:nat):expr:=match head n with Sdo(Eassign _ value _)=>value|_=>Eval Vundef tfloat end.
Fixpoint erase(a:expr)(z:float32):expr:=match a with Ecall _ _ ty=>Eval(Vsingle z)ty|Ebinop op l r ty=>Ebinop op(erase l z)(erase r z)ty|_=>a end.
Lemma c_source:rhs 2%nat=Ebinop Oadd(Ebinop Oadd(Eval(Vsingle one32)tfloat)(Ebinop Omul(Ebinop Omul(Eval(Vsingle two32)tfloat)cosine_call tfloat)(local_float FS._ohm)tfloat)tfloat)(Ebinop Omul(local_float FS._ohm)(local_float FS._ohm)tfloat)tfloat.
Proof. reflexivity. Qed.
Lemma a2_source:rhs 7%nat=Ebinop Odiv(Ebinop Oadd(Ebinop Osub(Eval(Vsingle one32)tfloat)(Ebinop Omul(Ebinop Omul(Eval(Vsingle two32)tfloat)cosine_call tfloat)(local_float FS._ohm)tfloat)tfloat)(Ebinop Omul(local_float FS._ohm)(local_float FS._ohm)tfloat)tfloat)(local_float FS._c)tfloat.
Proof. reflexivity. Qed.
Lemma c_pending:forall e m z,e!FS._cosf=None->
 MathContext.pending FE.ge e m cosine_fd[Vsingle(Float32.div pi32 four32)]z(rhs 2%nat)(erase(rhs 2%nat)z).
Proof.
 intros e m z GLOBAL;rewrite c_source;cbn[erase cosine_call local_float];apply MathContext.pending_left;[|reflexivity];apply MathContext.pending_right;[reflexivity|];apply MathContext.pending_left;[|reflexivity];apply MathContext.pending_right;[reflexivity|];apply MathContext.pending_call;apply cosine_pure_call;exact GLOBAL.
Qed.
Lemma a2_pending:forall e m z,e!FS._cosf=None->
 MathContext.pending FE.ge e m cosine_fd[Vsingle(Float32.div pi32 four32)]z(rhs 7%nat)(erase(rhs 7%nat)z).
Proof.
 intros e m z GLOBAL;rewrite a2_source;cbn[erase cosine_call local_float];apply MathContext.pending_left;[|reflexivity];apply MathContext.pending_left;[|reflexivity];apply MathContext.pending_right;[reflexivity|];apply MathContext.pending_left;[|reflexivity];apply MathContext.pending_right;[reflexivity|];apply MathContext.pending_call;apply cosine_pure_call;exact GLOBAL.
Qed.
Lemma c_value:forall e m bo sample cutoff T C,e!FS._ohm=Some(bo,tfloat)->
 Mem.load Mfloat32 m bo 0=Some(Vsingle(ohm T sample cutoff))->
 PureDenotation.pure_rval FE.ge e m(erase(rhs 2%nat)(cosine C))=Some(Vsingle(denominator T C sample cutoff)).
Proof.
 intros e m bo sample cutoff T C LOOK LOAD;rewrite c_source;cbn[erase cosine_call local_float];unfold denominator.
 pose proof(local_value e m FS._ohm bo(ohm T sample cutoff)LOOK LOAD)as O.
 cbn[local_float]in O.
 let rec evaluate:=first[reflexivity|exact O|eapply float_binop;[reflexivity|reflexivity|evaluate|evaluate|reflexivity]]in evaluate.
Qed.
Lemma a2_value:forall e m bo bc sample cutoff T C,e!FS._ohm=Some(bo,tfloat)->e!FS._c=Some(bc,tfloat)->
 Mem.load Mfloat32 m bo 0=Some(Vsingle(ohm T sample cutoff))->Mem.load Mfloat32 m bc 0=Some(Vsingle(denominator T C sample cutoff))->
 PureDenotation.pure_rval FE.ge e m(erase(rhs 7%nat)(cosine C))=Some(Vsingle(a2 T C sample cutoff)).
Proof.
 intros e m bo bc sample cutoff T C OLOOK CLOOK OLOAD CLOAD;rewrite a2_source;cbn[erase cosine_call local_float];unfold a2.
 pose proof(local_value e m FS._ohm bo(ohm T sample cutoff)OLOOK OLOAD)as O.
 pose proof(local_value e m FS._c bc(denominator T C sample cutoff)CLOOK CLOAD)as D.
 cbn[local_float]in O,D.
 let rec evaluate:=first[reflexivity|exact O|exact D|eapply float_binop;[reflexivity|reflexivity|evaluate|evaluate|reflexivity]]in evaluate.
Qed.
Print Assumptions c_pending.
Print Assumptions a2_pending.
Print Assumptions c_value.
Print Assumptions a2_value.
