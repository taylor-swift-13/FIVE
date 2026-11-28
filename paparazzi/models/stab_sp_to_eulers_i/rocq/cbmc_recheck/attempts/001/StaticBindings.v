From compcert Require Import AST Ctypes Csyntax Csyntaxdefs.
From StabCbmcProblem Require Import Spec.
From StabCbmcAttempt001 Require Import OriginalSites.
Module S:=PidTiltAttitude.Source.
Module H:=StabHarness.Source.

Theorem actual_ast_binding_001:OperationSite H.f_main 2 0.
Proof. first[reflexivity|eexists;reflexivity]. Qed.

Theorem actual_ast_binding_002:AssertionSite 1.
Proof. first[reflexivity|eexists;reflexivity]. Qed.

Theorem actual_ast_binding_003:OperationSite H.f_main 2 1.
Proof. first[reflexivity|eexists;reflexivity]. Qed.

Theorem actual_ast_binding_004:OperationSite H.f_main 3 0.
Proof. first[reflexivity|eexists;reflexivity]. Qed.

Theorem actual_ast_binding_005:AssertionSite 2.
Proof. first[reflexivity|eexists;reflexivity]. Qed.

Theorem actual_ast_binding_006:AssertionSite 3.
Proof. first[reflexivity|eexists;reflexivity]. Qed.

Theorem actual_ast_binding_007:AssertionSite 4.
Proof. first[reflexivity|eexists;reflexivity]. Qed.

Theorem actual_ast_binding_008:AssertionSite 5.
Proof. first[reflexivity|eexists;reflexivity]. Qed.

Theorem actual_ast_binding_009:AssertionSite 6.
Proof. first[reflexivity|eexists;reflexivity]. Qed.

Theorem actual_ast_binding_010:AssertionSite 7.
Proof. first[reflexivity|eexists;reflexivity]. Qed.

Theorem actual_ast_binding_011:AssertionSite 8.
Proof. first[reflexivity|eexists;reflexivity]. Qed.

Theorem actual_ast_binding_012:AssertionSite 9.
Proof. first[reflexivity|eexists;reflexivity]. Qed.

Theorem actual_ast_binding_013:Sites.FieldSiteExists(fn_body S.f_orientationGetEulers_f)S._status 0.
Proof. first[reflexivity|eexists;reflexivity]. Qed.

Theorem actual_ast_binding_014:Sites.FieldSiteExists (fn_body S.f_orientationGetEulers_i) S._status 0.
Proof. first[reflexivity|eexists;reflexivity]. Qed.

Theorem actual_ast_binding_015:OperationSite S.f_pprz_itrig_cos 0 0.
Proof. first[reflexivity|eexists;reflexivity]. Qed.

Theorem actual_ast_binding_016:OperationSite S.f_pprz_itrig_sin 4 0.
Proof. first[reflexivity|eexists;reflexivity]. Qed.

Theorem actual_ast_binding_017:OperationSite S.f_pprz_itrig_sin 5 0.
Proof. first[reflexivity|eexists;reflexivity]. Qed.

Theorem actual_ast_binding_018:OperationSite S.f_pprz_itrig_sin 1 0.
Proof. first[reflexivity|eexists;reflexivity]. Qed.

Theorem actual_ast_binding_019:OperationSite S.f_pprz_itrig_sin 1 1.
Proof. first[reflexivity|eexists;reflexivity]. Qed.

Theorem actual_ast_binding_020:OperationSite S.f_pprz_itrig_sin 8 0.
Proof. first[reflexivity|eexists;reflexivity]. Qed.

Theorem actual_ast_binding_021:OperationSite S.f_pprz_itrig_sin 6 0.
Proof. first[reflexivity|eexists;reflexivity]. Qed.

Theorem actual_ast_binding_022:OperationSite S.f_pprz_itrig_sin 8 1.
Proof. first[reflexivity|eexists;reflexivity]. Qed.

Theorem actual_ast_binding_023:OperationSite S.f_pprz_itrig_sin 7 0.
Proof. first[reflexivity|eexists;reflexivity]. Qed.

Theorem actual_ast_binding_024:Sites.FieldSiteExists(fn_body S.f_stab_sp_rotate_f)S._psi 0.
Proof. first[reflexivity|eexists;reflexivity]. Qed.

Theorem actual_ast_binding_025:Sites.FieldSiteExists(fn_body S.f_stab_sp_rotate_f)S._x 0.
Proof. first[reflexivity|eexists;reflexivity]. Qed.

