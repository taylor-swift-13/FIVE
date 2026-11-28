From Stdlib Require Import List ZArith Lia FunctionalExtensionality.
From compcert Require Import Coqlib Errors Maps Integers Floats AST Values Memory Memdata Events Globalenvs Ctypes Cop Csyntax Csyntaxdefs Csem Cexec Cstrategy Smallstep.
From PprzTrigRelationSupport Require Import Total PureEval.
From FiveStabEulerSupport Require Import CallPrefix.
From FivePIDFilteredSupport Require Import LPGeometry.
From PprzTrigInitSupport Require Import Control.
From FiveGuidanceAllOrder Require Import PureDenotation AtomicDenotation.
From FivePIDSupport Require Import Contract Bits CallMemory Memory Locals Atomic Body.
From FiveLPSupport Require Import Contract.
From FivePIDFilteredSupport Require Import Contract Memory Body LPBody LPChain Lift EffectAssign.
Import ListNotations.
Local Open Scope Z_scope.
Module E:=FiveCrazyfliePID.Execution.
Module S:=FiveCrazyfliePID.Source.
Local Opaque E.ge.
Definition lp_pos(p:ptrofs):ptrofs:=Ptrofs.add p(Ptrofs.repr 64).
Lemma lp_position:forall m b p s,Contract.PidMemory m b p s->base(lp_pos p)=base p+64.
Proof. intros;exact(Memory.pid_any_pointer m b p s 64 H ltac:(lia)). Qed.
Lemma pid_lp_memory:forall m b p s,Contract.PidMemory m b p s->LPMemory m b(lp_pos p)(filter_view s).
Proof.
 intros m b p s MEM;pose proof(lp_position _ _ _ _ MEM)as POS;constructor.
 - rewrite POS;destruct(pid_offset _ _ _ _ MEM)as[LO HI];lia.
 - intros j J;rewrite POS;unfold filter_view;replace(base p+64+float_offset j)with(base p+float_offset(16+j)%nat)by(unfold float_offset;rewrite Nat2Z.inj_add;change(Z.of_nat 16%nat)with 16;ring);exact(pid_load _ _ _ _ MEM (16+j)%nat ltac:(lia)).
 - intros j J;rewrite POS;replace(base p+64+float_offset j)with(base p+float_offset(16+j)%nat)by(unfold float_offset;rewrite Nat2Z.inj_add;change(Z.of_nat 16%nat)with 16;ring);exact(pid_write _ _ _ _ MEM (16+j)%nat ltac:(lia)).
Qed.
Definition after_filter(s:Snapshot)(x:float32)(j:nat):float32:=match j with 21%nat=>raw(filter_view s)x|22%nat=>s 21%nat|_=>s j end.
Lemma keep_access_perm:forall m mf,LPBody.KeepAccess m mf->forall b z perm,Mem.perm m b z Cur perm->Mem.perm mf b z Cur perm.
Proof.
 intros m mf ACC b z perm P;assert(A:Mem.valid_access m Mint8unsigned b z perm).
 { constructor;[intros zz Z;cbn[size_chunk]in Z;assert(zz=z)by lia;subst zz;exact P|cbn[align_chunk];exists z;ring]. }
 destruct(ACC _ _ _ _ A)as[R ALIGN];apply R;cbn[size_chunk];lia.
Qed.
Lemma pid_after_filter:forall m mf b p s x,Contract.PidMemory m b p s->
 LPMemory mf b(lp_pos p)(lp_updated(filter_view s)x)->LPBody.KeepAccess m mf->LPBody.LPKeep m mf b(lp_pos p)->
 Contract.PidMemory mf b p(after_filter s x).
