From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Maps Integers Floats AST Values Memory Events Ctypes Cop Csyntax Csyntaxdefs Csem Cexec.
From FiveGuidanceEntry Require Import StackCleanup FunctionAllocation.
From FiveGuidanceAllocation Require Import StackAllocation.
From FivePIDSupport Require Import Contract Bits Memory CallMemory.
From FiveLPSupport Require Import Contract Memory.
From FivePIDCompleteReset Require Import Spec.
From FivePIDCompleteResetSupport Require Import Initializer InitializerMath.
Import ListNotations.
Local Open Scope Z_scope.
Local Opaque FE.ge.
Definition float_ids:list ident:=[FS._sample_freq;FS._cutoff_freq;FS._fr;FS._ohm;FS._c].
Definition vars:=fn_params FS.f_lpf2pSetCutoffFreq++fn_vars FS.f_lpf2pSetCutoffFreq.
Definition Known:=ident->option float32.
Definition put_known(v:Known)(id:ident)(x:float32):Known:=fun k=>if peq k id then Some x else v k.
Record InitContext(original:mem)(e:env)(m:mem)(loc:ident->block)(b:block)(p:ptrofs)(s:Snapshot)(known:Known):Prop:={
 ctx_pointer:e!FS._lpfData=Some(loc FS._lpfData,Initializer.lp_pointer_type);
 ctx_floats:forall id,In id float_ids->e!id=Some(loc id,tfloat);
 ctx_pointer_load:Mem.load Mptr m(loc FS._lpfData)0=Some(Vptr b p);
 ctx_float_load:forall id x,In id float_ids->known id=Some x->Mem.load Mfloat32 m(loc id)0=Some(Vsingle x);
 ctx_sep:env_separated e;
 ctx_free:LocalFreeable FE.ge e m;
 ctx_fresh:FreshFrom e original;
 ctx_object:LPMemory m b p s;
 ctx_origin:Mem.valid_block original b;
 ctx_other:forall ch bb z,Mem.valid_block original bb->bb<>b->Mem.load ch m bb z=Mem.load ch original bb z;
 ctx_access:forall ch bb z perm,Mem.valid_access original ch bb z perm->Mem.valid_access m ch bb z perm;
 ctx_valid:forall bb,Mem.valid_block original bb->Mem.valid_block m bb;
 ctx_tan:e!FS._tanf=None;
 ctx_cos:e!FS._cosf=None
}.
Lemma float_access:forall e m id bb,e!id=Some(bb,tfloat)->LocalFreeable FE.ge e m->Mem.valid_access m Mfloat32 bb 0 Writable.
Proof.
 intros e m id bb LOOK FREE;split.
 - intros z R;eapply Mem.perm_implies;[apply(FREE id bb tfloat LOOK);change(0<=z<4);cbn[size_chunk]in R;lia|constructor].
 - change(4|0);exists 0;lia.
Qed.
Lemma float_not_pointer:forall id,In id float_ids->id<>FS._lpfData.
Proof. intros id IN;cbv[float_ids]in IN;destruct IN as[<-|[<-|[<-|[<-|[<-|[]]]]]];vm_compute;discriminate. Qed.
Lemma local_distinct:forall original e m loc b p s known id k,
 InitContext original e m loc b p s known->In id float_ids->In k float_ids->id<>k->loc id<>loc k.
Proof. intros original e m loc b p s known id k C ID K NE EQ;apply NE;eapply(ctx_sep _ _ _ _ _ _ _ _ C);[apply(ctx_floats _ _ _ _ _ _ _ _ C);exact ID|rewrite<-EQ;apply(ctx_floats _ _ _ _ _ _ _ _ C);exact K]. Qed.
Lemma local_pointer_distinct:forall original e m loc b p s known id,
 InitContext original e m loc b p s known->In id float_ids->loc id<>loc FS._lpfData.
Proof. intros original e m loc b p s known id C ID EQ;apply(float_not_pointer id ID);eapply(ctx_sep _ _ _ _ _ _ _ _ C);[apply(ctx_floats _ _ _ _ _ _ _ _ C);exact ID|rewrite EQ;exact(ctx_pointer _ _ _ _ _ _ _ _ C)]. Qed.
Lemma local_object_distinct:forall original e m loc b p s known id,
 InitContext original e m loc b p s known->In id float_ids->loc id<>b.
Proof. intros original e m loc b p s known id C ID EQ;apply(ctx_fresh _ _ _ _ _ _ _ _ C b(ctx_origin _ _ _ _ _ _ _ _ C)id tfloat);rewrite<-EQ;apply(ctx_floats _ _ _ _ _ _ _ _ C);exact ID. Qed.
Theorem local_store:forall original e m loc b p s known id x,
 InitContext original e m loc b p s known->In id float_ids->exists mf,
 Mem.store Mfloat32 m(loc id)0(Vsingle x)=Some mf/\InitContext original e mf loc b p s(put_known known id x).
