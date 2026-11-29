From Stdlib Require Import List ZArith.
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
Definition Lit z:=(Eval(Vint(Int.repr z))tint).
Definition ZF:=(Eval(Vsingle Float32.zero)tfloat).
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
