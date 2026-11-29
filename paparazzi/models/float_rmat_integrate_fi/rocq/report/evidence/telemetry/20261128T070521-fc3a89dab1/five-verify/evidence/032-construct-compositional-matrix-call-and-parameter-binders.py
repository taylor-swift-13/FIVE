
from pathlib import Path
root=Path.cwd();d=root/'paparazzi/models/float_rmat_integrate_fi/rocq/support'
def adapt(s):return s.replace('FiveQuatIntegrate','FiveRmatIntegrate')
(d/'Rates.v').write_text(adapt((root/'paparazzi/models/float_quat_integrate_fi/rocq/support/Rates.v').read_text()))
# Generic block-local array location for both stack matrix objects.
s=r"""From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Maps Integers Floats AST Values Memory Events Ctypes Cop Csyntax Csyntaxdefs Csem Cexec.
From PprzTrigRelationSupport Require Import PureEval.
From FiveRmatIntegrateProof Require Import Memory Matrix Locals.
Import ListNotations. Local Open Scope Z_scope.
Module QS:=FiveRmatIntegrate.Source. Module QE:=FiveRmatIntegrate.Execution.
Definition local_field(id:ident):=Efield(Evalof(Evar id mtype)mtype)QS._m(tarray tfloat 9).
Definition local_array id:=Evalof(local_field id)(tarray tfloat 9).
Definition local_cell id i:=Ederef(Ebinop Oadd(local_array id)(index i)(tptr tfloat))tfloat.
Lemma local_array_value:forall e m id b,e!id=Some(b,mtype)->
 pure_rval QE.ge e m(local_array id)=Some(Vptr b Ptrofs.zero).
Proof. intros;cbn[local_array local_field pure_rval pure_lval];rewrite H;reflexivity. Qed.
Lemma local_cell_location:forall e m id b i,
 e!id=Some(b,mtype)->(i<9)%nat->
 pure_lval QE.ge e m(local_cell id i)=Some(b,Ptrofs.repr(4*Z.of_nat i),Full).
Proof.
 intros e m id b i LOOK I.
 unfold local_cell;cbn[pure_lval pure_rval];fold(pure_rval QE.ge e m).
 rewrite(local_array_value _ _ _ _ LOOK).
 destruct i as[|[|[|[|[|[|[|[|[|i]]]]]]]]];try lia;reflexivity.
Qed.
Lemma local_matrix_access:forall original e m vars id b,
 Locals original e m vars->e!id=Some(b,mtype)->
 forall i,(i<9)%nat->Mem.valid_access m Mfloat32 b(4*Z.of_nat i)Writable.
Proof.
 intros original e m vars id b L LOOK i I;constructor;[|exists(Z.of_nat i);reflexivity].
 intros z Z;eapply Mem.perm_implies;[eapply(loc_free _ _ _ _ L id b mtype LOOK);change(0<=z<36);cbn[size_chunk]in Z;lia|constructor].
Qed.
Lemma local_matrix_all_perm:forall original e m vars id b,
 Locals original e m vars->e!id=Some(b,mtype)->Mem.range_perm m b 0 36 Cur Freeable.
Proof. intros;eapply loc_free;eauto. Qed.
"""
(d/'LocalArray.v').write_text(s)
# Generate explicit parameter binders from the prior successful three-parameter initialization.
src=(root/'paparazzi/models/float_quat_integrate_fi/rocq/support/Init.v').read_text()
assign=src[src.index('Lemma assign_zero:'):src.index('Theorem initialize:')].replace('FiveQuatIntegrate','FiveRmatIntegrate')
header=r"""From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Maps Integers Floats AST Values Memory Events Ctypes Cop Csyntax Csyntaxdefs Csem Cexec.
From PprzTrigInitSupport Require Import Control.
From FiveRmatIntegrateProof Require Import Memory Matrix Rates Locals.
Import ListNotations. Local Open Scope Z_scope.
Module QS:=FiveRmatIntegrate.Source. Module QE:=FiveRmatIntegrate.Execution.
"""
result=header+assign
for label,func,ids,tys,lastval,lastty,lastch in [
 ('main','float_rmat_integrate_fi',['_rm','_omega','_dt'],['mptr','rptr','tfloat'],'Vsingle dt','tfloat','Mfloat32'),
 ('copy','five_memcpy36',['_dst','_src','_size'],['tptr tvoid','tptr tvoid','tulong'],'Vlong dt','tulong','Mint64')]:
 # Wrap each binder in a module so its ds and parameter types remain explicit.
 body=src[src.index('Theorem initialize:'):src.index('Print Assumptions initialize.')]
 body=body.replace('QMemory original qb qp->RMemory original wb wp->\n ','')
 body=body.replace(' exists e ma m sq sw,',' exists e ma m sq sw sd,')
 body=body.replace('float_quat_integrate_fi',func).replace('QS._q','QS.'+ids[0]).replace('QS._omega','QS.'+ids[1]).replace('QS._dt','QS.'+ids[2])
 body=body.replace('qptr','ty1').replace('rptr','ty2')
 body=body.replace('Vsingle dt',lastval).replace('tfloat','ty3').replace('Mfloat32',lastch)
 body=body.replace('Live original e sq sw qb qp wb wp m[QS.'+ids[2]+']/\\Frame original m.',
 r"""Locals original e m ds/\Frame original m/\
 (forall id ty,In(id,ty)ds->exists b,e!id=Some(b,ty))/\
 e!QS."""+ids[0]+r"""=Some(sq,ty1)/\e!QS."""+ids[1]+r"""=Some(sw,ty2)/\e!QS."""+ids[2]+r"""=Some(sd,ty3)/\
 Mem.load Mint64 m sq 0=Some(Vptr qb qp)/\
 Mem.load Mint64 m sw 0=Some(Vptr wb wp)/\
 Mem.load """+lastch+r""" m sd 0=Some("""+lastval+").")
 body=body.replace('dt QM RM.','dt.')
 a=body.index(' assert(HAS:');b=body.index(' assert(FRESH:',a);body=body[:a]+body[b:]
 a=body.index(' exists e,ma,m,sq,sw;');body=body[:a]+r"""
 exists e,ma,m,sq,sw,sd;split;[exact AL|];split;[exact BIND|].
 split;[exact LM|];split;[exact FM|];split;[exact ALL|].
 split;[exact LQ|];split;[exact LW|];split;[exact LD|];split.
 - erewrite Mem.load_store_other;[|exact SD|left;exact QD].
   erewrite Mem.load_store_other;[|exact SW|left;exact QW].
   erewrite Mem.load_store_same by exact SQ;reflexivity.
 - split.
   + erewrite Mem.load_store_other;[|exact SD|left;exact WD].
     erewrite Mem.load_store_same by exact SW;reflexivity.
   + erewrite Mem.load_store_same by exact SD;reflexivity.
Qed.
"""
 result+='\nModule '+label.capitalize()+'.\nDefinition ty1:=('+tys[0]+').\nDefinition ty2:=('+tys[1]+').\nDefinition ty3:='+lastty+'.\nDefinition ds:=fn_params QS.f_'+func+'++fn_vars QS.f_'+func+'.\n'+body+'\nEnd '+label.capitalize()+'.\n'
