
from pathlib import Path
p=Path('paparazzi/models/float_rmat_integrate_fi/rocq/support/CompBody.v');s=p.read_text().replace('base op+36<=Ptrofs.modulus->','(base op+36<=Ptrofs.modulus)%Z->');p.write_text(s)
