
from pathlib import Path
p=Path('paparazzi/models/float_quat_derivative_lagrange/rocq/support/Pending.v');s=p.read_text().replace('Proof. intros C a a\' tr mf SL CT RR;inversion SL;subst;inversion CT;cbn in *;discriminate. Qed.',"""Proof.
 intros C a a' tr mf SL CT RR;inversion SL;subst;inversion CT;subst;cbn in *;
 repeat match goal with H:@eq expr _ _ |- _=>inversion H;clear H;subst end.
Qed.""");p.write_text(s)
