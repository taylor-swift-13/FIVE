from pathlib import Path
p=Path('/home/yangfp/five/paparazzi/models/float_quat_tilt_twist/rocq/support/MainCalls.v')
p.write_text(p.read_text().replace('cbn[inputs In]','cbn[MainState.inputs In]'))
