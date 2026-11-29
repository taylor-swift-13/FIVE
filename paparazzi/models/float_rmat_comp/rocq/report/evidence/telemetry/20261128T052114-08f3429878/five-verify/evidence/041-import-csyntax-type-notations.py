
from pathlib import Path
d=Path('paparazzi/models/float_rmat_comp/rocq/support')
for fn in ['Expressions.v','Body.v']:
 p=d/fn;p.write_text(p.read_text().replace('Cop Csyntax Csem','Cop Csyntax Csyntaxdefs Csem'))
