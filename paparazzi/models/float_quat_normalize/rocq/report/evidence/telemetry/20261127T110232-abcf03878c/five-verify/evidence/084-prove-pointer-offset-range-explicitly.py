
from pathlib import Path
p=Path('/home/yangfp/five/paparazzi/models/float_quat_normalize/rocq/support/QuatMemory.v')
s=p.read_text();a=s.index('Proof.\n intros p i I B;');b=s.index('Qed.',a)+4
s=s[:a]+r"""Proof.
 intros p i I B.
 assert(K:0<=4*Z.of_nat i<=12)by lia.
 assert(U:Ptrofs.unsigned(Ptrofs.repr(4*Z.of_nat i))=4*Z.of_nat i).
 { apply Ptrofs.unsigned_repr;change(0<=4*Z.of_nat i<=18446744073709551615);lia. }
 unfold Ptrofs.add,offset,base;rewrite U;apply Ptrofs.unsigned_repr.
 unfold base in B;change(Ptrofs.unsigned p+16<=18446744073709551616)in B.
 pose proof(Ptrofs.unsigned_range p)as P;change(0<=Ptrofs.unsigned p<18446744073709551616)in P.
 change(0<=Ptrofs.unsigned p+4*Z.of_nat i<=18446744073709551615);lia.
Qed."""+s[b:];p.write_text(s)
