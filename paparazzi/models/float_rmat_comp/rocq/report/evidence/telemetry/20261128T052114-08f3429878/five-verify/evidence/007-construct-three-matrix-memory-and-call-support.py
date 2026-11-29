
from pathlib import Path
import re
root=Path.cwd();c=root/'paparazzi/models/float_rmat_comp';d=c/'rocq/support';d.mkdir()
ref=root/'paparazzi/models/float_rmat_reorthogonalize/rocq/support'
def adapt(s):return s.replace('float_rmat_reorthogonalize','float_rmat_comp').replace('FiveRmatReorth','FiveRmatComp')
for fn in ['Memory.v','Locals.v','Atomic.v','build.py','checker.py']:(d/fn).write_text(adapt((ref/fn).read_text()))
s=adapt((ref/'Matrix.v').read_text()).replace('Definition mread:=','Section POINTER.\nVariable id:ident.\nDefinition mread:=').replace('QS._rm','id')
a=s.index('Definition index(');b=s.index('Definition cell',a)
s=s[:a]+'Definition index(i:nat):=Eval(Vint(Int.repr(Z.of_nat i)))tint.\n'+s[b:]
s+='\nEnd POINTER.\n';(d/'Matrix.v').write_text(s)
(d/'State.v').write_text(r"""From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Maps Integers Floats AST Values Memory Events Ctypes Cop Csyntax Csem Cexec.
From FiveRmatCompProof Require Import Memory Matrix Locals.
Import ListNotations. Local Open Scope Z_scope.
Module QS:=FiveRmatComp.Source. Module QE:=FiveRmatComp.Execution.
Definition ds:=fn_params QS.f_float_rmat_comp++fn_vars QS.f_float_rmat_comp.
Definition bindings(ob:block)(op:ptrofs)(ab:block)(ap:ptrofs)(bb:block)(bp:ptrofs):list(ident*block*ptrofs):=
 [(QS._m_a2c,ob,op);(QS._m_a2b,ab,ap);(QS._m_b2c,bb,bp)].
Record Live(original:mem)(e:env)(ob:block)(op:ptrofs)(ab:block)(ap:ptrofs)(bb:block)(bp:ptrofs)(m:mem):Prop:={
 lv_locals:Locals original e m ds;
 lv_repr:forall id b p,In(id,b,p)(bindings ob op ab ap bb bp)->
 exists slot,e!id=Some(slot,mptr)/\Mem.load Mint64 m slot 0=Some(Vptr b p);
 lv_om:MMemory m ob op;
 lv_am:MMemory m ab ap;
 lv_bm:MMemory m bb bp;
 lv_write:forall i,(i<9)%nat->Mem.valid_access m Mfloat32 ob(offset op i)Writable;
 lv_old:Mem.valid_block original ob
}.
Arguments lv_locals {original e ob op ab ap bb bp m}.
Arguments lv_repr {original e ob op ab ap bb bp m}.
Arguments lv_om {original e ob op ab ap bb bp m}.
Arguments lv_am {original e ob op ab ap bb bp m}.
Arguments lv_bm {original e ob op ab ap bb bp m}.
Arguments lv_write {original e ob op ab ap bb bp m}.
Arguments lv_old {original e ob op ab ap bb bp m}.
Lemma local_access:forall original e m id b ty ch,
 Locals original e m ds->e!id=Some(b,ty)->sizeof QE.ge ty=size_chunk ch->
 Mem.valid_access m ch b 0 Writable.
Proof.
 intros original e m id b ty ch L LOOK SIZE;constructor;[|exists 0;lia].
 intros z Z;eapply Mem.perm_implies;[eapply(loc_free _ _ _ _ L id b ty LOOK);rewrite SIZE;exact Z|constructor].
Qed.
Lemma live_output_store:forall original e ob op ab ap bb bp m mf i x,
 Live original e ob op ab ap bb bp m->(i<9)%nat->
 Mem.store Mfloat32 m ob(offset op i)(Vsingle x)=Some mf->
 Live original e ob op ab ap bb bp mf.
Proof.
 intros original e ob op ab ap bb bp m mf i x L I ST.
 constructor.
 - eapply locals_store;eauto using lv_locals.
 - intros id b p IN;destruct(lv_repr L id b p IN)as[slot[LOOK LOAD]];exists slot;split;[exact LOOK|].
   erewrite Mem.load_store_other;[exact LOAD|exact ST|left].
   intro EQ;subst slot;exact(loc_fresh _ _ _ _ (lv_locals L)ob(lv_old L)id mptr LOOK).
 - eapply m_any_single_store;[exact(lv_om L)|exact(lv_write L i I)|exact ST].
 - eapply m_any_single_store;[exact(lv_am L)|exact(lv_write L i I)|exact ST].
 - eapply m_any_single_store;[exact(lv_bm L)|exact(lv_write L i I)|exact ST].
 - intros;eapply Mem.store_valid_access_1;[exact ST|eapply lv_write;eauto].
 - exact(lv_old L).
Qed.
Lemma live_matrix:forall original e ob op ab ap bb bp m id b p,
 Live original e ob op ab ap bb bp m->In(id,b,p)(bindings ob op ab ap bb bp)->MMemory m b p.
Proof.
 intros original e ob op ab ap bb bp m id b p L IN.
 destruct IN as[EQ|[EQ|[EQ|BAD]]];try contradiction;inversion EQ;subst;eauto using lv_om,lv_am,lv_bm.
Qed.
""")
# Adapt the already checked three-pointer allocation/binding construction.
s=(root/'paparazzi/models/float_quat_derivative_lagrange/rocq/support/Init.v').read_text()
s=s.replace('FiveQuatLagrange','FiveRmatComp').replace('QuatMemory Rates Allocation Live','Memory Matrix Locals State').replace('Allocation.','Locals.').replace('float_quat_derivative_lagrange','float_rmat_comp').replace('QMemory','MMemory').replace('RMemory','MMemory').replace('qptr','mptr').replace('rptr','mptr').replace('QS._qd','QS._m_a2c').replace('QS._r','QS._m_a2b').replace('QS._q','QS._m_b2c').replace('q_after_frame','m_after_frame').replace('r_after_frame','m_after_frame')
s=s.replace('MMemory original qb qp->','MMemory original qb qp->\n (forall i,(i<9)%nat->Mem.valid_access original Mfloat32 ob(offset op i)Writable)->')
s=s.replace('exists e ma m so sr sq,','exists e ma m,').replace('Live original e so sr sq ob op rb rp qb qp m[]','Live original e ob op rb rp qb qp m')
s=s.replace('intros original ob op rb rp qb qp OM RM QM.','intros original ob op rb rp qb qp OM RM QM WRITE.')
a=s.index(' assert(HAS:');b=s.index(' assert(FRESH:',a);s=s[:a]+s[b:]
a=s.index(' exists e,ma,m,so,sr,sq;');s=s[:a]+r"""
 exists e,ma,m;split;[exact AL|];split;[exact BIND|];split;[|exact FM].
 constructor.
 - exact LM.
 - intros id b p IN;destruct IN as[EQ|[EQ|[EQ|BAD]]];try contradiction;inversion EQ;subst.
   + exists so;split;[exact LO|].
     erewrite Mem.load_store_other;[|exact SQ|left;exact OQ].
     erewrite Mem.load_store_other;[|exact SR|left;exact OR].
     erewrite Mem.load_store_same by exact SO;reflexivity.
   + exists sr;split;[exact LR|].
     erewrite Mem.load_store_other;[|exact SQ|left;exact RQ].
     erewrite Mem.load_store_same by exact SR;reflexivity.
   + exists sq;split;[exact LQ|].
     erewrite Mem.load_store_same by exact SQ;reflexivity.
 - eapply m_after_frame;[exact FM|exact OM].
 - eapply m_after_frame;[exact FM|exact RM].
 - eapply m_after_frame;[exact FM|exact QM].
 - intros i I;eapply frame_access;[exact FM|exact(WRITE i I)].
 - exact(access_valid _ _ _ _ _(WRITE 0%nat ltac:(lia))).
Qed.
"""
(d/'Init.v').write_text(s)
# One source function; all global external declarations remain unreachable from the entry.
s=adapt((ref/'ClosureTermination.v').read_text())
a=s.index('Definition block_cost(');b=s.index('Definition symbol_cost',a)
s=s[:a]+"Definition block_cost(_:block):nat :=10000.\n"+s[b:]
s=s.replace('FiveRmatComp.Source.f_five_sqrtf;FiveRmatComp.Source.f_renorm_factor;','')
s=s.replace('as[EQ|[EQ|[EQ|BAD]]]','as[EQ|BAD]')
s=s.replace('FiveRmatComp.Source.f_five_sqrtf FiveRmatComp.Source.f_renorm_factor ','')
(d/'ClosureTermination.v').write_text(s)
s=adapt((ref/'Closure.v').read_text()).replace('QS.f_five_sqrtf;QS.f_renorm_factor;','').replace('QS.f_five_sqrtf QS.f_renorm_factor ','').replace('as[EQ|[EQ|[EQ|BAD]]]','as[EQ|BAD]')
a=s.index('Definition signatures:');b=s.index('Lemma internal_body:',a)
s=s[:a]+s[b:]
s=s.replace('repeat split;try reflexivity;try exact I;\n apply compatible_call;cbn[signatures In];auto 10.','repeat split;try reflexivity;try exact I.')
(d/'Closure.v').write_text(s)
for name in ['no_error','termination']:
 a=c/'rocq'/name/'attempts/001';a.mkdir(parents=True)
 (a/'check.py').write_text('#!/usr/bin/env python3\nfrom pathlib import Path\nimport sys\nsys.path.insert(0,str(Path(__file__).resolve().parents[3]/"support"))\nimport checker\nchecker.main('+repr(name)+')\n')
print('Support created:',[p.name for p in d.iterdir()])
