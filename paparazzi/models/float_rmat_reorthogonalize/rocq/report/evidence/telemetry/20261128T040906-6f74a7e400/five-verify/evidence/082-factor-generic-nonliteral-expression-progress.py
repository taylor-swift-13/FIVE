
from pathlib import Path
p=Path('paparazzi/models/float_rmat_reorthogonalize/rocq/support/DivCall.v');s=p.read_text()
a=s.index('Theorem prefix_total:')
s=s[:a]+r"""Lemma nonliteral_progress:forall a f k,
 literal RV a=false->imm_safe ge e RV a m->
 exists tr next,Csem.step ge(ExprState f a k e m)tr next.
Proof.
 intros a f k NL IM;inversion IM;subst;try discriminate NL.
 - eexists;eexists;left;eapply Csem.step_lred with(C:=C);eauto.
 - eexists;eexists;left;eapply Csem.step_rred with(C:=C);eauto.
 - eexists;eexists;left;eapply Csem.step_call with(C:=C);eauto.
Qed.
"""+s[a:]
a=s.index(' - destruct INV as[rhs[EQ PC]];subst a.',s.index('Theorem prefix_total:'));b=s.index(' - intros tr next[ES|SS].',a)
s=s[:a]+r""" - eapply nonliteral_progress;[destruct INV as[rhs[EQ PC]];subst a;reflexivity|apply immediate;exact INV].
"""+s[b:]
p.write_text(s)
