
from pathlib import Path
import shutil
root=Path.cwd();c=root/'paparazzi/models/float_quat_derivative_lagrange';a=root/'paparazzi/models/float_quat_comp_norm_shortest/rocq/support';b=root/'paparazzi/models/float_quat_integrate_fi/rocq/support';d=c/'rocq/support';d.mkdir()
def repl(s):return s.replace('float_quat_comp_norm_shortest','float_quat_derivative_lagrange').replace('FiveQuatComp','FiveQuatLagrange').replace('float_quat_integrate_fi','float_quat_derivative_lagrange').replace('FiveQuatIntegrate','FiveQuatLagrange')
for n in ['QuatMemory.v','Locals.v','SoftwareSqrt.v','Norm.v','Atomic.v','Frame.v','ClosureTermination.v','Closure.v']:
 (d/n).write_text(repl((a/n).read_text()).replace('QS._qnorm','QS._c'))
for n in ['build.py','checker.py']:(d/n).write_text(repl((b/n).read_text()).replace('Memory Rates Body','QuatMemory Rates Body'))
s=(d/'ClosureTermination.v').read_text()
for name in ['float_quat_comp','float_quat_wrap_shortest','float_quat_normalize']:
 import re
 s=re.sub(r' if Pos.eqb b\(symbol_block FiveQuatLagrange.Source._'+name+r'\) then \d+ else\n','',s)
 s=s.replace(';FiveQuatLagrange.Source.f_'+name,'')
 s=s.replace(' FiveQuatLagrange.Source.f_'+name,'')
s=s.replace('as[EQ|[EQ|[EQ|[EQ|[EQ|[EQ|BAD]]]]]]','as[EQ|[EQ|[EQ|BAD]]]')
(d/'ClosureTermination.v').write_text(s)
# generic allocate_vars implementation has no entry-specific names
(d/'Allocation.v').write_text(repl((b/'Locals.v').read_text()).replace('Memory','QuatMemory'))
# rates with r pointer name, retaining _q norm device
(d/'Rates.v').write_text(repl((b/'Rates.v').read_text()).replace('Memory','QuatMemory').replace('QS._omega','QS._r'))
# copy checker entrypoints and independent problem obligations
for name in ['no_error','termination']:
 at=c/'rocq'/name/'attempts/001';at.mkdir(parents=True)
 for fn in ['check.py']:
  (at/fn).write_text(repl((root/'paparazzi/models/float_quat_integrate_fi/rocq'/name/'attempts/001'/fn).read_text()))
 (at/'evidence').mkdir()
 if name=='termination':(at/'Proof.v').write_text(repl((root/'paparazzi/models/float_quat_integrate_fi/rocq'/name/'attempts/001/Proof.v').read_text()))
