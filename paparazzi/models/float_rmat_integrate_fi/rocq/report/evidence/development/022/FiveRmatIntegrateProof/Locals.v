From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Maps Integers AST Values Memory Events Ctypes Csyntax Csyntaxdefs Csem Cexec.
From FiveGuidanceAllocation Require Import StackAllocation.
From FiveGuidanceEntry Require Import BigstepSupport FunctionAllocation StackCleanup.
From PprzTrigInitSupport Require Import Control.
From FiveRmatIntegrateProof Require Import Memory.
Import ListNotations.
Local Open Scope Z_scope.
Module QS := FiveRmatIntegrate.Source.
Module QE := FiveRmatIntegrate.Execution.
Record Locals(original:mem)(e:env)(m:mem)(vars:list(ident*type)):Prop:={
 loc_sep:env_separated e;
 loc_free:forall id b ty,e!id=Some(b,ty)->Mem.range_perm m b 0(sizeof QE.ge ty)Cur Freeable;
 loc_fresh:forall b,Mem.valid_block original b->forall id ty,e!id=Some(b,ty)->False;
 loc_none:forall id,~In id(map fst vars)->e!id=None
}.
Lemma locals_frame:forall original e m mf vars,Locals original e m vars->Frame m mf->Locals original e mf vars.
Proof.
 intros original e m mf vars L F;constructor.
 - exact(loc_sep _ _ _ _ L).
 - intros id b ty LOOK;eapply range_perm_access_preserved;[exact(frame_access _ _ F)|eapply loc_free;eauto].
 - exact(loc_fresh _ _ _ _ L).
 - exact(loc_none _ _ _ _ L).
Qed.
Lemma locals_store:forall original e m mf vars ch b z v,
 Locals original e m vars->Mem.store ch m b z v=Some mf->Locals original e mf vars.
Proof.
 intros original e m mf vars ch b z v L ST;constructor.
 - exact(loc_sep _ _ _ _ L).
 - intros id bx ty LOOK x R;eapply Mem.perm_store_1;[exact ST|eapply loc_free;eauto].
 - exact(loc_fresh _ _ _ _ L).
 - exact(loc_none _ _ _ _ L).
Qed.
Lemma free_locals:forall original e m vars,Locals original e m vars->exists mf,Mem.free_list m(blocks_of_env QE.ge e)=Some mf.
Proof. intros;destruct(free_environment QE.ge e m(loc_sep _ _ _ _ H)(loc_free _ _ _ _ H))as[mf[FREE REST]];eauto. Qed.
Lemma free_locals_frame:forall original e m vars,Locals original e m vars->Frame original m->
 exists mf,Mem.free_list m(blocks_of_env QE.ge e)=Some mf/\Frame original mf.
Proof.
 intros original e m vars L F.
 destruct(free_environment QE.ge e m(loc_sep _ _ _ _ L)(loc_free _ _ _ _ L))as[mf[FREE[LOAD ACCESS]]].
 exists mf;split;[exact FREE|];constructor.
 - intros ch b z perm VA;apply ACCESS.
   + apply(loc_fresh _ _ _ _ L b(access_valid _ _ _ _ _ VA)).
   + exact(frame_access _ _ F _ _ _ _ VA).
 - intros ch b z VA;rewrite(LOAD ch b z(loc_fresh _ _ _ _ L b(access_valid _ _ _ _ _ VA))).
   exact(frame_load _ _ F _ _ _ VA).
Qed.
Lemma allocate_vars:forall ds original,
 NoDup(map fst ds)->exists e ma,
 do_alloc_variables QE.ge empty_env original ds=(e,ma)/\
 Locals original e ma ds/\Frame original ma/\
 (forall id ty,In(id,ty)ds->exists bp,e!id=Some(bp,ty)).
