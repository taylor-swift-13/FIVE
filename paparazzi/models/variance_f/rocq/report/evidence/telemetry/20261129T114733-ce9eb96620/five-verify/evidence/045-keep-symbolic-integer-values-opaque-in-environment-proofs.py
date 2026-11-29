from pathlib import Path
d=Path('paparazzi/models/variance_f/rocq/support')
p=d/'Expr.v';s=p.read_text()
a=s.index('Proof.\n intros b p i id ty v IN;');b=s.index('Qed.',a)
s=s[:a]+'''Proof.
 intros b p i id ty v IN.
 destruct IN as[EQ|[EQ|[EQ|[EQ|[EQ|[EQ|[EQ|BAD]]]]]]];try contradiction.
 all:inversion EQ;subst id ty v.
 all:split.
 all:try reflexivity.
 all:cbn[DS F fn_params fn_vars QS.f_covariance_f List.app In].
 all:intuition congruence.
'''+s[b:]
s=s.replace('cbn;intuition congruence','cbn[In];intuition congruence').replace('subst id;vm_compute;reflexivity','subst id;reflexivity').replace('exact LI|];vm_compute;reflexivity','exact LI|];reflexivity')
p.write_text(s)
p=d/'Steps.v';s=p.read_text().replace('subst id;vm_compute;reflexivity','subst id;reflexivity').replace('exact LOOK|vm_compute;reflexivity','exact LOOK|reflexivity');p.write_text(s)
print('Avoided full VM normalization of symbolic machine integers in PTree values.')
