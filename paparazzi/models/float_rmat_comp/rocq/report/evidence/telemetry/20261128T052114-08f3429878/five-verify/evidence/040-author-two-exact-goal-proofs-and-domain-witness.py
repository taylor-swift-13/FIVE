
from pathlib import Path
p=Path('paparazzi/models/float_rmat_comp');ref=Path('paparazzi/models/float_rmat_reorthogonalize')
s=(ref/'rocq/no_error/attempts/001/Proof.v').read_text().replace('FiveRmatReorth','FiveRmatComp').replace('Spec.Matrix pointer m','Spec.Matrix Writable pointer m')
a=s.index('Theorem no_error:');b=s.index('Print Assumptions no_error.',a)
s=s[:a]+r"""Lemma readable_memory:forall perm pointer m,Spec.Matrix perm pointer m->
 exists b p,pointer=Vptr b p/\MMemory m b p.
Proof.
 intros perm pointer m[b[p[EQ[BOUND[PERM READ]]]]];exists b,p;split;[exact EQ|].
 constructor;[exact BOUND|];intros i I;exact(READ i I).
Qed.
Theorem no_error:Spec.NoError.
Proof.
 intros args m[out[a[b[EQ[OM[AM BM]]]]]].
 destruct(matrix_memory out m OM)as[ob[op[OEQ[OMM WRITE]]]].
 destruct(readable_memory Readable a m AM)as[ab[ap[AEQ AMM]]].
 destruct(readable_memory Readable b m BM)as[bb[bp[BEQ BMM]]].
 subst args out a b;apply(Total.total_no_error _ (fun _ _=>True)).
 exact(Body.entry_total m ob op ab ap bb bp OMM AMM BMM WRITE).
Qed.
"""+s[b:]
s=s.replace('Spec.Matrix(Vptr b Ptrofs.zero)m9','Spec.Matrix Writable(Vptr b Ptrofs.zero)m9')
s=s.replace(' exists(Vptr b Ptrofs.zero);split;[reflexivity|exact M].',r"""
 assert(R:Spec.Matrix Readable(Vptr b Ptrofs.zero)m9).
 { destruct M as[mb[mp[EQ[BOUND[PERM READ]]]]];exists mb,mp;split;[exact EQ|];split;[exact BOUND|];split;[|exact READ].
   intros z Z;eapply Mem.perm_implies;[apply PERM;exact Z|constructor]. }
 exists(Vptr b Ptrofs.zero),(Vptr b Ptrofs.zero),(Vptr b Ptrofs.zero).
 split;[reflexivity|];auto.
""")
(p/'rocq/no_error/attempts/001/Proof.v').write_text(s)
(p/'rocq/termination/attempts/001/Proof.v').write_text((ref/'rocq/termination/attempts/001/Proof.v').read_text().replace('FiveRmatReorth','FiveRmatComp'))
print('Actual frozen question proofs and shared-pointer nonempty witness authored.')
