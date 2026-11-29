from pathlib import Path
p=Path('/home/yangfp/five/paparazzi/models/float_quat_tilt_twist/rocq/support/Cells.v')
p.write_text(p.read_text().replace('rewrite SL,SR;reflexivity.','rewrite SL,SR,TL;reflexivity.'))
