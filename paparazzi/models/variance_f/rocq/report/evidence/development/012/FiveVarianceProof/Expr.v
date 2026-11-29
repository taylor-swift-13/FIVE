From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Maps Integers Floats AST Values Memory Events Ctypes Cop Csyntax Csyntaxdefs Csem Cexec Cstrategy.
From FiveGuidanceAllOrder Require Import PureDenotation AtomicDenotation.
From PprzTrigRelationSupport Require Import Total.
From PprzTrigInitSupport Require Import Control.
From FiveGuidanceEntry Require Import StackCleanup.
From FiveVarianceProof Require Import Domain Memory Syntax Atomic Increment.
Import ListNotations. Local Open Scope Z_scope.
Set Default Timeout 15.
Definition Lookups(e:env):Prop:=forall id ty,In(id,ty)DS->exists b,e!id=Some(b,ty).
Lemma small_unsigned:forall z,0<=z<=N->Int.unsigned(Int.repr z)=z.
Proof. intros;apply Int.unsigned_repr;unfold N in H;change(0<=z<=4294967295);lia. Qed.
Lemma rho_get:forall b p i id ty v,
 In(id,ty,v)[(QS._arr1,Ptr,Vptr b p);(QS._arr2,Ptr,Vptr b p);(QS._n_elements,tuint,Vint(Int.repr N));(QS._i,tuint,Vint(Int.repr i));(QS._sumX,tfloat,Vsingle Float32.zero);(QS._sumY,tfloat,Vsingle Float32.zero);(QS._sumXY,tfloat,Vsingle Float32.zero)]->
 In(id,ty)DS/\(rho b p i)!id=Some v.
Proof.
 intros b p i id ty v IN.
 destruct IN as[EQ|[EQ|[EQ|[EQ|[EQ|[EQ|[EQ|BAD]]]]]]];try contradiction.
 all:inversion EQ;subst id ty v.
 all:split.
 all:try reflexivity.
 all:cbn[DS F fn_params fn_vars QS.f_covariance_f List.app In].
 all:intuition congruence.
Qed.
Lemma read_context:forall old e m ds rr id b ty v,
 Context old e m ds rr->e!id=Some(b,ty)->rr!id=Some v->
 access_mode ty=By_value(chunk_of ty)->type_is_volatile ty=false->
 pure_rval QE.ge e m(Local id ty)=Some v.
Proof. intros;eapply Memory.local_read;[exact H0|exact H2|exact H3|eapply ctx_rep;eauto]. Qed.
Lemma known_read:forall old e m b p i id ty v,
 Context old e m DS(rho b p i)->Lookups e->
 In(id,ty,v)[(QS._arr1,Ptr,Vptr b p);(QS._arr2,Ptr,Vptr b p);(QS._n_elements,tuint,Vint(Int.repr N));(QS._i,tuint,Vint(Int.repr i));(QS._sumX,tfloat,Vsingle Float32.zero);(QS._sumY,tfloat,Vsingle Float32.zero);(QS._sumXY,tfloat,Vsingle Float32.zero)]->
 pure_rval QE.ge e m(Local id ty)=Some v.
Proof.
 intros old e m b p i id ty v C ENV IN.
 destruct(rho_get b p i id ty v IN)as[DECL VAL];destruct(ENV id ty DECL)as[slot LOOK].
 eapply read_context;[exact C|exact LOOK|exact VAL| |].
 all:repeat destruct IN as[EQ|IN];try contradiction;inversion EQ;subst;reflexivity.
Qed.
Ltac known:=eapply known_read;[eassumption|eassumption|cbn[In];intuition congruence].
Lemma test_read:forall old e m b p i,
 Context old e m DS(rho b p i)->Lookups e->0<=i<=N->
 pure_rval QE.ge e m Test=Some(Val.of_bool(Z.ltb i N)).
