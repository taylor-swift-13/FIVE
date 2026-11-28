From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Errors Maps Integers Floats AST Values Memory Memdata Events Ctypes Cop Csyntax Csyntaxdefs Csem Cexec Smallstep.
From FiveGuidanceAllOrder Require Import PureDenotation AtomicDenotation CallfreeExecution.
From FiveLowpassSupport Require Import Expressions Straightline.
From FiveGuidanceAllocation Require Import StackAllocation.
From FiveGuidanceEntry Require Import StackCleanup FunctionAllocation.
From FivePIDSupport Require Import Bits.
From FiveCrazyflieLPF2P Require Import Source Execution.
Import ListNotations.
Local Open Scope Z_scope.
Definition ut:=Tunion FiveCrazyflieLPF2P.Source.__101 noattr.
Definition uf:=FiveCrazyflieLPF2P.Source.___f.
Definition ui:=FiveCrazyflieLPF2P.Source.___i.
Definition uu:=FiveCrazyflieLPF2P.Source.___u.
Definition uexpr:=Evalof(Evar uu ut)ut.
Definition member(id:ident)(ty:type):expr:=Efield uexpr id ty.
Lemma union_size:sizeof FiveCrazyflieLPF2P.Execution.ge ut=4.
Proof. vm_compute;reflexivity. Qed.
Lemma union_member_lval:forall e m b id ty,
 e!uu=Some(b,ut)->(id=uf \/id=ui)->
 pure_lval FiveCrazyflieLPF2P.Execution.ge e m(member id ty)=Some(b,Ptrofs.zero,Full).
Proof.
 intros e m b id ty LOOK IDS;destruct IDS as[EQ|EQ];subst id;
 cbn[member uexpr pure_lval pure_rval];rewrite LOOK,dec_eq_true;
 cbv[Cexec.do_deref_loc ut access_mode];vm_compute;reflexivity.
Qed.
Lemma union_int_rval:forall e m b bits,
 e!uu=Some(b,ut)->Mem.load Mint32 m b 0=Some(Vint bits)->
 pure_rval FiveCrazyflieLPF2P.Execution.ge e m(Evalof(member ui tuint)tuint)=Some(Vint bits).
Proof.
 intros e m b bits LOOK LD.
 change(match pure_lval FiveCrazyflieLPF2P.Execution.ge e m(member ui tuint)with
 |Some(bx,ofs,bf)=>match Cexec.do_deref_loc FiveCrazyflieLPF2P.Execution.ge quiet_world tuint m bx ofs bf with
 |Some(_,_,v)=>Some v|None=>None end|None=>None end=Some(Vint bits)).
 rewrite(union_member_lval e m b ui tuint LOOK(or_intror eq_refl)).
 cbv[Cexec.do_deref_loc tuint noattr access_mode type_is_volatile attr_of_type attr_volatile Mem.loadv].
 rewrite Ptrofs.unsigned_zero,zle_true by(change(4<=18446744073709551616);lia).
 rewrite LD;reflexivity.
Qed.
Lemma body_evaluates:forall e m bf bu x,
 e!uf=Some(bf,tfloat)->e!uu=Some(bu,ut)->
 Mem.load Mfloat32 m bf 0=Some(Vsingle x)->
 Mem.valid_access m Mfloat32 bu 0 Writable->
 exists mb,stmt_eval FiveCrazyflieLPF2P.Execution.ge e tuint(fn_body FiveCrazyflieLPF2P.Source.f___FLOAT_BITS)m=
 Some(Nreturn(Vint(Float32.to_bits x)),mb) /\
 Mem.store Mfloat32 m bu 0(Vsingle x)=Some mb.
