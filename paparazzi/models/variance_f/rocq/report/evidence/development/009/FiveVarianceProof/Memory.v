From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Maps Integers Floats AST Values Memory Events Ctypes Cop Csyntax Csyntaxdefs Csem Cexec.
From FiveGuidanceAllocation Require Import StackAllocation.
From FiveGuidanceEntry Require Import BigstepSupport FunctionAllocation StackCleanup.
From PprzTrigInitSupport Require Import Control.
From FiveVariance Require Import Source Execution.
From FiveGuidanceAllOrder Require Import PureDenotation.
Import ListNotations. Local Open Scope Z_scope.
Module QS:=FiveVariance.Source. Module QE:=FiveVariance.Execution.
Definition chunk_of(ty:type):memory_chunk:=match ty with
 Tpointer _ _=>Mint64|Tint _ _ _=>Mint32|Tfloat F32 _=>Mfloat32|_=>Mint8unsigned end.
Record Frame(old m:mem):Prop:={
 fr_valid:forall b,Mem.valid_block old b->Mem.valid_block m b;
 fr_access:forall ch b z p,Mem.valid_access old ch b z p->Mem.valid_access m ch b z p;
 fr_load:forall ch b z,Mem.valid_block old b->Mem.load ch m b z=Mem.load ch old b z;
 fr_bytes:forall b z n,Mem.valid_block old b->Mem.loadbytes m b z n=Mem.loadbytes old b z n
}.
Lemma frame_refl:forall m,Frame m m.
Proof. intros;constructor;auto. Qed.
Record Locals(old:mem)(e:env)(m:mem)(ds:list(ident*type)):Prop:={
 lc_sep:env_separated e;
 lc_free:forall id b ty,e!id=Some(b,ty)->Mem.range_perm m b 0(sizeof QE.ge ty)Cur Freeable;
 lc_fresh:forall b,Mem.valid_block old b->forall id ty,e!id=Some(b,ty)->False;
 lc_none:forall id,~In id(map fst ds)->e!id=None
}.
Definition Rep(e:env)(m:mem)(rho:PTree.t val):Prop:=forall id b ty v,
 e!id=Some(b,ty)->rho!id=Some v->Mem.load(chunk_of ty)m b 0=Some v.
Record Context(old:mem)(e:env)(m:mem)(ds:list(ident*type))(rho:PTree.t val):Prop:={
 ctx_locals:Locals old e m ds;
 ctx_frame:Frame old m;
 ctx_rep:Rep e m rho
}.
Lemma locals_store:forall old e m ds ch b z v mf,
 Locals old e m ds->Mem.store ch m b z v=Some mf->Locals old e mf ds.
Proof.
 intros old e m ds ch b z v mf L ST;constructor;try solve[destruct L;assumption].
 intros id bx ty LOOK ofs R;eapply Mem.perm_store_1;[exact ST|eapply lc_free;eauto].
Qed.
Lemma frame_fresh_store:forall old m ch b z v mf,
 Frame old m->~Mem.valid_block old b->Mem.store ch m b z v=Some mf->Frame old mf.
Proof.
 intros old m ch b z v mf F NEW ST;constructor.
 - intros;eapply Mem.store_valid_block_1;[exact ST|eapply fr_valid;eauto].
 - intros;eapply Mem.store_valid_access_1;[exact ST|eapply fr_access;eauto].
 - intros ch' b' z' VB;erewrite Mem.load_store_other;[eapply fr_load;eauto|exact ST|left;congruence].
 - intros b' z' n VB;erewrite Mem.loadbytes_store_other;[eapply fr_bytes;eauto|exact ST|left;congruence].
Qed.
Lemma context_store:forall old e m ds rho id b ty ch v mf,
 Context old e m ds rho->e!id=Some(b,ty)->chunk_of ty=ch->
 Val.load_result ch v=v->Mem.store ch m b 0 v=Some mf->
 Context old e mf ds(PTree.set id v rho).
