
from pathlib import Path
import re
d=Path('paparazzi/models/float_quat_of_rmat/rocq/support')
(d/'Calls.v').write_text(r"""From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Maps Integers Floats AST Values Memory Events Globalenvs Ctypes Cop Csyntax Csyntaxdefs Csem Cexec Cstrategy.
From PprzTrigRelationSupport Require Import Total PureEval.
From PprzTrigInitSupport Require Import Control.
From FiveStabEulerSupport Require Import CallPrefix.
From FiveQuatOfRmatProof Require Import QuatMemory Matrix Locals Live Expressions Slots CallAssign SoftwareSqrt.
Import ListNotations. Local Open Scope Z_scope.
Module QS:=FiveQuatOfRmat.Source.
Module QE:=FiveQuatOfRmat.Execution.
Definition sqrt_ty:=Tfunction[tfloat]tfloat cc_default.
Definition sqrt_rf:=Evalof(Evar QS._five_sqrtf sqrt_ty)sqrt_ty.
Definition sqrt_call a:=Ecall sqrt_rf(Econs a Enil)tfloat.
Lemma sqrt_pure_call:forall original e sq sw qb qp wb wp m ready a ty,
 Live original e sq sw qb qp wb wp m ready->RHS ready a ty->
 exists x,CallPrefix.pure_call QE.ge e m(sqrt_call a)(Internal QS.f_five_sqrtf)[Vsingle x]tfloat.
Proof.
 intros original e sq sw qb qp wb wp m ready a ty L R.
 destruct(rhs_eval _ _ _ _ _ _ _ _ _ _ _ _ L R)as[v[SV RV]].
 destruct(scalar_cast _ _ SV)as[x CAST];exists x.
 assert(NONE:e!QS._five_sqrtf=None).
 { apply(loc_none _ _ _ _ (lv_locals L));vm_compute;intuition discriminate. }
 exists sqrt_rf,(Econs a Enil),(Vptr 57%positive Ptrofs.zero),(Econs(Eval v ty)Enil).
 split;[reflexivity|];split;[reflexivity|];split.
 - cbn[CallPrefix.simple_args];rewrite(rhs_simple _ _ _ R);reflexivity.
 - split.
   + unfold sqrt_rf;cbn[pure_rval pure_lval];rewrite NONE;reflexivity.
   + split.
     * cbn[CallPrefix.pure_args];rewrite RV,(rhs_type _ _ _ R);reflexivity.
     * eapply red_call with(tyargs:=[tfloat])(tyres:=tfloat)(cconv:=cc_default);try reflexivity.
       constructor;[apply CAST|constructor].
Qed.
Theorem sqrt_assignment_total:forall original e sq sw qb qp wb wp m ready id a ty Q k,
 Live original e sq sw qb qp wb wp m ready->In id scalars->RHS ready a ty->
 (forall mf,Live original e sq sw qb qp wb wp mf(id::ready)->
 Total.total QE.ge Q(State QS.f_float_quat_of_rmat Sskip k e mf))->
 Total.total QE.ge Q(State QS.f_float_quat_of_rmat(Sdo(Eassign(Evar id tfloat)(sqrt_call a)tfloat))k e m).
Proof.
 intros original e sq sw qb qp wb wp m ready id a ty Q k L IN R END.
 destruct(lv_has L id IN)as[bn LOOK].
 destruct(sqrt_pure_call _ _ _ _ _ _ _ _ _ _ _ _ L R)as[x PC].
 apply Control.do_total.
 eapply CallAssign.assignment_call_prefix_total with(Slot:=local_slot id bn)(b:=bn)(p:=Ptrofs.zero)
 (fd:=Internal QS.f_five_sqrtf)(args:=[Vsingle x])(res:=SoftwareSqrt.Result x).
 - eapply local_slot_data;eauto.
 - intros;eapply local_slot_lred;eauto.
 - intros;eapply local_slot_rred;eauto.
 - exists(Evar id tfloat),(sqrt_call a);split;[reflexivity|];split;[left;reflexivity|exact PC].
 - rewrite Ptrofs.unsigned_zero;change(4<=18446744073709551616);lia.
 - intros base BASE NEXT;apply SoftwareSqrt.helper_total;[exact BASE|].
   intros mf ACCESS LOADS BYTES;apply NEXT;constructor;[exact ACCESS|].
   intros ch b ofs VA;apply LOADS;eapply access_valid;exact VA.
 - intros mf FR;pose proof(live_frame _ _ _ _ _ _ _ _ _ _ _ L FR)as LF.
   destruct(Mem.valid_access_store mf Mfloat32 bn 0(Vsingle(SoftwareSqrt.Result x))
   (local_access original e mf ds id bn tfloat Mfloat32(lv_locals LF)LOOK eq_refl))as[ms ST].
   exists ms;split;[rewrite Ptrofs.unsigned_zero;exact ST|].
   apply END;eapply live_local_store;eauto.
Qed.
Print Assumptions sqrt_assignment_total.
""")
src=(d.parent.parent/'align/model/Source.v').read_text();part=src.split('Definition f_float_quat_of_rmat :=')[1].split('fn_body :=')[1].split('|}.')[0]
tokens=re.findall(r'\(|\)|[^\s()]+',part);pos=0
def parse():
 global pos
 a=tokens[pos];pos+=1
 if a!='(':return a
 out=[]
 while tokens[pos]!=')':out.append(parse())
 pos+=1;return out