Proof.
 intros e m bf bu x F U LD VA.
 destruct(Mem.valid_access_store _ _ _ _ (Vsingle x)VA)as[mb ST].
 assert(L:pure_lval FiveCrazyflieLPF2P.Execution.ge e m(member uf tfloat)=Some(bu,Ptrofs.zero,Full)).
 { apply union_member_lval;[exact U|left;reflexivity]. }
 assert(R:pure_rval FiveCrazyflieLPF2P.Execution.ge e m(Evalof(Evar uf tfloat)tfloat)=Some(Vsingle x)).
 { apply float_variable with(bx:=bf);assumption. }
 assert(A:atomic_eval FiveCrazyflieLPF2P.Execution.ge e m(Eassign(member uf tfloat)(Evalof(Evar uf tfloat)tfloat)tfloat)=Some(Vsingle x,mb)).
 { apply assign_float with(b:=bu)(p:=Ptrofs.zero);try reflexivity;try assumption.
   - rewrite Ptrofs.unsigned_zero;change(4<=18446744073709551616);lia.
 }
 assert(B:pure_rval FiveCrazyflieLPF2P.Execution.ge e mb(Evalof(member ui tuint)tuint)=Some(Vint(Float32.to_bits x))).
 { apply union_int_rval with(b:=bu);[exact U|apply bits_from_store with(m:=m);exact ST]. }
 exists mb;split;[|exact ST].
 cbn[fn_body FiveCrazyflieLPF2P.Source.f___FLOAT_BITS stmt_eval].
 fold ut uf ui uu uexpr.
 fold(member uf tfloat).
 fold(member ui tuint).
 rewrite A,B;reflexivity.
Qed.
Print Assumptions body_evaluates.

Definition vars:list(ident*type):=[(uf,tfloat);(uu,ut)].
Lemma vars_nodup:NoDup(map fst vars).
Proof. unfold vars;cbn[map fst];constructor.
 - simpl;intros[EQ|BAD];[vm_compute in EQ;discriminate|contradiction].
 - constructor;[simpl;tauto|constructor].
Qed.
Lemma bits_evaluator:forall x m,exists mf,
 state_eval FiveCrazyflieLPF2P.Execution.ge(Callstate(Internal FiveCrazyflieLPF2P.Source.f___FLOAT_BITS)[Vsingle x]Kstop m)=Some(Vint(Float32.to_bits x),mf) /\ OldFrame m mf.
