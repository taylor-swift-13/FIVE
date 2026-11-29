from pathlib import Path
p=Path('/home/yangfp/five/paparazzi/models/float_quat_tilt_twist/rocq/support/build.py')
p.write_text(p.read_text().replace("'FiveLowpassSupport':'paparazzi/models/update_first_order_low_pass/rocq/support'","'FiveLowpassSupport':'paparazzi/relations/lowpass_recovery/support'"))
print('mapping repaired')
