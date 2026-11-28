
from pathlib import Path
p=Path("paparazzi/models/float_quat_normalize/rocq/support/Norm.v")
p.write_text(r"""From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Maps Integers Floats AST Values Memory Events Globalenvs Ctypes Cop Csyntax Csyntaxdefs Csem Cexec.
From PprzTrigRelationSupport Require Import Total PureEval.
From PprzTrigInitSupport Require Import Control.
From FiveStabEulerSupport Require Import CallPrefix.
From FiveQuatProof Require Import QuatMemory Locals SoftwareSqrt.
Import ListNotations.
Module QS:=FiveQuatNormalize.Source.
Module QE:=FiveQuatNormalize.Execution.
Definition square i:=Ebinop Omul(Evalof(field i)tfloat)(Evalof(field i)tfloat)tfloat.
Definition sumexpr:=Ebinop Oadd(Ebinop Oadd(Ebinop Oadd(square 0)(square 1)tfloat)(square 2)tfloat)(square 3)tfloat.
Definition sqrt_ty:=Tfunction[tfloat]tfloat cc_default.
Definition sqrt_rf:=Evalof(Evar QS._five_sqrtf sqrt_ty)sqrt_ty.
Definition sqrt_call:=Ecall sqrt_rf(Econs sumexpr Enil)tfloat.
Lemma norm_body:fn_body QS.f_float_quat_norm=Sreturn(Some sqrt_call).
Proof. reflexivity. Qed.
Lemma float_bin:forall e m op a c x y,
 typeof a=tfloat->typeof c=tfloat->
 pure_rval QE.ge e m a=Some(Vsingle x)->pure_rval QE.ge e m c=Some(Vsingle y)->
 pure_rval QE.ge e m(Ebinop op a c tfloat)=
 sem_binary_operation QE.ge op(Vsingle x)tfloat(Vsingle y)tfloat m.
Proof.
 intros;cbn[pure_rval];fold(pure_rval QE.ge e m);rewrite H1,H2,H,H0;reflexivity.
Qed.
Definition sumval a b c d:=Float32.add(Float32.add(Float32.add(Float32.mul a a)(Float32.mul b b))(Float32.mul c c))(Float32.mul d d).
Lemma sum_eval:forall e m bp b p a c d f,
 e!QS._q=Some(bp,qptr)->Mem.load Mint64 m bp 0=Some(Vptr b p)->base p+16<=Ptrofs.modulus->
 Mem.load Mfloat32 m b(offset p 0)=Some(Vsingle a)->
 Mem.load Mfloat32 m b(offset p 1)=Some(Vsingle c)->
 Mem.load Mfloat32 m b(offset p 2)=Some(Vsingle d)->
 Mem.load Mfloat32 m b(offset p 3)=Some(Vsingle f)->
 pure_rval QE.ge e m sumexpr=Some(Vsingle(sumval a c d f)).
Proof.
 intros e m bp b p a c d f LOOK PTR B A C D F.
 assert(R0:pure_rval QE.ge e m(Evalof(field 0)tfloat)=Some(Vsingle a))by(eapply field_read;eauto;lia).
 assert(R1:pure_rval QE.ge e m(Evalof(field 1)tfloat)=Some(Vsingle c))by(eapply field_read;eauto;lia).
 assert(R2:pure_rval QE.ge e m(Evalof(field 2)tfloat)=Some(Vsingle d))by(eapply field_read;eauto;lia).
 assert(R3:pure_rval QE.ge e m(Evalof(field 3)tfloat)=Some(Vsingle f))by(eapply field_read;eauto;lia).
 assert(S:forall i x,pure_rval QE.ge e m(Evalof(field i)tfloat)=Some(Vsingle x)->
  pure_rval QE.ge e m(square i)=Some(Vsingle(Float32.mul x x))).
 { intros;unfold square;rewrite float_bin with(x:=x)(y:=x);try reflexivity;assumption. }
 pose proof(S _ _ R0)as S0;pose proof(S _ _ R1)as S1;pose proof(S _ _ R2)as S2;pose proof(S _ _ R3)as S3.
 unfold sumexpr,sumval.
 rewrite float_bin with(x:=Float32.add(Float32.add(Float32.mul a a)(Float32.mul c c))(Float32.mul d d))(y:=Float32.mul f f);try reflexivity;auto.
 rewrite float_bin with(x:=Float32.add(Float32.mul a a)(Float32.mul c c))(y:=Float32.mul d d);try reflexivity;auto.
 rewrite float_bin with(x:=Float32.mul a a)(y:=Float32.mul c c);try reflexivity;auto.
Qed.
Lemma sqrt_function:forall original e m vars,Locals original e m vars->
 ~In QS._five_sqrtf(map fst vars)->
 pure_rval QE.ge e m sqrt_rf=Some(Vptr 55 Ptrofs.zero).
Proof.
 intros;unfold sqrt_rf;cbn[pure_rval pure_lval];rewrite(loc_none _ _ _ _ H _ H0).
 reflexivity.
Qed.
Theorem norm_total:forall original b p,QMemory original b p->
 exists res,forall Q base,is_call_cont base->
 (forall mf,Frame original mf->Total.total QE.ge Q(Returnstate(Vsingle res)base mf))->
 Total.total QE.ge Q(Callstate(Internal QS.f_float_quat_norm)[Vptr b p]base original).
Proof.
 intros original b p QM.
 destruct(q_read _ _ _ QM 0 ltac:(lia))as[a A].
 destruct(q_read _ _ _ QM 1 ltac:(lia))as[c C].
 destruct(q_read _ _ _ QM 2 ltac:(lia))as[d D].
 destruct(q_read _ _ _ QM 3 ltac:(lia))as[f F].
 exists(SoftwareSqrt.Result(sumval a c d f));intros Q base BASE END.
 destruct(allocate_locals false original b p)as[e[ma[m[bp[AL[BIND[LOOK[PTR[L FRAME]]]]]]]]].
 assert(LOAD:forall i x,Mem.load Mfloat32 original b(offset p i)=Some(Vsingle x)->
 Mem.load Mfloat32 m b(offset p i)=Some(Vsingle x)).
 { intros;rewrite(frame_load _ _ FRAME);[assumption|eapply Mem.load_valid_access;eauto]. }
 assert(SUM:pure_rval QE.ge e m sumexpr=Some(Vsingle(sumval a c d f))).
 { eapply sum_eval;eauto using q_bound. }
 eapply Control.internal_function_total with(e:=e)(m1:=ma)(m2:=m).
 - vm_compute;repeat constructor;simpl;intuition discriminate.
 - exact AL.
 - exact BIND.
 - rewrite norm_body;apply Control.return_start_total.
   eapply CallPrefix.pure_call_prefix_total.
   + unfold CallPrefix.pure_call,sqrt_call.
     exists sqrt_rf,(Econs sumexpr Enil),(Vptr 55 Ptrofs.zero),(Econs(Eval(Vsingle(sumval a c d f))tfloat)Enil).
     repeat split;try reflexivity.
     * apply sqrt_function with(original:=original)(vars:=decls false);auto;vm_compute;intuition discriminate.
     * cbn[CallPrefix.pure_args];rewrite SUM;reflexivity.
     * eapply red_call with(tyargs:=[tfloat])(tyres:=tfloat)(cc:=cc_default);try reflexivity.
       constructor;[reflexivity|constructor].
   + apply SoftwareSqrt.helper_total;[exact I|].
     intros mf ACCESS LOADS BYTES.
     assert(FM:Frame m mf).
     { constructor;[exact ACCESS|intros;apply LOADS;eapply access_valid;eauto]. }
     apply Control.return_to_caller_total.
     destruct(free_locals_frame original e mf(decls false)(locals_frame _ _ _ _ _ L FM)(frame_trans _ _ _ FRAME FM))as[fin[FREE FIN]].
     eapply Control.return_value_total;[reflexivity|exact FREE|].
     rewrite call_cont_is_call_cont by exact BASE.
     apply END;exact FIN.
Qed.
Print Assumptions norm_total.
""")
