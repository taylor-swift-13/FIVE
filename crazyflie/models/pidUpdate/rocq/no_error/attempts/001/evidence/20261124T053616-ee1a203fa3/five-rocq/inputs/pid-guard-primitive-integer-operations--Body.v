From Stdlib Require Import List ZArith Lia Reals Lra FunctionalExtensionality.
From compcert Require Import Coqlib Errors Maps Integers Floats AST Values Memory Memdata Events Globalenvs Ctypes Cop Csyntax Csyntaxdefs Csem Cexec Cstrategy Smallstep.
From PprzTrigRelationSupport Require Import Total PureEval.
From PprzTrigInitSupport Require Import Control SideEffects.
From FiveGuidanceEntry Require Import StackCleanup.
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
 Mem.load Mfloat32 m b(Ptrofs.unsigned p)=Some(Vsingle v)->Ptrofs.unsigned p+4<=Ptrofs.modulus->
 Cexec.do_deref_loc Execution.ge PureDenotation.quiet_world tfloat m b p Full=Some(PureDenotation.quiet_world,E0,Vsingle v).
Proof.
 intros;cbv[Cexec.do_deref_loc tfloat noattr access_mode type_is_volatile attr_of_type attr_volatile Mem.loadv].
 rewrite zle_true by exact H0;rewrite H;reflexivity.
Qed.
Lemma bool_deref_at:forall m b p v,
 Mem.load Mbool m b(Ptrofs.unsigned p)=Some(Vint v)->Ptrofs.unsigned p+1<=Ptrofs.modulus->
 Cexec.do_deref_loc Execution.ge PureDenotation.quiet_world tbool m b p Full=Some(PureDenotation.quiet_world,E0,Vint v).
Proof.
 intros;cbv[Cexec.do_deref_loc tbool noattr access_mode type_is_volatile attr_of_type attr_volatile Mem.loadv].
 rewrite zle_true by exact H0;rewrite H;reflexivity.
Qed.
Lemma pid_field_end:forall m b p s j,PidMemory m b p s->(j<23)%nat->
 Ptrofs.unsigned(Ptrofs.add p(Ptrofs.repr(float_offset j)))+4<=Ptrofs.modulus.
Proof.
 intros m b p s j MEM J;rewrite(pid_field_pointer _ _ _ _ j MEM J).
 destruct(pid_offset _ _ _ _ MEM)as[LO HI];unfold float_offset;change Ptrofs.modulus with 18446744073709551616;change Ptrofs.max_unsigned with 18446744073709551615 in HI;lia.
Qed.
Lemma field_read_value:forall e m bp b p s j,
 e!Source._pid=Some(bp,pid_pointer_type)->Mem.load Mptr m bp 0=Some(Vptr b p)->PidMemory m b p s->(j<16)%nat->
 PureDenotation.pure_rval Execution.ge e m(field_read j)=Some(Vsingle(s j)).
Proof.
 intros e m bp b p s j LOOK LOAD MEM J;unfold field_read;eapply pure_read.
 - reflexivity.
 - eapply pid_field_lvalue;eauto.
 - apply float_deref_at;[rewrite(pid_field_pointer m b p s j MEM ltac:(lia));exact(pid_load _ _ _ _ MEM j ltac:(lia))|eapply pid_field_end;eauto;lia].
Qed.
Lemma local_float_value:forall e m id bb v,e!id=Some(bb,tfloat)->Mem.load Mfloat32 m bb 0=Some(Vsingle v)->
 PureDenotation.pure_rval Execution.ge e m(local_float id)=Some(Vsingle v).
Proof. intros;unfold local_float;eapply pure_read;[reflexivity|eapply pure_var;exact H|apply float_deref_at;[rewrite Ptrofs.unsigned_zero;exact H0|rewrite Ptrofs.unsigned_zero;change(4<=18446744073709551616);lia]]. Qed.
Lemma local_yaw_value:forall e m byaw,
 e!Source._isYawAngle=Some(byaw,tbool)->Mem.load Mbool m byaw 0=Some(Vint Int.zero)->
 PureDenotation.pure_rval Execution.ge e m(Evalof(Evar Source._isYawAngle tbool)tbool)=Some(Vint Int.zero).
Proof. intros;eapply pure_read;[reflexivity|eapply pure_var;exact H|apply bool_deref_at;[rewrite Ptrofs.unsigned_zero;exact H0|rewrite Ptrofs.unsigned_zero;change(1<=18446744073709551616);lia]]. Qed.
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
 - apply bool_deref_at.
   + rewrite(pid_any_pointer _ _ _ _ 92 H1 ltac:(lia));exact(pid_enable _ _ _ _ H1).
   + rewrite(pid_any_pointer _ _ _ _ 92 H1 ltac:(lia));destruct(pid_offset _ _ _ _ H1)as[LO HI];change Ptrofs.modulus with 18446744073709551616;change Ptrofs.max_unsigned with 18446744073709551615 in HI;lia.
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
 Mem.store Mfloat32 m b(Ptrofs.unsigned p)(Vsingle v)=Some mf->Ptrofs.unsigned p+4<=Ptrofs.modulus->
 Cexec.do_assign_loc Execution.ge PureDenotation.quiet_world tfloat m b p Full(Vsingle v)=Some(PureDenotation.quiet_world,E0,mf,Vsingle v).
Proof.
 intros;cbv[Cexec.do_assign_loc tfloat noattr access_mode type_is_volatile attr_of_type attr_volatile Mem.storev].
 rewrite zle_true by exact H0;rewrite H;reflexivity.
Qed.

Lemma assign_float_eval:forall e m lhs rhs b p v mf,
 typeof lhs=tfloat->typeof rhs=tfloat->PureDenotation.pure_lval Execution.ge e m lhs=Some(b,p,Full)->PureDenotation.pure_rval Execution.ge e m rhs=Some(Vsingle v)->
 Mem.store Mfloat32 m b(Ptrofs.unsigned p)(Vsingle v)=Some mf->Ptrofs.unsigned p+4<=Ptrofs.modulus->
 atomic_eval Execution.ge e m(Eassign lhs rhs tfloat)=Some(Vsingle v,mf).
Proof.
 intros e m lhs rhs b p v mf TL TR LV RV STORE BOUND.
 unfold atomic_eval;rewrite TL,dec_eq_true,LV,RV;unfold commit;rewrite TR,same_float_cast,(float_store_exec _ _ _ _ _ STORE BOUND);reflexivity.
Qed.
Lemma assignop_float_eval:forall e m op lhs rhs b p x y z mf,
 typeof lhs=tfloat->typeof rhs=tfloat->PureDenotation.pure_lval Execution.ge e m lhs=Some(b,p,Full)->PureDenotation.pure_rval Execution.ge e m rhs=Some(Vsingle y)->
 Mem.load Mfloat32 m b(Ptrofs.unsigned p)=Some(Vsingle x)->sem_binary_operation Execution.ge op(Vsingle x)tfloat(Vsingle y)tfloat m=Some(Vsingle z)->
 Mem.store Mfloat32 m b(Ptrofs.unsigned p)(Vsingle z)=Some mf->Ptrofs.unsigned p+4<=Ptrofs.modulus->
 atomic_eval Execution.ge e m(Eassignop op lhs rhs tfloat tfloat)=Some(Vsingle z,mf).
Proof.
 intros e m op lhs rhs b p x y z mf TL TR LV RV LOAD OP STORE BOUND.
 unfold atomic_eval;rewrite TL,dec_eq_true,LV,RV,(float_deref_at _ _ _ _ LOAD BOUND),TR,OP;unfold commit;rewrite same_float_cast,(float_store_exec _ _ _ _ _ STORE BOUND);reflexivity.
Qed.
Print Assumptions field_read_value.
Print Assumptions assignop_float_eval.

