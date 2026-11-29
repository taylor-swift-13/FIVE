
from pathlib import Path
import re
root=Path.cwd();c=root/'paparazzi/models/float_quat_of_rmat';d=c/'rocq/support';d.mkdir()
prev=root/'paparazzi/models/float_quat_derivative_lagrange/rocq/support'
repl=lambda s:s.replace('float_quat_derivative_lagrange','float_quat_of_rmat').replace('FiveQuatLagrange','FiveQuatOfRmat')
for fn in ['QuatMemory.v','SoftwareSqrt.v','Atomic.v','CallAssign.v','ClosureTermination.v','Closure.v','build.py','checker.py']:
 source=prev/fn if (prev/fn).exists()else root/'paparazzi/models/float_quat_comp_norm_shortest/rocq/support'/fn
 (d/fn).write_text(repl(source.read_text()))
(d/'Locals.v').write_text(repl((prev/'Allocation.v').read_text()))
p=d/'ClosureTermination.v';s=p.read_text()
s=re.sub(r' if Pos.eqb b\(symbol_block FiveQuatOfRmat.Source._float_quat_norm\) then \d+ else\n','',s)
s=s.replace(';FiveQuatOfRmat.Source.f_float_quat_norm','').replace(' FiveQuatOfRmat.Source.f_float_quat_norm','').replace('as[EQ|[EQ|[EQ|BAD]]]','as[EQ|[EQ|BAD]]').replace('then 100000 else','then 200000 else')
p.write_text(s)
p=d/'Closure.v';s=p.read_text().replace(';QS.f_float_quat_norm','').replace(' QS.f_float_quat_norm','').replace('as[EQ|[EQ|[EQ|BAD]]]','as[EQ|[EQ|BAD]]')
a=s.index('Definition signatures:');b=s.index('Lemma compatible_call:',a)
s=s[:a]+'Definition signatures:list(list type*type):=[([tfloat],tfloat)].\n'+s[b:]
s=s.replace('destruct TYPES as[EQ|[EQ|[EQ|[EQ|BAD]]]]','destruct TYPES as[EQ|BAD]')
p.write_text(s)
old=(root/'paparazzi/models/float_quat_normalize/rocq/support/Body.v').read_text();a=old.index('Definition local_slot(');b=old.index('Lemma norm_pure_call:',a)
head=r"""From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Maps Integers Floats AST Values Memory Events Globalenvs Ctypes Cop Csyntax Csyntaxdefs Csem Cexec Cstrategy.
From PprzTrigRelationSupport Require Import Total PureEval.
From FiveQuatOfRmatProof Require Import QuatMemory Atomic.
Module QS:=FiveQuatOfRmat.Source.
Module QE:=FiveQuatOfRmat.Execution.
"""
(d/'Slots.v').write_text(head+old[a:b])
for name in ['no_error','termination']:
 at=c/'rocq'/name/'attempts/001';at.mkdir(parents=True);(at/'evidence').mkdir()
 source=root/'paparazzi/models/float_quat_derivative_lagrange/rocq'/name/'attempts/001'
 (at/'check.py').write_text(repl((source/'check.py').read_text()))
 if name=='termination':(at/'Proof.v').write_text(repl((source/'Proof.v').read_text()))