Proof.
 intros m mf b p s x MEM LP ACC KEEP;pose proof(lp_position _ _ _ _ MEM)as POS;constructor.
 - exact(pid_offset _ _ _ _ MEM).
 - intros j J;destruct(Nat.eq_dec j 21)as[EQ|N21];[subst j|destruct(Nat.eq_dec j 22)as[EQ|N22];[subst j|]].
   + pose proof(lp_load _ _ _ _ LP 5%nat ltac:(lia))as L;rewrite POS in L;change(Mem.load Mfloat32 mf b(base p+64+20)=Some(Vsingle(raw(filter_view s)x)))in L;replace(base p+float_offset 21%nat)with(base p+64+20)by(unfold float_offset;lia);exact L.
   + pose proof(lp_load _ _ _ _ LP 6%nat ltac:(lia))as L;rewrite POS in L;change(Mem.load Mfloat32 mf b(base p+64+24)=Some(Vsingle(s 21%nat)))in L;replace(base p+float_offset 22%nat)with(base p+64+24)by(unfold float_offset;lia);exact L.
   + assert(V:after_filter s x j=s j)by(unfold after_filter;do 23(destruct j as[|j];[try reflexivity;lia|]);lia).
     rewrite V,KEEP;[apply pid_load;assumption|exact(Memory.pid_valid _ _ _ _ MEM)|rewrite POS;right;cbn[size_chunk];unfold float_offset;lia].
 - intros j J;apply ACC;exact(pid_write _ _ _ _ MEM j J).
 - rewrite KEEP;[exact(pid_enable _ _ _ _ MEM)|exact(Memory.pid_valid _ _ _ _ MEM)|rewrite POS;right;right;lia].
 - apply ACC;exact(pid_enable_write _ _ _ _ MEM).
Qed.
Lemma frame_filter:forall original m mf b p s,Contract.PidMemory m b p s->Frame original m b p Contract.dirty->
 (forall bb,Mem.valid_block original bb->Mem.valid_block m bb)->Frame m mf b(lp_pos p)lp_dirty->Frame original mf b p Contract.dirty.
Proof.
 intros original m mf b p s MEM OLD VALID FR bb z VB OUT;rewrite FR;[apply OLD;assumption|apply VALID;exact VB|].
 destruct OUT as[NE|NO];[left;exact NE|right;intros[off[IN RANGE]]].
 rewrite(lp_position _ _ _ _ MEM)in RANGE;unfold lp_dirty in IN;cbn[In]in IN;destruct IN as[EQ|[EQ|BAD]];[subst off|subst off|contradiction];apply NO.
 - exists 84;split;[vm_compute;auto 20|lia].
 - exists 88;split;[vm_compute;auto 20|lia].
Qed.
Theorem live_after_filter:forall original e m mf bp bm byaw bo bd b p y s out d x,
 Body.Live original e m bp bm byaw bo bd b p y s out d->
 LPChain.LPStrongPost m b(lp_pos p)(filter_view s)x(Vsingle(lp_output(filter_view s)x))mf->
 Body.Live original e mf bp bm byaw bo bd b p y(after_filter s x)out d.
Proof.
 intros original e m mf bp bm byaw bo bd b p y s out d x C[VALUE[LP[FRAME[VALID[ACC KEEP]]]]].
 destruct C as[LOC MEM OLD OV ORIGIN O D FILTER].
 destruct(fresh_object_distinct _ _ _ _ _ _ _ _ _ _ _ _ LOC ORIGIN)as[NP[NM[NY[NO ND]]]].
 pose proof LOC as[PLOOK MLOOK YLOOK OLOOK DLOOK PL ML YL SEP FREE FRESH WO WD BITS CONSTRAIN].
 constructor.
 - constructor;try assumption.
   + rewrite KEEP;[exact PL|exact(from_load_valid _ _ _ _ _ PL)|left;congruence].
   + rewrite KEEP;[exact ML|exact(from_load_valid _ _ _ _ _ ML)|left;congruence].
   + rewrite KEEP;[exact YL|exact(from_load_valid _ _ _ _ _ YL)|left;congruence].
   + intros id bb ty LOOK z RANGE;eapply keep_access_perm;[exact ACC|apply(FREE id bb ty LOOK);exact RANGE].
   + apply ACC;exact WO.
   + apply ACC;exact WD.
 - eapply pid_after_filter;eauto.
 - eapply frame_filter;eauto.
 - intros bb VB;apply VALID;apply OV;exact VB.
 - exact ORIGIN.
 - destruct out;cbn[FivePIDSupport.Body.MaybeLoad LPBody.MaybeLoad]in *;auto;rewrite KEEP;[exact O|exact(from_load_valid _ _ _ _ _ O)|left;congruence].
 - destruct d;cbn[FivePIDSupport.Body.MaybeLoad LPBody.MaybeLoad]in *;auto;rewrite KEEP;[exact D|exact(from_load_valid _ _ _ _ _ D)|left;congruence].
 - exact FILTER.