Definition MaybeLoad(m:mem)(b:block)(v:option float32):Prop:=match v with None=>True|Some f=>Mem.load Mfloat32 m b 0=Some(Vsingle f)end.
Record Live(original:mem)(e:env)(m:mem)(bp bm byaw bo bd b:block)(p:ptrofs)(y:float32)(s:Snapshot)(out d:option float32):Prop:={
 live_locals:LocalContext original e m bp bm byaw bo bd b p y;
 live_object:PidMemory m b p s;
 live_frame:Frame original m b p dirty;
 live_valid:forall bb,Mem.valid_block original bb->Mem.valid_block m bb;
 live_origin:Mem.valid_block original b;
 live_output:MaybeLoad m bo out;live_delta:MaybeLoad m bd d
}.
Lemma live_after_old:forall original e m mf bp bm byaw bo bd b p y s out d,
 Live original e m bp bm byaw bo bd b p y s out d->OldFrame m mf->Live original e mf bp bm byaw bo bd b p y s out d.
Proof.
 intros original e m mf bp bm byaw bo bd b p y s out d C F;destruct C as[LOC MEM FRAME VALID ORIGIN O D];constructor.
 - eapply locals_after_old;eauto.
 - eapply pid_after_old;eauto.
 - eapply frame_after_old;eauto.
 - intros bb VB;eapply old_valid;eauto.
 - exact ORIGIN.
 - destruct out;cbn[MaybeLoad]in *;auto;rewrite(old_load _ _ F Mfloat32 bo 0(from_load_valid _ _ _ _ _ O));exact O.
 - destruct d;cbn[MaybeLoad]in *;auto;rewrite(old_load _ _ F Mfloat32 bd 0(from_load_valid _ _ _ _ _ D));exact D.
Qed.
Theorem live_object_store:forall original e m bp bm byaw bo bd b p y s out d j v,
 Live original e m bp bm byaw bo bd b p y s out d->(j<23)%nat->In(float_offset j)dirty->
 exists mf,Mem.store Mfloat32 m b(base p+float_offset j)(Vsingle v)=Some mf/\Live original e mf bp bm byaw bo bd b p y(put s j v)out d.
Proof.
 intros original e m bp bm byaw bo bd b p y s out d j v C J DIRTY.
 destruct C as[LOC MEM FRAME VALID ORIGIN O D].
 destruct(pid_store _ _ _ _ j v J MEM)as[mf[ST NEW]].
 destruct(fresh_object_distinct _ _ _ _ _ _ _ _ _ _ _ _ LOC ORIGIN)as[NP[NM[NY[NO ND]]]].
 exists mf;split;[exact ST|constructor].
 - eapply locals_after_store;eauto.
 - exact NEW.
 - eapply frame_store;eauto.
 - intros bb VB;eapply Mem.store_valid_block_1;[exact ST|apply VALID;exact VB].
 - exact ORIGIN.
 - destruct out;cbn[MaybeLoad]in *;auto;erewrite Mem.load_store_other by(exact ST||(left;congruence));exact O.
 - destruct d;cbn[MaybeLoad]in *;auto;erewrite Mem.load_store_other by(exact ST||(left;congruence));exact D.
Qed.
Inductive LocalTarget:=OutputTarget|DeltaTarget.
Definition target_block(k:LocalTarget)(bo bd:block):block:=match k with OutputTarget=>bo|DeltaTarget=>bd end.
Definition target_id(k:LocalTarget):ident:=match k with OutputTarget=>Source._output|DeltaTarget=>Source._delta end.
Definition write_output(k:LocalTarget)(v:float32)(out:option float32):option float32:=match k with OutputTarget=>Some v|DeltaTarget=>out end.
Definition write_delta(k:LocalTarget)(v:float32)(d:option float32):option float32:=match k with OutputTarget=>d|DeltaTarget=>Some v end.
Lemma local_target_separated:forall original e m bp bm byaw bo bd b p y k,
 LocalContext original e m bp bm byaw bo bd b p y->
 target_block k bo bd<>bp/\target_block k bo bd<>bm/\target_block k bo bd<>byaw/\bo<>bd.
Proof.
 intros original e m bp bm byaw bo bd b p y k C;destruct C as[P M Y O D LP LM LY SEP FREE FRESH WO WD BITS CON];
 destruct k;cbn[target_block];repeat split;eapply env_blocks_distinct;eauto;vm_compute;discriminate.
Qed.
Theorem live_local_store:forall original e m bp bm byaw bo bd b p y s out d k v,
 Live original e m bp bm byaw bo bd b p y s out d->exists mf,
 Mem.store Mfloat32 m(target_block k bo bd)0(Vsingle v)=Some mf/\
 Live original e mf bp bm byaw bo bd b p y s(write_output k v out)(write_delta k v d).
Proof.
 intros original e m bp bm byaw bo bd b p y s out d k v C.
 destruct C as[LOC MEM FRAME VALID ORIGIN O D].
 assert(ACCESS:Mem.valid_access m Mfloat32(target_block k bo bd)0 Writable).
 { destruct k;cbn[target_block];[exact(local_output_write _ _ _ _ _ _ _ _ _ _ _ LOC)|exact(local_delta_write _ _ _ _ _ _ _ _ _ _ _ LOC)]. }
 destruct(Mem.valid_access_store _ _ _ _ (Vsingle v) ACCESS)as[mf ST].
 destruct(local_target_separated _ _ _ _ _ _ _ _ _ _ _ k LOC)as[NP[NM[NY OD]]].
 assert(FRESH:~Mem.valid_block original(target_block k bo bd)).
 { intro VB;destruct k;cbn[target_block]in VB;eapply(local_fresh _ _ _ _ _ _ _ _ _ _ _ LOC);[exact VB| |exact VB|];[exact(local_output _ _ _ _ _ _ _ _ _ _ _ LOC)|exact(local_delta _ _ _ _ _ _ _ _ _ _ _ LOC)]. }
 exists mf;split;[exact ST|constructor].
 - eapply locals_after_store;eauto.
 - eapply pid_after_other_store with(q:=target_block k bo bd);[exact MEM|intro EQ;apply FRESH;rewrite EQ;exact ORIGIN|exact ST].
 - eapply frame_fresh_store;eauto.
 - intros bb VB;eapply Mem.store_valid_block_1;[exact ST|apply VALID;exact VB].
 - exact ORIGIN.
 - destruct k;cbn[write_output target_block MaybeLoad]in *.
   + erewrite Mem.load_store_same by exact ST;reflexivity.
   + destruct out;cbn[MaybeLoad]in *;auto;erewrite Mem.load_store_other by(exact ST||(left;exact OD));exact O.
 - destruct k;cbn[write_delta target_block MaybeLoad]in *.
   + destruct d;cbn[MaybeLoad]in *;auto;erewrite Mem.load_store_other by(exact ST||(left;congruence));exact D.
   + erewrite Mem.load_store_same by exact ST;reflexivity.
Qed.
Print Assumptions live_local_store.
Print Assumptions live_object_store.

Lemma local_target_lookup:forall original e m bp bm byaw bo bd b p y k,
 LocalContext original e m bp bm byaw bo bd b p y->e!(target_id k)=Some(target_block k bo bd,tfloat).
Proof. intros;destruct k;[exact(local_output _ _ _ _ _ _ _ _ _ _ _ H)|exact(local_delta _ _ _ _ _ _ _ _ _ _ _ H)]. Qed.
Theorem object_assignment_total:forall original e m bp bm byaw bo bd b p y s out d j v rhs Q k,
 Live original e m bp bm byaw bo bd b p y s out d->(j<16)%nat->In(float_offset j)dirty->
 simple rhs=true->typeof rhs=tfloat->PureDenotation.pure_rval Execution.ge e m rhs=Some(Vsingle v)->
 (forall mf,Live original e mf bp bm byaw bo bd b p y(put s j v)out d->Total.total Execution.ge Q(State Source.f_pidUpdate Sskip k e mf))->
 Total.total Execution.ge Q(State Source.f_pidUpdate(Sdo(Eassign(pid_field j)rhs tfloat))k e m).
