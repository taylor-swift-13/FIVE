
from pathlib import Path
p=Path('paparazzi/models/float_quat_derivative_lagrange/rocq/support/Expressions.v');s=p.read_text().replace('   rewrite LV,ER;cbn[commit typeof scaled at_field].',r"""   rewrite LV,ER;cbn[commit typeof scaled at_field].
   change((match Cexec.do_assign_loc QE.ge PureDenotation.quiet_world tfloat m ob
    (Ptrofs.add op(Ptrofs.repr(4*Z.of_nat i)))Full
    (Vsingle(Float32.of_double(Float.mul(Float.neg half)(Float.of_single x))))with
    |Some(_,_,mm,v)=>Some(v,mm)|None=>None end)=
    Some(Vsingle(Float32.of_double(Float.mul(Float.neg half)(Float.of_single x)))),mf)).""");p.write_text(s)
