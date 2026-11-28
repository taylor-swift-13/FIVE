#!/usr/bin/env python3
from pathlib import Path
import sys,json,hashlib,shutil,os
attempt=Path(__file__).resolve().parent
root=attempt.parents[6]
case=attempt.parents[3]
sys.path.insert(0,str(root/'scripts'))
from five_telemetry import Run
if '--run' not in sys.argv: raise SystemExit('Pass --run RUN_DIR for measured compilation and kernel check.')
run=Run(sys.argv[sys.argv.index('--run')+1])
idx=json.loads((attempt/'inputs.json').read_text())
for p,h in idx['dependency_sha256'].items():
 if hashlib.sha256((root/p).read_bytes()).hexdigest()!=h: raise SystemExit('Changed input: '+p)
seq=1
while (attempt/f'evidence/checked-{seq:03}').exists(): seq+=1
build=attempt/f'evidence/checked-{seq:03}';build.mkdir(parents=True)
model=build/'model';spec=build/'spec';shared=build/'shared';proof=build/'proof'
spec2=build/'term_spec'
for p in [model,spec,spec2,shared,proof]:p.mkdir()
for n in ['Source.v','Execution.v','proof/Precondition.v','proof/Obligations.v']:
 p=model/n;p.parent.mkdir(parents=True,exist_ok=True);shutil.copyfile(case/'align/model'/n,p)
shutil.copyfile(case/'rocq/no_error/problem/Spec.v',spec/'Spec.v')
shutil.copyfile(case/'rocq/termination/problem/Spec.v',spec2/'Spec.v')
shutil.copyfile(root/'shared/verification/Obligations.v',shared/'Obligations.v')
shutil.copyfile(attempt/'Proof.v',proof/'Proof.v')
flags=['-Q',str(model),'FiveKalmanSpeed','-Q',str(spec),'FiveKalmanNoError','-Q',str(shared),'FiveShared.verification','-Q',str(spec2),'FiveKalmanTermination','-Q',str(proof),'FiveKalmanTerminationAttempt']
os.environ['PATH']='/home/yangfp/.opam/five/bin:'+os.environ.get('PATH','')
order=[shared/'Obligations.v',model/'Source.v',model/'Execution.v',model/'proof/Precondition.v',model/'proof/Obligations.v',spec/'Spec.v',spec2/'Spec.v',proof/'Proof.v']
for p in order: run.command(['rocq','compile',*flags,str(p)],'termination-002-'+p.stem,timeout=180)
run.command(['rocq','check','-silent',*flags,'FiveKalmanTerminationAttempt.Proof'],'termination-002-independent-kernel',timeout=180)
print('Local atomic-external Acc lemmas kernel checked; requested entry termination Goal remains unproved.')
