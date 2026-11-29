from pathlib import Path
d=Path('paparazzi/models/variance_f/rocq/support')
p=d/'Memory.v';s=p.read_text().replace('Record Frame(old m:mem):Prop:={','Record Frame(old m:mem):Prop:={\n fr_valid:forall b,Mem.valid_block old b->Mem.valid_block m b;')
s=s.replace('intros old m ch b z v mf F NEW ST;constructor.\n - intros;eapply Mem.store_valid_access_1','intros old m ch b z v mf F NEW ST;constructor.\n - intros;eapply Mem.store_valid_block_1;[exact ST|eapply fr_valid;eauto].\n - intros;eapply Mem.store_valid_access_1')
s=s.replace('   + constructor.\n     * intros ch b z p VA;','   + constructor.\n     * intros b VB;pose proof(allocation_valid_block QE.ge ds empty_env old b VB)as A;rewrite AL in A;exact A.\n     * intros ch b z p VA;')
s=s.replace('apply PTree.ext;','apply PTree.extensionality;')
s+=r'''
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
'''
s=s.replace('From FiveVariance Require Import Source Execution.','From FiveVariance Require Import Source Execution.\nFrom FiveGuidanceAllOrder Require Import PureDenotation.')
p.write_text(s)
(d/'Syntax.v').write_text(r'''From Stdlib Require Import List ZArith.
From compcert Require Import Coqlib Maps Integers Floats AST Values Ctypes Cop Csyntax Csyntaxdefs.
From FiveVariance Require Import Source Execution.
From FiveVarianceProof Require Import Domain Memory.
Import ListNotations. Local Open Scope Z_scope.
Module QS:=FiveVariance.Source. Module QE:=FiveVariance.Execution.
Definition F:=QS.f_covariance_f.
Definition W:=QS.f_variance_f.
Definition DS:=fn_params F++fn_vars F.
Definition WS:=fn_params W++fn_vars W.
Definition Ptr:=tptr tfloat.
Definition Local id ty:=Evalof(Evar id ty)ty.
Definition NN:=Local QS._n_elements tuint.
Definition II:=Local QS._i tuint.
Definition Sum id:=Local id tfloat.
Definition Lit z:=Eval(Vint(Int.repr z))tint.
Definition ZF:=Eval(Vsingle Float32.zero)tfloat.
Definition Test0:=Ebinop Oeq NN(Lit 0)tint.
Definition InitSum id:=Sdo(Eassign(Evar id tfloat)ZF tfloat).
Definition InitI:=Sdo(Eassign(Evar QS._i tuint)(Lit 0)tuint).
Definition Test:=Ebinop Olt II NN tint.
Definition Inc:=Sdo(Epostincr Incr(Evar QS._i tuint)tuint).
Definition Read id:=Evalof(Ederef(Ebinop Oadd(Local id Ptr)II Ptr)tfloat)tfloat.
Definition AX:=Sdo(Eassignop Oadd(Evar QS._sumX tfloat)(Read QS._arr1)tfloat tfloat).
Definition AY:=Sdo(Eassignop Oadd(Evar QS._sumY tfloat)(Read QS._arr2)tfloat tfloat).
Definition AXY:=Sdo(Eassignop Oadd(Evar QS._sumXY tfloat)(Ebinop Omul(Read QS._arr1)(Read QS._arr2)tfloat)tfloat tfloat).
Definition LoopBody:=Ssequence AX(Ssequence AY AXY).
Definition Loop:=Sfor InitI Test Inc LoopBody.
Definition Ret:=Ebinop Osub(Ebinop Odiv(Sum QS._sumXY)NN tfloat)
 (Ebinop Odiv(Ebinop Omul(Sum QS._sumX)(Sum QS._sumY)tfloat)(Ebinop Omul NN NN tuint)tfloat)tfloat.
Definition CallTy:=Tfunction[Ptr;Ptr;tuint]tfloat cc_default.
Definition Call:=Ecall(Evalof(Evar QS._covariance_f CallTy)CallTy)
 (Econs(Local QS._array Ptr)(Econs(Local QS._array Ptr)(Econs NN Enil)))tfloat.
Lemma body_shape:fn_body F=
 Ssequence(Sifthenelse Test0(Sreturn(Some ZF))Sskip)
 (Ssequence(InitSum QS._sumX)(Ssequence(InitSum QS._sumY)(Ssequence(InitSum QS._sumXY)(Ssequence Loop(Sreturn(Some Ret)))))).
Proof. reflexivity. Qed.
Lemma wrapper_shape:fn_body W=Sreturn(Some Call).
Proof. reflexivity. Qed.
Definition Params b p:list Arg:=[(QS._arr1,Ptr,Mint64,Vptr b p);(QS._arr2,Ptr,Mint64,Vptr b p);(QS._n_elements,tuint,Mint32,Vint(Int.repr N))].
Definition WParams b p:list Arg:=[(QS._array,Ptr,Mint64,Vptr b p);(QS._n_elements,tuint,Mint32,Vint(Int.repr N))].
Definition base_rho b p:=PTree.set QS._sumXY(Vsingle Float32.zero)
 (PTree.set QS._sumY(Vsingle Float32.zero)(PTree.set QS._sumX(Vsingle Float32.zero)(arho(Params b p)(PTree.empty val)))).
Definition rho b p i:=PTree.set QS._i(Vint(Int.repr i))(base_rho b p).
Definition sums:=[QS._sumX;QS._sumY;QS._sumXY].
Lemma args_shape:avars(Params 1%positive Ptrofs.zero)=fn_params F.
Proof. reflexivity. Qed.
Lemma wargs_shape:avars(WParams 1%positive Ptrofs.zero)=fn_params W.
Proof. reflexivity. Qed.
''')
print('Memory frames now preserve block validity, bytes, permissions and values; actual statement shape authored.')