Proof.
 intros old e m b p i C ENV B.
 assert(RI:pure_rval QE.ge e m II=Some(Vint(Int.repr i)))by(unfold II;known).
 assert(RN:pure_rval QE.ge e m NN=Some(Vint(Int.repr N)))by(unfold NN;known).
 unfold Test;change((match pure_rval QE.ge e m II,pure_rval QE.ge e m NN with
 Some v,Some w=>sem_binary_operation QE.ge Olt v tuint w tuint m|_,_=>None end)=Some(Val.of_bool(Z.ltb i N))).
 rewrite RI,RN;change(Some(Val.of_bool(Int.ltu(Int.repr i)(Int.repr N)))=Some(Val.of_bool(Z.ltb i N))).
 unfold Int.ltu;rewrite !small_unsigned by(unfold N in *;lia);unfold zlt;destruct(Z_lt_dec i N).
 - assert(T:Z.ltb i N=true)by(apply Z.ltb_lt;assumption);rewrite T;reflexivity.
 - assert(T:Z.ltb i N=false)by(apply Z.ltb_ge;lia);rewrite T;reflexivity.
Qed.
Lemma bool_value:forall m b,bool_val(Val.of_bool b)tint m=Some b.
Proof. destruct b;reflexivity. Qed.
Lemma array_read:forall e m id bp bi b ofs i,
 e!id=Some(bp,Ptr)->e!QS._i=Some(bi,tuint)->
 Mem.load Mint64 m bp 0=Some(Vptr b ofs)->Mem.load Mint32 m bi 0=Some(Vint(Int.repr i))->
 0<=i<N->Ptrofs.unsigned ofs+4*N<=Ptrofs.modulus->
 Mem.load Mfloat32 m b(Ptrofs.unsigned ofs+4*i)=Some(Vsingle Float32.zero)->
 pure_rval QE.ge e m(Read id)=Some(Vsingle Float32.zero).
Proof.
 intros e m id bp bi b ofs i EP EI LP LI B NW LD.
 assert(RP:pure_rval QE.ge e m(Local id Ptr)=Some(Vptr b ofs))by(eapply Memory.local_read;eauto;reflexivity).
 assert(RI:pure_rval QE.ge e m II=Some(Vint(Int.repr i)))by(eapply Memory.local_read;eauto;reflexivity).
 assert(SCALE:Ptrofs.mul(Ptrofs.repr 4)(Ptrofs.of_intu(Int.repr i))=Ptrofs.repr(4*i)).
 { unfold Ptrofs.of_intu,Ptrofs.of_int;rewrite small_unsigned by lia;unfold Ptrofs.mul;rewrite(Ptrofs.unsigned_repr i ltac:(unfold N in *;change(0<=i<=18446744073709551615);lia));reflexivity. }
 assert(ADDR:Ptrofs.unsigned(Ptrofs.add ofs(Ptrofs.repr(4*i)))=Ptrofs.unsigned ofs+4*i).
 { rewrite Ptrofs.add_unsigned,(Ptrofs.unsigned_repr(4*i)ltac:(unfold N in *;change(0<=4*i<=18446744073709551615);lia)),Ptrofs.unsigned_repr;[reflexivity|].
   pose proof(Ptrofs.unsigned_range ofs);unfold N in *;change Ptrofs.modulus with 18446744073709551616 in NW;change(0<=Ptrofs.unsigned ofs+4*i<=18446744073709551615);lia. }
 unfold Read;cbn[pure_rval pure_lval];rewrite !dec_eq_true.
 fold(pure_rval QE.ge e m(Local id Ptr))(pure_rval QE.ge e m II).
 rewrite RP,RI;change((match Cexec.do_deref_loc QE.ge PureDenotation.quiet_world tfloat m b(Ptrofs.add ofs(Ptrofs.mul(Ptrofs.repr 4)(Ptrofs.of_intu(Int.repr i))))Full with Some(_,_,v)=>Some v|_=>None end)=Some(Vsingle Float32.zero)).
 rewrite SCALE;cbn[Cexec.do_deref_loc Mem.loadv access_mode type_is_volatile tfloat noattr].
 rewrite ADDR,zle_true;[rewrite LD;reflexivity|unfold N in *;change Ptrofs.modulus with 18446744073709551616 in NW;change(Ptrofs.unsigned ofs+4*i+4<=18446744073709551616);lia].