Theorem actual_ast_binding_026:Sites.FieldSiteExists(fn_body S.f_stab_sp_rotate_f)S._y 0.
Proof. first[reflexivity|eexists;reflexivity]. Qed.

Theorem actual_ast_binding_027:Sites.FieldSiteExists (fn_body S.f_stab_sp_rotate_i) S._psi 0.
Proof. first[reflexivity|eexists;reflexivity]. Qed.

Theorem actual_ast_binding_028:OperationSite S.f_stab_sp_rotate_i 3 0.
Proof. first[reflexivity|eexists;reflexivity]. Qed.

Theorem actual_ast_binding_029:Sites.FieldSiteExists (fn_body S.f_stab_sp_rotate_i) S._x 0.
Proof. first[reflexivity|eexists;reflexivity]. Qed.

Theorem actual_ast_binding_030:OperationSite S.f_stab_sp_rotate_i 2 0.
Proof. first[reflexivity|eexists;reflexivity]. Qed.

Theorem actual_ast_binding_031:Sites.FieldSiteExists (fn_body S.f_stab_sp_rotate_i) S._y 0.
Proof. first[reflexivity|eexists;reflexivity]. Qed.

Theorem actual_ast_binding_032:OperationSite S.f_stab_sp_rotate_i 2 1.
Proof. first[reflexivity|eexists;reflexivity]. Qed.

Theorem actual_ast_binding_033:OperationSite S.f_stab_sp_rotate_i 0 0.
Proof. first[reflexivity|eexists;reflexivity]. Qed.

Theorem actual_ast_binding_034:OperationSite S.f_stab_sp_rotate_i 2 2.
Proof. first[reflexivity|eexists;reflexivity]. Qed.

Theorem actual_ast_binding_035:OperationSite S.f_stab_sp_rotate_i 2 3.
Proof. first[reflexivity|eexists;reflexivity]. Qed.

Theorem actual_ast_binding_036:OperationSite S.f_stab_sp_rotate_i 0 1.
Proof. first[reflexivity|eexists;reflexivity]. Qed.

Theorem actual_ast_binding_037:OperationSite S.f_stab_sp_rotate_i 3 1.
Proof. first[reflexivity|eexists;reflexivity]. Qed.

Theorem actual_ast_binding_038:Sites.FieldSiteExists Sites.entry_body S._type 0.
Proof. first[reflexivity|eexists;reflexivity]. Qed.

Theorem actual_ast_binding_039:Sites.FieldSiteExists Sites.euler_branch S._format 0.
Proof. first[reflexivity|eexists;reflexivity]. Qed.

Theorem actual_ast_binding_040:Sites.FieldSiteExists Sites.euler_integer_branch S._sp 0.
Proof. first[reflexivity|eexists;reflexivity]. Qed.

Theorem actual_ast_binding_041:Sites.FieldSiteExists Sites.euler_float_branch S._sp 0.
Proof. first[reflexivity|eexists;reflexivity]. Qed.

Theorem actual_ast_binding_042:Sites.FieldSiteExists Sites.entry_else1 S._type 0.
Proof. first[reflexivity|eexists;reflexivity]. Qed.

Theorem actual_ast_binding_043:Sites.FieldSiteExists Sites.entry_else1 S._type 1.
Proof. first[reflexivity|eexists;reflexivity]. Qed.

Theorem actual_ast_binding_044:Sites.FieldSiteExists Sites.quat_branch S._format 0.
Proof. first[reflexivity|eexists;reflexivity]. Qed.

Theorem actual_ast_binding_045:Sites.FieldSiteExists Sites.quat_float_branch S._sp 0.
Proof. first[reflexivity|eexists;reflexivity]. Qed.

Theorem actual_ast_binding_046:Sites.FieldSiteExists Sites.entry_else2 S._type 0.
Proof. first[reflexivity|eexists;reflexivity]. Qed.

Theorem actual_ast_binding_047:Sites.FieldSiteExists Sites.ltp_format S._format 0.
Proof. first[reflexivity|eexists;reflexivity]. Qed.

Theorem actual_ast_binding_048:Sites.AggregateSite.
Proof. first[reflexivity|eexists;reflexivity]. Qed.

Theorem actual_ast_binding_049:Sites.FieldSiteExists Sites.ltp_float_branch S._sp 0.
Proof. first[reflexivity|eexists;reflexivity]. Qed.

Print Assumptions actual_ast_binding_049.
