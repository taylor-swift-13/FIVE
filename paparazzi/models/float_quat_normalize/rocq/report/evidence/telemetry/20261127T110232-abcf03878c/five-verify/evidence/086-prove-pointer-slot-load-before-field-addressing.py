
from pathlib import Path
p=Path('/home/yangfp/five/paparazzi/models/float_quat_normalize/rocq/support/QuatMemory.v')
s=p.read_text();old=""" unfold field;cbn[PureEval.pure_lval PureEval.pure_rval].
 fold qread;rewrite P,D.
"""
new=r""" assert(DP:Cexec.do_deref_loc QE.ge PureEval.quiet_world qptr m bp Ptrofs.zero Full=Some(PureEval.quiet_world,E0,Vptr b p)).
 { apply Cexec.do_deref_loc_complete;[|constructor].
   eapply deref_loc_value with(ch:=Mint64);[reflexivity|reflexivity|].
   unfold Mem.loadv;rewrite Ptrofs.unsigned_zero.
   rewrite zle_true;[exact LOAD|change(8<=18446744073709551616);lia]. }
 unfold field;cbn[PureEval.pure_lval PureEval.pure_rval].
 rewrite LOOK;repeat rewrite dec_eq_true;rewrite DP,D.
"""
assert old in s;s=s.replace(old,new);p.write_text(s)
