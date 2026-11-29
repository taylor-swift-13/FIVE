from pathlib import Path
p=Path('/home/yangfp/five/paparazzi/models/float_quat_tilt_twist/rocq/support/Invert.v')
s=p.read_text().replace('eapply Control.skip_call_total;[exact BASE|exact FREE|apply END;[exact FR|]].','assert(KEEP:forall ch b z,(forall id ty,e!id=Some(b,ty)->False)->Mem.load ch mf b z=Mem.load ch m4 b z).\n   { destruct(free_environment QE.ge e m4(loc_sep _ _ _ _ (il_locals _ _ _ _ _ _ _ _ L4))(loc_free _ _ _ _ (il_locals _ _ _ _ _ _ _ _ L4)))as[other[F2[K A]]];rewrite FREE in F2;injection F2 as EQ;subst other;exact K. }\n   eapply Control.skip_call_total;[exact BASE|exact FREE|apply END;[exact FR|]].')
s=s.replace('exists x;erewrite free_environment_load_frame;[exact LD|exact FREE|].','exists x;rewrite KEEP;[exact LD|].')
p.write_text(s)
