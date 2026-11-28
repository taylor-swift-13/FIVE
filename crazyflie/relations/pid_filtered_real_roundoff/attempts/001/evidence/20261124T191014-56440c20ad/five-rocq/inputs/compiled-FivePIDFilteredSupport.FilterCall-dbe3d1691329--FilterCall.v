From Stdlib Require Import List ZArith Lia FunctionalExtensionality.
From compcert Require Import Coqlib Errors Maps Integers Floats AST Values Memory Memdata Events Globalenvs Ctypes Cop Csyntax Csyntaxdefs Csem Cexec Cstrategy Smallstep.
From PprzTrigRelationSupport Require Import Total PureEval.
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
