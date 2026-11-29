from pathlib import Path
d=Path('/home/yangfp/five/paparazzi/models/float_quat_tilt_twist/rocq/support')
p=d/'MainInvoke.v';p.write_text(p.read_text().replace('cbn[locals_ids];auto','vm_compute;auto 10'))
