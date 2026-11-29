from pathlib import Path
p=Path('/home/yangfp/five/paparazzi/models/float_quat_tilt_twist/rocq/support/Cells.v')
p.write_text(p.read_text().replace('cbn[atomic_eval];rewrite TL,dec_eq_true,LV,RV;','change(PureDenotation.pure_lval QE.ge e m lhs=Some(b,p,Full))in LV.\n   change(PureDenotation.pure_rval QE.ge e m rhs=Some(Vsingle x))in RV.\n   cbn[atomic_eval];rewrite TL,dec_eq_true,LV,RV;'))
