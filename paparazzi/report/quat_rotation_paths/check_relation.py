exec(open('paparazzi/report/quat_rotation_paths/stages.py').read().split("if __name__")[0])
import importlib.util
spec=importlib.util.spec_from_file_location('quat_evidence',P/'evidence_tools.py');t=importlib.util.module_from_spec(spec);spec.loader.exec_module(t)
A=R/'paparazzi/relations/quat_rotation_paths/attempts/001';ns='FiveQuatRotation';mp=json.loads((P/'mappings.json').read_text());mods={ns+'.Proof':str((A/'Proof.v').relative_to(R))}
for e,n in zip(ENTRIES,NAMES):
 for kind,suffix in [('no_error','NoError'),('cbmc_recheck','Recheck')]:mods[n+suffix+'.Proof']=str((case(e)/'rocq'/kind/'attempts/001/Proof.v').relative_to(R))
goals=[{'requested_goal':g,'theorem':ns+'.Proof.'+theorem,'type':ns+'.Spec.'+ty}for g,theorem,ty in [('unit original Csem protocol and bytes','unit_protocol_witness','UnitWitness'),('exact original CBMC trace replay','actual_cbmc_trace_replayed','ActualTraceWitness'),('candidate1 universal equality refuted','candidate1_refuted','Refutation'),('all original 300 successful properties','all_original_300_proved','Independent300'),('unit original assertion Csem false','unit_assertion_false','UnitAssertionFalse'),('actual trace original assertion Csem false','actual_assertion_replayed','ActualAssertionFalse')]]
gate=[]
for e in ENTRIES:
 C=case(e);gate.extend([str((C/p).relative_to(R))for p in ['prepare/source/'+e+'.c','prepare/source/quat_types.h','align/model/Source.v','align/model/Execution.v']])
cfg={'root':str(R),'attempt':str(A.relative_to(R)),'namespace':ns,'mappings':mp,'modules':mods,'imports':[ns+'.Spec',ns+'.Proof'],'goal_bindings':goals,'extra_inputs':[str((P/'runtime-configuration.json').relative_to(R)),str((P/'cbmc/harness.c').relative_to(R)),str((P/'cbmc/counterexample-trace.json').relative_to(R))]+[str((case(e)/p).relative_to(R))for e in ENTRIES for p in ['prepare/source/bindings.json','align/request.json','align/model/compcert-manifest.json']],'gate_inputs':gate,'build':'_build/quat-rotation-ultra/relation-checked-002','timeout':600}
dump(A/'check-config.json',cfg)
(A/'check.py').write_text('''from pathlib import Path
import importlib.util,json
here=Path(__file__).resolve().parent
root=here.parents[4]
spec=importlib.util.spec_from_file_location("checker",root/"paparazzi/report/quat_rotation_paths/evidence_tools.py")
m=importlib.util.module_from_spec(spec);spec.loader.exec_module(m)
print(m.check(json.loads((here/"check-config.json").read_text())))
''')
print(t.check(cfg,record_run=json.loads((BASE/'resume-run.json').read_text())['run']),flush=True)