def show(x):return '('+' '.join(map(show,x))+')'if isinstance(x,list)else x
def flatten(t):return flatten(t[1])+flatten(t[2])if t[0]=='Ssequence'else[t]
tree=parse();assert tree[0]=='Ssequence'
trace=tree[1];node=tree[2];conditions=[];branches=[]
for _ in range(3):
 assert node[0]=='Sifthenelse';conditions.append(node[1]);branches.append(flatten(node[2]));node=node[3]
branches.append(flatten(node));assert all(len(b)==6 for b in branches)
s=r"""From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Maps Integers Floats AST Values Memory Events Ctypes Cop Csyntax Csyntaxdefs Csem Cexec.
From FiveQuatOfRmatProof Require Import QuatMemory Matrix Live Expressions Calls.
Import ListNotations. Local Open Scope nat_scope.
Module QS:=FiveQuatOfRmat.Source.
Module QE:=FiveQuatOfRmat.Execution.
Definition two_id(i:nat):ident:=match i with 0=>QS._two_qi|1=>QS._two_qx|2=>QS._two_qy|_=>QS._two_qz end.
Definition four_id(i:nat):ident:=match i with 0=>QS._four_qi|1=>QS._four_qx|2=>QS._four_qy|_=>QS._four_qz end.
Definition branch_ready k:=[four_id k;two_id k;QS._tr].
"""
s+='Definition trace_rhs:expr:='+show(trace[1][2])+'.\n'
s+='Definition sqrt_arg(k:nat):expr:=match k with\n'
for k,b in enumerate(branches):s+=('|'+str(k)if k<3 else'|_')+'=>'+show(b[0][1][2][2][1])+'\n'
s+='end.\n'
s+='Definition output_rhs(k i:nat):expr:=match k with\n'
for k,b in enumerate(branches):
 s+=('|'+str(k)if k<3 else'|_')+'=>match i with\n'
 for i,st in enumerate(b[2:]):s+=('|'+str(i)if i<3 else'|_')+'=>'+show(st[1][2])+'\n'
 s+='end\n'
s+='end.\n'
for j,cond in enumerate(conditions):s+=f'Definition cond{j}:expr:='+show(cond)+'.\n'
s+=r"""Definition trace_stmt:=Sdo(Eassign(Evar QS._tr tfloat)trace_rhs tfloat).
Definition root_stmt k:=Sdo(Eassign(Evar(two_id k)tfloat)(sqrt_call(sqrt_arg k))tfloat).
Definition factor_rhs k:=Ebinop Omul(Eval(Vfloat(Float.of_bits(Int64.repr 4611686018427387904)))tdouble)(read_local(two_id k))tdouble.
Definition factor_stmt k:=Sdo(Eassign(Evar(four_id k)tfloat)(factor_rhs k)tfloat).
Definition output_stmt k i:=Sdo(Eassign(field i)(output_rhs k i)tfloat).
Definition outputs k:=Ssequence(output_stmt k 0)(Ssequence(output_stmt k 1)(Ssequence(output_stmt k 2)(output_stmt k 3))).
Definition branch k:=Ssequence(root_stmt k)(Ssequence(factor_stmt k)(outputs k)).
Definition body:=Ssequence trace_stmt(Sifthenelse cond0(branch 0)(Sifthenelse cond1(branch 1)(Sifthenelse cond2(branch 2)(branch 3)))).
Lemma body_shape:fn_body QS.f_float_quat_of_rmat=body.
Proof. reflexivity. Qed.
Ltac solve_formula :=
 repeat first[
 apply form_local;cbn[branch_ready two_id four_id In];auto 20|
 apply(form_matrix 0 ltac:(lia))|
 apply(form_matrix 1 ltac:(lia))|
 apply(form_matrix 2 ltac:(lia))|
 apply(form_matrix 3 ltac:(lia))|
 apply(form_matrix 4 ltac:(lia))|
 apply(form_matrix 5 ltac:(lia))|
 apply(form_matrix 6 ltac:(lia))|
 apply(form_matrix 7 ltac:(lia))|
 apply(form_matrix 8 ltac:(lia))|
 apply form_add_one|
 eapply form_bin;[cbn;tauto| |]].
Lemma trace_formula:Formula[]trace_rhs.
Proof. unfold trace_rhs;solve_formula. Qed.
Lemma sqrt_formula:forall k,(k<4)->RHS[QS._tr](sqrt_arg k)(typeof(sqrt_arg k)).
Proof.
 intros k K;destruct k as[|[|[|[|k]]]];try lia;unfold sqrt_arg;cbn[typeof].
 all:first[eapply rhs_mixed;[cbn;tauto|solve_formula]|apply rhs_float;solve_formula].
Qed.
Lemma output_formula:forall k i,(k<4)->(i<4)->RHS(branch_ready k)(output_rhs k i)(typeof(output_rhs k i)).
Proof.
 intros k i K I;destruct k as[|[|[|[|k]]]];try lia;destruct i as[|[|[|[|i]]]];try lia;unfold output_rhs;cbn[typeof].
 all:first[eapply rhs_mixed;[cbn;tauto|solve_formula]|apply rhs_float;solve_formula].
Qed.
Lemma two_scalar:forall k,In(two_id k)scalars.
Proof. intros k;destruct k as[|[|[|k]]];vm_compute;auto 30. Qed.
Lemma four_scalar:forall k,In(four_id k)scalars.
Proof. intros k;destruct k as[|[|[|k]]];vm_compute;auto 30. Qed.
"""
for id in sorted(set(re.findall(r'(?<![\w.])_[A-Za-z][A-Za-z_0-9]*',s)),key=len,reverse=True):s=re.sub(r'(?<![\w.])'+re.escape(id)+r'(?!\w)','QS.'+id,s)
(d/'Syntax.v').write_text(s)
