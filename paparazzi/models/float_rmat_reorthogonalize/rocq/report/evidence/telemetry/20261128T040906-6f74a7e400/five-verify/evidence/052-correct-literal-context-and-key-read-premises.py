
from pathlib import Path
d=Path('paparazzi/models/float_rmat_reorthogonalize/rocq/support')
p=d/'DivCall.v';p.write_text(p.read_text().replace('exact H|symmetry;assumption','exact H|exact H2'))
p=d/'Cells.v';s=p.read_text().replace('Csem Cexec.','Csem Cexec Cstrategy.')
s=s.replace(' - reflexivity.\n - apply slot_type.\n - eapply key_location;eauto.\n - unfold Mem.loadv.',' - apply slot_type.\n - eapply key_location;eauto.\n - reflexivity.\n - reflexivity.\n - unfold Mem.loadv.')
p.write_text(s)
