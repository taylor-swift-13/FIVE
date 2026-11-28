
from pathlib import Path
import re
root=Path.cwd();old=root/'paparazzi/models/float_quat_comp_norm_shortest';c=root/'paparazzi/models/float_quat_integrate_fi';s=c/'rocq/support';s.mkdir()
def adapt(text):return text.replace('FiveQuatComp','FiveQuatIntegrate').replace('float_quat_comp_norm_shortest/','float_quat_integrate_fi/')
for name in ['build.py','checker.py','Atomic.v']:
 text=adapt((old/'rocq/support'/name).read_text())
 text=text.replace("CASE=ROOT/'paparazzi/models/float_quat_comp_norm_shortest'","CASE=ROOT/'paparazzi/models/float_quat_integrate_fi'")
 (s/name).write_text(text)
(s/'Memory.v').write_text(adapt((old/'rocq/support/QuatMemory.v').read_text()))
loc=(old/'rocq/support/Locals.v').read_text()
header=loc[:loc.index('Definition decls')]
record=loc[loc.index('Record Locals'):loc.index('Lemma decls_nodup')]
lemmas=loc[loc.index('Lemma locals_frame:'):loc.index('Theorem allocate_locals:')]
free=loc[loc.index('Lemma free_locals:'):loc.index('Print Assumptions allocate_locals.')]
ptr=(old/'rocq/support/Pointers.v').read_text();alloc=ptr[ptr.index('Lemma allocate_vars:'):ptr.index('Theorem allocate_ptrs:')]
fr=(old/'rocq/support/Frame.v').read_text();fresh=fr[fr.index('Lemma frame_fresh_store:'):fr.index('Lemma locals_access:')]
(s/'Locals.v').write_text(adapt(header+record+lemmas+free+alloc+fresh).replace('Import QuatMemory.','Import Memory.'))
t=(old/'rocq/support/ClosureTermination.v').read_text()
oldnames=['f_five_sqrtf','f_float_quat_norm','f_float_quat_normalize','f_float_quat_comp','f_float_quat_wrap_shortest','f_float_quat_comp_norm_shortest']
a=t.index('Definition block_cost');z=t.index('Lemma symbol_cost_binding:',a)
t=t[:a]+r"""Definition block_cost(b:block):nat :=
 if Pos.eqb b(symbol_block FiveQuatComp.Source._float_quat_integrate_fi)then 40000 else 10.
Definition symbol_cost(id:ident):nat :=
 match Genv.find_symbol(Genv.globalenv ast_prog)id with Some b=>block_cost b|None=>0 end.
"""+t[z:]
t=t.replace('['+';'.join('FiveQuatComp.Source.'+n for n in oldnames)+']','[FiveQuatComp.Source.f_float_quat_integrate_fi]')
t=t.replace('as[EQ|[EQ|[EQ|[EQ|[EQ|[EQ|BAD]]]]]]','as[EQ|BAD]')
t=t.replace(' '.join('FiveQuatComp.Source.'+n for n in oldnames),'FiveQuatComp.Source.f_float_quat_integrate_fi')
t=t.replace('Source.f_float_quat_comp_norm_shortest','Source.f_float_quat_integrate_fi').replace('Source._float_quat_comp_norm_shortest','Source._float_quat_integrate_fi')
(s/'ClosureTermination.v').write_text(adapt(t))
template=(root/'paparazzi/models/float_mat_inv_3d/rocq/execution_correspondence/problem/Closure.v').read_text().replace('FivePprzFloatMatInv3d','FiveQuatIntegrate').replace('float_mat_inv_3d','float_quat_integrate_fi')
extra=(old/'rocq/support/Closure.v').read_text();extra=extra[extra.index('Theorem reachable_step_correspondence:'):].replace('QE.','Execution.')
template=template.replace('Theorem source_step_invariant:',r"""Theorem domain_preservation:forall args m,
 Execution.entry args m=Callstate(Internal Source.f_float_quat_integrate_fi)args Kstop m/\SS(Execution.entry args m).
Proof. intros;split;[reflexivity|apply entry_source]. Qed.
Theorem source_step_invariant:""")
(s/'Closure.v').write_text(template+extra)
for name in ['no_error','termination']:
 a=c/'rocq'/name/'attempts/001';a.mkdir(parents=True);(a/'check.py').write_text((old/'rocq'/name/'attempts/001/check.py').read_text())
 if name=='termination':(a/'Proof.v').write_text(adapt((old/'rocq'/name/'attempts/001/Proof.v').read_text()))
print('Case-local generic devices installed.')