Proof.
 intros original e m bp bm byaw bo bd b p y s out d j v rhs Q k C J DIRTY SIMPLE TYPE VALUE END.
 destruct(live_object_store original e m bp bm byaw bo bd b p y s out d j v C ltac:(lia)DIRTY)as[mf[STORE NEW]].
 pose proof(live_locals _ _ _ _ _ _ _ _ _ _ _ _ _ _ C)as LOC;pose proof(live_object _ _ _ _ _ _ _ _ _ _ _ _ _ _ C)as MEM.
 apply Control.do_total;eapply atomic_do_prefix_total with(v:=Vsingle v)(mf:=mf).
 - cbn[atomic_expr];rewrite SIMPLE;reflexivity.
 - eapply assign_float_eval;[reflexivity|exact TYPE|eapply pid_field_lvalue;eauto using local_pid,local_pid_load|exact VALUE| |eapply pid_field_end;eauto;lia].
   rewrite(pid_field_pointer _ _ _ _ j MEM ltac:(lia));exact STORE.
 - apply END;exact NEW.
Qed.
Theorem local_assignment_total:forall original e m bp bm byaw bo bd b p y s out d target v rhs Q k,
 Live original e m bp bm byaw bo bd b p y s out d->
 simple rhs=true->typeof rhs=tfloat->PureDenotation.pure_rval Execution.ge e m rhs=Some(Vsingle v)->
 (forall mf,Live original e mf bp bm byaw bo bd b p y s(write_output target v out)(write_delta target v d)->Total.total Execution.ge Q(State Source.f_pidUpdate Sskip k e mf))->
 Total.total Execution.ge Q(State Source.f_pidUpdate(Sdo(Eassign(Evar(target_id target)tfloat)rhs tfloat))k e m).
Proof.
 intros original e m bp bm byaw bo bd b p y s out d target v rhs Q k C SIMPLE TYPE VALUE END.
 destruct(live_local_store original e m bp bm byaw bo bd b p y s out d target v C)as[mf[STORE NEW]].
 pose proof(live_locals _ _ _ _ _ _ _ _ _ _ _ _ _ _ C)as LOC.
 apply Control.do_total;eapply atomic_do_prefix_total with(v:=Vsingle v)(mf:=mf).
 - cbn[atomic_expr];rewrite SIMPLE;reflexivity.
 - eapply assign_float_eval;[reflexivity|exact TYPE|eapply pure_var;eapply local_target_lookup;exact LOC|exact VALUE|rewrite Ptrofs.unsigned_zero;exact STORE|rewrite Ptrofs.unsigned_zero;change(4<=18446744073709551616);lia].
 - apply END;exact NEW.
Qed.
Theorem object_assignop_total:forall original e m bp bm byaw bo bd b p y s out d j v z rhs op Q k,
 Live original e m bp bm byaw bo bd b p y s out d->(j<16)%nat->In(float_offset j)dirty->
 simple rhs=true->typeof rhs=tfloat->PureDenotation.pure_rval Execution.ge e m rhs=Some(Vsingle v)->
 sem_binary_operation Execution.ge op(Vsingle(s j))tfloat(Vsingle v)tfloat m=Some(Vsingle z)->
 (forall mf,Live original e mf bp bm byaw bo bd b p y(put s j z)out d->Total.total Execution.ge Q(State Source.f_pidUpdate Sskip k e mf))->
 Total.total Execution.ge Q(State Source.f_pidUpdate(Sdo(Eassignop op(pid_field j)rhs tfloat tfloat))k e m).
Proof.
 intros original e m bp bm byaw bo bd b p y s out d j v z rhs op Q k C J DIRTY SIMPLE TYPE VALUE OP END.
 destruct(live_object_store original e m bp bm byaw bo bd b p y s out d j z C ltac:(lia)DIRTY)as[mf[STORE NEW]].
 pose proof(live_locals _ _ _ _ _ _ _ _ _ _ _ _ _ _ C)as LOC;pose proof(live_object _ _ _ _ _ _ _ _ _ _ _ _ _ _ C)as MEM.
 apply Control.do_total;eapply atomic_do_prefix_total with(v:=Vsingle z)(mf:=mf).
 - cbn[atomic_expr];rewrite SIMPLE;reflexivity.
 - eapply assignop_float_eval;[reflexivity|exact TYPE|eapply pid_field_lvalue;eauto using local_pid,local_pid_load|exact VALUE| |exact OP| |eapply pid_field_end;eauto;lia].
   + rewrite(pid_field_pointer _ _ _ _ j MEM ltac:(lia));exact(pid_load _ _ _ _ MEM j ltac:(lia)).
   + rewrite(pid_field_pointer _ _ _ _ j MEM ltac:(lia));exact STORE.
 - apply END;exact NEW.
Qed.
Theorem local_assignop_total:forall original e m bp bm byaw bo bd b p y s out d target old v z rhs op Q k,
 Live original e m bp bm byaw bo bd b p y s out d->Mem.load Mfloat32 m(target_block target bo bd)0=Some(Vsingle old)->
 simple rhs=true->typeof rhs=tfloat->PureDenotation.pure_rval Execution.ge e m rhs=Some(Vsingle v)->
 sem_binary_operation Execution.ge op(Vsingle old)tfloat(Vsingle v)tfloat m=Some(Vsingle z)->
 (forall mf,Live original e mf bp bm byaw bo bd b p y s(write_output target z out)(write_delta target z d)->Total.total Execution.ge Q(State Source.f_pidUpdate Sskip k e mf))->
 Total.total Execution.ge Q(State Source.f_pidUpdate(Sdo(Eassignop op(Evar(target_id target)tfloat)rhs tfloat tfloat))k e m).
Proof.
 intros original e m bp bm byaw bo bd b p y s out d target old v z rhs op Q k C LOAD SIMPLE TYPE VALUE OP END.
 destruct(live_local_store original e m bp bm byaw bo bd b p y s out d target z C)as[mf[STORE NEW]].
 pose proof(live_locals _ _ _ _ _ _ _ _ _ _ _ _ _ _ C)as LOC.
 apply Control.do_total;eapply atomic_do_prefix_total with(v:=Vsingle z)(mf:=mf).
 - cbn[atomic_expr];rewrite SIMPLE;reflexivity.
 - eapply assignop_float_eval;[reflexivity|exact TYPE|eapply pure_var;eapply local_target_lookup;exact LOC|exact VALUE|rewrite Ptrofs.unsigned_zero;exact LOAD|exact OP|rewrite Ptrofs.unsigned_zero;exact STORE|rewrite Ptrofs.unsigned_zero;change(4<=18446744073709551616);lia].
 - apply END;exact NEW.
Qed.
Print Assumptions object_assignment_total.
Print Assumptions local_assignop_total.

Definition constrain_type:=Tfunction[tfloat;tfloat;tfloat]tfloat cc_default.
Definition constrain_block:block:=match Genv.find_symbol Execution.ge Source._constrain with Some bb=>bb|None=>1%positive end.
Definition constrain_function_expr:=Evalof(Evar Source._constrain constrain_type)constrain_type.
Definition constrain_call(a1 a2 a3:expr):expr:=Ecall constrain_function_expr(Econs a1(Econs a2(Econs a3 Enil)))tfloat.
Lemma constrain_symbol:Genv.find_symbol Execution.ge Source._constrain=Some constrain_block. Proof. vm_compute;reflexivity. Qed.
Lemma constrain_function:Genv.find_funct Execution.ge(Vptr constrain_block Ptrofs.zero)=Some(Internal Source.f_constrain). Proof. vm_compute;reflexivity. Qed.
Lemma rvalue_denotations_same:forall ge e m a,PureDenotation.pure_rval ge e m a=PureEval.pure_rval ge e m a.
Proof. reflexivity. Qed.
Lemma constrain_function_value:forall e m,e!Source._constrain=None->
 PureDenotation.pure_rval Execution.ge e m constrain_function_expr=Some(Vptr constrain_block Ptrofs.zero).