Qed.
Lemma known_array:forall old e m b p i id,
 Context old e m DS(rho b p i)->Lookups e->ZeroArray(Vptr b p)old->
 In id[QS._arr1;QS._arr2]->0<=i<N->
 pure_rval QE.ge e m(Read id)=Some(Vsingle Float32.zero).
Proof.
 intros old e m b p i id C ENV ZA ID B.
 destruct ZA as[bb[pp[PTR[NW[RANGE ARRAY]]]]];inversion PTR;subst bb pp.
 assert(DECL:In(id,Ptr)DS)by(destruct ID as[EQ|[EQ|BAD]];try contradiction;subst id;vm_compute;intuition congruence).
 destruct(ENV id Ptr DECL)as[bp LP];destruct(ENV QS._i tuint ltac:(vm_compute;intuition congruence))as[bi LI].
 eapply array_read;[exact LP|exact LI| | |exact B|exact NW|].
 - eapply(ctx_rep _ _ _ _ _ C id bp Ptr(Vptr b p));[exact LP|];destruct ID as[EQ|[EQ|BAD]];try contradiction;subst id;reflexivity.
 - eapply(ctx_rep _ _ _ _ _ C QS._i bi tuint(Vint(Int.repr i)));[exact LI|reflexivity].
 - assert(OLD:Mem.valid_block old b).
   { eapply Mem.valid_access_valid_block;eapply Mem.valid_access_implies;[eapply Mem.load_valid_access;apply(ARRAY 0);unfold N;lia|constructor]. }
   rewrite(fr_load _ _ (ctx_frame _ _ _ _ _ C)Mfloat32 b(Ptrofs.unsigned p+4*i)OLD);apply ARRAY;exact B.
Qed.
Lemma zero_product:Float32.mul Float32.zero Float32.zero=Float32.zero.
Proof. vm_compute;reflexivity. Qed.
Lemma zero_sum:Float32.add Float32.zero Float32.zero=Float32.zero.
Proof. vm_compute;reflexivity. Qed.
Lemma product_read:forall e m,
 pure_rval QE.ge e m(Read QS._arr1)=Some(Vsingle Float32.zero)->
 pure_rval QE.ge e m(Read QS._arr2)=Some(Vsingle Float32.zero)->
 pure_rval QE.ge e m(Ebinop Omul(Read QS._arr1)(Read QS._arr2)tfloat)=Some(Vsingle Float32.zero).
Proof.
 intros e m A B;change((match pure_rval QE.ge e m(Read QS._arr1),pure_rval QE.ge e m(Read QS._arr2)with
 Some v,Some w=>sem_binary_operation QE.ge Omul v tfloat w tfloat m|_,_=>None end)=Some(Vsingle Float32.zero)).
 rewrite A,B;change(Some(Vsingle(Float32.mul Float32.zero Float32.zero))=Some(Vsingle Float32.zero));rewrite zero_product;reflexivity.
Qed.
Lemma zero_after_frame:forall m mf pointer,ZeroArray pointer m->Frame m mf->ZeroArray pointer mf.
Proof.
 intros m mf pointer[b[p[PTR[NW[RANGE ARRAY]]]]] F;exists b,p;split;[exact PTR|];split;[exact NW|];split.
 - eapply range_perm_access_preserved;[exact(fr_access _ _ F)|exact RANGE].
 - intros i I;rewrite(fr_load _ _ F Mfloat32 b(Ptrofs.unsigned p+4*i));[apply ARRAY;exact I|].
   eapply Mem.valid_access_valid_block;eapply Mem.valid_access_implies;[eapply Mem.load_valid_access;apply(ARRAY 0);unfold N;lia|constructor].
Qed.
