#!/usr/bin/env python3
from pathlib import Path
import sys,json,hashlib,shutil,os
attempt=Path(__file__).resolve().parent;root=attempt.parents[6]
sys.path.insert(0,str(root/'scripts'))
from five_telemetry import Run
if '--run' not in sys.argv: raise SystemExit('Pass --run RUN_DIR for measured compilation and kernel check.')
run=Run(sys.argv[sys.argv.index('--run')+1]);idx=json.loads((attempt/'inputs.json').read_text())
for p,h in idx['dependency_sha256'].items():
 if hashlib.sha256((root/p).read_bytes()).hexdigest()!=h: raise SystemExit('Changed input: '+p)
seq=1
while (attempt/f'evidence/checked-{seq:03}').exists():seq+=1
build=attempt/f'evidence/checked-{seq:03}';build.mkdir(parents=True)
shutil.copyfile(attempt/'Proof.v',build/'Proof.v')
flags=['-Q',str(build),'FiveKalmanCbmcObservation']
os.environ['PATH']='/home/yangfp/.opam/five/bin:'+os.environ.get('PATH','')
run.command(['rocq','compile',*flags,str(build/'Proof.v')],'recheck-002-observation-compile',timeout=180)
run.command(['rocq','check','-silent',*flags,'FiveKalmanCbmcObservation.Proof'],'recheck-002-observation-kernel',timeout=180)
print('Binary32 observation arithmetic kernel checked; original 551-ID execution recheck remains pending.')
