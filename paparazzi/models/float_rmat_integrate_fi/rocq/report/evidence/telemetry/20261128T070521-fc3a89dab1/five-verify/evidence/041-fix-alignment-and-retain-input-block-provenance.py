
from pathlib import Path
d=Path('paparazzi/models/float_rmat_integrate_fi/rocq/support')
p=d/'LocalArray.v';p.write_text(p.read_text().replace('exists(Z.of_nat i);reflexivity','exists(Z.of_nat i);cbn[align_chunk];lia'))
p=d/'MainState.v';s=p.read_text().replace('ml_old:Mem.valid_block original rm','ml_old:Mem.valid_block original rm;\n ml_oldomega:Mem.valid_block original omega')
s=s.replace('Arguments ml_old {','Arguments ml_oldomega {original e sr sw sd exp out rm rp omega wp dt m done}.\nArguments ml_old {')
s=s.replace('exact(ml_outlook L)|exact(ml_old L)','exact(ml_outlook L)|exact(ml_old L)|exact(ml_oldomega L)')
a=s.index(' - eapply m_after_frame;[|exact(ml_matrix L)].');b=s.index(' - intros j J;',a)
s=s[:a]+r"""
 - constructor;[exact(m_bound _ _ _ (ml_matrix L))|].
   intros j J;destruct(m_read _ _ _ (ml_matrix L)j J)as[y LD];exists y.
   rewrite Fstep;[exact LD|intro EQ;subst exp;exact(FRESH(ml_old L))].
 - constructor;[exact(r_bound _ _ _ (ml_rates L))|].
   intros j J;destruct(r_read _ _ _ (ml_rates L)j J)as[y LD];exists y.
   rewrite Fstep;[exact LD|intro EQ;subst exp;exact(FRESH(ml_oldomega L))].
"""+s[b:]
s=s.replace(' - exact(access_valid _ _ _ _ _(WRITE 0%nat ltac:(lia))).',' - exact(access_valid _ _ _ _ _(WRITE 0%nat ltac:(lia))).\n - destruct(r_read _ _ _ RM 0%nat ltac:(lia))as[x RX];eapply access_valid;eapply Mem.load_valid_access;exact RX.')
p.write_text(s)
