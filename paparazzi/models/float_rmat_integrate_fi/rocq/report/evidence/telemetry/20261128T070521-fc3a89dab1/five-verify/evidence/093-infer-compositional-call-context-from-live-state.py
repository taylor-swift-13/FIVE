from pathlib import Path
p=Path('paparazzi/models/float_rmat_integrate_fi/rocq/support/MainCalls.v');p.write_text(p.read_text().replace('[apply comp_pure;exact L|]','[eapply comp_pure;exact L|]'))