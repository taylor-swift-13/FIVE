from pathlib import Path
d=Path('paparazzi/models/variance_f/rocq/support')
p=d/'Loop.v';p.write_text(p.read_text().replace('eapply H with(m:=mf)(i:=i+1).','eapply H with(m:=Z.to_nat(N-(i+1)))(m0:=mf)(i:=i+1).'))
for name in ['no_error','termination']:
 p=d.parent/name/'attempts/001/Proof.v';s=p.read_text().replace('Values.Vsingle Domain.ActualResult/\\Memory.Frame m mf','Values.Vsingle FiveVarianceProof.Domain.ActualResult/\\FiveVarianceProof.Memory.Frame m mf');p.write_text(s)
