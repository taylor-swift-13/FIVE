from pathlib import Path
p=Path('/home/yangfp/five/paparazzi/models/float_quat_tilt_twist/rocq/support/Cells.v')
p.write_text(p.read_text().replace('cbv[Cexec.do_assign_loc tfloat','change((match Cexec.do_assign_loc QE.ge PureDenotation.quiet_world tfloat m b p Full(Vsingle x)with\n |Some(_,_,mm,v)=>Some(v,mm)|None=>None end)=Some(Vsingle x,mf)).\n   cbv[Cexec.do_assign_loc tfloat'))
