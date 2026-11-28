
from pathlib import Path
p=Path('paparazzi/models/float_quat_integrate_fi/rocq/support/Init.v');p.write_text(p.read_text().replace('cbn[ds fn_params fn_vars QS.f_float_quat_integrate_fi In];auto 20.','cbn[ds fn_params fn_vars QS.f_float_quat_integrate_fi List.app In];auto 20.'))
