#!/usr/bin/env python3
"""Rebuild the frozen local source closure and independently check termination."""
from pathlib import Path
import argparse, hashlib, json, os, shutil, subprocess, sys, tempfile

ROOT=Path(__file__).resolve().parents[7]
ATTEMPT=Path(__file__).resolve().parent
def sha(p):return hashlib.sha256(Path(p).read_bytes()).hexdigest()
def main():
 parser=argparse.ArgumentParser(description=__doc__)
 parser.add_argument('--run',type=Path)
 parser.add_argument('--build',type=Path)
 parser.add_argument('--receipt',type=Path)
 args=parser.parse_args()
 cfg=json.loads((ATTEMPT/'evidence/build-configuration.json').read_text())
 index=json.loads((ATTEMPT/'inputs.json').read_text())
 for rel,expected in index['dependency_sha256'].items():
  if sha(ROOT/rel)!=expected:raise RuntimeError('Input changed: '+rel)
 for name,expected in index['semantic_dependencies'].items():
  if sha(name)!=expected:raise RuntimeError('Semantic dependency changed: '+name)
 temp=None
 if args.build:
  build=args.build.resolve();build.mkdir(parents=True,exist_ok=True)
  if any(build.iterdir()):raise RuntimeError('Fresh checker build directory is not empty: '+str(build))
 else:
  temp=tempfile.TemporaryDirectory(prefix='five-stab-termination-');build=Path(temp.name)
 run=None
 if args.run:
  sys.path.insert(0,str(ROOT/'scripts'))
  from five_telemetry import Run
  run=Run(args.run)
 flags=[]
 for row in cfg['loadpaths']:
  directory=build/row['directory'];directory.mkdir(parents=True,exist_ok=True)
  flags+=['-Q',str(directory),row['namespace']]
 snapshots={}
 for row in cfg['sources']:
  source=ROOT/row['path'];target=build/row['path'];target.parent.mkdir(parents=True,exist_ok=True)
  shutil.copyfile(source,target)
  snapshots[row['path']]={'path':str(target),'sha256':sha(target),'module':row['module']}
  if run:run.capture(target,'checked-source-'+row['module'],area='inputs')
 commands=[]
 def execute(argv,label):
  if run:
   rec=run.command(argv,label,timeout=300,cwd=ROOT);commands.append(rec['id'])
   print(rec['id'],rec['status'],flush=True)
   return rec['id']
  subprocess.run(argv,cwd=ROOT,check=True)
  return None
 for row in cfg['sources']:
  execute(['rocq','compile',*flags,str(build/row['path'])],'cold-compile-'+row['module'])
 proof_kernel=execute(['rocq','check','-silent',*flags,cfg['proof_module']],'independent-termination-kernel')
 certificate_kernel=execute(['rocq','check','-silent',*flags,cfg['certificate_module']],'independent-termination-certificate-kernel')
 result={'schema':'five-source-closure-check/1','status':'passed','build':str(build),'sources':snapshots,
  'commands':commands,'proof_kernel_command_id':proof_kernel,'certificate_kernel_command_id':certificate_kernel,
  'proof_module':cfg['proof_module'],'certificate_module':cfg['certificate_module']}
 if args.receipt:
  args.receipt.parent.mkdir(parents=True,exist_ok=True);args.receipt.write_text(json.dumps(result,indent=2)+'\n')
 print('Fresh source closure compiled; exact generated termination goal independently kernel-checked.',flush=True)
 if temp:temp.cleanup()
if __name__=='__main__':main()
