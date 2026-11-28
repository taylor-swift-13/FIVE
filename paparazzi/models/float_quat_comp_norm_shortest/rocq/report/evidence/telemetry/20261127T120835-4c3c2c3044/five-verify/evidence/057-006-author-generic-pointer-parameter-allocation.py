
from pathlib import Path
p=Path('paparazzi/models/float_quat_comp_norm_shortest/rocq/support/Pointers.v')
p.write_text(r"""From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Maps Integers AST Values Memory Events Ctypes Csyntax Csyntaxdefs Csem Cexec.
From FiveGuidanceAllocation Require Import StackAllocation.
From FiveGuidanceEntry Require Import BigstepSupport FunctionAllocation StackCleanup.
From PprzTrigInitSupport Require Import Control.
From FiveQuatCompProof Require Import QuatMemory Locals Frame.
Import ListNotations. Local Open Scope Z_scope.
Module QE:=FiveQuatComp.Execution.
Definition Inputs:=list(ident*(block*ptrofs)).
Definition vars(xs:Inputs):list(ident*type):=map(fun x=>(fst x,qptr))xs.
Definition vals(xs:Inputs):list val:=map(fun x=>Vptr(fst(snd x))(snd(snd x)))xs.
Definition Rep(e:env)(m:mem)(xs:Inputs):Prop:=forall id b p,In(id,(b,p))xs->
 exists bp,e!id=Some(bp,qptr)/\Mem.load Mint64 m bp 0=Some(Vptr b p).
Definition Objects(m:mem)(xs:Inputs):Prop:=forall id b p,In(id,(b,p))xs->QMemory m b p.
Definition Outside(e:env)(xs:Inputs)(b:block):Prop:=
 forall id,In id(map fst xs)->e!id<>Some(b,qptr).
Lemma vars_names:forall xs,map fst(vars xs)=map fst xs.
Proof. induction xs as[|[id[b p]]xs IH];cbn;congruence. Qed.
Lemma pointer_access:forall original e m ds id bp,
 Locals original e m ds->e!id=Some(bp,qptr)->Mem.valid_access m Mint64 bp 0 Writable.
Proof.
 intros original e m ds id bp L LOOK;constructor;[|exists 0;lia].
 intros z Z;eapply Mem.perm_implies;[eapply(loc_free _ _ _ _ L id bp qptr LOOK);change(0<=z<8);cbn[size_chunk]in Z;lia|constructor].
Qed.
Lemma bind_ptrs:forall xs original e m ds,
 NoDup(map fst xs)->Locals original e m ds->
 (forall id,In id(map fst xs)->exists bp,e!id=Some(bp,qptr))->
 exists mf,bind_parameters QE.ge e m(vars xs)(vals xs)mf /\
 Locals original e mf ds /\ access_preserved m mf /\ Rep e mf xs /\
 (forall ch b z,Outside e xs b->Mem.load ch mf b z=Mem.load ch m b z).
Proof.
 induction xs as[|[id[b p]]xs IH];intros original e m ds ND L LOOK.
 - exists m;repeat split;try constructor;auto.
   + intros ch bb z perm VA;exact VA.
   + intros id bb p IN;contradiction.
 - inversion ND as[|? ? NOT ND'];subst.
   destruct(LOOK id ltac:(left;reflexivity))as[bp LP].
   destruct(Mem.valid_access_store m Mint64 bp 0(Vptr b p)(pointer_access _ _ _ _ _ _ L LP))as[ms ST].
   destruct(IH original e ms ds ND'(locals_store _ _ _ _ _ _ _ _ _ L ST)
     ltac:(intros;apply LOOK;right;assumption))as[mf[BIND[LF[ACCESS[REP LOAD]]]]].
   exists mf;split.
   + cbn[vars vals];eapply bind_parameters_cons;[exact LP| |exact BIND].
     eapply assign_loc_value with(chunk:=Mint64);[reflexivity|reflexivity|].
     unfold Mem.storev;rewrite Ptrofs.unsigned_zero.
     rewrite zle_true by(change(8<=18446744073709551616);lia);exact ST.
   + split;[exact LF|];split.
     * intros ch bb z perm VA;apply ACCESS;eapply Mem.store_valid_access_1;eauto.
     * split.
       -- intros id' b' p' IN;destruct IN as[EQ|IN].
          ++ inversion EQ;subst id' b' p';exists bp;split;[exact LP|].
             rewrite LOAD.
             ** erewrite Mem.load_store_same by exact ST;reflexivity.
             ** intros other IN E;apply NOT.
                pose proof(loc_sep _ _ _ _ L id other bp qptr qptr LP E)as EQ;subst other;exact IN.
          ++ eapply REP;eauto.
       -- intros ch bb z OUT;rewrite LOAD.
          ++ erewrite Mem.load_store_other;[reflexivity|exact ST|left].
             intro EQ;subst bb;exact(OUT id ltac:(left;reflexivity)LP).
          ++ intros other IN;apply OUT;right;exact IN.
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
Theorem allocate_ptrs:forall xs original,NoDup(map fst xs)->
 exists e ma m,do_alloc_variables QE.ge empty_env original(vars xs)=(e,ma)/\
 sem_bind_parameters QE.ge Control.quiet e ma(vars xs)(vals xs)=Some m /\
 Locals original e m(vars xs)/\Rep e m xs/\Frame original m.
Proof.
 intros xs original ND.
 destruct(allocate_vars(vars xs)original ltac:(rewrite vars_names;exact ND))as[e[ma[AL[L[F LOOK]]]]].
 assert(LOOKS:forall id,In id(map fst xs)->exists bp,e!id=Some(bp,qptr)).
 { intros id IN;apply LOOK;unfold vars;apply in_map_iff.
   apply in_map_iff in IN;destruct IN as[[id'[b p]][EQ IN]];cbn in EQ;subst id;exists(id',(b,p));auto. }
 destruct(bind_ptrs xs original e ma(vars xs)ND L LOOKS)as[m[BIND[LM[A[REP LOAD]]]]].
 exists e,ma,m;split;[exact AL|];split;[apply sem_bind_parameters_complete;exact BIND|].
 split;[exact LM|];split;[exact REP|];constructor.
 - intros ch b z perm VA;apply A;eapply frame_access;eauto.
 - intros ch b z VA;rewrite LOAD.
   + eapply frame_load;eauto.
   + intros id IN E;exact(loc_fresh _ _ _ _ L b(access_valid _ _ _ _ _ VA)id qptr E).
Qed.
Record Context(original:mem)(e:env)(m:mem)(xs:Inputs)(target:block):Prop:={
 ctx_locals:Locals original e m(vars xs);
 ctx_rep:Rep e m xs;
 ctx_objects:Objects m xs;
 ctx_frame:Except original target m;
 ctx_target:Mem.valid_block original target
}.
Lemma context_after_store:forall original e m xs target mf z x,
 Context original e m xs target->
 Mem.valid_access m Mfloat32 target z Writable->
 Mem.store Mfloat32 m target z(Vsingle x)=Some mf->
 Context original e mf xs target.
Proof.
 intros original e m xs target mf z x C VA ST;constructor.
 - eapply locals_store;eauto using ctx_locals.
 - intros id b p IN;destruct(ctx_rep _ _ _ _ _ C id b p IN)as[bp[LOOK LOAD]].
   exists bp;split;[exact LOOK|];erewrite Mem.load_store_other;[exact LOAD|exact ST|left].
   intro EQ;subst bp;exact(loc_fresh _ _ _ _ (ctx_locals _ _ _ _ _ C)target(ctx_target _ _ _ _ _ C)id qptr LOOK).
 - intros id b p IN;eapply q_any_single_store;[eapply ctx_objects;eauto|exact VA|exact ST].
 - eapply except_store_trans;eauto using ctx_frame.
 - exact(ctx_target _ _ _ _ _ C).
Qed.
Lemma context_after_call:forall original e m xs target mf,
 Context original e m xs target->Except m target mf->Context original e mf xs target.
Proof.
 intros original e m xs target mf C F;constructor.
 - eapply locals_access;[eapply ctx_locals;eauto|exact(ex_access _ _ _ F)].
 - intros id b p IN;destruct(ctx_rep _ _ _ _ _ C id b p IN)as[bp[LOOK LOAD]].
   exists bp;split;[exact LOOK|];rewrite(ex_load _ _ _ F Mint64 bp 0);[exact LOAD| |eapply Mem.load_valid_access;exact LOAD].
   intro EQ;subst bp;exact(loc_fresh _ _ _ _ (ctx_locals _ _ _ _ _ C)target(ctx_target _ _ _ _ _ C)id qptr LOOK).
 - intros id b p IN;eapply ex_quat;[exact F|eapply ctx_objects;eauto].
 - eapply except_trans;eauto using ctx_frame.
 - exact(ctx_target _ _ _ _ _ C).
Qed.
Lemma initial_context:forall original xs target,Objects original xs->
 Mem.valid_block original target->NoDup(map fst xs)->
 exists e ma m,do_alloc_variables QE.ge empty_env original(vars xs)=(e,ma)/\
 sem_bind_parameters QE.ge Control.quiet e ma(vars xs)(vals xs)=Some m/\
 Context original e m xs target.
Proof.
 intros original xs target O VB ND.
 destruct(allocate_ptrs xs original ND)as[e[ma[m[AL[BIND[L[REP F]]]]]]].
 exists e,ma,m;split;[exact AL|];split;[exact BIND|];constructor;auto.
 - intros id b p IN;eapply q_after_frame;[exact F|eapply O;eauto].
 - apply except_of_frame;exact F.
Qed.
Print Assumptions initial_context.
""")
