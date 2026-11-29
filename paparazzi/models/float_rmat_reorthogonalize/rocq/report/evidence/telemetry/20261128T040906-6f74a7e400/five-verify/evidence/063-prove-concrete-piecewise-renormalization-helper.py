
from pathlib import Path
p=Path('paparazzi/models/float_rmat_reorthogonalize/rocq/support/Renorm.v')
p.write_text(r"""From Stdlib Require Import List Bool ZArith Lia.
From compcert Require Import Coqlib Maps Integers Floats AST Values Memory Events Globalenvs Ctypes Cop Csyntax Csyntaxdefs Csem Cexec Cstrategy.
From PprzTrigRelationSupport Require Import Total PureEval.
From PprzTrigInitSupport Require Import Control SideEffects.
From FiveStabEulerSupport Require Import CallPrefix EntryControl.
From FiveGuidanceSoftwareProof Require Import LocalMemory.
From FiveRmatReorthProof Require Import Memory Locals SoftwareSqrt DivCall ShortCircuit.
Import ListNotations. Local Open Scope Z_scope.
Module QS:=FiveRmatReorth.Source.
Module QE:=FiveRmatReorth.Execution.
Definition decls:=[(QS._n,tfloat)].
Definition rn:=Evalof(Evar QS._n tfloat)tfloat.
Definition test op bits:=Ebinop op rn(Eval(Vsingle(Float32.of_bits(Int.repr bits)))tfloat)tint.
Definition near n:=andb(Float32.cmp Clt n(Float32.of_bits(Int.repr 1070071808)))(Float32.cmp Cgt n(Float32.of_bits(Int.repr 1059313418))).
Definition far n:=andb(Float32.cmp Clt n(Float32.of_bits(Int.repr 1120403456)))(Float32.cmp Cgt n(Float32.of_bits(Int.repr 1008981770))).
Definition half:=Float.of_bits(Int64.repr 4602678819172646912).
Definition near_expr:=Ebinop Omul(Eval(Vfloat half)tdouble)(Ebinop Osub(Eval(Vint(Int.repr 3))tint)rn tfloat)tdouble.
Definition NearValue n:=Float32.of_double(Float.mul half(Float.of_single(Float32.sub(Float32.of_int(Int.repr 3))n))).
Definition FarValue n:=Float32.of_double(Float.div(Float.of_bits(Int64.repr 4607182418800017408))(Float.of_single(SoftwareSqrt.Result n))).
Definition ZeroValue:=Float32.of_double(Float.of_bits(Int64.repr 0)).
Definition Result n:=if near n then NearValue n else if far n then FarValue n else ZeroValue.
Definition sqrt_ty:=Tfunction[tfloat]tfloat cc_default.
Definition sqrt_rf:=Evalof(Evar QS._five_sqrtf sqrt_ty)sqrt_ty.
Definition sqrt_call:=Ecall sqrt_rf(Econs rn Enil)tfloat.
Definition near_ret:=Sreturn(Some near_expr).
Definition far_ret:=Sreturn(Some(reciprocal sqrt_call)).
Definition zero_ret:=Sreturn(Some(Eval(Vfloat(Float.of_bits(Int64.repr 0)))tdouble)).
Definition far_if:=Sifthenelse(Eseqand(test Olt 1120403456)(test Ogt 1008981770)tint)far_ret zero_ret.
Lemma body_shape:fn_body QS.f_renorm_factor=
 Sifthenelse(Eseqand(test Olt 1070071808)(test Ogt 1059313418)tint)near_ret far_if.
Proof. reflexivity. Qed.
Lemma binary:forall e m op a b ty va vb,
 pure_rval QE.ge e m a=Some va->pure_rval QE.ge e m b=Some vb->
 pure_rval QE.ge e m(Ebinop op a b ty)=sem_binary_operation QE.ge op va(typeof a)vb(typeof b)m.
Proof. intros;cbn[pure_rval];fold(pure_rval QE.ge e m);rewrite H,H0;reflexivity. Qed.
Lemma test_lt:forall e m n bits,pure_rval QE.ge e m rn=Some(Vsingle n)->
 pure_rval QE.ge e m(test Olt bits)=Some(Val.of_bool(Float32.cmp Clt n(Float32.of_bits(Int.repr bits)))).
Proof. intros;unfold test;rewrite binary with(va:=Vsingle n)(vb:=Vsingle(Float32.of_bits(Int.repr bits)));try reflexivity;exact H. Qed.
Lemma test_gt:forall e m n bits,pure_rval QE.ge e m rn=Some(Vsingle n)->
 pure_rval QE.ge e m(test Ogt bits)=Some(Val.of_bool(Float32.cmp Cgt n(Float32.of_bits(Int.repr bits)))).
Proof. intros;unfold test;rewrite binary with(va:=Vsingle n)(vb:=Vsingle(Float32.of_bits(Int.repr bits)));try reflexivity;exact H. Qed.
Lemma and_if_total:forall Q f e m k a b yes no ca cb,
 simple a=true->typeof a=tint->pure_rval QE.ge e m a=Some(Val.of_bool ca)->
 simple b=true->typeof b=tint->pure_rval QE.ge e m b=Some(Val.of_bool cb)->quiet_expr b=true->
 Total.total QE.ge Q(State f(if andb ca cb then yes else no)k e m)->
 Total.total QE.ge Q(State f(Sifthenelse(Eseqand a b tint)yes no)k e m).
Proof.
 intros Q f e m k a b yes no ca cb SA TA EA SB TB EB QB END.
 apply Control.if_start_total;destruct ca,cb;cbn[andb]in END.
 - eapply pure_seqand_true_total;[exact SA|exact EA|exact TA|exact QB|].
   eapply pure_paren_one_total;[exact SB|exact EB|exact TB|].
   eapply Control.if_value_total with(choice:=true);[reflexivity|exact END].
 - eapply pure_seqand_true_total;[exact SA|exact EA|exact TA|exact QB|].
   eapply pure_paren_zero_total;[exact SB|exact EB|exact TB|].
   eapply Control.if_value_total with(choice:=false);[reflexivity|exact END].
 - eapply pure_seqand_false_total;[exact SA|exact EA|exact TA|exact QB|].
   eapply Control.if_value_total with(choice:=false);[reflexivity|exact END].
 - eapply pure_seqand_false_total;[exact SA|exact EA|exact TA|exact QB|].
   eapply Control.if_value_total with(choice:=false);[reflexivity|exact END].
Qed.
Lemma initialize:forall original n,exists e ma m bn,
 do_alloc_variables QE.ge empty_env original decls=(e,ma)/\
 sem_bind_parameters QE.ge Control.quiet e ma(fn_params QS.f_renorm_factor)[Vsingle n]=Some m/\
 e!QS._n=Some(bn,tfloat)/\Mem.load Mfloat32 m bn 0=Some(Vsingle n)/\
 Locals original e m decls/\Frame original m.
Proof.
 intros original n;destruct(allocate_vars decls original ltac:(vm_compute;repeat constructor;simpl;intuition discriminate))as[e[ma[AL[L[F ALL]]]]].
 destruct(ALL QS._n tfloat ltac:(left;reflexivity))as[bn LOOK].
 assert(VA:Mem.valid_access ma Mfloat32 bn 0 Writable).
 { constructor;[|exists 0;lia].
   intros z Z;eapply Mem.perm_implies;[apply(loc_free _ _ _ _ L QS._n bn tfloat LOOK);change(0<=z<4);cbn[size_chunk]in Z;lia|constructor]. }
 destruct(Mem.valid_access_store ma Mfloat32 bn 0(Vsingle n)VA)as[m ST].
 assert(FRESH:~Mem.valid_block original bn)by(intro VB;exact(loc_fresh _ _ _ _ L bn VB QS._n tfloat LOOK)).
 exists e,ma,m,bn;split;[exact AL|];split.
 - apply sem_bind_parameters_complete;eapply bind_parameters_cons;[exact LOOK| |constructor].
   eapply assign_loc_value with(chunk:=Mfloat32);try reflexivity.
   unfold Mem.storev;rewrite Ptrofs.unsigned_zero,zle_true by(change(4<=18446744073709551616);lia);exact ST.
 - split;[exact LOOK|];split;[erewrite Mem.load_store_same by exact ST;reflexivity|];split.
   + eapply locals_store;eauto.
   + eapply frame_fresh_store;eauto.
Qed.
Lemma return_pure:forall original e m Q base a v res,
 Locals original e m decls->Frame original m->is_call_cont base->
 simple a=true->pure_rval QE.ge e m a=Some v->sem_cast v(typeof a)tfloat m=Some(Vsingle res)->
 (forall mf,Frame original mf->Total.total QE.ge Q(Returnstate(Vsingle res)base mf))->
 Total.total QE.ge Q(State QS.f_renorm_factor(Sreturn(Some a))base e m).
Proof.
 intros original e m Q base a v res L F BASE SI EV CAST END.
 destruct(free_locals_frame _ _ _ _ L F)as[mf[FREE FM]].
 eapply Control.return_pure_total with(v:=v)(res:=Vsingle res)(mf:=mf);try exact SI;try exact EV;try exact CAST;try exact FREE.
 assert(CB:call_cont base=base)by(destruct base;cbn in *;tauto).
 rewrite CB;apply END;exact FM.
Qed.
Lemma reciprocal_total:forall original e m bn n Q base,
 Locals original e m decls->Frame original m->e!QS._n=Some(bn,tfloat)->
 Mem.load Mfloat32 m bn 0=Some(Vsingle n)->is_call_cont base->
 (forall mf,Frame original mf->Total.total QE.ge Q(Returnstate(Vsingle(FarValue n))base mf))->
 Total.total QE.ge Q(State QS.f_renorm_factor far_ret base e m).
Proof.
 intros original e m bn n Q base L F LOOK LOAD BASE END.
 assert(RN:pure_rval QE.ge e m rn=Some(Vsingle n))by(unfold rn;eapply LocalMemory.read_scalar_local with(ch:=Mfloat32);try reflexivity;eauto).
 assert(PC:pure_call QE.ge e m sqrt_call(Internal QS.f_five_sqrtf)[Vsingle n]tfloat).
 { exists sqrt_rf,(Econs rn Enil),(Vptr 57%positive Ptrofs.zero),(Econs(Eval(Vsingle n)tfloat)Enil).
   repeat split;try reflexivity.
   - unfold sqrt_rf;cbn[pure_rval pure_lval];rewrite(loc_none _ _ _ _ L QS._five_sqrtf ltac:(vm_compute;intuition discriminate));reflexivity.
   - cbn[pure_args];rewrite RN;reflexivity.
   - eapply red_call with(tyargs:=[tfloat])(tyres:=tfloat)(cconv:=cc_default);try reflexivity;constructor;[reflexivity|constructor]. }
 unfold far_ret;apply Control.return_start_total.
 eapply DivCall.prefix_total with(fd:=Internal QS.f_five_sqrtf)(args:=[Vsingle n])(res:=SoftwareSqrt.Result n).
 - exact PC.
 - intros k K NEXT;apply SoftwareSqrt.helper_total;[exact K|].
   intros mf ACCESS LOAD BYTES;apply NEXT;constructor;[exact ACCESS|intros ch b ofs VA;apply LOAD;eapply access_valid;exact VA].
 - intros mf FM.
   destruct(free_locals_frame original e mf decls(locals_frame _ _ _ _ _ L FM)(frame_trans _ _ _ F FM))as[fin[FREE FF]].
   eapply Total.pure_prefix_total with(v:=Vfloat(Float.div(Float.of_bits(Int64.repr 4607182418800017408))(Float.of_single(SoftwareSqrt.Result n)))).
   + reflexivity.
   + reflexivity.
   + eapply Control.return_value_total with(res:=Vsingle(FarValue n))(mf:=fin).
     * reflexivity.
     * exact FREE.
     * assert(CB:call_cont base=base)by(destruct base;cbn in *;tauto).
       rewrite CB;apply END;exact FF.
Qed.
Theorem renorm_total:forall original n,exists res,forall Q base,is_call_cont base->
 (forall mf,Frame original mf->Total.total QE.ge Q(Returnstate(Vsingle res)base mf))->
 Total.total QE.ge Q(Callstate(Internal QS.f_renorm_factor)[Vsingle n]base original).
Proof.
 intros original n;exists(Result n);intros Q base BASE END.
 destruct(initialize original n)as[e[ma[m[bn[AL[BIND[LOOK[LOAD[L F]]]]]]]]].
 assert(RN:pure_rval QE.ge e m rn=Some(Vsingle n))by(unfold rn;eapply LocalMemory.read_scalar_local with(ch:=Mfloat32);try reflexivity;eauto).
 eapply Control.internal_function_total with(e:=e)(m1:=ma)(m2:=m).
 - vm_compute;repeat constructor;simpl;intuition discriminate.
 - exact AL.
 - exact BIND.
 - rewrite body_shape;eapply and_if_total.
   + reflexivity.
   + reflexivity.
   + apply test_lt;exact RN.
   + reflexivity.
   + reflexivity.
   + apply test_gt;exact RN.
   + reflexivity.
   + fold(near n);destruct(near n)eqn:NEAR.
     * unfold Result in END;rewrite NEAR in END;unfold near_ret.
       eapply return_pure with(v:=Vfloat(Float.mul half(Float.of_single(Float32.sub(Float32.of_int(Int.repr 3))n)))).
       -- exact L.
       -- exact F.
       -- exact BASE.
       -- reflexivity.
       -- unfold near_expr;rewrite binary with(va:=Vfloat half)(vb:=Vsingle(Float32.sub(Float32.of_int(Int.repr 3))n));try reflexivity.
          rewrite binary with(va:=Vint(Int.repr 3))(vb:=Vsingle n);try reflexivity;exact RN.
       -- reflexivity.
       -- exact END.
     * unfold Result in END;rewrite NEAR in END;unfold far_if;eapply and_if_total.
       -- reflexivity.
       -- reflexivity.
       -- apply test_lt;exact RN.
       -- reflexivity.
       -- reflexivity.
       -- apply test_gt;exact RN.
       -- reflexivity.
       -- fold(far n);destruct(far n)eqn:FAR;rewrite FAR in END.
          ++ eapply reciprocal_total;eauto.
          ++ unfold zero_ret;eapply return_pure;try exact L;try exact F;try exact BASE;try reflexivity;exact END.
Qed.
Print Assumptions renorm_total.
""")
