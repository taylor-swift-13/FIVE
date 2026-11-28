
from pathlib import Path
p=Path('paparazzi/models/float_quat_derivative_lagrange/rocq/support/Pending.v');s=p.read_text()
s=s.replace('eapply literal_lred_absurd;[exact H|reflexivity|unfold one in *;symmetry;assumption|exact LR].','exact(literal_lred_absurd LV C0 sub sub\' mf(Vint(Int.repr 1))tint H eq_refl(eq_sym H2)LR).')
s=s.replace('eapply literal_rred_absurd;[exact H|unfold one in *;symmetry;assumption|exact RR].','exact(literal_rred_absurd C0 sub sub\' tr mf(Vint(Int.repr 1))tint H(eq_sym H2)RR).')
p.write_text(s)
