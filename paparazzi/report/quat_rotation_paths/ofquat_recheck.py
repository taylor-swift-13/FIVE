from pathlib import Path
import json
C=Path('paparazzi/models/float_rmat_of_quat');D=C/'rocq/cbmc_recheck';(D/'problem').mkdir(parents=True,exist_ok=True);(D/'attempts/001').mkdir(parents=True,exist_ok=True)
s='''From Stdlib Require Import List String ZArith.
From compcert Require Import AST Integers Floats Values Memory Memdata Ctypes Csyntax Csyntaxdefs Csem Smallstep.
From FiveShared.verification Require Import Obligations.
From FiveRmatOfQuat Require Import Source Execution.
From FiveRmatOfQuatCase Require Import Base Contract Body Output.
From FiveRmatOfQuatNoError Require Import Spec.
Import ListNotations.
Local Open Scope Z_scope.
Local Open Scope string_scope.
Local Open Scope list_scope.
Inductive GuardKind:=Qfield(i:Z)|MatrixBase|Index(i:Z).
Definition ValidKind(k:GuardKind):Prop:=match k with Qfield i=>0<=i<4|MatrixBase=>True|Index i=>0<=i<9 end.
Definition FieldValid(m:mem)(b:block)(delta:Z)(perm:permission):Prop:=Mem.valid_block m b /\\ Ptrofs.unsigned(Ptrofs.repr delta)=delta /\\delta+4<=Ptrofs.modulus /\\ Mem.valid_access m Mfloat32 b delta perm.
Definition SiteFacts(k:GuardKind):Prop:=forall args m,Contract.Precondition args m->exists q out qi qx qy qz,
 args=Args out q /\\Inputs m q out qi qx qy qz /\\
 match k with Qfield i=>FieldValid m q(4*i)Readable|MatrixBase=>Mem.valid_block m out /\\forall i,0<=i<9->FieldValid m out(4*i)Writable|Index i=>0<=i<9 /\\FieldValid m out(4*i)Writable end.
Definition ExactObservation:Prop:=forall m q out qi qx qy qz,Inputs m q out qi qx qy qz->exists mf,
 (exists t,star Csem.step Execution.ge(Execution.entry(Args out q)m)t(Returnstate Vundef Kstop mf)) /\\
 Mem.loadbytes mf out 0 36=Some(matrix_bytes(matrix_values qi qx qy qz)) /\\
 (forall i:nat,(i<9)%nat->Mem.load Mfloat32 mf out(Z.of_nat i*4)=Some(Vsingle(nth i(matrix_values qi qx qy qz)Float32.zero))) /\\
 (forall b z n,Mem.valid_block m b->(b<>out\\/z+n<=0\\/36<=z)->Mem.loadbytes mf b z n=Mem.loadbytes m b z n) /\\
 (forall ch b ofs p,Mem.valid_block m b->Mem.valid_access m ch b ofs p->Mem.valid_access mf ch b ofs p) /\\
 (forall t vr mr,star Csem.step Execution.ge(Execution.entry(Args out q)m)t(Returnstate vr Kstop mr)->vr=Vundef /\\mr=mf).
Definition RuntimeContexts:Prop:=forall args m,Contract.Precondition args m->forall t f a k e mm,
 star Csem.step Execution.ge(Execution.entry args m)t(ExprState f a k e mm)->Csem.not_stuck Execution.ge e a mm.
Definition RuntimeLoads:Prop:=forall args m,Contract.Precondition args m->forall t f k e mm C b p,
 star Csem.step Execution.ge(Execution.entry args m)t(ExprState f(C(Evalof(Eloc b p Full tfloat)tfloat))k e mm)->context RV RV C->exists value,Mem.loadv Mfloat32 mm(Vptr b p)=Some value.
Definition RuntimeStores:Prop:=forall args m,Contract.Precondition args m->forall t f k e mm C b p x,
 star Csem.step Execution.ge(Execution.entry args m)t(ExprState f(C(Eassign(Eloc b p Full tfloat)(Eval(Vsingle x)tfloat)tfloat))k e mm)->context RV RV C->exists mf,Mem.storev Mfloat32 mm(Vptr b p)(Vsingle x)=Some mf.
Definition RuntimeDefined:Prop:=RuntimeContexts /\\RuntimeLoads /\\RuntimeStores.
Fixpoint ExprNodes(a:expr):list expr:=a::match a with
 |Evalof x _|Ederef x _|Efield x _ _|Eaddrof x _|Ecast x _|Eunop _ x _=>ExprNodes x
 |Ebinop _ x y _|Eassign x y _|Eassignop _ x y _ _=>ExprNodes x++ExprNodes y|_=>[]end.
Definition OriginalNodes:list expr:=List.concat(map ExprNodes acts).
Definition OriginalSite(k:GuardKind):expr:=match k with
 |Qfield i=>Evalof(qfield(if Z.eqb i 0 then Source._qi else if Z.eqb i 1 then Source._qx else if Z.eqb i 2 then Source._qy else Source._qz))tfloat
 |MatrixBase=>rmarray|Index i=>lhs(nth(Z.to_nat i+11)%nat acts(Eval Vundef tvoid))end.
Definition SourceOccurrence(k:GuardKind):Prop:=In(OriginalSite k)OriginalNodes.
Definition MappedGoal(k:GuardKind):Prop:=FiveRmatOfQuatNoError.Spec.NoError /\\SiteFacts k /\\SourceOccurrence k /\\RuntimeDefined /\\ExactObservation.
Definition OriginalLedger:list(string*GuardKind):=[
'''
props=[x for x in json.load(open('paparazzi/report/quat_rotation_paths/cbmc/properties.json'))if x['property'].startswith('float_rmat_of_quat.')]
ledger=[]
for p in props:
 idx=int(p['property'].rsplit('.',1)[1]);kind='Index '+str(idx-1)if'.array_bounds.'in p['property']else('Qfield '+str((idx-1)//6)if idx<=24 else'MatrixBase');ledger.append(' ("'+p['property']+'",'+kind+')')
s+=';\n'.join(ledger)+'].\nDefinition AllOriginal87:Prop:=forall id k,In(id,k)OriginalLedger->MappedGoal k.\n';(D/'problem/Spec.v').write_text(s)
s='''From Stdlib Require Import List String ZArith Lia.
From compcert Require Import Coqlib Integers Floats Values Memory Memdata Csem Smallstep.
From FiveShared.verification Require Import Obligations.
From FiveGuidanceAllOrder Require Import PureSyntax CallfreeExecution.
From FiveLowpassSupport Require Import Straightline.
From FiveRmatOfQuat Require Import Execution.
From FiveRmatOfQuatCase Require Import Base Contract Output CallSummary.
From FiveRmatVmultCase Require Import Runtime.
Require FiveRmatOfQuatNoError.Proof.
From FiveRmatOfQuatRecheck Require Import Spec.
Import ListNotations.
Local Open Scope Z_scope.
Lemma field_valid_load:forall m b delta x,0<=delta<=32->Mem.load Mfloat32 m b delta=Some(Vsingle x)->Spec.FieldValid m b delta Readable.
Proof. intros m b delta x B L;repeat split.
 - eapply Mem.valid_access_valid_block;eapply Mem.valid_access_implies;[eapply Mem.load_valid_access;exact L|constructor].
 - apply Ptrofs.unsigned_repr;change(0<=delta<=18446744073709551615);lia.
 - change(delta+4<=18446744073709551616);lia.
 - eapply Mem.load_valid_access;exact L. Qed.
Lemma field_valid_store:forall m b delta,0<=delta<=32->Mem.valid_access m Mfloat32 b delta Writable->Spec.FieldValid m b delta Writable.
Proof. intros m b delta B W;repeat split.
 - eapply Mem.valid_access_valid_block;eapply Mem.valid_access_implies;[exact W|constructor].
 - apply Ptrofs.unsigned_repr;change(0<=delta<=18446744073709551615);lia.
 - change(delta+4<=18446744073709551616);lia.
 - exact W. Qed.
Lemma q_fields:forall m q out qi qx qy qz i,Inputs m q out qi qx qy qz->0<=i<4->Spec.FieldValid m q(4*i)Readable.
Proof. intros m q out qi qx qy qz i IN B;assert(F:i=0\\/i=1\\/i=2\\/i=3)by lia;destruct F as[->|[->|[->| ->]]];eapply field_valid_load;try lia;[exact(lqi _ _ _ _ _ _ _ IN)|exact(lqx _ _ _ _ _ _ _ IN)|exact(lqy _ _ _ _ _ _ _ IN)|exact(lqz _ _ _ _ _ _ _ IN)]. Qed.
Lemma matrix_fields:forall m q out qi qx qy qz i,Inputs m q out qi qx qy qz->0<=i<9->Spec.FieldValid m out(4*i)Writable.
Proof. intros;eapply field_valid_store;[lia|];apply(wout _ _ _ _ _ _ _ H);assert(F:i=0\\/i=1\\/i=2\\/i=3\\/i=4\\/i=5\\/i=6\\/i=7\\/i=8)by lia;destruct F as[->|[->|[->|[->|[->|[->|[->|[->| ->]]]]]]]];simpl;tauto. Qed.
Lemma site_facts:forall k,Spec.ValidKind k->Spec.SiteFacts k.
Proof. intros k K args m(q&out&qi&qx&qy&qz&EQ&IN);exists q,out,qi,qx,qy,qz;split;[exact EQ|];split;[exact IN|].
 destruct k;simpl in K|-*.
 - eapply q_fields;eauto.
 - split;[exact(proj1(matrix_fields m q out qi qx qy qz 0 IN ltac:(lia)))|intros i B;eapply matrix_fields;eauto].
 - split;[exact K|eapply matrix_fields;eauto]. Qed.
Theorem exact_observation:Spec.ExactObservation.
Proof. intros m q out qi qx qy qz IN;destruct(call_summary m q out qi qx qy qz IN)as[mf[EV[FRAME[BYTES[LOADS ACCESS]]]]].
 assert(N:normal_state(Execution.entry(Args out q)m)=true)by(vm_compute;reflexivity).
 assert(CN:call_names(Execution.entry(Args out q)m))by(vm_compute;repeat constructor;simpl;intuition discriminate).
 exists mf;split;[eapply defined_evaluator_return_exists;eauto|].
 split;[exact BYTES|];split;[exact LOADS|];split;[exact FRAME|];split;[exact ACCESS|].
 intros t vr mr PATH;eapply defined_evaluator_exact_return;eauto. Qed.
Lemma initial_invariant:forall args m,Contract.Precondition args m->execution_invariant Execution.ge(Execution.entry args m).
Proof. intros args m(q&out&qi&qx&qy&qz&EQ&IN);subst args;destruct(call_summary m q out qi qx qy qz IN)as[mf[EV POST]].
 split;[vm_compute;reflexivity|];split;[vm_compute;repeat constructor;simpl;intuition discriminate|exists(Vundef,mf);exact EV]. Qed.
Theorem runtime_defined:Spec.RuntimeDefined.
Proof. split.
 - intros args m P t f a k e mm PATH;eapply invariant_expression_not_stuck;eapply reachable_invariant;[eapply initial_invariant;exact P|exact PATH].
 - split.
 + intros args m P t f k e mm C b p PATH CT;eapply reachable_float_load;[eapply initial_invariant;exact P|exact PATH|exact CT].
 + intros args m P t f k e mm C b p x PATH CT;eapply reachable_float_store;[eapply initial_invariant;exact P|exact PATH|exact CT]. Qed.
Lemma source_occurrences:forall k,Spec.ValidKind k->Spec.SourceOccurrence k.
Proof. intros k K;destruct k;simpl in K;unfold Spec.SourceOccurrence.
 - assert(F:i=0\\/i=1\\/i=2\\/i=3)by lia;destruct F as[->|[->|[->| ->]]].
'''
for idx in [4,14,24,34]:s+=f' + eapply nth_error_In with(n:={idx}%nat);reflexivity.\n'
s+=' - eapply nth_error_In with(n:=94%nat);reflexivity.\n - assert(F:i=0\\/i=1\\/i=2\\/i=3\\/i=4\\/i=5\\/i=6\\/i=7\\/i=8)by lia;destruct F as[->|[->|[->|[->|[->|[->|[->|[->| ->]]]]]]]].\n'
for idx in [92,114,133,152,171,193,212,231,250]:s+=f' + eapply nth_error_In with(n:={idx}%nat);reflexivity.\n'
s+='''Qed.
Lemma ledger_kinds:Forall(fun row=>Spec.ValidKind(snd row))Spec.OriginalLedger.
Proof. unfold Spec.OriginalLedger;do 87(apply Forall_cons;[solve[cbn[Spec.ValidKind snd];simpl;intuition lia]|]);constructor. Qed.
Theorem all_original_87_proved:Spec.AllOriginal87.
Proof. intros id k IN;pose proof((proj1(Forall_forall _ _))ledger_kinds(id,k)IN)as K.
 split;[exact FiveRmatOfQuatNoError.Proof.no_error_proved|];split;[apply site_facts;exact K|];split;[apply source_occurrences;exact K|];split;[exact runtime_defined|exact exact_observation]. Qed.
Print Assumptions runtime_defined.
Print Assumptions exact_observation.
Print Assumptions all_original_87_proved.
''';(D/'attempts/001/Proof.v').write_text(s)
