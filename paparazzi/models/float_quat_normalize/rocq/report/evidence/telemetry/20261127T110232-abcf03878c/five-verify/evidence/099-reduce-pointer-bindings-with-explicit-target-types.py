
from pathlib import Path
p=Path('/home/yangfp/five/paparazzi/models/float_quat_normalize/rocq/support/Locals.v')
s=p.read_text().replace('cbv[Cexec.do_assign_loc qptr noattr','cbv[Cexec.do_assign_loc qptr tptr qtype noattr')
s=s.replace('rewrite Ptrofs.unsigned_zero;rewrite zle_true by(change(8<=18446744073709551616);lia);rewrite ST;reflexivity.','rewrite ?Ptrofs.unsigned_zero;rewrite ?zle_true by(change(8<=18446744073709551616);lia);rewrite ST;reflexivity.')
p.write_text(s)