Proof.
 intros;unfold constrain_function_expr;eapply pure_read;[reflexivity| |reflexivity].
 cbn[PureDenotation.pure_lval];rewrite H,constrain_symbol;reflexivity.
Qed.
Lemma pure_args_float_cons:forall ge e m a args v vs,
 typeof a=tfloat->PureDenotation.pure_rval ge e m a=Some(Vsingle v)->CallPrefix.pure_args ge e m args=Some vs->
 CallPrefix.pure_args ge e m(Econs a args)=Some(Econs(Eval(Vsingle v)tfloat)vs).
Proof. intros;change(match PureDenotation.pure_rval ge e m a,CallPrefix.pure_args ge e m args with Some vv,Some vals=>Some(Econs(Eval vv(typeof a))vals)|_,_=>None end=Some(Econs(Eval(Vsingle v)tfloat)vs));rewrite H,H0,H1;reflexivity. Qed.
Lemma constrain_pure_call:forall e m a1 a2 a3 v1 v2 v3,
 e!Source._constrain=None->simple a1=true->simple a2=true->simple a3=true->
 typeof a1=tfloat->typeof a2=tfloat->typeof a3=tfloat->
 PureDenotation.pure_rval Execution.ge e m a1=Some(Vsingle v1)->PureDenotation.pure_rval Execution.ge e m a2=Some(Vsingle v2)->PureDenotation.pure_rval Execution.ge e m a3=Some(Vsingle v3)->
 CallPrefix.pure_call Execution.ge e m(constrain_call a1 a2 a3)(Internal Source.f_constrain)[Vsingle v1;Vsingle v2;Vsingle v3]tfloat.
Proof.
 intros e m a1 a2 a3 v1 v2 v3 GLOBAL S1 S2 S3 T1 T2 T3 V1 V2 V3.
 exists constrain_function_expr,(Econs a1(Econs a2(Econs a3 Enil))),(Vptr constrain_block Ptrofs.zero),
 (Econs(Eval(Vsingle v1)tfloat)(Econs(Eval(Vsingle v2)tfloat)(Econs(Eval(Vsingle v3)tfloat)Enil))).
 split;[reflexivity|split;[reflexivity|split]].
 - cbn[simple_args];rewrite S1,S2,S3;reflexivity.
 - split.
   + exact(constrain_function_value e m GLOBAL).
   + split.
     * eapply pure_args_float_cons;[exact T1|exact V1|].
       eapply pure_args_float_cons;[exact T2|exact V2|].
       eapply pure_args_float_cons;[exact T3|exact V3|reflexivity].
     * eapply red_call with(tyargs:=[tfloat;tfloat;tfloat])(tyres:=tfloat)(cconv:=cc_default).
       -- exact constrain_function.
       -- repeat constructor;reflexivity.
       -- reflexivity.
       -- reflexivity.
Qed.
Theorem object_call_total:forall original e m bp bm byaw bo bd b p y s out d j a1 a2 a3 v1 v2 v3 Q k,
 Live original e m bp bm byaw bo bd b p y s out d->(j<16)%nat->In(float_offset j)dirty->
 simple a1=true->simple a2=true->simple a3=true->typeof a1=tfloat->typeof a2=tfloat->typeof a3=tfloat->
 PureDenotation.pure_rval Execution.ge e m a1=Some(Vsingle v1)->PureDenotation.pure_rval Execution.ge e m a2=Some(Vsingle v2)->PureDenotation.pure_rval Execution.ge e m a3=Some(Vsingle v3)->
 finite32 v1->finite32 v2->finite32 v3->
 (forall mf,Live original e mf bp bm byaw bo bd b p y(put s j(constrained v1 v2 v3))out d->Total.total Execution.ge Q(State Source.f_pidUpdate Sskip k e mf))->
 Total.total Execution.ge Q(State Source.f_pidUpdate(Sdo(Eassign(pid_field j)(constrain_call a1 a2 a3)tfloat))k e m).
Proof.
 intros original e m bp bm byaw bo bd b p y s out d j a1 a2 a3 v1 v2 v3 Q k C J DIRTY S1 S2 S3 T1 T2 T3 V1 V2 V3 F1 F2 F3 END.
 pose proof(live_locals _ _ _ _ _ _ _ _ _ _ _ _ _ _ C)as LOC;pose proof(live_object _ _ _ _ _ _ _ _ _ _ _ _ _ _ C)as MEM.
 pose proof(local_pid _ _ _ _ _ _ _ _ _ _ _ LOC)as LOOK;pose proof(local_pid_load _ _ _ _ _ _ _ _ _ _ _ LOC)as LOAD.
 apply Control.do_total;eapply assignment_call_prefix_total with(Slot:=field_slot bp b p j)(b:=b)(p:=Ptrofs.add p(Ptrofs.repr(float_offset j)))
 (fd:=Internal Source.f_constrain)(args:=[Vsingle v1;Vsingle v2;Vsingle v3])(res:=constrained v1 v2 v3).
 - eapply field_slot_data;eauto.
 - intros;eapply field_slot_lred;eauto.
 - intros;eapply field_slot_rred;eauto.
 - exists(pid_field j),(constrain_call a1 a2 a3);split;[reflexivity|split].
   + exists PtrName;reflexivity.
   + eapply constrain_pure_call;eauto using local_constrain.
 - eapply pid_field_end;eauto;lia.
 - intros base BASE CONT;eapply constrain_total_cont;eauto.
 - intros mf FRAME;pose proof(live_after_old _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ C FRAME)as CURRENT.
   destruct(live_object_store original e mf bp bm byaw bo bd b p y s out d j(constrained v1 v2 v3)CURRENT ltac:(lia)DIRTY)as[ms[STORE NEW]].
   exists ms;split;[rewrite(pid_field_pointer _ _ _ _ j(live_object _ _ _ _ _ _ _ _ _ _ _ _ _ _ CURRENT)ltac:(lia));exact STORE|apply END;exact NEW].
Qed.
Print Assumptions object_call_total.

Definition local_slot(id:ident)(bb:block)(a:expr):Prop:=a=Evar id tfloat\/a=Eloc bb Ptrofs.zero Full tfloat.
Lemma local_slot_data:forall e m id bb,e!id=Some(bb,tfloat)->forall lhs,local_slot id bb lhs->
 simple lhs=true/\typeof lhs=tfloat/\forall mf,OldFrame m mf->PureEval.pure_lval Execution.ge e mf lhs=Some(bb,Ptrofs.zero,Full).
Proof. intros e m id bb LOOK lhs[EQ|EQ];subst lhs;repeat split;try reflexivity;intros;change(PureDenotation.pure_lval Execution.ge e mf(Evar id tfloat)=Some(bb,Ptrofs.zero,Full));eapply pure_var;exact LOOK. Qed.
Lemma local_slot_lred:forall e m id bb lhs from C a a' mf,
 e!id=Some(bb,tfloat)->local_slot id bb lhs->context from LV C->from=LV->lhs=C a->lred Execution.ge e a m a' mf->mf=m/\local_slot id bb(C a').
Proof.
 intros e m id bb lhs from C a a' mf LOOK SLOT CT KIND EQ LR;subst from.
 destruct SLOT as[SL|SL];subst lhs;inversion CT;subst;cbn in EQ;try discriminate;subst a;inversion LR;subst;try congruence;
 match goal with H:e!id=Some _|-_=>rewrite LOOK in H;inversion H;subst;split;[reflexivity|right;reflexivity]end.
Qed.
Lemma local_slot_rred:forall(e:env)m id bb lhs C a a' t mf,
 local_slot id bb lhs->context RV LV C->lhs=C a->rred Execution.ge a m t a' mf->mf=m/\local_slot id bb(C a').
