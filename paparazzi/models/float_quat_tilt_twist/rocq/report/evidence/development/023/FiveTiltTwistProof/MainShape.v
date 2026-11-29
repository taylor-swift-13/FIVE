From Stdlib Require Import List ZArith.
From compcert Require Import AST Values Ctypes Csyntax Csyntaxdefs.
From FiveTiltTwist Require Import Source.
Import ListNotations.
Module QS:=FiveTiltTwist.Source.
Fixpoint statements(s:statement):list expr:=match s with Sdo a=>[a]|Ssequence a b=>statements a++statements b|_=>[]end.
Definition acts:=Eval cbv[statements QS.f_float_quat_tilt_twist fn_body app]in statements(fn_body QS.f_float_quat_tilt_twist).
Definition act0:=Eval cbv[acts nth]in nth 0 acts(Eval Vundef tvoid).
Definition act1:=Eval cbv[acts nth]in nth 1 acts(Eval Vundef tvoid).
Definition act2:=Eval cbv[acts nth]in nth 2 acts(Eval Vundef tvoid).
Definition act3:=Eval cbv[acts nth]in nth 3 acts(Eval Vundef tvoid).
Definition act4:=Eval cbv[acts nth]in nth 4 acts(Eval Vundef tvoid).
Definition act5:=Eval cbv[acts nth]in nth 5 acts(Eval Vundef tvoid).
Definition act6:=Eval cbv[acts nth]in nth 6 acts(Eval Vundef tvoid).
Definition act7:=Eval cbv[acts nth]in nth 7 acts(Eval Vundef tvoid).
Definition act8:=Eval cbv[acts nth]in nth 8 acts(Eval Vundef tvoid).
Definition act9:=Eval cbv[acts nth]in nth 9 acts(Eval Vundef tvoid).
Definition act10:=Eval cbv[acts nth]in nth 10 acts(Eval Vundef tvoid).
Definition act11:=Eval cbv[acts nth]in nth 11 acts(Eval Vundef tvoid).
Definition act12:=Eval cbv[acts nth]in nth 12 acts(Eval Vundef tvoid).
Definition act13:=Eval cbv[acts nth]in nth 13 acts(Eval Vundef tvoid).
Lemma body_shape:fn_body QS.f_float_quat_tilt_twist=(Ssequence (Sdo(act0)) (Ssequence (Sdo(act1)) (Ssequence (Sdo(act2)) (Ssequence (Sdo(act3)) (Ssequence (Sdo(act4)) (Ssequence (Ssequence (Sdo(act5)) (Ssequence (Sdo(act6)) (Sdo(act7)))) (Ssequence (Sdo(act8)) (Ssequence (Sdo(act9)) (Ssequence (Sdo(act10)) (Ssequence (Sdo(act11)) (Ssequence (Sdo(act12)) (Sdo(act13))))))))))))).
Proof. reflexivity. Qed.
