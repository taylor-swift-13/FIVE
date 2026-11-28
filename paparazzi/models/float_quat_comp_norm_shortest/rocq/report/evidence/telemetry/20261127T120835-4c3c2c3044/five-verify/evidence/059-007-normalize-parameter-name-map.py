
from pathlib import Path
p=Path('paparazzi/models/float_quat_comp_norm_shortest/rocq/support/Pointers.v');p.write_text(p.read_text().replace('induction xs as[|[id[b p]]xs IH];cbn;congruence.','induction xs as[|[id[b p]]xs IH];[reflexivity|].\n change(id::map fst(vars xs)=id::map fst xs);rewrite IH;reflexivity.'))
