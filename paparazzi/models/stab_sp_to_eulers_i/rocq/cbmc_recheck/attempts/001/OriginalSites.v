From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib AST Values Ctypes Csyntax Csyntaxdefs.
From PidTiltAttitude Require Import Source.
From StabCbmcAttempt001 Require Import ObserverExpressions.
Import ListNotations.
Module Sites.
Module S:=PidTiltAttitude.Source.
Fixpoint expression_nodes(a:expr):list expr:=a::
 match a with
 |Evalof b _|Ederef b _|Eaddrof b _|Eunop _ b _|Ecast b _|Epostincr _ b _|Eparen b _ _|Efield b _ _=>expression_nodes b
 |Ebinop _ a b _|Eseqand a b _|Eseqor a b _|Eassign a b _|Eassignop _ a b _ _|Ecomma a b _=>expression_nodes a++expression_nodes b
 |Econdition a b c _=>expression_nodes a++expression_nodes b++expression_nodes c
 |Ecall a args _=>expression_nodes a++expression_list_nodes args
 |Ebuiltin _ _ args _=>expression_list_nodes args
 |_=>[]end
with expression_list_nodes(args:exprlist):list expr:=match args with Enil=>[]|Econs a rest=>expression_nodes a++expression_list_nodes rest end.
Fixpoint statement_expressions(st:statement):list expr:=
 match st with
 |Sdo a=>expression_nodes a
 |Ssequence a b=>statement_expressions a++statement_expressions b
 |Sifthenelse a b c=>expression_nodes a++statement_expressions b++statement_expressions c
 |Swhile a b=>expression_nodes a++statement_expressions b
 |Sdowhile a b=>statement_expressions b++expression_nodes a
 |Sfor a b c d=>statement_expressions a++expression_nodes b++statement_expressions c++statement_expressions d
 |Sreturn(Some a)=>expression_nodes a
 |Sswitch a _=>expression_nodes a
 |Slabel _ a=>statement_expressions a
 |_=>[]end.
Definition field_read_is(field:ident)(a:expr):bool:=match a with Evalof(Efield _ f _) _=>Pos.eqb f field|_=>false end.
Definition field_read_site(st:statement)(field:ident)(n:nat):option expr:=nth_error(filter(field_read_is field)(statement_expressions st))n.
Definition FieldSiteExists(st:statement)(field:ident)(n:nat):Prop:=exists a,field_read_site st field n=Some a.
Lemma field_site_actual st field n a:field_read_site st field n=Some a->In a(statement_expressions st)/\field_read_is field a=true.
Proof.
 intros HIT;unfold field_read_site in HIT;apply nth_error_In in HIT;apply filter_In in HIT;exact HIT.
Qed.
Definition outer_yes(st:statement):statement:=match st with Sifthenelse _ yes _=>yes|_=>Sskip end.
Definition outer_no(st:statement):statement:=match st with Sifthenelse _ _ no=>no|_=>Sskip end.
Definition entry_body:=fn_body S.f_stab_sp_to_eulers_i.
Definition euler_branch:=outer_yes entry_body.
Definition entry_else1:=outer_no entry_body.
Definition quat_branch:=outer_yes entry_else1.
Definition entry_else2:=outer_no entry_else1.
Definition ltp_format:=outer_yes entry_else2.
Definition ltp_integer_branch:=outer_yes ltp_format.
Definition ltp_float_branch:=outer_no ltp_format.
Definition euler_integer_branch:=outer_yes euler_branch.
Definition euler_float_branch:=outer_no euler_branch.
Definition quat_float_branch:=outer_no quat_branch.
Definition fallback_branch:=outer_no entry_else2.

(** These selectors are finite AST occurrences in the unchanged production
    definitions. Their runtime safety claims live in canonical Spec.v. *)
Definition ScalarSites:Prop:=
 FieldSiteExists(fn_body S.f_orientationGetEulers_i)S._status 0 /\
 FieldSiteExists(fn_body S.f_stab_sp_rotate_i)S._psi 0 /\
 FieldSiteExists(fn_body S.f_stab_sp_rotate_i)S._x 0 /\
 FieldSiteExists(fn_body S.f_stab_sp_rotate_i)S._y 0 /\
 FieldSiteExists entry_body S._type 0 /\
 FieldSiteExists entry_else1 S._type 0 /\
 FieldSiteExists entry_else1 S._type 1 /\
 FieldSiteExists entry_else2 S._type 0 /\
 FieldSiteExists ltp_format S._format 0.
Theorem original_scalar_sites:ScalarSites.
Proof. repeat split;unfold FieldSiteExists,field_read_site;eexists;reflexivity. Qed.
Definition AggregateSite:Prop:=FieldSiteExists ltp_integer_branch S._sp 0.
Theorem original_aggregate_site:AggregateSite.
Proof. unfold AggregateSite,FieldSiteExists,field_read_site;eexists;reflexivity. Qed.
Definition ColdSites:Prop:=
 FieldSiteExists(fn_body S.f_orientationGetEulers_f)S._status 0 /\
 FieldSiteExists(fn_body S.f_stab_sp_rotate_f)S._psi 0 /\
 FieldSiteExists(fn_body S.f_stab_sp_rotate_f)S._x 0 /\
 FieldSiteExists(fn_body S.f_stab_sp_rotate_f)S._y 0 /\
 FieldSiteExists euler_branch S._format 0 /\
 FieldSiteExists euler_integer_branch S._sp 0 /\
 FieldSiteExists euler_float_branch S._sp 0 /\
 FieldSiteExists quat_branch S._format 0 /\
 FieldSiteExists quat_float_branch S._sp 0 /\
 FieldSiteExists ltp_float_branch S._sp 0.
Theorem original_cold_sites:ColdSites.
Proof. repeat split;unfold FieldSiteExists,field_read_site;eexists;reflexivity. Qed.

Fixpoint expression_names(a:expr):list ident:=
 match a with
 |Evar id _=>[id]
 |Evalof b _|Ederef b _|Eaddrof b _|Eunop _ b _|Ecast b _|Epostincr _ b _|Eparen b _ _|Efield b _ _=>expression_names b
 |Ebinop _ a b _|Eseqand a b _|Eseqor a b _|Eassign a b _|Eassignop _ a b _ _|Ecomma a b _=>expression_names a++expression_names b
 |Econdition a b c _=>expression_names a++expression_names b++expression_names c
 |Ecall a args _=>expression_names a++expression_list_names args
 |Ebuiltin _ _ args _=>expression_list_names args
 |_=>[]end
with expression_list_names(args:exprlist):list ident:=match args with Enil=>[]|Econs a r=>expression_names a++expression_list_names r end.
Theorem original_lookup_only_global_names:
 expression_names(original_assertion_expr 7)=[H._pprz_itrig_sin;H._pprz_itrig_cos].
Proof. reflexivity. Qed.
End Sites.
Print Assumptions Sites.original_scalar_sites.
Print Assumptions Sites.original_cold_sites.
Print Assumptions Sites.original_lookup_only_global_names.
