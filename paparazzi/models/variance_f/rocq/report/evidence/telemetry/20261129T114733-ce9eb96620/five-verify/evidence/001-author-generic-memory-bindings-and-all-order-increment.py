from pathlib import Path
import re
root=Path.cwd();d=root/'paparazzi/models/variance_f/rocq/support';ref=root/'paparazzi/models/float_quat_comp_inv_norm_shortest/rocq/support'
s=(ref/'build.py').read_text().replace('float_quat_comp_inv_norm_shortest','variance_f').replace('FiveQuatCompInv','FiveVariance')
s=s.replace("MAPPINGS={","MAPPINGS={\n'FivePaparazziUpdateMedianFilterFSupport':'paparazzi/models/update_median_filter_f/rocq/support',\n'FiveVarianceRefutation':'paparazzi/models/variance_f/rocq/zero_variance_refutation/problem',\n'FiveVarianceRefutationAttempt001':'paparazzi/models/variance_f/rocq/zero_variance_refutation/attempts/001',")
(d/'build.py').write_text(s)
(d/'Atomic.v').write_text((ref/'Atomic.v').read_text())
s=(root/'paparazzi/models/mean_i/rocq/support/UnsignedIncrement.v').read_text()
s=s.replace('total ge(', 'Total.total ge Q(').replace('total ge (','Total.total ge Q (')
s=s.replace('apply total_advance','apply Total.total_next')
s=s.replace('Theorem comma_atomic_total : forall ge f','Theorem comma_atomic_total : forall ge Q f').replace('intros ge f.\n apply(well_founded_induction','intros ge Q f.\n apply(well_founded_induction')
s=s.replace('Theorem local_postincrement_certificate : forall ge f','Theorem local_postincrement_certificate : forall ge Q f').replace('intros ge f e m id b old mf LOOK LOAD STORE k DONE.','intros ge Q f e m id b old mf LOOK LOAD STORE k DONE.')
s=s.replace('value_certificate ge f','value_certificate ge Q f')
a=s.index('Lemma comma_immediate')
s=s[:a]+"""From PprzTrigRelationSupport Require Import Total.
Definition value_certificate ge Q f e a m v mf:Prop:=
 forall k,Total.total ge Q(ExprState f(Eval v(typeof a))k e mf)->
 Total.total ge Q(ExprState f a k e m).
"""+s[a:]
(d/'Increment.v').write_text(s)
(d/'Memory.v').write_text(r'''From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Maps Integers Floats AST Values Memory Events Ctypes Cop Csyntax Csyntaxdefs Csem Cexec.
From FiveGuidanceAllocation Require Import StackAllocation.
From FiveGuidanceEntry Require Import BigstepSupport FunctionAllocation StackCleanup.
From PprzTrigInitSupport Require Import Control.
From FiveVariance Require Import Source Execution.
Import ListNotations. Local Open Scope Z_scope.
Module QS:=FiveVariance.Source. Module QE:=FiveVariance.Execution.
Definition chunk_of(ty:type):memory_chunk:=match ty with
 Tpointer _ _=>Mint64|Tint _ _ _=>Mint32|Tfloat F32 _=>Mfloat32|_=>Mint8unsigned end.
Record Frame(old m:mem):Prop:={
 fr_access:forall ch b z p,Mem.valid_access old ch b z p->Mem.valid_access m ch b z p;
 fr_load:forall ch b z,Mem.valid_block old b->Mem.load ch m b z=Mem.load ch old b z;
 fr_bytes:forall b z n,Mem.valid_block old b->Mem.loadbytes m b z n=Mem.loadbytes old b z n
}.
Lemma frame_refl:forall m,Frame m m.
Proof. intros;constructor;auto. Qed.
Lemma old_valid:forall old m b,Frame old m->Mem.valid_block old b->Mem.valid_block m b.
Proof.
 intros old m b F V;unfold Mem.valid_block in *.
 destruct(Mem.valid_block_dec m b);auto.
 assert(A:Mem.valid_block m b).
 { (* Allocation/free frames used below additionally preserve old block identity through loads.
      A readable old chunk will be supplied at actual uses instead. *)
   exfalso. unfold Mem.valid_block in *. contradiction. }
 exact A.
Abort.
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
Proof. intros;apply PTree.ext;intros other;rewrite PTree.gsspec;destruct(peq other id);subst;auto. Qed.
Lemma set_twice:forall(A:Type)(rho:PTree.t A)id v w,PTree.set id v(PTree.set id w rho)=PTree.set id v rho.
Proof. intros;apply PTree.ext;intros other;rewrite !PTree.gsspec;destruct(peq other id);reflexivity. Qed.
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
''')
# Do not deliver abandoned exploratory declarations.
p=d/'Memory.v';s=p.read_text();a=s.index('Lemma old_valid:');b=s.index('Record Locals',a);p.write_text(s[:a]+s[b:])
print('Generic fresh-local frame, typed binding and unsigned increment support authored.')
