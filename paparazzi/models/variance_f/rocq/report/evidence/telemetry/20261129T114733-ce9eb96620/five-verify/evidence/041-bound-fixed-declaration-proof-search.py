from pathlib import Path
d=Path('paparazzi/models/variance_f/rocq/support')
for fn in ['Expr.v','Steps.v']:
 p=d/fn;s=p.read_text().replace('vm_compute;auto 15','vm_compute;intuition congruence').replace('cbn;auto 15','cbn;intuition congruence');p.write_text(s)
print('Replaced exponential generic auto search for fixed declarations with direct propositional congruence.')
