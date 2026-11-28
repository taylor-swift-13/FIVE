
from pathlib import Path
d=Path('paparazzi/models/float_quat_derivative_lagrange/rocq/support')
p=d/'Pending.v';s=p.read_text().replace('sem_unary_operation sem_neg classify_neg','sem_unary_operation sem_neg classify_neg tdouble');p.write_text(s)
p=d/'Live.v';s=p.read_text();a=s.index('Lemma local_access');b=s.index('Lemma live_frame')
s=s[:a]+r"""Lemma local_access:forall original e m id b ty ch,
 Allocation.Locals original e m ds->e!id=Some(b,ty)->sizeof QE.ge ty=size_chunk ch->
 Mem.valid_access m ch b 0 Writable.
Proof.
 intros original e m id b ty ch L LOOK SIZE;constructor;[|exists 0;lia].
 intros z Z;eapply Mem.perm_implies;[eapply(Allocation.loc_free _ _ _ _ L id b ty LOOK);rewrite SIZE;exact Z|constructor].
Qed.
"""+s[b:];p.write_text(s)
