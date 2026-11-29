
from pathlib import Path
import re
d=Path('paparazzi/models/float_quat_of_rmat/rocq/support')
for fn in ['Syntax.v','Conditions.v']:
 p=d/fn;s=p.read_text();s=re.sub(r'apply\(form_matrix (\d+) ltac:\(lia\)\)',r'apply form_matrix with(i:=\1);lia',s);p.write_text(s)
