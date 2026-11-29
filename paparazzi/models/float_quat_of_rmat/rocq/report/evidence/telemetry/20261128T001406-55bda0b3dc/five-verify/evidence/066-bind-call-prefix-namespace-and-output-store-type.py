
from pathlib import Path
d=Path('paparazzi/models/float_quat_of_rmat/rocq/support')
p=d/'CallAssign.v';p.write_text(p.read_text().replace('FiveQuatComp','FiveQuatOfRmat'))
p=d/'Expressions.v';s=p.read_text();a=s.index('Theorem output_assignment_total')
head=s[:a];tail=s[a:]
tail=tail.replace('   cbv[Cexec.do_assign_loc',r"""   change((match Cexec.do_assign_loc QE.ge PureDenotation.quiet_world tfloat m qb
    (Ptrofs.add qp(Ptrofs.repr(4*Z.of_nat i)))Full(Vsingle x)with
    |Some(_,_,mm,v)=>Some(v,mm)|None=>None end)=Some(Vsingle x,mf)).
   cbv[Cexec.do_assign_loc""")
p.write_text(head+tail)