Proof. intros e m id bb lhs C a a' t mf[SL|SL]CT EQ RR;subst lhs;inversion CT;subst;cbn in EQ;discriminate. Qed.
Theorem local_call_total:forall original e m bp bm byaw bo bd b p y s out d target a1 a2 a3 v1 v2 v3 Q k,
 Live original e m bp bm byaw bo bd b p y s out d->
 simple a1=true->simple a2=true->simple a3=true->typeof a1=tfloat->typeof a2=tfloat->typeof a3=tfloat->
 PureDenotation.pure_rval Execution.ge e m a1=Some(Vsingle v1)->PureDenotation.pure_rval Execution.ge e m a2=Some(Vsingle v2)->PureDenotation.pure_rval Execution.ge e m a3=Some(Vsingle v3)->
 finite32 v1->finite32 v2->finite32 v3->
 (forall mf,Live original e mf bp bm byaw bo bd b p y s(write_output target(constrained v1 v2 v3)out)(write_delta target(constrained v1 v2 v3)d)->Total.total Execution.ge Q(State Source.f_pidUpdate Sskip k e mf))->
 Total.total Execution.ge Q(State Source.f_pidUpdate(Sdo(Eassign(Evar(target_id target)tfloat)(constrain_call a1 a2 a3)tfloat))k e m).
Proof.
 intros original e m bp bm byaw bo bd b p y s out d target a1 a2 a3 v1 v2 v3 Q k C S1 S2 S3 T1 T2 T3 V1 V2 V3 F1 F2 F3 END.
 pose proof(live_locals _ _ _ _ _ _ _ _ _ _ _ _ _ _ C)as LOC.
 pose proof(local_target_lookup _ _ _ _ _ _ _ _ _ _ _ target LOC)as LOOK.
 apply Control.do_total;eapply assignment_call_prefix_total with(Slot:=local_slot(target_id target)(target_block target bo bd))(b:=target_block target bo bd)(p:=Ptrofs.zero)
 (fd:=Internal Source.f_constrain)(args:=[Vsingle v1;Vsingle v2;Vsingle v3])(res:=constrained v1 v2 v3).
 - eapply local_slot_data;eauto.
 - intros;eapply local_slot_lred;eauto.
 - intros;eapply local_slot_rred;eauto.
 - exists(Evar(target_id target)tfloat),(constrain_call a1 a2 a3);split;[reflexivity|split].
   + left;reflexivity.
   + eapply constrain_pure_call;eauto using local_constrain.
 - rewrite Ptrofs.unsigned_zero;change(4<=18446744073709551616);lia.
 - intros base BASE CONT;eapply constrain_total_cont;eauto.
 - intros mf FRAME;pose proof(live_after_old _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ C FRAME)as CURRENT.
   destruct(live_local_store original e mf bp bm byaw bo bd b p y s out d target(constrained v1 v2 v3)CURRENT)as[ms[STORE NEW]].
   exists ms;split;[rewrite Ptrofs.unsigned_zero;exact STORE|apply END;exact NEW].
Qed.
Print Assumptions local_call_total.

Lemma uint_mask_eval:forall x m,Cop.sem_and(Vint x)tuint(Vint(Int.repr 2147483647))tint m=Some(Vint(Int.and x(Int.repr 2147483647))).
Proof. reflexivity. Qed.
Lemma uint_gt_eval:forall x m,Cop.sem_cmp Cgt(Vint x)tuint(Vint(Int.repr 2139095040))tint m=Some(Val.of_bool(Int.cmpu Cgt x(Int.repr 2139095040))).
Proof. reflexivity. Qed.
Local Opaque Execution.ge.
Definition field_nan_test(j:nat):expr:=Ebinop Ogt
 (Ebinop Oand(Ecall(Evalof(Evar Source.___FLOAT_BITS bit_type)bit_type)(Econs(field_read j)Enil)tuint)(Eval(Vint(Int.repr 2147483647))tint)tuint)
 (Eval(Vint(Int.repr 2139095040))tint)tint.
Theorem field_nan_total:forall f e m k bp b p s Q,
 e!Source._pid=Some(bp,pid_pointer_type)->e!Source.___FLOAT_BITS=None->Mem.load Mptr m bp 0=Some(Vptr b p)->PidMemory m b p s->
 (forall mf,OldFrame m mf->Total.total Execution.ge Q(ExprState f(Eval(nan_value(s 4%nat))tint)k e mf))->
 Total.total Execution.ge Q(ExprState f(field_nan_test 4%nat)k e m).
Proof.
 intros f e m k bp b p s Q LOOK GLOBAL PD MEM END.
 destruct pid_composite as[co[CO OFF]].
 pose proof(OFF 4%nat ltac:(lia))as FIELD_OFFSET;change(field_offset Execution.ge Source._deriv(co_members co)=OK(16,Full))in FIELD_OFFSET.
 pose proof(old_frame_refl m)as FRAME.
 let facts cur :=
 pose proof(pointer_deref cur bp b p PD)as PTR;
 change(Cexec.do_deref_loc Execution.ge Control.quiet pid_pointer_type cur bp Ptrofs.zero Full=Some(Control.quiet,E0,Vptr b p))in PTR;
 pose proof(object_deref cur b p)as OBJ;
 change(Cexec.do_deref_loc Execution.ge Control.quiet pid_type cur b p Full=Some(Control.quiet,E0,Vptr b p))in OBJ;
 assert(ARG:Cexec.do_deref_loc Execution.ge Control.quiet tfloat cur b(Ptrofs.add p(Ptrofs.repr(float_offset 4%nat)))Full=Some(Control.quiet,E0,Vsingle(s 4%nat)))by
 (change(Cexec.do_deref_loc Execution.ge PureDenotation.quiet_world tfloat cur b(Ptrofs.add p(Ptrofs.repr(float_offset 4%nat)))Full=Some(PureDenotation.quiet_world,E0,Vsingle(s 4%nat)));
 apply float_deref_at;[rewrite(pid_field_pointer _ _ _ _ 4%nat MEM ltac:(lia));exact(pid_load _ _ _ _ MEM 4%nat ltac:(lia))|eapply pid_field_end;eauto;lia]);
 change(Cexec.do_deref_loc Execution.ge Control.quiet tfloat cur b(Ptrofs.add p(Ptrofs.repr 16))Full=Some(Control.quiet,E0,Vsingle(s 4%nat)))in ARG in
 facts m.
 let rec reduce := repeat(progress(
 cbn[field_nan_test field_read pid_field pid_object pid_pointer bit_type Cexec.do_step Cexec.step_expr Cexec.step_exprlist
 Cexec.is_val Cexec.is_loc Cexec.is_val_list Cexec.incontext Cexec.incontext2 Cexec.topred Cexec.ret Cexec.expr_final_state
 List.map List.app fst snd Cexec.sem_cast_arguments classify_fun typeof tfloat tint tuint pid_pointer_type pid_type tptr noattr
 sem_binary_operation sem_and sem_binarith classify_binarith sem_cmp classify_cmp sem_cast classify_cast cast_int_int];
 rewrite ?LOOK,?GLOBAL,?bit_symbol,?bit_function,?bit_signature,?bit_address,?PTR,?OBJ,?ARG,?CO,?FIELD_OFFSET,?uint_mask_eval,?uint_gt_eval,?dec_eq_true))in
 let rec reduce_in IN := repeat(progress(
 cbn[field_nan_test field_read pid_field pid_object pid_pointer bit_type Cexec.do_step Cexec.step_expr Cexec.step_exprlist
 Cexec.is_val Cexec.is_loc Cexec.is_val_list Cexec.incontext Cexec.incontext2 Cexec.topred Cexec.ret Cexec.expr_final_state
 List.map List.app fst snd Cexec.sem_cast_arguments classify_fun typeof tfloat tint tuint pid_pointer_type pid_type tptr noattr
 sem_binary_operation sem_and sem_binarith classify_binarith sem_cmp classify_cmp sem_cast classify_cast cast_int_int]in IN;
 rewrite ?LOOK,?GLOBAL,?bit_symbol,?bit_function,?bit_signature,?bit_address,?PTR,?OBJ,?ARG,?CO,?FIELD_OFFSET,?uint_mask_eval,?uint_gt_eval,?dec_eq_true in IN))in
 let rec dag frame :=first[
 solve[apply END;exact frame]|
 match goal with|-Total.total _ _ (Returnstate _ (Kcall _ _ _ _ _) _) =>apply Control.return_to_caller_total;dag frame end|
 match goal with|-Total.total _ _ (Callstate(Internal Source.f___FLOAT_BITS)[Vsingle ?xx]?base ?cur)=>
 eapply bits_total_cont;[exact I|];let mf:=fresh "mf"in let F:=fresh "BITFRAME"in intros mf F;
 let M:=fresh "MEM"in pose proof(pid_after_old _ _ _ _ _ MEM F)as M;
 let P:=fresh "PD"in assert(P:Mem.load Mptr mf bp 0=Some(Vptr b p))by(rewrite(old_load _ _ F Mptr bp 0(from_load_valid _ _ _ _ _ PD));exact PD);
 clear PD MEM PTR OBJ ARG;rename M into MEM;rename P into PD;
 pose proof(pointer_deref mf bp b p PD)as PTR;change(Cexec.do_deref_loc Execution.ge Control.quiet pid_pointer_type mf bp Ptrofs.zero Full=Some(Control.quiet,E0,Vptr b p))in PTR;
 pose proof(object_deref mf b p)as OBJ;change(Cexec.do_deref_loc Execution.ge Control.quiet pid_type mf b p Full=Some(Control.quiet,E0,Vptr b p))in OBJ;
 assert(ARG:Cexec.do_deref_loc Execution.ge Control.quiet tfloat mf b(Ptrofs.add p(Ptrofs.repr(float_offset 4%nat)))Full=Some(Control.quiet,E0,Vsingle(s 4%nat)))by
 (change(Cexec.do_deref_loc Execution.ge PureDenotation.quiet_world tfloat mf b(Ptrofs.add p(Ptrofs.repr(float_offset 4%nat)))Full=Some(PureDenotation.quiet_world,E0,Vsingle(s 4%nat)));
 apply float_deref_at;[rewrite(pid_field_pointer _ _ _ _ 4%nat MEM ltac:(lia));exact(pid_load _ _ _ _ MEM 4%nat ltac:(lia))|eapply pid_field_end;eauto;lia]);
 change(Cexec.do_deref_loc Execution.ge Control.quiet tfloat mf b(Ptrofs.add p(Ptrofs.repr 16))Full=Some(Control.quiet,E0,Vsingle(s 4%nat)))in ARG;
 let NEW:=fresh "FRAME"in pose proof(old_frame_trans _ _ _ frame F)as NEW;dag NEW end|
 eapply quiet_successors_total;[reflexivity|reduce;repeat eexists;cbn[Cexec.expr_final_state];left;reflexivity|
 let IN:=fresh "IN"in intros rule trace next IN;reduce_in IN;
 cbn in IN;repeat match goal with H:_\/_|-_=>destruct H end;try contradiction;
 match goal with H:TR _ _ _=TR _ _ _|-_=>inversion H;subst;clear H end;dag frame]]in dag FRAME.