(d/'Bind.v').write_text(result)
# Composition: indexed initialization certificate and continuation-aware complete call.
s= (root/'paparazzi/models/float_rmat_comp/rocq/support/Body.v').read_text().replace('FiveRmatComp','FiveRmatIntegrate')
s=s.replace('Memory Matrix Locals State Init Expressions','Memory Matrix Locals CompState CompInit CompExpressions')
a=s.index('Inductive Plan:');b=s.index('Theorem entry_total:',a)
s=s[:a]+r"""Inductive Plan:list nat->statement->list nat->Prop:=
| pl_skip:forall done,Plan done Sskip done
| pl_assign:forall done i rhs,i<9->Formula rhs->Plan done(Sdo(Eassign(cell QS._m_a2c i)rhs tfloat))(i::done)
| pl_seq:forall before a mid b after,Plan before a mid->Plan mid b after->Plan before(Ssequence a b)after.
Theorem plan_total:forall before s after,Plan before s after->forall original e ob op ab ap bb bp m Q cont,
 Live original e ob op ab ap bb bp m before->
 (forall mf,Live original e ob op ab ap bb bp mf after->
 Total.total QE.ge Q(State QS.f_float_rmat_comp Sskip cont e mf))->
 Total.total QE.ge Q(State QS.f_float_rmat_comp s cont e m).
Proof.
 intros before s after P;induction P;intros original e ob op ab ap bb bp m Q cont L END.
 - apply END;exact L.
 - eapply assignment_total;eauto.
 - apply Control.sequence_total;eapply IHP1;[exact L|].
   intros mm LM;apply Control.skip_sequence_total;eapply IHP2;eauto.
Qed.
Ltac solve_formula:=repeat first[eapply form_bin;[cbn;tauto| |]|
"""+'|\n'.join('eapply form_matrix with(i:='+str(i)+');[cbn;auto 10|lia]'for i in range(9))+r"""].
Definition completed:list nat:=[8;7;6;5;4;3;2;1;0].
Lemma source_plan:Plan[](fn_body QS.f_float_rmat_comp)completed.
Proof.
 unfold QS.f_float_rmat_comp;cbn[fn_body];unfold completed.
"""+'\n'.join(' eapply pl_seq with(mid:=['+';'.join(str(x)for x in range(i,-1,-1))+']);[eapply pl_assign with(i:='+str(i)+');[lia|solve_formula]|].'for i in range(8))+r"""
 eapply pl_assign with(i:=8);[lia|solve_formula].
Qed.
Theorem comp_total:forall original ob op ab ap bb bp,
 base op+36<=Ptrofs.modulus->MMemory original ab ap->MMemory original bb bp->
 (forall i,i<9->Mem.valid_access original Mfloat32 ob(offset op i)Writable)->
 forall Q k,is_call_cont k->
 (forall mf,Outside original mf ob->MMemory mf ob op->
 (forall i,i<9->Mem.valid_access mf Mfloat32 ob(offset op i)Writable)->
 Total.total QE.ge Q(Returnstate Vundef k mf))->
 Total.total QE.ge Q(Callstate(Internal QS.f_float_rmat_comp)[Vptr ob op;Vptr ab ap;Vptr bb bp]k original).
Proof.
 intros original ob op ab ap bb bp BOUND AM BM WRITE Q k KC END.
 destruct(initialize original ob op ab ap bb bp BOUND AM BM WRITE)as[e[ma[m[AL[BIND[L FRAME]]]]]].
 eapply Control.internal_function_total with(e:=e)(m1:=ma)(m2:=m).
 - vm_compute;repeat constructor;simpl;intuition discriminate.
 - exact AL.
 - exact BIND.
 - eapply plan_total;[exact source_plan|exact L|].
   intros mm LM.
   destruct(free_environment QE.ge e mm(loc_sep _ _ _ _ (lv_locals LM))(loc_free _ _ _ _ (lv_locals LM)))as[mf[FREE[LOAD ACCESS]]].
   assert(NLOCAL:forall b,Mem.valid_block original b->forall id ty,e!id=Some(b,ty)->False).
   { intros;eapply loc_fresh;eauto using lv_locals. }
   eapply Control.skip_call_total;[exact KC|exact FREE|].
   apply END.
   + constructor;intros.
     * apply ACCESS;[eapply NLOCAL;eapply access_valid;exact H|eapply outside_access;[exact(lv_frame LM)|exact H]].
     * rewrite(LOAD ch b z(NLOCAL b(access_valid _ _ _ _ _ H0))).
       eapply outside_load;[exact(lv_frame LM)|exact H|exact H0].
   + constructor;[exact(lv_bound LM)|].
     intros i I;destruct(lv_done LM i ltac:(unfold completed;destruct i as[|[|[|[|[|[|[|[|[|i]]]]]]]]];cbn;try lia;auto 15))as[x LD];exists x.
     rewrite(LOAD Mfloat32 ob(offset op i)(NLOCAL ob(lv_old LM)));exact LD.
   + intros i I;apply ACCESS;[exact(NLOCAL ob(lv_old LM))|exact(lv_write LM i I)].
Qed.
Print Assumptions comp_total.
"""
s=s.replace('Require Import Memory Matrix Locals','Require Import Memory Matrix Locals') # source import free_environment
s=s.replace('From PprzTrigRelationSupport Require Import Total.','From PprzTrigRelationSupport Require Import Total.\nFrom FiveGuidanceEntry Require Import StackCleanup.')
(d/'CompBody.v').write_text(s)
print('Composition/copy allocation and local array support authored.')
