
from pathlib import Path
p=Path('paparazzi/models/float_quat_normalize/rocq/support/Body.v');s=p.read_text().replace('with(v:=Val.of_bool(Float32.cmp Cgt r(Float32.of_bits(Int.repr 8388608)))).','with(v:=Val.of_bool(Float32.cmp Cgt r(Float32.of_bits(Int.repr 8388608))))\n (choice:=Float32.cmp Cgt r(Float32.of_bits(Int.repr 8388608))).');p.write_text(s)
