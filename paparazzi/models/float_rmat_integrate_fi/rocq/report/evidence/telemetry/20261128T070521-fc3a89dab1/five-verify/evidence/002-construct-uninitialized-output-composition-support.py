
from pathlib import Path
root=Path.cwd();c=root/'paparazzi/models/float_rmat_integrate_fi';d=c/'rocq/support';d.mkdir()
ref=root/'paparazzi/models/float_rmat_comp/rocq/support'
def adapt(s):return s.replace('FiveRmatComp','FiveRmatIntegrate').replace('paparazzi/models/float_rmat_comp','paparazzi/models/float_rmat_integrate_fi')
for fn in ['Memory.v','Matrix.v','Locals.v','Atomic.v','build.py','checker.py']:(d/fn).write_text(adapt((ref/fn).read_text()))
# Checked support for local scalar access for any declaration list.
p=d/'Locals.v'
p.write_text(p.read_text()+r"""
Lemma local_access:forall original e m vars id b ty ch,
 Locals original e m vars->e!id=Some(b,ty)->sizeof QE.ge ty=size_chunk ch->
 Mem.valid_access m ch b 0 Writable.
Proof.
 intros original e m vars id b ty ch L LOOK SIZE;constructor;[|exists 0;lia].
 intros z Z;eapply Mem.perm_implies;[eapply(loc_free _ _ _ _ L id b ty LOOK);rewrite SIZE;exact Z|constructor].
Qed.
""")
p=d/'Memory.v';p.write_text(p.read_text()+r"""
Record Outside(original current:mem)(changed:block):Prop:={
 outside_access:forall ch b z perm,Mem.valid_access original ch b z perm->Mem.valid_access current ch b z perm;
 outside_load:forall ch b z,b<>changed->Mem.valid_access original ch b z Readable->Mem.load ch current b z=Mem.load ch original b z
}.
Lemma outside_of_frame:forall m mf b,Frame m mf->Outside m mf b.
Proof. intros;constructor;intros;eauto using frame_access,frame_load. Qed.
Lemma outside_store:forall original m mf ch changed z v,
 Outside original m changed->Mem.store ch m changed z v=Some mf->Outside original mf changed.
Proof.
 intros original m mf ch changed z v F ST;constructor;intros.
 - eapply Mem.store_valid_access_1;[exact ST|eapply outside_access;eauto].
 - erewrite Mem.load_store_other;[eapply outside_load;eauto|exact ST|left;exact H].
Qed.
""")
(d/'CompState.v').write_text(r"""From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Maps Integers Floats AST Values Memory Events Ctypes Cop Csyntax Csyntaxdefs Csem Cexec.
From FiveRmatIntegrateProof Require Import Memory Matrix Locals.
Import ListNotations. Local Open Scope Z_scope.
Module QS:=FiveRmatIntegrate.Source. Module QE:=FiveRmatIntegrate.Execution.
Definition ds:=fn_params QS.f_float_rmat_comp++fn_vars QS.f_float_rmat_comp.
Definition bindings(ob:block)(op:ptrofs)(ab:block)(ap:ptrofs)(bb:block)(bp:ptrofs):list(ident*block*ptrofs):=
 [(QS._m_a2c,ob,op);(QS._m_a2b,ab,ap);(QS._m_b2c,bb,bp)].
Record Live(original:mem)(e:env)(ob:block)(op:ptrofs)(ab:block)(ap:ptrofs)(bb:block)(bp:ptrofs)(m:mem)(done:list nat):Prop:={
 lv_locals:Locals original e m ds;
 lv_repr:forall id b p,In(id,b,p)(bindings ob op ab ap bb bp)->
 exists slot,e!id=Some(slot,mptr)/\Mem.load Mint64 m slot 0=Some(Vptr b p);
 lv_bound:base op+36<=Ptrofs.modulus;
 lv_am:MMemory m ab ap;
 lv_bm:MMemory m bb bp;
 lv_write:forall i,(i<9)%nat->Mem.valid_access m Mfloat32 ob(offset op i)Writable;
 lv_done:forall i,In i done->exists x,Mem.load Mfloat32 m ob(offset op i)=Some(Vsingle x);
 lv_frame:Outside original m ob;
 lv_old:Mem.valid_block original ob
}.
Arguments lv_locals {original e ob op ab ap bb bp m done}.
Arguments lv_repr {original e ob op ab ap bb bp m done}.
Arguments lv_bound {original e ob op ab ap bb bp m done}.
Arguments lv_am {original e ob op ab ap bb bp m done}.
Arguments lv_bm {original e ob op ab ap bb bp m done}.
Arguments lv_write {original e ob op ab ap bb bp m done}.
Arguments lv_done {original e ob op ab ap bb bp m done}.
Arguments lv_frame {original e ob op ab ap bb bp m done}.
Arguments lv_old {original e ob op ab ap bb bp m done}.
Lemma live_output_store:forall original e ob op ab ap bb bp m mf done i x,
 Live original e ob op ab ap bb bp m done->(i<9)%nat->
 Mem.store Mfloat32 m ob(offset op i)(Vsingle x)=Some mf->
 Live original e ob op ab ap bb bp mf(i::done).
Proof.
 intros original e ob op ab ap bb bp m mf done i x L I ST;constructor.
 - eapply locals_store;eauto using lv_locals.
 - intros id b p IN;destruct(lv_repr L id b p IN)as[slot[LOOK LOAD]];exists slot;split;[exact LOOK|].
   erewrite Mem.load_store_other;[exact LOAD|exact ST|left].
   intro EQ;subst slot;exact(loc_fresh _ _ _ _ (lv_locals L)ob(lv_old L)id mptr LOOK).
 - exact(lv_bound L).
 - eapply m_any_single_store;[exact(lv_am L)|exact(lv_write L i I)|exact ST].
 - eapply m_any_single_store;[exact(lv_bm L)|exact(lv_write L i I)|exact ST].
 - intros;eapply Mem.store_valid_access_1;[exact ST|eapply lv_write;eauto].
 - intros j[EQ|IN];[subst j;exists x;erewrite Mem.load_store_same by exact ST;reflexivity|].
   destruct(Z.eq_dec(offset op j)(offset op i))as[EQ|NE].
   + exists x;rewrite EQ;erewrite Mem.load_store_same by exact ST;reflexivity.
   + destruct(lv_done L j IN)as[y LD];exists y;erewrite Mem.load_store_other;[exact LD|exact ST|right].
     unfold offset in *;cbn[size_chunk];lia.
 - eapply outside_store;[exact(lv_frame L)|exact ST].
 - exact(lv_old L).
Qed.
""")
# Reuse exact three-pointer binding, with output initialization deliberately absent.
s=adapt((ref/'Init.v').read_text()).replace('Memory Matrix Locals State','Memory Matrix Locals CompState')
s=s.replace('MMemory original ob op->','base op+36<=Ptrofs.modulus->')
s=s.replace('Live original e ob op rb rp qb qp m','Live original e ob op rb rp qb qp m[]')
s=s.replace('OM RM QM WRITE','BOUND RM QM WRITE')
s=s.replace(' - eapply m_after_frame;[exact FM|exact OM].',' - exact BOUND.')
s=s.replace(' - exact(access_valid _ _ _ _ _(WRITE 0%nat ltac:(lia))).',' - intros i BAD;contradiction.\n - apply outside_of_frame;exact FM.\n - exact(access_valid _ _ _ _ _(WRITE 0%nat ltac:(lia))).')
# local_access now generic to vars list
s=s.replace('local_access original e ma QS.','local_access original e ma ds QS.').replace('local_access original e m1 QS.','local_access original e m1 ds QS.').replace('local_access original e m2 QS.','local_access original e m2 ds QS.')
(d/'CompInit.v').write_text(s)
s=adapt((ref/'Expressions.v').read_text()).replace('Memory Matrix Locals State Atomic','Memory Matrix Locals CompState Atomic')
s=s.replace('QS._m_a2c;QS._m_a2b;QS._m_b2c','QS._m_a2b;QS._m_b2c')
s=s.replace(' m a,\n Live',' m done a,\n Live').replace(' m->Formula',' m done->Formula').replace('m a L F;','m done a L F;')
a=s.index('   { destruct H as');b=s.index('   destruct EX',a)
s=s[:a]+"   { destruct H as[EQ|[EQ|BAD]];try contradiction;subst id;unfold bindings;repeat eexists;cbn;auto 10. }\n"+s[b:]
s=s.replace('   pose proof(live_matrix _ _ _ _ _ _ _ _ _ _ _ _ L IN)as MM.','   assert(MM:MMemory m b p).\n   { destruct IN as[EQ|[EQ|[EQ|BAD]]];try contradiction;inversion EQ;subst;try contradiction;auto using lv_am,lv_bm.\n     exfalso;destruct H as[H|[H|H]];try contradiction;vm_compute in H;discriminate. }')
# Better avoid existential selecting output: directly pick only the two input triples.
a=s.index(' - assert(EX:');b=s.index('   destruct(m_read',a)
s=s[:a]+r""" - destruct H as[EQ|[EQ|BAD]];try contradiction;subst id.
   + destruct(lv_repr L QS._m_a2b ab ap ltac:(right;left;reflexivity))as[slot[LOOK PTR]].
     destruct(m_read _ _ _ (lv_am L)i H0)as[x LD];exists x;eapply matrix_read;eauto using m_bound,lv_am.
   + destruct(lv_repr L QS._m_b2c bb bp ltac:(right;right;left;reflexivity))as[slot[LOOK PTR]].
     destruct(m_read _ _ _ (lv_bm L)i H0)as[x LD];exists x;eapply matrix_read;eauto using m_bound,lv_bm.
"""+s[s.index(' - destruct IHF1',b):]
s=s.replace(' m i rhs Q cont,',' m done i rhs Q cont,').replace(' m->(i<9)',' m done->(i<9)').replace(' mf->\n Total',' mf(i::done)->\n Total')
s=s.replace('m i rhs Q cont L I F END.','m done i rhs Q cont L I F END.')
s=s.replace('formula_eval _ _ _ _ _ _ _ _ _ _ L F','formula_eval _ _ _ _ _ _ _ _ _ _ _ L F')
s=s.replace('eauto using m_bound,lv_om','eauto using lv_bound').replace('pose proof(m_bound _ _ _ (lv_om L))','pose proof(lv_bound L)')
(d/'CompExpressions.v').write_text(s)
print('Comp support created.')
