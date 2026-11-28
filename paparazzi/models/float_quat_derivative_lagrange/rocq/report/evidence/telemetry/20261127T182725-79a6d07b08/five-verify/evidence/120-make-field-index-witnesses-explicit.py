
from pathlib import Path
p=Path('paparazzi/models/float_quat_derivative_lagrange/rocq/support/Body.v');s=p.read_text()
s=s.replace(' apply form_quat;lia|\n apply form_rate;lia|', '\n'.join(' apply(form_quat '+str(i)+' ltac:(lia))|'for i in range(4))+'\n'+'\n'.join(' apply(form_rate '+str(i)+' ltac:(lia))|'for i in range(3)))
p.write_text(s)
