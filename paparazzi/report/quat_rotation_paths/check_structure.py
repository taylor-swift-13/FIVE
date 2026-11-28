exec(open('paparazzi/report/quat_rotation_paths/stages.py').read().split("if __name__")[0])
import importlib.util
spec=importlib.util.spec_from_file_location('quat_evidence',P/'evidence_tools.py');t=importlib.util.module_from_spec(spec);spec.loader.exec_module(t)
mp=json.loads((P/'mappings.json').read_text());mods={}
for e,n in zip(ENTRIES,NAMES):
 for k,suffix in [('termination','Termination'),('execution_correspondence','Correspondence')]:
  mods[n+suffix+'.Proof']=str((case(e)/'rocq'/k/'attempts/001/Proof.v').relative_to(R))
items=[('domain_preservation','domain_preservation_goal'),('floating_point_correspondence','floating_point_correspondence_goal'),('machine_integer_correspondence','machine_integer_correspondence_goal'),('memory_access_correspondence','memory_access_correspondence_goal'),('control_and_exhaustion_correspondence','control_and_exhaustion_correspondence_goal'),('normal_result_and_memory_correspondence','normal_result_and_memory_correspondence_goal'),('invalid_operation_correspondence','invalid_operation_correspondence_goal'),('whole_execution_correspondence','whole_execution_correspondence_goal')]
for e,n in zip(ENTRIES,NAMES):
 for k,suffix in [('termination','Termination'),('execution_correspondence','Correspondence')]:
  A=case(e)/'rocq'/k/'attempts/001';ns=n+suffix;goals=[{'requested_goal':g,'theorem':ns+'.Proof.'+g,'type':ns+'.Spec.'+ty}for g,ty in items] if k=='execution_correspondence' else [{'requested_goal':'Termination','theorem':ns+'.Proof.termination_proved','type':ns+'.Spec.Termination'}]
  cfg={'root':str(R),'attempt':str(A.relative_to(R)),'namespace':ns,'mappings':mp,'modules':mods,'imports':[ns+'.Spec',ns+'.Proof'],'goal_bindings':goals,'extra_inputs':[str((case(e)/'prepare/source/bindings.json').relative_to(R)),str((case(e)/'align/request.json').relative_to(R)),str((P/'runtime-configuration.json').relative_to(R))],'gate_inputs':[str((case(e)/'prepare/source'/(e+'.c')).relative_to(R)),str((case(e)/'align/model/Source.v').relative_to(R)),str((case(e)/'align/model/Execution.v').relative_to(R))],'build':'_build/quat-rotation-ultra/structural-checked-001'}
  dump(A/'check-config.json',cfg)
  (A/'check.py').write_text('''from pathlib import Path
import importlib.util,json
here=Path(__file__).resolve().parent
root=here.parents[6]
spec=importlib.util.spec_from_file_location("checker",root/"paparazzi/report/quat_rotation_paths/evidence_tools.py")
m=importlib.util.module_from_spec(spec);spec.loader.exec_module(m)
print(m.check(json.loads((here/"check-config.json").read_text())))
''')
  print(e,k,t.check(cfg,record_run=json.loads((BASE/'rocq-run.json').read_text())['run']),flush=True)
