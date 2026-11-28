
from pathlib import Path
c=Path('paparazzi/models/float_quat_integrate_fi/rocq/support')
p=c/'Init.v';s=p.read_text()
for old,new in [
 ('local_access _ _ _ _ _ _ _ _ L LQ eq_refl','local_access original e ma ds QS._q sq qptr Mint64 L LQ eq_refl'),
 ('local_access _ _ _ _ _ _ _ _ L1 LW eq_refl','local_access original e m1 ds QS._omega sw rptr Mint64 L1 LW eq_refl'),
 ('local_access _ _ _ _ _ _ _ _ L2 LD eq_refl','local_access original e m2 ds QS._dt sd tfloat Mfloat32 L2 LD eq_refl')]:s=s.replace(old,new)
p.write_text(s)
p=c/'Expressions.v';p.write_text(p.read_text().replace('local_access _ _ _ _ _ _ _ _ (lv_locals L)LOOK eq_refl','local_access original e m ds id b tfloat Mfloat32 (lv_locals L)LOOK eq_refl'))
