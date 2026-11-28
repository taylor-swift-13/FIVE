from pathlib import Path
D=Path('paparazzi/models/float_rmat_of_quat/rocq/support')
header='''From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Errors Maps Integers Floats AST Values Memory Memdata Events Globalenvs Ctypes Cop Csyntax Csyntaxdefs Csem Cexec Smallstep.
From FiveGuidanceAllOrder Require Import PureDenotation AtomicDenotation CallfreeExecution.
From FiveRmatOfQuat Require Import Source Execution.
From FiveLowpassSupport Require Import Expressions.
Import ListNotations.
Local Open Scope Z_scope.
'''
s=header+'''
Fixpoint statements(s:statement):list expr:=match s with Sdo a=>[a]|Ssequence a b=>statements a++statements b|_=>[]end.
Definition acts:=Eval cbv [statements Source.f_float_rmat_of_quat fn_body] in statements(fn_body Source.f_float_rmat_of_quat).
'''
for i in range(20):s+=f'Definition act{i}:=Eval cbv [acts nth] in nth {i} acts (Eval Vundef tvoid).\n'
s+='''Lemma assign_float_any:forall ge e m l r b p rv x mf,
 typeof l=tfloat->pure_lval ge e m l=Some(b,p,Full)->pure_rval ge e m r=Some rv->
 sem_cast rv(typeof r)tfloat m=Some(Vsingle x)->Ptrofs.unsigned p+4<=Ptrofs.modulus->
 Mem.store Mfloat32 m b(Ptrofs.unsigned p)(Vsingle x)=Some mf->
 atomic_eval ge e m(Eassign l r tfloat)=Some(Vsingle x,mf).
Proof. intros;cbn[atomic_eval];rewrite H,dec_eq_true,H0,H1;unfold commit;rewrite H2.
 cbv[Cexec.do_assign_loc tfloat noattr access_mode type_is_volatile attr_of_type attr_volatile Mem.storev].
 rewrite zle_true by exact H3;rewrite H4;reflexivity. Qed.
'''
(D/'Base.v').write_text(s)
