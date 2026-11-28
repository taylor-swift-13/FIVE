#!/usr/bin/env python3
from pathlib import Path
import argparse,datetime,hashlib,json,os,shutil,sys,tempfile
root=Path(__file__).resolve().parents[7]
attempt=Path(__file__).resolve().parent
case=root/'crazyflie/models/pidUpdate'
sys.path.insert(0,str(root/'scripts'))
from five_telemetry import Run
ap=argparse.ArgumentParser();ap.add_argument('--run',required=True);args=ap.parse_args();run=Run(args.run)
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
inputs={
 'shared/verification/Obligations.v':root/'shared/verification/Obligations.v',
 'semantics/WeightedTermination.v':root/'paparazzi/relations/guidance_mode/support/semantics/WeightedTermination.v',
 'target/TargetTermination.v':root/'paparazzi/relations/pid_position_translation/attempts/002/safety/TargetTermination.v',
 'model/Source.v':case/'align/model/Source.v','model/Execution.v':case/'align/model/Execution.v',
 'proof/Spec.v':case/'rocq/termination/problem/Spec.v','proof/Proof.v':attempt/'Proof.v','proof/GoalBinding.v':attempt/'GoalBinding.v'}
index={'schema':'five-proof-inputs/1','dependency_sha256':{str(p.relative_to(root)):sha(p) for key,p in inputs.items() if key!='proof/GoalBinding.v'},'semantic_dependencies':json.loads((case/'align/model/compcert-manifest.json').read_text())['semantic_dependencies']}
index['dependency_sha256'].update({str((case/'prepare/source'/n).relative_to(root)):sha(case/'prepare/source'/n) for n in ['pidUpdate.c','bindings.json','math.h','pid.h','filter.h','num.h','autoconf.h']})
(attempt/'inputs.json').write_text(json.dumps(index,indent=2)+'\n')
evidence=attempt/'evidence';receipt={'schema':'five-checker-run/1','status':'running','run':str(run.folder.relative_to(root)),'inputs':[],'commands':[],'theorem_module':'FivePIDTermination.Proof'}
if True:
 b=evidence/'checked'
 for rel,src in inputs.items():
  dst=b/rel;dst.parent.mkdir(parents=True,exist_ok=True);shutil.copyfile(src,dst)
  snap=dst;run.capture(dst,'compiled-'+rel.replace('/','-'),area='inputs')
  receipt['inputs'].append({'source':str(src.relative_to(root)),'path':rel,'sha256':sha(src),'snapshot':str(snap.relative_to(root))})
 flags=['-Q',str(b/'shared'),'FiveShared','-Q',str(b/'semantics'),'FiveGuidanceSemantics','-Q',str(b/'target'),'FivePIDTerminationSupport','-Q',str(b/'model'),'FiveCrazyfliePID','-Q',str(b/'proof'),'FivePIDTermination']
 def command(argv,label):
  try:run.command(argv,label,300)
  finally:
   q=run.read('run.json')['commands'][-1];receipt['commands'].append(q)
   if q['status']!='passed':receipt['status']='failed'
   (evidence/'checker-run.json').write_text(json.dumps(receipt,indent=2)+'\n')
 for rel in inputs:command(['rocq','compile',*flags,str(b/rel)],'compile-'+Path(rel).stem)
 command(['rocq','check','-silent',*flags,'FivePIDTermination.Proof'],'independent-proof-kernel-check')
 command(['rocq','check','-silent',*flags,'FivePIDTermination.GoalBinding'],'independent-goal-kernel-check')
 receipt['status']='passed';(evidence/'checker-run.json').write_text(json.dumps(receipt,indent=2)+'\n')
 print('Full Csem all-successor termination checked independently, with exactGoalBinding.')