Proof.
 intros ds original ND;destruct(do_alloc_variables QE.ge empty_env original ds)as[e ma]eqn:AL.
 assert(AV:alloc_variables QE.ge empty_env original ds e ma).
 { pose proof(do_alloc_variables_sound QE.ge ds empty_env original)as A;rewrite AL in A;exact A. }
 assert(ALL:forall id ty,In(id,ty)ds->exists bb,e!id=Some(bb,ty)/\~Mem.valid_block original bb/\Mem.range_perm ma bb 0(sizeof QE.ge ty)Cur Freeable).
 { intros id ty IN;destruct(allocated_variable QE.ge ds empty_env original id ty ND IN)as[bb[LOOK[FRESH[VALID PERM]]]].
   rewrite AL in LOOK,PERM;exists bb;auto. }
 assert(SEP:env_separated e).
 { pose proof(allocation_env_separated QE.ge ds empty_env original
   ltac:(intros id bb ty E;rewrite PTree.gempty in E;discriminate)
   ltac:(intros id1 id2 bb t1 t2 E;rewrite PTree.gempty in E;discriminate))as X;rewrite AL in X;exact X. }
 exists e,ma;split;[reflexivity|];split.
 - constructor;[exact SEP| | |].
   + intros id bb ty E;pose proof(allocated_environment_origin QE.ge ds original e ma AV id bb ty E)as IN.
     destruct(ALL id ty IN)as[bb'[E'[F P]]];rewrite E in E';injection E' as B;subst bb';exact P.
   + intros bb VB id ty E;pose proof(allocated_environment_origin QE.ge ds original e ma AV id bb ty E)as IN.
     destruct(ALL id ty IN)as[bb'[E'[F P]]];rewrite E in E';injection E' as B;subst bb';exact(F VB).
   + intros id NOT;pose proof(allocation_keeps_binding QE.ge ds empty_env original id NOT)as X;rewrite AL in X;cbn[fst]in X;rewrite PTree.gempty in X;exact X.
 - split.
   + constructor.
     * intros ch bb z perm VA;pose proof(allocation_access QE.ge ds empty_env original ch bb z perm VA)as A;rewrite AL in A;exact A.
     * intros ch bb z VA;pose proof(allocation_load_frame QE.ge ds empty_env original ch bb z(access_valid _ _ _ _ _ VA))as A;rewrite AL in A;exact A.
   + intros id ty IN;destruct(ALL id ty IN)as[bp[LOOK REST]];exists bp;exact LOOK.
Qed.
Lemma frame_fresh_store:forall original m mf ch b z v,
 Frame original m->~Mem.valid_block original b->
 Mem.store ch m b z v=Some mf->Frame original mf.
Proof.
 intros original m mf ch b z v F FRESH ST;constructor;intros.
 - eapply Mem.store_valid_access_1;[exact ST|eapply frame_access;eauto].
 - erewrite Mem.load_store_other;[eapply frame_load;eauto|exact ST|left].
   intro EQ;subst b0;apply FRESH;eapply access_valid;eauto.
Qed.

Lemma local_access:forall original e m vars id b ty ch,
 Locals original e m vars->e!id=Some(b,ty)->sizeof QE.ge ty=size_chunk ch->
 Mem.valid_access m ch b 0 Writable.
Proof.
 intros original e m vars id b ty ch L LOOK SIZE;constructor;[|exists 0;lia].
 intros z Z;eapply Mem.perm_implies;[eapply(loc_free _ _ _ _ L id b ty LOOK);rewrite SIZE;exact Z|constructor].
Qed.

Lemma locals_access:forall original e m mf vars,
 Locals original e m vars->
 (forall ch b z perm,Mem.valid_access m ch b z perm->Mem.valid_access mf ch b z perm)->
 Locals original e mf vars.
Proof.
 intros original e m mf vars L ACCESS;constructor;try exact(loc_sep _ _ _ _ L);try exact(loc_fresh _ _ _ _ L);try exact(loc_none _ _ _ _ L).
 intros id b ty LOOK;eapply range_perm_access_preserved;[exact ACCESS|exact(loc_free _ _ _ _ L id b ty LOOK)].
Qed.
