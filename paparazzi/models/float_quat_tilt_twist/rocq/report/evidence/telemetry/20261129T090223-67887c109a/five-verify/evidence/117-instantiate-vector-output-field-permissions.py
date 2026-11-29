from pathlib import Path
p=Path('/home/yangfp/five/paparazzi/models/float_quat_tilt_twist/rocq/support/MainInvoke.v')
s=p.read_text().replace('intros ofs IX;destruct IX as[EQ|[EQ|[EQ|BAD]]];try contradiction;subst ofs.\n     all: eapply local_float_access with(ty:=vtype)(n:=3%nat);[exact(ml_locals _ _ _ _ _ L)|exact OLOOK|reflexivity|lia].','assert(WR:forall i,(i<3)%nat->Mem.valid_access m Mfloat32 out(4*Z.of_nat i)Writable).\n     { intros i IX;eapply local_float_access with(ty:=vtype)(n:=3%nat);[exact(ml_locals _ _ _ _ _ L)|exact OLOOK|reflexivity|exact IX]. }\n     intros ofs IX;destruct IX as[EQ|[EQ|[EQ|BAD]]];try contradiction;subst ofs;[exact(WR 0%nat ltac:(lia))|exact(WR 1%nat ltac:(lia))|exact(WR 2%nat ltac:(lia))].')
p.write_text(s)
