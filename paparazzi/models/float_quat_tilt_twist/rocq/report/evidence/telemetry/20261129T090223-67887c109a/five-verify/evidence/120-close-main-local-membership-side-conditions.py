from pathlib import Path
p=Path('/home/yangfp/five/paparazzi/models/float_quat_tilt_twist/rocq/support/Main.v')
p.write_text(p.read_text().replace('cbn[vec_ids];auto 10','vm_compute;auto 10').replace('cbn[vec_ids];auto','vm_compute;auto 10'))
