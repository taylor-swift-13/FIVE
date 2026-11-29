
from pathlib import Path
root=Path.cwd();d=root/'paparazzi/models/float_rmat_reorthogonalize/rocq/support';d.mkdir()
prev=root/'paparazzi/models/float_quat_of_rmat/rocq/support'
rep=lambda s:s.replace('float_quat_of_rmat','float_rmat_reorthogonalize').replace('FiveQuatOfRmat','FiveRmatReorth').replace('QuatMemory','Memory')
q=(prev/'QuatMemory.v').read_text();a=q.index('Record Frame');b=q.index('Record QMemory')
head=r"""From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Errors Maps Integers Floats AST Values Memory Memdata Events Ctypes Cop Csyntax Csyntaxdefs Csem Cexec.
From FiveRmatReorth Require Import Source Execution.
Import ListNotations. Local Open Scope Z_scope.
Definition base:=Ptrofs.unsigned.
Definition offset(p:ptrofs)(i:nat):=base p+4*Z.of_nat i.
"""
(d/'Memory.v').write_text(head+q[a:b])
for fn in ['Matrix.v','Locals.v','Atomic.v','CallAssign.v','Slots.v','ShortCircuit.v','SoftwareSqrt.v','build.py','checker.py']:(d/fn).write_text(rep((prev/fn).read_text()))
q=Path('paparazzi/models/float_quat_derivative_lagrange/rocq/support/ClosureTermination.v').read_text()
q=q.replace('float_quat_derivative_lagrange','float_rmat_reorthogonalize').replace('FiveQuatLagrange','FiveRmatReorth').replace('float_quat_norm','renorm_factor').replace('then 100000 else','then 400000 else').replace('then 20000 else','then 40000 else')
(d/'ClosureTermination.v').write_text(q)
q=rep((prev/'Closure.v').read_text());q=q.replace('QS.f_five_sqrtf;QS.f_float_rmat_reorthogonalize','QS.f_five_sqrtf;QS.f_renorm_factor;QS.f_float_rmat_reorthogonalize').replace('as[EQ|[EQ|BAD]]','as[EQ|[EQ|[EQ|BAD]]]').replace('QS.f_five_sqrtf QS.f_float_rmat_reorthogonalize','QS.f_five_sqrtf QS.f_renorm_factor QS.f_float_rmat_reorthogonalize')
(d/'Closure.v').write_text(q)
for name in ['no_error','termination']:
 at=d.parent/name/'attempts/001';at.mkdir(parents=True);(at/'evidence').mkdir()
 source=root/'paparazzi/models/float_quat_of_rmat/rocq'/name/'attempts/001'
 (at/'check.py').write_text(rep((source/'check.py').read_text()))
 if name=='termination':(at/'Proof.v').write_text(rep((source/'Proof.v').read_text()))