Proof.
 intros original e m loc b p s known id x C ID.
 pose proof(ctx_floats _ _ _ _ _ _ _ _ C id ID)as LOOK.
 destruct(Mem.valid_access_store m Mfloat32(loc id)0(Vsingle x)(float_access e m id(loc id)LOOK(ctx_free _ _ _ _ _ _ _ _ C)))as[mf ST].
 exists mf;split;[exact ST|];constructor.
 - exact(ctx_pointer _ _ _ _ _ _ _ _ C).
 - exact(ctx_floats _ _ _ _ _ _ _ _ C).
 - erewrite Mem.load_store_other by(exact ST||(left;intro EQ;apply(local_pointer_distinct _ _ _ _ _ _ _ _ id C ID);congruence));exact(ctx_pointer_load _ _ _ _ _ _ _ _ C).
 - intros k v K VALUE;unfold put_known in VALUE;destruct(peq k id)as[EQ|NE].
   + subst k;inversion VALUE;subst v;erewrite Mem.load_store_same by exact ST;reflexivity.
   + erewrite Mem.load_store_other by(exact ST||(left;apply(local_distinct _ _ _ _ _ _ _ _ k id C K ID NE)));eapply ctx_float_load;[exact C|exact K|exact VALUE].
 - exact(ctx_sep _ _ _ _ _ _ _ _ C).
 - intros k bb ty LOOK' z R;eapply Mem.perm_store_1;[exact ST|apply(ctx_free _ _ _ _ _ _ _ _ C k bb ty LOOK');exact R].
 - exact(ctx_fresh _ _ _ _ _ _ _ _ C).
 - eapply lp_after_other_store;[exact(ctx_object _ _ _ _ _ _ _ _ C)|apply(local_object_distinct _ _ _ _ _ _ _ _ id C ID)|exact ST].
 - exact(ctx_origin _ _ _ _ _ _ _ _ C).
 - intros ch bb z VB NE;erewrite Mem.load_store_other by(exact ST||(left;intro EQ;apply(ctx_fresh _ _ _ _ _ _ _ _ C bb VB id tfloat);rewrite EQ;exact LOOK));apply(ctx_other _ _ _ _ _ _ _ _ C);assumption.
 - intros ch bb z perm VA;eapply Mem.store_valid_access_1;[exact ST|apply(ctx_access _ _ _ _ _ _ _ _ C);exact VA].
 - intros bb VB;eapply Mem.store_valid_block_1;[exact ST|apply(ctx_valid _ _ _ _ _ _ _ _ C);exact VB].
 - exact(ctx_tan _ _ _ _ _ _ _ _ C).
 - exact(ctx_cos _ _ _ _ _ _ _ _ C).
Qed.
Theorem object_store_context:forall original e m mf loc b p s sn known ch z v,
 InitContext original e m loc b p s known->Mem.store ch m b z v=Some mf->LPMemory mf b p sn->InitContext original e mf loc b p sn known.
Proof.
 intros original e m mf loc b p s sn known ch z v C ST OBJECT;constructor.
 - exact(ctx_pointer _ _ _ _ _ _ _ _ C).
 - exact(ctx_floats _ _ _ _ _ _ _ _ C).
 - erewrite Mem.load_store_other by(exact ST||(left;intro EQ;apply(ctx_fresh _ _ _ _ _ _ _ _ C b(ctx_origin _ _ _ _ _ _ _ _ C)FS._lpfData Initializer.lp_pointer_type);rewrite EQ;exact(ctx_pointer _ _ _ _ _ _ _ _ C)));exact(ctx_pointer_load _ _ _ _ _ _ _ _ C).
 - intros id x ID VALUE;erewrite Mem.load_store_other by(exact ST||(left;apply(local_object_distinct _ _ _ _ _ _ _ _ id C ID)));apply(ctx_float_load _ _ _ _ _ _ _ _ C id x ID VALUE).
 - exact(ctx_sep _ _ _ _ _ _ _ _ C).
 - intros id bb ty LOOK q R;eapply Mem.perm_store_1;[exact ST|apply(ctx_free _ _ _ _ _ _ _ _ C id bb ty LOOK);exact R].
 - exact(ctx_fresh _ _ _ _ _ _ _ _ C).
 - exact OBJECT.
 - exact(ctx_origin _ _ _ _ _ _ _ _ C).
 - intros chunk bb ofs VB NE;erewrite Mem.load_store_other by(exact ST||(left;exact NE));apply(ctx_other _ _ _ _ _ _ _ _ C);assumption.
 - intros chunk bb ofs perm VA;eapply Mem.store_valid_access_1;[exact ST|apply(ctx_access _ _ _ _ _ _ _ _ C);exact VA].
 - intros bb VB;eapply Mem.store_valid_block_1;[exact ST|apply(ctx_valid _ _ _ _ _ _ _ _ C);exact VB].
 - exact(ctx_tan _ _ _ _ _ _ _ _ C).
 - exact(ctx_cos _ _ _ _ _ _ _ _ C).
Qed.
Print Assumptions local_store.
Print Assumptions object_store_context.
