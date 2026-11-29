
from pathlib import Path
p=Path('paparazzi/models/float_rmat_integrate_fi/rocq/support/Copy.v');s=p.read_text().replace(' - econstructor;try exact READ;try exact ST;try(left;reflexivity);try lia;try(exists 9;reflexivity);try assumption;left;congruence.',r""" - econstructor.
   + right;right;left;reflexivity.
   + lia.
   + exists 9;reflexivity.
   + intros;exact AS.
   + intros;exact AD.
   + left;congruence.
   + exact READ.
   + exact ST.""");p.write_text(s)
