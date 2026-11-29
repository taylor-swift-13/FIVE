
from pathlib import Path
root=Path.cwd();c=root/'paparazzi/models/float_rmat_integrate_fi';d=c/'rocq/support'
s=r"""From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Maps Integers Floats AST Values Memory Events Ctypes Cop Csyntax Csyntaxdefs Csem Cexec.
From PprzTrigRelationSupport Require Import Total.
From PprzTrigInitSupport Require Import Control.
From FiveRmatIntegrateProof Require Import Memory Matrix Rates MainState MainExpressions MainCalls.
Import ListNotations. Local Open Scope Z_scope.
Module QS:=FiveRmatIntegrate.Source. Module QE:=FiveRmatIntegrate.Execution.
Definition act(i:nat):=Sdo(Eassign(LocalArray.local_cell QS._exp_omega_dt i)(MainExpressions.rhs i)tfloat).
Fixpoint init_from(i n:nat):statement:=match n with
 |0%nat=>MainCalls.calls|S n'=>Ssequence(act i)(init_from(S i)n')end.
Lemma source_body:fn_body QS.f_float_rmat_integrate_fi=init_from 0 9.
Proof. reflexivity. Qed.
Theorem entry_total:forall original rm rp omega wp dt,
 MMemory original rm rp->RMemory original omega wp->
 (forall i,(i<9)%nat->Mem.valid_access original Mfloat32 rm(offset rp i)Writable)->
 Mem.range_perm original rm(base rp)(base rp+36)Cur Writable->
 Total.total QE.ge(fun _ _=>True)(QE.entry[Vptr rm rp;Vptr omega wp;Vsingle dt]original).
Proof.
 intros original rm rp omega wp dt MM RM WRITE WR.
 destruct(MainState.initialize original rm rp omega wp dt MM RM WRITE)as[e[ma[m[sr[sw[sd[exp[out[AL[BIND L]]]]]]]]]].
 unfold QE.entry;eapply Control.internal_function_total with(e:=e)(m1:=ma)(m2:=m).
 - vm_compute;repeat constructor;simpl;intuition discriminate.
 - exact AL.
 - exact BIND.
 - rewrite source_body;cbn[init_from];unfold act.
"""
for i in range(9):
 s+='   apply Control.sequence_total;eapply MainExpressions.assignment_total;[exact '+('L'if i==0 else 'L'+str(i))+'|lia|].\n'
 s+='   intros m'+str(i+1)+' L'+str(i+1)+';apply Control.skip_sequence_total.\n'
s+='   eapply MainCalls.calls_total;[exact L9|exact WR].\nQed.\nPrint Assumptions entry_total.\n'
(d/'Body.v').write_text(s)
ref=root/'paparazzi/models/float_rmat_reorthogonalize/rocq/support'
def adapt(s):return s.replace('float_rmat_reorthogonalize','float_rmat_integrate_fi').replace('FiveRmatReorth','FiveRmatIntegrate').replace('f_five_sqrtf','f_five_memcpy36').replace('f_renorm_factor','f_float_rmat_comp').replace('_five_sqrtf','_five_memcpy36').replace('_renorm_factor','_float_rmat_comp')
s=adapt((ref/'ClosureTermination.v').read_text()).replace('40000 else','10000 else')
(d/'ClosureTermination.v').write_text(s)
s=adapt((ref/'Closure.v').read_text())
s=s.replace('Definition signatures:list(list type*type):=[([tfloat],tfloat)].','Definition signatures:list(list type*type):=[([tptr(Tstruct QS._FloatRMat noattr);tptr(Tstruct QS._FloatRMat noattr);tptr(Tstruct QS._FloatRMat noattr)],tvoid);([tptr tvoid;tptr tvoid;tulong],tptr tvoid)].')
s=s.replace('destruct TYPES as[EQ|BAD];try contradiction;','destruct TYPES as[EQ|[EQ|BAD]];try contradiction;')
(d/'Closure.v').write_text(s)
for n in ['no_error','termination']:
 a=c/'rocq'/n/'attempts/001';a.mkdir(parents=True)
 (a/'check.py').write_text('#!/usr/bin/env python3\nfrom pathlib import Path\nimport sys\nsys.path.insert(0,str(Path(__file__).resolve().parents[3]/"support"))\nimport checker\nchecker.main('+repr(n)+')\n')
s=(root/'paparazzi/models/float_rmat_reorthogonalize/rocq/no_error/attempts/001/Proof.v').read_text().replace('FiveRmatReorth','FiveRmatIntegrate').replace('Require Import Memory Matrix Body.','Require Import Memory Matrix Rates Body.')
a=s.index('Theorem no_error:');b=s.index('Print Assumptions no_error.',a)
s=s[:a]+r"""Lemma rates_memory:forall pointer m,Spec.Rates pointer m->exists b p,pointer=Vptr b p/\RMemory m b p.
Proof.
 intros pointer m[b[p[EQ[BOUND[PERM READ]]]]];exists b,p;split;[exact EQ|].
 constructor;[exact BOUND|];intros i I;exact(READ i I).
Qed.
Theorem no_error:Spec.NoError.
Proof.
 intros args m[rm[omega[dt[EQ[M R]]]]].
 destruct(matrix_memory rm m M)as[b[p[MEQ[MM WRITE]]]].
 destruct(rates_memory omega m R)as[wb[wp[WEQ RM]]].
 assert(WR:Mem.range_perm m b(base p)(base p+36)Cur Writable).
 { destruct M as[mb[mp[EQM[BOUND[PERM READ]]]]];rewrite MEQ in EQM;inversion EQM;subst;exact PERM. }
 subst args rm omega;apply(Total.total_no_error _ (fun _ _=>True)).
 exact(Body.entry_total m b p wb wp dt MM RM WRITE WR).
Qed.
"""+s[b:]
s=s.replace(' exists[Vptr b Ptrofs.zero],m9.\n exists(Vptr b Ptrofs.zero);split;[reflexivity|exact M].',r"""
 assert(R:Spec.Rates(Vptr b Ptrofs.zero)m9).
 { exists b,Ptrofs.zero;split;[reflexivity|];split;[change(12<=18446744073709551616);lia|];split.
   - rewrite Ptrofs.unsigned_zero;intros z Z;eapply Mem.perm_implies;[apply PERM;change(0<=z<12)in Z;lia|constructor].
   - intros i I;exists Float32.zero;rewrite Ptrofs.unsigned_zero,Z.add_0_l;apply LD;lia. }
 exists[Vptr b Ptrofs.zero;Vptr b Ptrofs.zero;Vsingle Float32.zero],m9.
 exists(Vptr b Ptrofs.zero),(Vptr b Ptrofs.zero),Float32.zero;split;[reflexivity|auto].
""")
(c/'rocq/no_error/attempts/001/Proof.v').write_text(s)
s=(root/'paparazzi/models/float_rmat_comp/rocq/termination/attempts/001/Proof.v').read_text().replace('FiveRmatComp','FiveRmatIntegrate')
(c/'rocq/termination/attempts/001/Proof.v').write_text(s)
print('Main body and both frozen theorem proofs authored.')
