
from pathlib import Path
p=Path('/home/yangfp/five/paparazzi/models/float_quat_normalize/rocq/support/QuatMemory.v')
s=p.read_text().replace(' match goal with |- ?G=>idtac G end.\n rewrite LOOK;repeat rewrite dec_eq_true;rewrite DP,D.',' fold (PureEval.pure_rval QE.ge e m).\n rewrite P;cbn[typeof];repeat rewrite dec_eq_true;rewrite D.')
p.write_text(s)
