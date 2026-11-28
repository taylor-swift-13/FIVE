
from pathlib import Path
p=Path('/home/yangfp/five/paparazzi/models/float_quat_normalize/rocq/support/Locals.v')
s=p.read_text();a=s.index(' { cbn[Cexec.sem_bind_parameters];');b=s.index('\n exists e,ma,m,bp;',a)
s=s[:a]+r""" { apply Cexec.sem_bind_parameters_complete.
   eapply bind_parameters_cons;[exact LOOK| |constructor].
   eapply assign_loc_value with(chunk:=Mint64);[reflexivity|reflexivity|].
   unfold Mem.storev;rewrite ?Ptrofs.unsigned_zero;rewrite ?zle_true by(change(8<=18446744073709551616);lia);exact ST. }
"""+s[b:];p.write_text(s)
