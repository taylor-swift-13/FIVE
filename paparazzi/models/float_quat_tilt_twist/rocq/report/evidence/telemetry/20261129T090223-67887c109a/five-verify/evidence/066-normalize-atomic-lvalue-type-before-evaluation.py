from pathlib import Path
p=Path('/home/yangfp/five/paparazzi/models/float_quat_tilt_twist/rocq/support/Cells.v');s=p.read_text().replace('cbn[atomic_eval];rewrite dec_eq_true,LV,RV;cbn[commit];rewrite TL,TR.','cbn[atomic_eval];rewrite TL,dec_eq_true,LV,RV;cbn[commit];rewrite TR.')
p.write_text(s)
