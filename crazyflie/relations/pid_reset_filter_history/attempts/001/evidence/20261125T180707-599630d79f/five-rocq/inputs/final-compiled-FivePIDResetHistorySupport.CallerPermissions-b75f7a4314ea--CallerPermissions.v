From Stdlib Require Import List Bool ZArith Lia.
From compcert Require Import Coqlib Maps Integers AST Values Memory Events Globalenvs Ctypes Cop Csyntax Csem Smallstep.
From PprzTrigRelationSupport Require Import ClosedCalls.
From StabCbmcAttempt001 Require Import StackPermissions.
Require FiveCrazyfliePID.Source FiveCrazyfliePID.Execution.
Import ListNotations.
Module S:=FiveCrazyfliePID.Source.
Module E:=FiveCrazyfliePID.Execution.
Module C:=ClosedCalls.
Module K:=StackPermissions.
Definition functions:list function:=[S.f_pidUpdate;S.f_lpf2pApply;S.f___FLOAT_BITS;S.f_constrain;S.f_fminf;S.f_fmaxf].
Definition own_allowed(f:function):Prop:=In f functions.
Definition ids:list ident:=[S._lpf2pApply;S.___FLOAT_BITS;S._constrain;S._fminf;S._fmaxf].
Lemma static_bodies:forall f,own_allowed f->C.static_stmt ids(fn_body f)=true.
Proof. intros f IN;unfold own_allowed,functions in IN;destruct IN as[EQ|[EQ|[EQ|[EQ|[EQ|[EQ|BAD]]]]]];try contradiction;subst f;vm_compute;reflexivity. Qed.
Lemma static_locals:forall f,own_allowed f->Forall(fun p=>~In(fst p)ids)(fn_params f++fn_vars f).
Proof. intros f IN;unfold own_allowed,functions in IN;destruct IN as[EQ|[EQ|[EQ|[EQ|[EQ|[EQ|BAD]]]]]];try contradiction;subst f;vm_compute;repeat constructor;intuition discriminate. Qed.
Lemma known:forall id,In id ids->exists b target,Genv.find_symbol E.ge id=Some b/\Genv.find_funct E.ge(Vptr b Ptrofs.zero)=Some(Internal target)/\own_allowed target.
Proof. intros id IN;unfold ids in IN;destruct IN as[EQ|[EQ|[EQ|[EQ|[EQ|BAD]]]]];try contradiction;subst id.
 - destruct(PprzTrigRelationSupport.LowDispatcher.source_function_link S.prog S._lpf2pApply S.f_lpf2pApply ltac:(vm_compute;reflexivity))as[b[SYM FUN]];exists b,S.f_lpf2pApply;repeat split;try assumption;unfold own_allowed,functions;cbn;auto 10.
 - destruct(PprzTrigRelationSupport.LowDispatcher.source_function_link S.prog S.___FLOAT_BITS S.f___FLOAT_BITS ltac:(vm_compute;reflexivity))as[b[SYM FUN]];exists b,S.f___FLOAT_BITS;repeat split;try assumption;unfold own_allowed,functions;cbn;auto 10.
 - destruct(PprzTrigRelationSupport.LowDispatcher.source_function_link S.prog S._constrain S.f_constrain ltac:(vm_compute;reflexivity))as[b[SYM FUN]];exists b,S.f_constrain;repeat split;try assumption;unfold own_allowed,functions;cbn;auto 10.
 - destruct(PprzTrigRelationSupport.LowDispatcher.source_function_link S.prog S._fminf S.f_fminf ltac:(vm_compute;reflexivity))as[b[SYM FUN]];exists b,S.f_fminf;repeat split;try assumption;unfold own_allowed,functions;cbn;auto 10.
 - destruct(PprzTrigRelationSupport.LowDispatcher.source_function_link S.prog S._fmaxf S.f_fmaxf ltac:(vm_compute;reflexivity))as[b[SYM FUN]];exists b,S.f_fmaxf;repeat split;try assumption;unfold own_allowed,functions;cbn;auto 10.
Qed.
Lemma closed_bodies:forall f,own_allowed f->forall e,C.unshadowed ids e->C.closed_stmt E.ge own_allowed e(fn_body f).
Proof. intros;eapply C.static_stmt_sound;eauto using known,static_bodies. Qed.
Definition Closed:=C.closed_state E.ge own_allowed ids.
Lemma closed_step:forall s t next,Closed s->Csem.step E.ge s t next->Closed next.
Proof. intros;eapply C.closed_step;eauto using static_locals,closed_bodies. Qed.
Lemma closed_star:forall s t next,star Csem.step E.ge s t next->Closed s->Closed next.
Proof. intros s t next PATH;induction PATH;intros;auto;apply IHPATH;eauto using closed_step. Qed.
Theorem entry_closed:forall args m t reached,star Csem.step E.ge(E.entry args m)t reached->Closed reached.
Proof. intros args m t reached PATH;eapply closed_star;[exact PATH|].
 split;[exists S.f_pidUpdate;split;[reflexivity|unfold own_allowed,functions;cbn;auto]|split;[exact I|exists empty_env;exact I]]. Qed.
Theorem entry_administrative:forall args m t reached,star Csem.step E.ge(E.entry args m)t reached->K.administrative_safe reached.
Proof. intros args m t reached PATH;pose proof(entry_closed args m t reached PATH)as CL;destruct reached as[f st k e mm|f a k e mm|fd av k mm|v k mm|].
 - destruct st;cbn[K.administrative_safe];try exact I;unfold Closed,C.closed_state in CL;cbn[C.closed_stmt]in CL;tauto.
 - exact(C.closed_callback_free E.ge own_allowed ids _ CL).
 - destruct fd;cbn[K.administrative_safe];try exact I;unfold Closed,C.closed_state in CL;destruct CL as[[target[EQ AF]]REST];discriminate EQ.
 - exact I.
 - exact I.
Qed.
Theorem return_permissions:forall args original t v mf,star Csem.step E.ge(E.entry args original)t(Returnstate v Kstop mf)->
 forall b z perm,Mem.perm original b z Cur perm->Mem.perm mf b z Cur perm.
Proof. intros args original t v mf PATH b z perm PERM;eapply K.all_reachable_initial_permissions;
 [intros u reached REACH;exact(entry_administrative args original u reached REACH)|exact PATH|reflexivity|exact PERM]. Qed.
Theorem return_range:forall args original t v mf,star Csem.step E.ge(E.entry args original)t(Returnstate v Kstop mf)->
 forall b lo hi perm,Mem.range_perm original b lo hi Cur perm->Mem.range_perm mf b lo hi Cur perm.
Proof. intros args original t v mf PATH b lo hi perm RANGE z Z;eapply return_permissions;[exact PATH|apply RANGE;exact Z]. Qed.
Print Assumptions entry_administrative.
Print Assumptions return_permissions.