Qed.
Print Assumptions field_nan_total.

Theorem live_finish:forall original e m bp bm byaw bo bd b p y s out d,
 Live original e m bp bm byaw bo bd b p y s out d->exists mf,
 Mem.free_list m(blocks_of_env Execution.ge e)=Some mf/\PidMemory mf b p s/\Frame original mf b p dirty/\
 (forall bb,Mem.valid_block original bb->Mem.valid_block mf bb).
Proof.
 intros original e m bp bm byaw bo bd b p y s out d C.
 destruct C as[LOC MEM FRAME VALID ORIGIN O D].
 pose proof(local_separated _ _ _ _ _ _ _ _ _ _ _ LOC)as SEP.
 pose proof(local_free _ _ _ _ _ _ _ _ _ _ _ LOC)as FREE.
 pose proof(local_fresh _ _ _ _ _ _ _ _ _ _ _ LOC)as FRESH.
 destruct(free_environment Execution.ge e m SEP FREE)as[mf[FM[LOAD ACCESS]]].
 exists mf;split;[exact FM|split;[constructor|split]].
 - exact(pid_offset _ _ _ _ MEM).
 - intros j J;rewrite(LOAD Mfloat32 b(base p+float_offset j)(FRESH b ORIGIN));exact(pid_load _ _ _ _ MEM j J).
 - intros j J;apply ACCESS;[exact(FRESH b ORIGIN)|exact(pid_write _ _ _ _ MEM j J)].
 - rewrite(LOAD Mbool b(base p+92)(FRESH b ORIGIN));exact(pid_enable _ _ _ _ MEM).
 - apply ACCESS;[exact(FRESH b ORIGIN)|exact(pid_enable_write _ _ _ _ MEM)].
 - intros bb z VB OUT;erewrite free_environment_bytes_frame by(exact FM||exact(FRESH bb VB));apply FRAME;assumption.
 - intros bb VB;eapply free_list_valid;[exact FM|apply VALID;exact VB].
Qed.
Theorem live_return_total:forall original e m bp bm byaw bo bd b p y s v d Q,
 Live original e m bp bm byaw bo bd b p y s(Some v)d->
 (forall mf,PidMemory mf b p s->Frame original mf b p dirty->(forall bb,Mem.valid_block original bb->Mem.valid_block mf bb)->Total.total Execution.ge Q(Returnstate(Vsingle v)Kstop mf))->
 Total.total Execution.ge Q(State Source.f_pidUpdate(Sreturn(Some(local_float Source._output)))Kstop e m).
Proof.
 intros original e m bp bm byaw bo bd b p y s v d Q C END.
 destruct(live_finish _ _ _ _ _ _ _ _ _ _ _ _ _ _ C)as[mf[FREE[MEM[FRAME VALID]]]].
 eapply Control.return_pure_total with(v:=Vsingle v)(res:=Vsingle v)(mf:=mf).
 - reflexivity.
 - change(PureDenotation.pure_rval Execution.ge e m(local_float Source._output)=Some(Vsingle v)).
   eapply local_float_value;[exact(local_output _ _ _ _ _ _ _ _ _ _ _(live_locals _ _ _ _ _ _ _ _ _ _ _ _ _ _ C))|exact(live_output _ _ _ _ _ _ _ _ _ _ _ _ _ _ C)].
 - reflexivity.
 - exact FREE.
 - apply END;assumption.
Qed.
Fixpoint tail_at(n:nat)(st:statement):statement:=match n with O=>st|S k=>match st with Ssequence _ right=>tail_at k right|_=>st end end.
Definition pid_tail(n:nat):statement:=tail_at n(fn_body Source.f_pidUpdate).
Definition pid_head(n:nat):statement:=match pid_tail n with Ssequence head _=>head|st=>st end.
Lemma pid_sequence:forall n,(n<19)%nat,pid_tail n=Ssequence(pid_head n)(pid_tail(S n)).
Proof. intros n N;do 19(destruct n as[|n];[reflexivity|]);lia. Qed.
Lemma pid_return_source:pid_tail 19=Sreturn(Some(local_float Source._output)). Proof. reflexivity. Qed.
Print Assumptions live_finish.

Definition yaw_read:expr:=Evalof(Evar Source._isYawAngle tbool)tbool.
Definition limit_guard(j:nat):expr:=Ebinop One(field_read j)(Eval(Vint Int.zero)tint)tint.
Lemma pure_binary_eval:forall e m op a c ta tc va vc v ty,
 typeof a=ta->typeof c=tc->PureDenotation.pure_rval Execution.ge e m a=Some va->PureDenotation.pure_rval Execution.ge e m c=Some vc->
 sem_binary_operation Execution.ge op va ta vc tc m=Some v->PureDenotation.pure_rval Execution.ge e m(Ebinop op a c ty)=Some v.
