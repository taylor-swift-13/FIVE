
from pathlib import Path
p=Path('paparazzi/models/float_rmat_integrate_fi/rocq/support/Copy.v');s=p.read_text().replace('rewrite LV,RV;unfold commit;cbn[sem_cast classify_cast].',r"""rewrite LV,RV;unfold commit.
       change((match Cexec.do_assign_loc QE.ge PureDenotation.quiet_world mtype m db dp Full(Vptr sb sp)with
        |Some(_,_,mm,vv)=>Some(vv,mm)|None=>None end)=Some(Vptr sb sp,mm)).""");p.write_text(s)