Proof.
 intros x m.
 destruct(Cexec.do_alloc_variables FiveCrazyflieLPF2P.Execution.ge empty_env m vars)as[e ma]eqn:AL.
 destruct(allocated_variable FiveCrazyflieLPF2P.Execution.ge vars empty_env m uf tfloat vars_nodup(or_introl eq_refl))as[bf[F[FF[FV FP]]]].
 destruct(allocated_variable FiveCrazyflieLPF2P.Execution.ge vars empty_env m uu ut vars_nodup(or_intror(or_introl eq_refl)))as[bu[U[UF[UV UP]]]].
 rewrite AL in F,FP,U,UP;cbn[fst snd]in F,FP,U,UP.
 assert(SEP:env_separated e).
 { pose proof(allocation_env_separated FiveCrazyflieLPF2P.Execution.ge vars empty_env m
  ltac:(intros id b ty E;rewrite PTree.gempty in E;discriminate)
  ltac:(intros id1 id2 b ty1 ty2 E;rewrite PTree.gempty in E;discriminate))as S.
  rewrite AL in S;exact S. }
 assert(FREE:forall id b ty,e!id=Some(b,ty)->Mem.range_perm ma b 0(sizeof FiveCrazyflieLPF2P.Execution.ge ty)Cur Freeable).
 { intros id b ty E.
   pose proof(Cexec.do_alloc_variables_sound FiveCrazyflieLPF2P.Execution.ge vars empty_env m)as AA.
   rewrite AL in AA;cbn[fst snd]in AA.
   destruct(allocated_environment_origin FiveCrazyflieLPF2P.Execution.ge vars m e ma AA id b ty E)as[EQ|[EQ|BAD]];[| |contradiction].
   - injection EQ as EI ET;subst id ty;rewrite F in E;injection E as EB;subst b;exact FP.
   - injection EQ as EI ET;subst id ty;rewrite U in E;injection E as EB;subst b;exact UP. }
 assert(OUT:forall b,Mem.valid_block m b->forall id ty,e!id=Some(b,ty)->False).
 { intros b VB id ty E.
   pose proof(Cexec.do_alloc_variables_sound FiveCrazyflieLPF2P.Execution.ge vars empty_env m)as AA.
   rewrite AL in AA;cbn[fst snd]in AA.
   destruct(allocated_environment_origin FiveCrazyflieLPF2P.Execution.ge vars m e ma AA id b ty E)as[EQ|[EQ|BAD]];[| |contradiction].
   - injection EQ as EI ET;subst id ty;rewrite F in E;injection E as EB;subst b;exact(FF VB).
   - injection EQ as EI ET;subst id ty;rewrite U in E;injection E as EB;subst b;exact(UF VB). }
 assert(AF:Mem.valid_access ma Mfloat32 bf 0 Writable).
 { apply access32;exact FP. }
 assert(AU:Mem.valid_access ma Mfloat32 bu 0 Writable).
 { apply access32;rewrite union_size in UP;exact UP. }
 destruct(Mem.valid_access_store ma Mfloat32 bf 0(Vsingle x)AF)as[mp SP].
 assert(LD:Mem.load Mfloat32 mp bf 0=Some(Vsingle x)).
 { erewrite Mem.load_store_same by exact SP;reflexivity. }
 assert(AUP:Mem.valid_access mp Mfloat32 bu 0 Writable).
 { eapply Mem.store_valid_access_1;[exact SP|exact AU]. }
 destruct(body_evaluates e mp bf bu x F U LD AUP)as[mb[BODY SU]].
 destruct(free_environment FiveCrazyflieLPF2P.Execution.ge e mb SEP)as[mf[FM REST]].
 { intros id b ty LOOK z RANGE.
   eapply Mem.perm_store_1;[exact SU|].
   eapply Mem.perm_store_1;[exact SP|].
   apply(FREE id b ty LOOK);exact RANGE. }
 assert(BIND:Cexec.sem_bind_parameters FiveCrazyflieLPF2P.Execution.ge quiet_world e ma[(uf,tfloat)][Vsingle x]=Some mp).
 { cbn[Cexec.sem_bind_parameters];rewrite F,dec_eq_true.
   cbv[Cexec.do_assign_loc tfloat noattr access_mode type_is_volatile attr_of_type attr_volatile Mem.storev].
   rewrite Ptrofs.unsigned_zero,zle_true by(change(4<=18446744073709551616);lia).
   rewrite SP;reflexivity. }
 exists mf;split.
 - change(match Cexec.do_alloc_variables FiveCrazyflieLPF2P.Execution.ge empty_env m vars with(e1,m1)=>
 match Cexec.sem_bind_parameters FiveCrazyflieLPF2P.Execution.ge quiet_world e1 m1[(uf,tfloat)][Vsingle x]with
 |Some m2=>match stmt_eval FiveCrazyflieLPF2P.Execution.ge e1 tuint(fn_body FiveCrazyflieLPF2P.Source.f___FLOAT_BITS)m2 with
 |Some(out,m3)=>cont_eval FiveCrazyflieLPF2P.Execution.ge e1 tuint Kstop out m3|None=>None end|None=>None end end=Some(Vint(Float32.to_bits x),mf)).
   rewrite AL,BIND,BODY;cbn[cont_eval];rewrite FM;reflexivity.
 - constructor.
   + intros ch b ofs VB.
     rewrite(proj1 REST ch b ofs(OUT b VB)).
     erewrite Mem.load_store_other by(exact SU||(left;intro EQ;subst b;exact(UF VB))).
     erewrite Mem.load_store_other by(exact SP||(left;intro EQ;subst b;exact(FF VB))).
     pose proof(allocation_load_frame FiveCrazyflieLPF2P.Execution.ge vars empty_env m ch b ofs VB)as KEEP.
     rewrite AL in KEEP;exact KEEP.
   + intros b ofs n VB.
     erewrite free_environment_bytes_frame by(exact FM||exact(OUT b VB)).
     erewrite Mem.loadbytes_store_other by(exact SU||(left;intro EQ;subst b;exact(UF VB))).
     erewrite Mem.loadbytes_store_other by(exact SP||(left;intro EQ;subst b;exact(FF VB))).
     pose proof(allocation_bytes_frame FiveCrazyflieLPF2P.Execution.ge vars empty_env m b ofs n VB)as KEEP.
     rewrite AL in KEEP;exact KEEP.
   + intros ch b ofs perm VA.
     apply(proj2 REST ch b ofs perm).
     * apply OUT;eapply Mem.valid_access_valid_block;eapply Mem.valid_access_implies;[exact VA|constructor].
     * eapply Mem.store_valid_access_1;[exact SU|].
       eapply Mem.store_valid_access_1;[exact SP|].
       pose proof(allocation_access FiveCrazyflieLPF2P.Execution.ge vars empty_env m ch b ofs perm VA)as KEEP.
       rewrite AL in KEEP;exact KEEP.
   + intros b VB;apply(free_list_valid _ _ _ FM).
     eapply Mem.store_valid_block_1;[exact SU|].
     eapply Mem.store_valid_block_1;[exact SP|].
     pose proof(allocation_valid_block FiveCrazyflieLPF2P.Execution.ge vars empty_env m b VB)as KEEP.
     rewrite AL in KEEP;exact KEEP.