Proof. intros;change(match PureDenotation.pure_rval Execution.ge e m a,PureDenotation.pure_rval Execution.ge e m c with Some v1,Some v2=>sem_binary_operation Execution.ge op v1(typeof a)v2(typeof c)m|_,_=>None end=Some v);rewrite H,H0,H1,H2;exact H3. Qed.
Theorem yaw_false_total:forall original e m bp bm byaw bo bd b p y s out d yes no k Q,
 Live original e m bp bm byaw bo bd b p y s out d->Total.total Execution.ge Q(State Source.f_pidUpdate no k e m)->
 Total.total Execution.ge Q(State Source.f_pidUpdate(Sifthenelse yaw_read yes no)k e m).
Proof.
 intros original e m bp bm byaw bo bd b p y s out d yes no k Q C END;
 pose proof(live_locals _ _ _ _ _ _ _ _ _ _ _ _ _ _ C)as LOC.
 eapply Control.if_pure_total with(v:=Vint Int.zero)(choice:=false);[reflexivity| |reflexivity|exact END].
 change(PureDenotation.pure_rval Execution.ge e m yaw_read=Some(Vint Int.zero));unfold yaw_read;eapply local_yaw_value;eauto using local_yaw,local_yaw_load.
Qed.
Theorem enable_false_total:forall original e m bp bm byaw bo bd b p y s out d yes no k Q,
 Live original e m bp bm byaw bo bd b p y s out d->Total.total Execution.ge Q(State Source.f_pidUpdate no k e m)->
 Total.total Execution.ge Q(State Source.f_pidUpdate(Sifthenelse enable_read yes no)k e m).
Proof.
 intros original e m bp bm byaw bo bd b p y s out d yes no k Q C END;
 pose proof(live_locals _ _ _ _ _ _ _ _ _ _ _ _ _ _ C)as LOC.
 eapply Control.if_pure_total with(v:=Vint Int.zero)(choice:=false);[reflexivity| |reflexivity|exact END].
 change(PureDenotation.pure_rval Execution.ge e m enable_read=Some(Vint Int.zero));eapply enable_read_value;eauto using local_pid,local_pid_load,live_object.
Qed.
Local Transparent Float32.of_bits Float32.of_int Float32.zero Float32.cmp.
Lemma li_guard_value:forall m,sem_binary_operation Execution.ge One(Vsingle li)tfloat(Vint Int.zero)tint m=Some(Vint Int.one).
Proof. intro;vm_compute;reflexivity. Qed.
Lemma lu_guard_value:forall m,sem_binary_operation Execution.ge One(Vsingle lu)tfloat(Vint Int.zero)tint m=Some(Vint Int.one).
Proof. intro;vm_compute;reflexivity. Qed.
Theorem limit_true_total:forall original e m bp bm byaw bo bd b p y s out d j L yes no k Q,
 Live original e m bp bm byaw bo bd b p y s out d->(j<16)%nat->s j=L->
 sem_binary_operation Execution.ge One(Vsingle L)tfloat(Vint Int.zero)tint m=Some(Vint Int.one)->
 Total.total Execution.ge Q(State Source.f_pidUpdate yes k e m)->
 Total.total Execution.ge Q(State Source.f_pidUpdate(Sifthenelse(limit_guard j)yes no)k e m).
Proof.
 intros original e m bp bm byaw bo bd b p y s out d j L yes no k Q C J VALUE SEM END;
 pose proof(live_locals _ _ _ _ _ _ _ _ _ _ _ _ _ _ C)as LOC.
 eapply Control.if_pure_total with(v:=Vint Int.one)(choice:=true);[reflexivity| |reflexivity|exact END].
 change(PureDenotation.pure_rval Execution.ge e m(limit_guard j)=Some(Vint Int.one));unfold limit_guard.
 eapply pure_binary_eval;[reflexivity|reflexivity| |reflexivity|exact SEM].
 rewrite <-VALUE;eapply field_read_value;eauto using local_pid,local_pid_load,live_object.
Qed.
Theorem field_nan_false_total:forall original e m bp bm byaw bo bd b p y s out d yes no k Q,
 Live original e m bp bm byaw bo bd b p y s out d->finite32(s 4%nat)->
 (forall mf,Live original e mf bp bm byaw bo bd b p y s out d->Total.total Execution.ge Q(State Source.f_pidUpdate no k e mf))->
 Total.total Execution.ge Q(State Source.f_pidUpdate(Sifthenelse(field_nan_test 4%nat)yes no)k e m).
Proof.
 intros original e m bp bm byaw bo bd b p y s out d yes no k Q C FIN END;
 pose proof(live_locals _ _ _ _ _ _ _ _ _ _ _ _ _ _ C)as LOC.
 apply Control.if_start_total;eapply field_nan_total.
 - exact(local_pid _ _ _ _ _ _ _ _ _ _ _ LOC).
 - exact(local_bits _ _ _ _ _ _ _ _ _ _ _ LOC).
 - exact(local_pid_load _ _ _ _ _ _ _ _ _ _ _ LOC).
 - exact(live_object _ _ _ _ _ _ _ _ _ _ _ _ _ _ C).
 - intros mf FRAME;rewrite(finite_nan_guard _ FIN);eapply Control.if_value_total with(choice:=false);[reflexivity|apply END;eapply live_after_old;eauto].
Qed.
Lemma constrained_li:forall x,finite32 x->constrained x(Float32.neg li)li=clip32 li x.
Proof. intros;apply constrain_clip_exact;auto using li_finite,neg_finite,neg_real;rewrite li_real;lra. Qed.
Lemma constrained_lu:forall x,finite32 x->constrained x(Float32.neg lu)lu=clip32 lu x.
Proof. intros;apply constrain_clip_exact;auto using lu_finite,neg_finite,neg_real;rewrite lu_real;lra. Qed.
Print Assumptions field_nan_false_total.

Definition StrongPost(original:mem)(b:block)(p:ptrofs)(s:Snapshot)(y:float32)(v:val)(mf:mem):Prop:=
 v=Vsingle(output s y)/\PidMemory mf b p(updated s y)/\Frame original mf b p dirty/\
 (forall bb,Mem.valid_block original bb->Mem.valid_block mf bb).
Theorem pid_body_total:forall original e m bp bm byaw bo bd b p y initial,
 Domain initial y->Live original e m bp bm byaw bo bd b p y initial None None->
 Total.total Execution.ge(StrongPost original b p initial y)(State Source.f_pidUpdate(fn_body Source.f_pidUpdate)Kstop e m).
