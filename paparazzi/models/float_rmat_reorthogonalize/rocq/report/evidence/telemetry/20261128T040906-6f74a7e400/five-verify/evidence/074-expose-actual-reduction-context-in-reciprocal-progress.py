
from pathlib import Path
p=Path('paparazzi/models/float_rmat_reorthogonalize/rocq/support/DivCall.v');s=p.read_text()
s=s.replace('   + eexists;eexists;left;eapply Csem.step_lred;eauto.','   + unfold reciprocal;match goal with EQ:Ebinop _ _ _ _ = _ |- _=>rewrite EQ end;eexists;eexists;left;eapply Csem.step_lred;eauto.')
s=s.replace('   + eexists;eexists;left;eapply Csem.step_rred;eauto.','   + unfold reciprocal;match goal with EQ:Ebinop _ _ _ _ = _ |- _=>rewrite EQ end;eexists;eexists;left;eapply Csem.step_rred;eauto.')
s=s.replace('   + eexists;eexists;left;eapply Csem.step_call;eauto.','   + unfold reciprocal;match goal with EQ:Ebinop _ _ _ _ = _ |- _=>rewrite EQ end;eexists;eexists;left;eapply Csem.step_call;eauto.')
p.write_text(s)