Qed.
Definition filter_address:expr:=Eaddrof(Efield FivePIDSupport.Memory.pid_object S._dFilter LPGeometry.lp_type)LPGeometry.lp_pointer_type.
Definition filter_function_type:=Tfunction[LPGeometry.lp_pointer_type;tfloat]tfloat cc_default.
Definition filter_function:expr:=Evalof(Evar S._lpf2pApply filter_function_type)filter_function_type.
Definition filter_call(a:expr):expr:=Ecall filter_function(Econs filter_address(Econs a Enil))tfloat.
Definition filter_block:block:=match Genv.find_symbol E.ge S._lpf2pApply with Some b=>b|None=>1%positive end.
Lemma filter_symbol:Genv.find_symbol E.ge S._lpf2pApply=Some filter_block.
Proof. vm_compute;reflexivity. Qed.
Lemma filter_funct:Genv.find_funct E.ge(Vptr filter_block Ptrofs.zero)=Some(Internal S.f_lpf2pApply).
Proof. vm_compute;reflexivity. Qed.
Lemma filter_function_value:forall e m,e!S._lpf2pApply=None->PureDenotation.pure_rval E.ge e m filter_function=Some(Vptr filter_block Ptrofs.zero).
Proof. intros;unfold filter_function;eapply pure_read;[reflexivity| |reflexivity];cbn[PureDenotation.pure_lval];rewrite H,filter_symbol;reflexivity. Qed.
Lemma filter_composite:exists co,(genv_cenv E.ge)!S.__98=Some co/\field_offset E.ge S._dFilter(co_members co)=OK(64,Full).
Proof. eexists;split;vm_compute;reflexivity. Qed.
Lemma filter_address_value:forall e m bp b p,e!S._pid=Some(bp,pid_pointer_type)->Mem.load Mptr m bp 0=Some(Vptr b p)->PureDenotation.pure_rval E.ge e m filter_address=Some(Vptr b(lp_pos p)).
Proof.
 intros e m bp b p LOOK LOAD;destruct filter_composite as[co[CO OFF]].
 assert(L:PureDenotation.pure_lval E.ge e m(Efield pid_object S._dFilter LPGeometry.lp_type)=Some(b,lp_pos p,Full)).
 { eapply pure_field;[eapply pid_object_value;eauto|reflexivity|exact CO|exact OFF]. }
 change(match PureDenotation.pure_lval E.ge e m(Efield pid_object S._dFilter LPGeometry.lp_type)with Some(b,p,Full)=>Some(Vptr b p)|_=>None end=Some(Vptr b(lp_pos p)));rewrite L;reflexivity.
Qed.
Lemma filter_pure_call:forall e m bp b p a x,e!S._lpf2pApply=None->e!S._pid=Some(bp,pid_pointer_type)->Mem.load Mptr m bp 0=Some(Vptr b p)->
 simple a=true->typeof a=tfloat->PureDenotation.pure_rval E.ge e m a=Some(Vsingle x)->
 CallPrefix.pure_call E.ge e m(filter_call a)(Internal S.f_lpf2pApply)[Vptr b(lp_pos p);Vsingle x]tfloat.
Proof.
 intros e m bp b p a x GLOBAL LOOK LOAD SIMPLE TYPE VALUE.
 pose proof(filter_address_value _ _ _ _ _ LOOK LOAD)as ADDRESS.
 exists filter_function,(Econs filter_address(Econs a Enil)),(Vptr filter_block Ptrofs.zero),
 (Econs(Eval(Vptr b(lp_pos p))LPGeometry.lp_pointer_type)(Econs(Eval(Vsingle x)tfloat)Enil)).
 split;[reflexivity|split;[reflexivity|split]].
 - cbn[simple_args filter_address lp_field lp_object lp_pointer];rewrite SIMPLE;reflexivity.
 - split;[apply filter_function_value;exact GLOBAL|];split.
   + change(match PureDenotation.pure_rval E.ge e m filter_address,CallPrefix.pure_args E.ge e m(Econs a Enil)with Some v,Some vs=>Some(Econs(Eval v LPGeometry.lp_pointer_type)vs)|_,_=>None end=Some(Econs(Eval(Vptr b(lp_pos p))LPGeometry.lp_pointer_type)(Econs(Eval(Vsingle x)tfloat)Enil))).
     rewrite ADDRESS,(pure_args_float_cons E.ge e m a Enil x Enil TYPE VALUE eq_refl);reflexivity.
   + eapply red_call with(tyargs:=[LPGeometry.lp_pointer_type;tfloat])(tyres:=tfloat)(cconv:=cc_default).
     * exact filter_funct.
     * repeat constructor;reflexivity.
     * reflexivity.
     * reflexivity.