Proof.
 intros original e m bp bm byaw bo bd b p y initial DOMAIN START.
 pose proof(domain_numerical initial y DOMAIN)as NUM.
 destruct DOMAIN as[DES[PRE[INT[GAINS[LI[LU[DT[FINITE MEAS]]]]]]]].
 destruct NUM as[NE ND NDER NST NRAW NI NP NOD NOI NFF NSP NSPDI NSPDII NALL NOUT].
 cbn[error derivative delta integral_step integral_raw integral outP outD outI outFF sumP sumPD sumPDI sumPDIF output]in NE,ND,NDER,NST,NRAW,NI,NP,NOD,NOI,NFF,NSP,NSPDI,NSPDII,NALL,NOUT.
 rewrite ?LI,?LU,?DT in NE,ND,NDER,NST,NRAW,NI,NP,NOD,NOI,NFF,NSP,NSPDI,NSPDII,NALL,NOUT.
 repeat match goal with H:Bounded _ _|-_=>let F:=fresh "FINITE_VALUE"in let B:=fresh "VALUE_BOUND"in destruct H as[F B]end.
 let finite :=first[assumption|exact li_finite|exact lu_finite|exact h_finite|exact zero_finite|apply neg_finite;assumption]in
 let field_index a:=lazymatch a with
 |Efield _ Source._desired _=>constr:(0%nat)|Efield _ Source._error _=>constr:(1%nat)
 |Efield _ Source._prevMeasured _=>constr:(2%nat)|Efield _ Source._integ _=>constr:(3%nat)|Efield _ Source._deriv _=>constr:(4%nat)
 |Efield _ Source._kp _=>constr:(5%nat)|Efield _ Source._ki _=>constr:(6%nat)|Efield _ Source._kd _=>constr:(7%nat)|Efield _ Source._kff _=>constr:(8%nat)
 |Efield _ Source._outP _=>constr:(9%nat)|Efield _ Source._outI _=>constr:(10%nat)|Efield _ Source._outD _=>constr:(11%nat)|Efield _ Source._outFF _=>constr:(12%nat)
 |Efield _ Source._iLimit _=>constr:(13%nat)|Efield _ Source._outputLimit _=>constr:(14%nat)|Efield _ Source._dt _=>constr:(15%nat)end in
 let target id:=lazymatch id with Source._output=>constr:(OutputTarget)|Source._delta=>constr:(DeltaTarget)end in
 let binary :=first[apply float_add|apply float_sub|apply float_mul|apply float_div]in
 let rec evaluate C:=
 lazymatch type of C with Live ?orig ?env ?mm ?pp ?me ?yaw ?outb ?db ?objb ?pos ?yy ?ss ?ov ?dv=>
 lazymatch goal with|-PureDenotation.pure_rval _ _ _ ?a=Some(Vsingle _)=>
 lazymatch a with
 |Eval _ _=>reflexivity
 |Ebinop _ _ _ _=>eapply pure_float_binop;[reflexivity|reflexivity|evaluate C|evaluate C|binary]
 |Eunop Oneg _ _=>eapply pure_float_neg;[reflexivity|evaluate C]
 |Evalof(Evar Source._measured _) _=>eapply local_float_value with(bb:=me);[exact(local_measured _ _ _ _ _ _ _ _ _ _ _(live_locals _ _ _ _ _ _ _ _ _ _ _ _ _ _ C))|exact(local_measured_load _ _ _ _ _ _ _ _ _ _ _(live_locals _ _ _ _ _ _ _ _ _ _ _ _ _ _ C))]
 |Evalof(Evar Source._output _) _=>eapply local_float_value with(bb:=outb);[exact(local_output _ _ _ _ _ _ _ _ _ _ _(live_locals _ _ _ _ _ _ _ _ _ _ _ _ _ _ C))|exact(live_output _ _ _ _ _ _ _ _ _ _ _ _ _ _ C)]
 |Evalof(Evar Source._delta _) _=>eapply local_float_value with(bb:=db);[exact(local_delta _ _ _ _ _ _ _ _ _ _ _(live_locals _ _ _ _ _ _ _ _ _ _ _ _ _ _ C))|exact(live_delta _ _ _ _ _ _ _ _ _ _ _ _ _ _ C)]
 |Evalof ?lhs _=>let j:=field_index lhs in
 let V:=fresh "READ"in pose proof(field_read_value env mm pp objb pos ss j
 (local_pid _ _ _ _ _ _ _ _ _ _ _(live_locals _ _ _ _ _ _ _ _ _ _ _ _ _ _ C))
 (local_pid_load _ _ _ _ _ _ _ _ _ _ _(live_locals _ _ _ _ _ _ _ _ _ _ _ _ _ _ C))
 (live_object _ _ _ _ _ _ _ _ _ _ _ _ _ _ C)ltac:(lia))as V;
 cbn[put]in V;rewrite ?LI,?LU,?DT in V;exact V
 end end end in
 let rec run C:=
 cbn[fn_body];
 lazymatch goal with
 | |-Total.total _ _ (State _ (Ssequence _ _) _ _ _)=>apply Control.sequence_total;run C
 | |-Total.total _ _ (State _ Sskip(Kseq _ _) _ _)=>apply Control.skip_sequence_total;run C
 | |-Total.total _ _ (State _ (Sifthenelse _ _ _) _ _ _)=>
 first[
 eapply yaw_false_total;[exact C|run C]|
 eapply enable_false_total;[exact C|run C]|
 eapply field_nan_false_total;[exact C|cbn[put];finite|let mf:=fresh "m"in let NEW:=fresh "LIVE"in intros mf NEW;run NEW]|
 eapply limit_true_total with(j:=13%nat)(L:=li);[exact C|lia|cbn[put];exact LI|apply li_guard_value|run C]|
 eapply limit_true_total with(j:=14%nat)(L:=lu);[exact C|lia|cbn[put];exact LU|apply lu_guard_value|run C]]
 | |-Total.total _ _ (State _ (Sdo(Eassign ?lhs(Ecall _ _ _) _)) _ _ _)=>
 first[
 let j:=field_index lhs in eapply object_call_total with(j:=j);[exact C|lia|vm_compute;auto|reflexivity|reflexivity|reflexivity|reflexivity|reflexivity|reflexivity|evaluate C|evaluate C|evaluate C|finite|finite|finite|
 let mf:=fresh "m"in let NEW:=fresh "LIVE"in intros mf NEW;rewrite ?constrained_li,?constrained_lu in NEW by finite;run NEW]|
 lazymatch lhs with Evar ?id _=>let k:=target id in eapply local_call_total with(target:=k);[exact C|reflexivity|reflexivity|reflexivity|reflexivity|reflexivity|reflexivity|evaluate C|evaluate C|evaluate C|finite|finite|finite|
 let mf:=fresh "m"in let NEW:=fresh "LIVE"in intros mf NEW;rewrite ?constrained_li,?constrained_lu in NEW by finite;run NEW]end]
 | |-Total.total _ _ (State _ (Sdo(Eassign ?lhs _ _)) _ _ _)=>
 first[
 let j:=field_index lhs in eapply object_assignment_total with(j:=j);[exact C|lia|vm_compute;auto|reflexivity|reflexivity|evaluate C|
 let mf:=fresh "m"in let NEW:=fresh "LIVE"in intros mf NEW;run NEW]|
 lazymatch lhs with Evar ?id _=>let k:=target id in eapply local_assignment_total with(target:=k);[exact C|reflexivity|reflexivity|evaluate C|
 let mf:=fresh "m"in let NEW:=fresh "LIVE"in intros mf NEW;run NEW]end]
 | |-Total.total _ _ (State _ (Sdo(Eassignop _ ?lhs _ _ _)) _ _ _)=>
 first[
 let j:=field_index lhs in eapply object_assignop_total with(j:=j);[exact C|lia|vm_compute;auto|reflexivity|reflexivity|evaluate C|binary|
 let mf:=fresh "m"in let NEW:=fresh "LIVE"in intros mf NEW;run NEW]|
 lazymatch lhs with Evar ?id _=>let k:=target id in eapply local_assignop_total with(target:=k);[exact C|
 first[exact(live_output _ _ _ _ _ _ _ _ _ _ _ _ _ _ C)|exact(live_delta _ _ _ _ _ _ _ _ _ _ _ _ _ _ C)]|reflexivity|reflexivity|evaluate C|binary|
 let mf:=fresh "m"in let NEW:=fresh "LIVE"in intros mf NEW;run NEW]end]
 | |-Total.total _ _ (State _ (Sreturn _) Kstop _ _)=>
 eapply live_return_total;[exact C|];let mf:=fresh "m"in let MEM:=fresh "MEM"in let FRAME:=fresh "FRAME"in let VALID:=fresh "VALID"in intros mf MEM FRAME VALID;
 apply Total.total_final;unfold StrongPost;split;[
 cbn[output outP outD outI outFF integral error derivative];rewrite ?LI,?LU,?DT;reflexivity|split;[|split;assumption]];
 lazymatch type of C with Live _ _ _ _ _ _ _ _ _ _ _ ?ss _ _=>
 assert(SNAPSHOT:ss=updated initial y)by(apply functional_extensionality;let j:=fresh "j"in intro j;
 do 13(destruct j as[|j];[cbn[updated put error derivative integral outP outD outI outFF];rewrite ?LI,?LU,?DT;reflexivity|]);cbn[updated put];reflexivity);
 rewrite <-SNAPSHOT;exact MEM end
 end in
 run START.
Qed.
Print Assumptions pid_body_total.
