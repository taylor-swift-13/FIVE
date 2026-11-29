from pathlib import Path
p=CASE/'rocq/support/build.py'
p.write_text(p.read_text().replace("'FiveLowpassSupport':'paparazzi/models/update_first_order_low_pass/rocq/support'","'FiveLowpassSupport':'paparazzi/relations/lowpass_recovery/support'"))
print('mapping repaired')