Qed.
Theorem filter_assignment_total:forall original e m bp bm byaw bo bd b p y s out d a x Q k,
 Body.Live original e m bp bm byaw bo bd b p y s out d->simple a=true->typeof a=tfloat->PureDenotation.pure_rval E.ge e m a=Some(Vsingle x)->LPDomain(filter_view s)x->
 (forall mf,Body.Live original e mf bp bm byaw bo bd b p y(put(after_filter s x)4%nat(lp_output(filter_view s)x))out d->Total.total E.ge Q(State S.f_pidUpdate Sskip k e mf))->
 Total.total E.ge Q(State S.f_pidUpdate(Sdo(Eassign(pid_field 4%nat)(filter_call a)tfloat))k e m).
Proof.
 intros original e m bp bm byaw bo bd b p y s out d a x Q k C SIMPLE TYPE VALUE DOM END.
 pose proof(Body.live_locals _ _ _ _ _ _ _ _ _ _ _ _ _ _ C)as LOC;pose proof(Body.live_object _ _ _ _ _ _ _ _ _ _ _ _ _ _ C)as MEM.
 pose proof(local_pid _ _ _ _ _ _ _ _ _ _ _ LOC)as LOOK;pose proof(local_pid_load _ _ _ _ _ _ _ _ _ _ _ LOC)as PD.
 destruct(fresh_object_distinct _ _ _ _ _ _ _ _ _ _ _ _ LOC(Body.live_origin _ _ _ _ _ _ _ _ _ _ _ _ _ _ C))as[NP REST].
 apply Control.do_total;eapply EffectAssign.assignment_call_prefix_total_effect with(Slot:=field_slot bp b p 4%nat)(b:=b)(p:=Ptrofs.add p(Ptrofs.repr 16))
 (fd:=Internal S.f_lpf2pApply)(args:=[Vptr b(lp_pos p);Vsingle x])(res:=lp_output(filter_view s)x)
 (Effect:=fun mf=>LPChain.LPStrongPost m b(lp_pos p)(filter_view s)x(Vsingle(lp_output(filter_view s)x))mf).
 - eapply field_slot_data;[exact LOOK|exact PD|lia].
 - intros;eapply field_slot_lred;eauto;lia.
 - intros;eapply field_slot_rred;eauto;lia.
 - intros lhs mf SLOT POST;destruct POST as[V[LP[F[VB[ACC KEEP]]]]].
   assert(PD':Mem.load Mptr mf bp 0=Some(Vptr b p))by(rewrite KEEP;[exact PD|exact(from_load_valid _ _ _ _ _ PD)|left;congruence]).
   destruct(field_slot_data e mf bp b p 4%nat LOOK PD' ltac:(lia)lhs SLOT)as[SI[TY DEN]];apply DEN;apply old_frame_refl.
 - exists(pid_field 4%nat),(filter_call a);split;[reflexivity|split;[exists PtrName;reflexivity|]].
   eapply filter_pure_call;[exact(Body.live_filter _ _ _ _ _ _ _ _ _ _ _ _ _ _ C)|exact LOOK|exact PD|exact SIMPLE|exact TYPE|exact VALUE].
 - exact(Memory.pid_field_end _ _ _ _ 4%nat MEM ltac:(lia)).
 - intros base BASE CONT;eapply Lift.lp_total_cont;[apply pid_lp_memory;exact MEM|exact DOM|exact BASE|].
   intros v mf POST;pose proof(proj1 POST)as V;subst v;apply CONT;exact POST.
 - intros mf POST;pose proof(live_after_filter _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ C POST)as CURRENT.
   destruct(Body.live_object_store _ _ _ _ _ _ _ _ _ _ _ _ _ _ 4%nat(lp_output(filter_view s)x)CURRENT ltac:(lia)ltac:(vm_compute;auto 20))as[ms[STORE NEW]].
   exists ms;split;[|apply END;exact NEW].
   pose proof(Memory.pid_field_pointer _ _ _ _ 4%nat(Body.live_object _ _ _ _ _ _ _ _ _ _ _ _ _ _ CURRENT)ltac:(lia))as POS;change(Ptrofs.unsigned(Ptrofs.add p(Ptrofs.repr 16))=base p+16)in POS;rewrite POS;exact STORE.
Qed.
