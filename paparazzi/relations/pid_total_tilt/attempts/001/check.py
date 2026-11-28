#!/usr/bin/env python3
"""Compile fresh immutable source snapshots for the PID total-tilt relation.

Use --baseline while the final entry proof is being authored. Final goal
certificate/publication is a separate, explicit action and never inferred
from a baseline build. Mathematical proof sources are authored by the
separately recorded Sol Ultra workers.
"""
from pathlib import Path
import sys,os,json,hashlib,shutil,importlib.util,argparse
R=next((p for p in Path(__file__).resolve().parents if (p/'scripts/example_proof_gate.py').is_file() and (p/'paparazzi/relations/pid_total_tilt/support/AttitudeInitialMemory.v').is_file()),Path('/home/yangfp/five'));os.chdir(R);sys.path.insert(0,str(R/'scripts'))
from five_telemetry import Run
from example_proof_gate import certificate_source
REL=R/'paparazzi/relations/pid_total_tilt'
def digest(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def relative(p):return str(p.resolve().relative_to(R))
def write(p,x):p.parent.mkdir(parents=True,exist_ok=True);p.write_text(json.dumps(x,indent=2)+'\n')
def configuration():
 p=R/'paparazzi/relations/pid_saturation_placement/attempts/001/check.py'
 s=importlib.util.spec_from_file_location('pid_tilt_existing_build',p);m=importlib.util.module_from_spec(s);s.loader.exec_module(m)
 pairs=m.config();extra=[
 ('paparazzi/relations/pid_total_tilt/support','PidTotalTiltSupport'),
 ('paparazzi/relations/pid_total_tilt/problem','PidTotalTiltProblem'),
 ('paparazzi/relations/pid_total_tilt/attempts/001','PidTotalTiltAttempt001'),
 ('paparazzi/models/stab_sp_to_eulers_i/align/model','PidTiltAttitude'),
 ('paparazzi/models/trig_plain/pprz_itrig_sin/align/model','PprzTrigPlain'),
 ('paparazzi/relations/trig_plain_compressed_12/support','PprzTrigRelationSupport'),
 ('paparazzi/relations/trig_plain_compressed_12/init_support','PprzTrigInitSupport'),
 ('paparazzi/relations/guidance_mode/support/entry','FiveGuidanceEntry')]
 by={n:d for d,n in pairs}
 for d,n in extra:
  if n in by:assert by[n]==d,(n,by[n],d)
  else:pairs.append((d,n));by[n]=d
 m.ATTEMPT=REL/'attempts/001'
 return m,pairs
def baseline_roots():
 return [REL/'support'/n for n in ['PIDReachability.v','PIDGoalBinding.v','ReferenceLimiter.v','AttitudeInitialMemory.v','AttitudeTrig.v']]
def compile_closure(run,roots):
 m,pairs=configuration();run.capture(Path(__file__),'current-checker-'+str(len(run.read('commands.json'))),area='inputs')
 run.capture(R/'paparazzi/relations/pid_saturation_placement/attempts/001/check.py','dependency-enumerator',area='inputs')
 order=m.source_closure(run,pairs,roots)
 base=run.folder/'evidence/current/checked'
 flags=[a for d,n in pairs for a in ('-Q',str(base/d),n)]
 plan=[]
 for p in order:
  dst=base/p.relative_to(R)
  if dst.exists():
   assert digest(dst)==digest(p),('Source changed after snapshot; use a new run',p)
   if dst.with_suffix('.vo').exists():continue
  else:
   dst.parent.mkdir(parents=True,exist_ok=True);shutil.copyfile(p,dst)
   run.capture(dst,'source-'+str(len(run.read('commands.json')))+'-'+p.stem,area='inputs')
  row=run.command(['rocq','compile',*flags,str(dst)],'fresh-'+p.stem,cwd=R,timeout=360)
  print(row['id'],relative(p),flush=True)
  plan.append({'path':relative(p),'snapshot':relative(dst),'sha256':digest(p),'command':row['id']})
 out=run.folder/'evidence/current'/('baseline-build.json' if roots==baseline_roots() else 'current-build.json')
 out.parent.mkdir(parents=True,exist_ok=True)
 out.write_text(json.dumps({'status':'compiled-not-final-acceptance','roots':[relative(p) for p in roots],'closure':[relative(p) for p in order],'compiled_in_this_call':plan},indent=2)+'\n')
 print('CURRENT_CLOSURE',len(order),flush=True)
 return pairs,base,order
def finalize(run,binding_file):
 group=json.loads(binding_file.read_text());bindings=group['bindings'];imports=group['imports']
 status_path=REL/'problem/status.json';status=json.loads(status_path.read_text())
 assert [b['requested_goal'] for b in bindings]==status['requested_goals']
 attempt=REL/'attempts/001';proof=attempt/'Proof.v';spec=REL/'problem/Spec.v'
 pairs,base,order=compile_closure(run,[spec,proof])
 flags=[a for d,n in pairs for a in ('-Q',str(base/d),n)]
 current={relative(p):digest(p) for p in order}
 snapshots={relative(p):relative(base/p.relative_to(R)) for p in order}
 modules=list(dict.fromkeys(b['theorem'].rsplit('.',1)[0] for b in bindings))
 kernel=run.command(['rocq','check','-silent',*flags,*modules],'independent-requested-proof-kernel',cwd=R,timeout=600)
 hashes={snapshots[p]:h for p,h in current.items()}
 receipt=run.folder/'evidence/current/proof-kernel-evidence.json'
 write(receipt,{'kind':'rocq-kernel-check','run':relative(run.folder),'command_id':kernel['id'],'theorems':[b['theorem'] for b in bindings],'statement_artifacts':[snapshots[relative(p)] for p in [spec,proof]],'dependency_sha256':hashes})
 cert=base/attempt.relative_to(R)/'GoalBinding.v';cert.write_text(certificate_source(imports,bindings))
 run.capture(cert,'exact-requested-goal-certificate',area='inputs')
 compile_cmd=run.command(['rocq','compile',*flags,str(cert)],'compile-exact-requested-goals',cwd=R,timeout=360)
 certmod='PidTotalTiltAttempt001.GoalBinding'
 certkernel=run.command(['rocq','check','-silent',*flags,certmod],'independent-exact-goals-kernel',cwd=R,timeout=600)
 certreceipt=run.folder/'evidence/current/certificate-kernel-evidence.json'
 write(certreceipt,{'kind':'rocq-kernel-check','run':relative(run.folder),'command_id':certkernel['id'],'theorems':[certmod+'.goal_'+str(i) for i in range(len(bindings))],'statement_artifacts':[relative(cert)],'dependency_sha256':{**hashes,relative(cert):digest(cert)}})
 m,_=configuration();semantics=m.semantic_dependencies()
 manifest=R/'paparazzi/models/stab_sp_to_eulers_i/align/model/compcert-manifest.json'
 for p,h in json.loads(manifest.read_text())['semantic_dependencies'].items():
  assert Path(p).is_absolute() and digest(Path(p))==h,p
  assert p not in semantics or semantics[p]==h,p
  semantics[p]=h
 extras={relative(Path(__file__)):digest(Path(__file__)),relative(binding_file):digest(binding_file)}
 for p,h in m.model_binding_inputs().items():extras[relative(p)]=h
 extras.update({relative(p):digest(p) for p in [R/'paparazzi/relations/pid_saturation_placement/attempts/001/check.py',m.OLD_CONFIGURATION,manifest]})
 case=R/'paparazzi/models/stab_sp_to_eulers_i'
 for directory,names in [('prepare/source',None),('align',['request.json']),('align/model',['preprocessed.i']),('cbmc',['harness.c','scope.json','results.json','properties.json','command.json'])]:
  files=(case/directory).iterdir() if names is None else [case/directory/n for n in names]
  for p in files:
   if p.is_file():extras[relative(p)]=digest(p)
 for name,h in {**current,**extras}.items():assert digest(R/name)==h,('Source changed during final check',name)
 for name in extras:run.capture(R/name,'binding-'+hashlib.sha256(name.encode()).hexdigest()[:16],area='inputs')
 index=attempt/'provenance.json'
 assert not (attempt/'inputs.json').exists()
 indexed={**current,**extras};write(index,{'schema':'five-proof-inputs/1','dependency_sha256':indexed,'semantic_dependencies':semantics})
 validation=attempt/'evidence/goal-validation.json'
 write(validation,{'schema':'five-proof-validation/1','index':{'path':relative(index),'sha256':digest(index)},'inputs':[{'path':p,'sha256':h,**({'snapshot':snapshots[p]} if p in snapshots else {})} for p,h in sorted(indexed.items())],'kernel_evidence':relative(receipt),'goal_bindings':bindings,'certificate':{'path':relative(cert),'sha256':digest(cert),'module':certmod,'imports':imports,'run':relative(run.folder),'compile_command_id':compile_cmd['id'],'kernel_command_id':certkernel['id'],'kernel_evidence':relative(certreceipt)}})
 status.update({'status':'proved','active_attempt':'../attempts/001','goal_status':{b['requested_goal']:'proved' for b in bindings}});write(status_path,status)
 run.finish('passed','Fresh actual-source closure, requested original-Csem pipeline relation and exact typed-goal independent kernel checks passed.',{'specification':spec,'proof':proof,'current_validation':validation,'proof_kernel':receipt,'certificate_kernel':certreceipt})
 print(json.dumps({'status':'kernel-passed-awaiting-current-validator','run':relative(run.folder),'source_count':len(order),'goals':len(bindings)}))
def main():
 ap=argparse.ArgumentParser(description=__doc__);ap.add_argument('--run',required=True,type=Path);ap.add_argument('--baseline',action='store_true');ap.add_argument('--bindings',type=Path);ap.add_argument('--source',action='append',type=Path);args=ap.parse_args()
 run=Run(args.run.resolve());assert run.read('run.json')['status']=='running'
 if args.baseline:compile_closure(run,baseline_roots())
 elif args.source:compile_closure(run,[p.resolve() for p in args.source])
 elif args.bindings:finalize(run,args.bindings.resolve())
 else:raise SystemExit('Supply --baseline or the frozen exact --bindings file.')
if __name__=='__main__':main()