Qed.
Definition bits_entry(x:float32)(m:mem):Csem.state:=Callstate(Internal FiveCrazyflieLPF2P.Source.f___FLOAT_BITS)[Vsingle x]Kstop m.
Lemma bits_normal:forall x m,normal_state(bits_entry x m)=true.
Proof. intros;vm_compute;reflexivity. Qed.
Lemma bits_names:forall x m,call_names(bits_entry x m).
Proof. intros;change(list_norepet[uf;uu]);constructor.
 - simpl;intros[EQ|BAD];[vm_compute in EQ;discriminate|contradiction].
 - constructor;[simpl;tauto|constructor].
Qed.
Theorem bits_call_exists:forall x m,exists mf t,
 star Csem.step FiveCrazyflieLPF2P.Execution.ge(bits_entry x m)t(Returnstate(Vint(Float32.to_bits x))Kstop mf).
Proof.
 intros x m;destruct(bits_evaluator x m)as[mf[EV FRAME]];exists mf.
 eapply defined_evaluator_return_exists;[apply bits_normal|apply bits_names|exact EV].
Qed.
Theorem bits_no_error:forall x m,FiveShared.verification.Obligations.no_error FiveCrazyflieLPF2P.Execution.ge(bits_entry x m).
Proof.
 intros x m;destruct(bits_evaluator x m)as[mf[EV FRAME]].
 eapply defined_evaluator_no_error;[apply bits_normal|apply bits_names|exact EV].
Qed.
Theorem bits_every_return:forall x m t v mf,
 star Csem.step FiveCrazyflieLPF2P.Execution.ge(bits_entry x m)t(Returnstate v Kstop mf)->v=Vint(Float32.to_bits x).
Proof.
 intros x m t v mf RUN;destruct(bits_evaluator x m)as[expected[EV FRAME]].
 exact(proj1(defined_evaluator_exact_return FiveCrazyflieLPF2P.Execution.ge(bits_entry x m)(Vint(Float32.to_bits x))expected t v mf(bits_normal x m)EV RUN)).
Qed.
Print Assumptions bits_call_exists.
Print Assumptions bits_no_error.
Print Assumptions bits_every_return.
