
from pathlib import Path
p=Path('paparazzi/models/float_quat_normalize/rocq/support/Body.v');p.write_text(p.read_text().replace('FiveGuidanceEntry.FunctionAllocation.allocated_variable','FiveGuidanceAllocation.StackAllocation.allocated_variable'))