Proof.
 intros old e m ds rho id b ty ch v mf C LOOK CH VR ST;constructor.
 - eapply locals_store;[exact(ctx_locals _ _ _ _ _ C)|exact ST].
 - eapply frame_fresh_store;[exact(ctx_frame _ _ _ _ _ C)| |exact ST].
   intro VB;exact(lc_fresh _ _ _ _ (ctx_locals _ _ _ _ _ C)b VB id ty LOOK).
 - intros id' b' ty' v' LP VAL;rewrite PTree.gsspec in VAL;destruct(peq id' id)as[EQ|NE].
   + subst id';rewrite LOOK in LP;injection LP as B T;subst b' ty';injection VAL as E;subst v'.
     rewrite CH;erewrite Mem.load_store_same by exact ST;rewrite VR;reflexivity.
   + erewrite Mem.load_store_other;[eapply ctx_rep;eauto|exact ST|left].
     intro EQ;subst b';pose proof(lc_sep _ _ _ _ (ctx_locals _ _ _ _ _ C)_ _ _ _ _ LOOK LP);congruence.
Qed.
Lemma local_access:forall old e m ds id b ty ch,
 Locals old e m ds->e!id=Some(b,ty)->sizeof QE.ge ty=size_chunk ch->
 Mem.valid_access m ch b 0 Writable.
Proof.
 intros old e m ds id b ty ch L LOOK SZ;constructor.
 - intros z Z;eapply Mem.perm_implies;[eapply lc_free;[exact L|exact LOOK|rewrite SZ;exact Z]|constructor].
 - destruct ch;cbn[align_chunk];exists 0;reflexivity.
Qed.
Lemma store_context:forall old e m ds rho id b ty ch v,
 Context old e m ds rho->e!id=Some(b,ty)->chunk_of ty=ch->
 sizeof QE.ge ty=size_chunk ch->Val.load_result ch v=v->
 exists mf,Mem.store ch m b 0 v=Some mf/\Context old e mf ds(PTree.set id v rho).
Proof.
 intros;destruct(Mem.valid_access_store m ch b 0 v(local_access _ _ _ _ _ _ _ _ (ctx_locals _ _ _ _ _ H)H0 H2))as[mf ST].
 exists mf;split;[exact ST|eapply context_store;eauto].
Qed.
Lemma lookup_distinct:forall old e m ds id id' b b' ty ty',
 Locals old e m ds->e!id=Some(b,ty)->e!id'=Some(b',ty')->id<>id'->b<>b'.
Proof. intros;intro EQ;subst b';pose proof(lc_sep _ _ _ _ H _ _ _ _ _ H0 H1);congruence. Qed.
Lemma set_same:forall(A:Type)(rho:PTree.t A)id v,rho!id=Some v->PTree.set id v rho=rho.
Proof. intros;apply PTree.extensionality;intros other;rewrite PTree.gsspec;destruct(peq other id);subst;auto. Qed.
Lemma set_twice:forall(A:Type)(rho:PTree.t A)id v w,PTree.set id v(PTree.set id w rho)=PTree.set id v rho.
Proof. intros;apply PTree.extensionality;intros other;rewrite !PTree.gsspec;destruct(peq other id);reflexivity. Qed.
Lemma allocate:forall ds old,NoDup(map fst ds)->
 exists e ma,do_alloc_variables QE.ge empty_env old ds=(e,ma)/\
 Context old e ma ds(PTree.empty val)/\
 (forall id ty,In(id,ty)ds->exists b,e!id=Some(b,ty)).
Proof.
 intros ds old ND;destruct(do_alloc_variables QE.ge empty_env old ds)as[e ma]eqn:AL.
 assert(AV:alloc_variables QE.ge empty_env old ds e ma).
 { pose proof(do_alloc_variables_sound QE.ge ds empty_env old)as A;rewrite AL in A;exact A. }
 assert(ALL:forall id ty,In(id,ty)ds->exists b,e!id=Some(b,ty)/\~Mem.valid_block old b/\Mem.range_perm ma b 0(sizeof QE.ge ty)Cur Freeable).
 { intros id ty IN;destruct(allocated_variable QE.ge ds empty_env old id ty ND IN)as[b[LOOK[F[V P]]]].
   rewrite AL in LOOK,P;exists b;auto. }
 exists e,ma;split;[reflexivity|];split.
 - constructor.
   + constructor.
     * pose proof(allocation_env_separated QE.ge ds empty_env old ltac:(intros;discriminate)ltac:(intros;discriminate))as S;rewrite AL in S;exact S.
     * intros id b ty LOOK;pose proof(allocated_environment_origin QE.ge ds old e ma AV id b ty LOOK)as IN.
       destruct(ALL id ty IN)as[bb[LP[F P]]];rewrite LOOK in LP;injection LP as E;subst bb;exact P.
     * intros b VB id ty LOOK;pose proof(allocated_environment_origin QE.ge ds old e ma AV id b ty LOOK)as IN.
       destruct(ALL id ty IN)as[bb[LP[F P]]];rewrite LOOK in LP;injection LP as E;subst bb;auto.
     * intros id NOT;pose proof(allocation_keeps_binding QE.ge ds empty_env old id NOT)as A;rewrite AL in A;cbn in A;rewrite PTree.gempty in A;exact A.
   + constructor.
     * intros b VB;pose proof(allocation_valid_block QE.ge ds empty_env old b VB)as A;rewrite AL in A;exact A.
     * intros ch b z p VA;pose proof(allocation_access QE.ge ds empty_env old ch b z p VA)as A;rewrite AL in A;exact A.
     * intros ch b z VB;pose proof(allocation_load_frame QE.ge ds empty_env old ch b z VB)as A;rewrite AL in A;exact A.
     * intros b z n VB;pose proof(allocation_bytes_frame QE.ge ds empty_env old b z n VB)as A;rewrite AL in A;exact A.
   + intros id b ty v LOOK VAL;rewrite PTree.gempty in VAL;discriminate.
 - intros id ty IN;destruct(ALL id ty IN)as[b[LOOK REST]];eauto.
Qed.
Definition Arg:=(ident*type*memory_chunk*val)%type.
Definition avars(xs:list Arg):list(ident*type):=map(fun x=>let '(id,ty,_,_):=x in(id,ty))xs.
Definition avals(xs:list Arg):list val:=map(fun x=>let '(_,_,_,v):=x in v)xs.
Fixpoint arho(xs:list Arg)(rho:PTree.t val):PTree.t val:=
 match xs with []=>rho|(id,_,_,v)::rest=>arho rest(PTree.set id v rho)end.
Definition Good(e:env)(xs:list Arg):Prop:=forall id ty ch v,In(id,ty,ch,v)xs->
 access_mode ty=By_value ch/\type_is_volatile ty=false/\sizeof QE.ge ty=size_chunk ch/\
 chunk_of ty=ch/\Val.load_result ch v=v/\exists b,e!id=Some(b,ty).
Lemma bind_args:forall xs old e ma ds rho,
 Context old e ma ds rho->Good e xs->
 exists m,bind_parameters QE.ge e ma(avars xs)(avals xs)m/\Context old e m ds(arho xs rho).
Proof.
 induction xs as[|[[[id ty]ch]v]xs IH];intros old e ma ds rho C G.
 - exists ma;split;[constructor|exact C].
 - destruct(G id ty ch v ltac:(left;reflexivity))as[MODE[NV[SZ[CH[VR[b LOOK]]]]]].
   destruct(store_context _ _ _ _ _ _ _ _ _ _ C LOOK CH SZ VR)as[mm[ST CM]].
   destruct(IH old e mm ds(PTree.set id v rho)CM ltac:(intros id' ty' ch' v' IN;apply G;right;exact IN))as[m[BIND CT]].
   exists m;split;[|exact CT];cbn[avars avals].
   eapply bind_parameters_cons;[exact LOOK| |exact BIND].
   eapply assign_loc_value with(chunk:=ch);[exact MODE|exact NV|].
   unfold Mem.storev;rewrite Ptrofs.unsigned_zero,zle_true;[exact ST|].
   change(size_chunk ch<=18446744073709551616);destruct ch;cbn;lia.
Qed.

Lemma frame_trans:forall a b c,Frame a b->Frame b c->Frame a c.
Proof.
 intros a b c A B;constructor.
 - intros;eapply fr_valid;[exact B|eapply fr_valid;eauto].
 - intros;eapply fr_access;[exact B|eapply fr_access;eauto].
 - intros ch bb z VB;rewrite(fr_load _ _ B ch bb z(fr_valid _ _ A bb VB));apply(fr_load _ _ A ch bb z VB).
 - intros bb z n VB;rewrite(fr_bytes _ _ B bb z n(fr_valid _ _ A bb VB));apply(fr_bytes _ _ A bb z n VB).
Qed.
Lemma context_frame:forall old e m ds rho mf,
 Context old e m ds rho->Frame m mf->Context old e mf ds rho.
Proof.
 intros old e m ds rho mf C F;constructor.
 - pose proof(ctx_locals _ _ _ _ _ C)as L;constructor;try solve[destruct L;assumption].
   intros id b ty LOOK;eapply range_perm_access_preserved;[exact(fr_access _ _ F)|eapply lc_free;eauto].
 - eapply frame_trans;[exact(ctx_frame _ _ _ _ _ C)|exact F].
 - intros id b ty v LOOK VAL;pose proof(ctx_rep _ _ _ _ _ C id b ty v LOOK VAL)as LD.
   rewrite(fr_load _ _ F _ _ _);[exact LD|eapply Mem.valid_access_valid_block;eapply Mem.valid_access_implies;[eapply Mem.load_valid_access;exact LD|constructor]].
Qed.
Lemma free_valid:forall regions m mf,
 Mem.free_list m regions=Some mf->forall b,Mem.valid_block m b->Mem.valid_block mf b.
Proof.
 induction regions as[|[[bb lo]hi]rs IH];intros m mf FREE b VB;cbn[Mem.free_list]in FREE.
 - inversion FREE;subst;exact VB.
 - destruct(Mem.free m bb lo hi)as[mm|]eqn:F;try discriminate.
   eapply IH;[exact FREE|eapply Mem.valid_block_free_1;eauto].
Qed.
Lemma finish_frame:forall old e m ds rho,
 Context old e m ds rho->exists mf,Mem.free_list m(blocks_of_env QE.ge e)=Some mf/\Frame old mf.
Proof.
 intros old e m ds rho C;pose proof(ctx_locals _ _ _ _ _ C)as L;pose proof(ctx_frame _ _ _ _ _ C)as F.
 destruct(free_environment QE.ge e m(lc_sep _ _ _ _ L)(lc_free _ _ _ _ L))as[mf[FREE[LOAD ACCESS]]].
 exists mf;split;[exact FREE|];constructor.
 - intros b VB;eapply free_valid;[exact FREE|eapply fr_valid;eauto].
 - intros ch b z p VA;apply ACCESS;[apply(lc_fresh _ _ _ _ L b);eapply Mem.valid_access_valid_block;eapply Mem.valid_access_implies;[exact VA|constructor]|eapply fr_access;eauto].
 - intros ch b z VB;rewrite LOAD by(apply(lc_fresh _ _ _ _ L b VB));eapply fr_load;eauto.
 - intros b z n VB;erewrite free_environment_bytes_frame;[eapply fr_bytes;eauto|exact FREE|apply(lc_fresh _ _ _ _ L b VB)].
Qed.
Lemma local_read:forall e m id b ty ch v,
 e!id=Some(b,ty)->access_mode ty=By_value ch->type_is_volatile ty=false->
 Mem.load ch m b 0=Some v->PureDenotation.pure_rval QE.ge e m(Evalof(Evar id ty)ty)=Some v.
Proof.
 intros e m id b ty ch v LOOK MODE NV LD;cbn[PureDenotation.pure_rval PureDenotation.pure_lval];rewrite LOOK;repeat rewrite dec_eq_true.
 assert(D:Cexec.do_deref_loc QE.ge PureDenotation.quiet_world ty m b Ptrofs.zero Full=Some(PureDenotation.quiet_world,E0,v)).
 { apply Cexec.do_deref_loc_complete;[|constructor];eapply deref_loc_value;[exact MODE|exact NV|].
   unfold Mem.loadv;rewrite Ptrofs.unsigned_zero,zle_true;[exact LD|change(size_chunk ch<=18446744073709551616);destruct ch;cbn;lia]. }
 rewrite D;reflexivity.
Qed.
