from pathlib import Path
d=Path('/home/yangfp/five/paparazzi/models/float_quat_tilt_twist/rocq/support')
p=d/'Invert.v';p.write_text(p.read_text().replace('exists(Float32.neg x);cbn[pure_rval];fold(pure_rval QE.ge e m);rewrite RV;reflexivity.','exists(Float32.neg x);change((match pure_rval QE.ge e m(Evalof(at_field QS._qi i)tfloat)with Some v=>sem_unary_operation Oneg v tfloat m|None=>None end)=Some(Vsingle(Float32.neg x)));rewrite RV;reflexivity.'))
p=d/'Straight.v';p.write_text(p.read_text().replace('assert(oo=Nnormal)by(eapply straight_normal;eauto);subst oo.','assert(oo=Nnormal)by(eapply straight_normal;[eassumption|exact A]);subst oo.'))
