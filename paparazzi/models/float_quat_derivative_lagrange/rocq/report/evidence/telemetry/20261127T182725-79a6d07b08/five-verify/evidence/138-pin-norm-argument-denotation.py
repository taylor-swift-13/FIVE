
from pathlib import Path
p=Path('paparazzi/models/float_quat_derivative_lagrange/rocq/support/Body.v');s=p.read_text().replace('   + cbn[CallPrefix.pure_args];fold(pure_rval QE.ge e m).\n     rewrite(QuatMemory.pointer_read _ _ _ _ _ (lv_qlook L)(lv_qptr L));reflexivity.',r"""   + change((match pure_rval QE.ge e m qread with
      |Some v=>Some(Econs(Eval v qptr)Enil)|None=>None end)=Some(Econs(Eval(Vptr qb qp)qptr)Enil)).
     rewrite(QuatMemory.pointer_read _ _ _ _ _ (lv_qlook L)(lv_qptr L));reflexivity.""");p.write_text(s)
