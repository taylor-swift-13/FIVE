
from pathlib import Path
p=Path('paparazzi/models/float_rmat_integrate_fi/rocq/support/MainExpressions.v');s=p.read_text().replace('rewrite LV,RV;unfold commit;rewrite CAST.',r"""rewrite LV,RV;unfold commit.
   change((match sem_cast v(typeof(rhs i))tfloat m with
    |Some vc=>match Cexec.do_assign_loc QE.ge PureDenotation.quiet_world tfloat m exp(Ptrofs.repr(4*Z.of_nat i))Full vc with
    |Some(_,_,mm,vv)=>Some(vv,mm)|None=>None end|None=>None end)=Some(Vsingle x,mf)).
   rewrite CAST.""");p.write_text(s)
