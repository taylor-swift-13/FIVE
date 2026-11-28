From Stdlib Require Import List ZArith.
From compcert Require Import AST Integers Floats Values Ctypes Cop Csyntax Csyntaxdefs.
From FivePaparazziUpdateMedianFilterF Require Import Source.
Import ListNotations.
Open Scope Z_scope.
Definition FilterTy:=Tstruct Source._MedianFilterFloat noattr.
Definition FilterPtr:=Evalof(Evar Source._filter(tptr FilterTy))(tptr FilterTy).
Definition Field(id:ident)(ty:type):=Efield(Evalof(Ederef FilterPtr FilterTy)FilterTy)id ty.
Definition FieldValue(id:ident)(ty:type):=Evalof(Field id ty)ty.
Definition Size:=FieldValue Source._size tuchar.
Definition Index:=FieldValue Source._dataIndex tuchar.
Definition Raw:=FieldValue Source._data(tarray tfloat 13).
Definition Sort:=FieldValue Source._sortData(tarray tfloat 13).
Definition Local(id:ident)(ty:type):=Evalof(Evar id ty)ty.
Definition I:=Local Source._i tint.
Definition J:=Local Source._j tint.
Definition Temp:=Local Source._temp tfloat.
Definition Lit(n:Z):expr :=(Eval(Vint(Int.repr n))tint).
Definition At(a idx:expr):=Ederef(Ebinop Oadd a idx(tptr tfloat))tfloat.
Definition Read(a idx:expr):=Evalof(At a idx)tfloat.
Definition RawInsert:=Eassign(At Raw Index)(Local Source._new_data tfloat)tfloat.
Definition AdvanceIndex:=Eassign(Field Source._dataIndex tuchar)
 (Ebinop Omod(Ebinop Oadd Index(Lit 1)tint)Size tint)tuchar.
Definition OuterInit:=Sdo(Eassign(Evar Source._i tint)(Lit 1)tint).
Definition OuterTest:=Ebinop Olt I Size tint.
Definition OuterInc:=Sdo(Epostincr Incr(Evar Source._i tint)tint).
Definition TempSet:=Sdo(Eassign(Evar Source._temp tfloat)(Read Sort I)tfloat).
Definition JInit:=Sdo(Eassign(Evar Source._j tint)(Ebinop Osub I(Lit 1)tint)tint).
Definition InnerLeft:=Ebinop Oge J(Lit 0)tint.
Definition InnerRight:=Ebinop Olt Temp(Read Sort J)tint.
Definition InnerTest:=Eseqand InnerLeft InnerRight tint.
Definition Shift:=Sdo(Eassign(At Sort(Ebinop Oadd J(Lit 1)tint))(Read Sort J)tfloat).
Definition JDec:=Sdo(Eassign(Evar Source._j tint)(Ebinop Osub J(Lit 1)tint)tint).
Definition InnerBody:=Ssequence Shift JDec.
Definition InnerLoop:=Swhile InnerTest InnerBody.
Definition Insert:=Sdo(Eassign(At Sort(Ebinop Oadd J(Lit 1)tint))Temp tfloat).
Definition OuterBody:=Ssequence TempSet(Ssequence JInit(Ssequence InnerLoop Insert)).
Definition SortLoop:=Sfor OuterInit OuterTest OuterInc OuterBody.

Lemma source_sort_loop :
 (match fn_body Source.f_update_median_filter_f with
  |Ssequence _ (Ssequence _ (Ssequence _ (Ssequence loop _)))=>loop
  |_=>Sskip end)=SortLoop.
Proof. reflexivity. Qed.
Lemma source_raw_insert :
 (match fn_body Source.f_update_median_filter_f with
 |Ssequence(Sdo a)_=>a|_=>Lit 0 end)=RawInsert.
Proof. reflexivity. Qed.
Lemma source_advance_index :
 (match fn_body Source.f_update_median_filter_f with
 |Ssequence _ (Ssequence(Sdo a)_)=>a|_=>Lit 0 end)=AdvanceIndex.
Proof. reflexivity. Qed.
