
from pathlib import Path
p=Path('paparazzi/models/float_quat_derivative_lagrange/rocq/support/Expressions.v');s=p.read_text().replace('Some(Vsingle(Float32.of_double(Float.mul(Float.neg half)(Float.of_single x)))),mf)).','Some (Vsingle (Float32.of_double (Float.mul (Float.neg half) (Float.of_single x))), mf)).');p.write_text(s)
