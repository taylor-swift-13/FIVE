#!/usr/bin/env python3
"""Clean source rebuild and exact-goal kernel certificates for get_transport_delay.

Recorded mode writes immutable checked snapshots and canonical single-source
rocq compile/check receipts. Ordinary mode is the reproducible attempt checker.
"""
from pathlib import Path
import argparse,hashlib,json,re,shutil,subprocess,sys,tempfile
from datetime import datetime,timezone

ROOT=Path(__file__).resolve().parents[5]
CASE=ROOT/'paparazzi/models/get_transport_delay'
GUIDANCE=ROOT/'paparazzi/relations/guidance_mode/support'
FAMILIES={
 'no_error':('NoError','generated_no_error_goal'),
 'termination':('Termination','generated_termination_goal')}

def sha(p):return hashlib.sha256(Path(p).read_bytes()).hexdigest()
def rel(p):return str(Path(p).resolve().relative_to(ROOT))
def dump(p,data):p.parent.mkdir(parents=True,exist_ok=True);p.write_text(json.dumps(data,indent=2)+'\n')
def ns_for(family,attempt=False):
 label=FAMILIES[family][0]
 return 'GetTransportDelay'+label+('Attempt001' if attempt else '')

def main():
 ap=argparse.ArgumentParser();ap.add_argument('--family',choices=[*FAMILIES,'both'],default='both')
 ap.add_argument('--support');ap.add_argument('--list-inputs',action='store_true');ap.add_argument('--resume-work',type=Path);ap.add_argument('--record-run',type=Path);ap.add_argument('--publish',action='store_true');args=ap.parse_args()
 families=[] if args.support else (list(FAMILIES)if args.family=='both'else[args.family])
 if args.publish and(args.record_run is None or families!=list(FAMILIES)):raise SystemExit('Publish both goals from an explicit measured parent run.')
 namespaces={
  'FiveShared':ROOT/'shared',
  'FiveGuidanceSemantics':GUIDANCE/'semantics',
  'FiveGuidanceAllOrder':GUIDANCE/'allorder',
  'FiveGuidanceAllocation':GUIDANCE/'allocation',
  'FiveGuidanceEntry':GUIDANCE/'entry',
  'FivePaparazziGetTransportDelay':CASE/'align/model',
  'FivePaparazziGetTransportDelaySupport':CASE/'rocq/support',
  'FivePaparazziUpdateMedianFilterF':ROOT/'paparazzi/models/update_median_filter_f/align/model',
  'FivePaparazziUpdateMedianFilterFSupport':ROOT/'paparazzi/models/update_median_filter_f/rocq/support'}
 for family in FAMILIES:
  namespaces[ns_for(family)]=CASE/'rocq'/family/'problem'
  namespaces[ns_for(family,True)]=CASE/'rocq'/family/'attempts/001'
 def resolve(module):
  matching=[n for n in namespaces if module==n or module.startswith(n+'.')]
  if not matching:return None
  n=max(matching,key=len);return(namespaces[n]/module[len(n):].strip('.').replace('.','/')).with_suffix('.v')
 def imports(source):
  txt=re.sub(r'\(\*.*?\*\)','',source.read_text(),flags=re.S)
  found=[]
  for prefix,mods in re.findall(r'From\s+([A-Za-z0-9_.]+)\s+Require\s+(?:Import|Export)\s+([^.]*)\.',txt):
   for mod in mods.split():
    q=resolve(prefix+'.'+mod)
    if q is not None:found.append(q)
  for mods in re.findall(r'^[ \t]*Require\s+(?:Import|Export)\s+([A-Za-z0-9_. \t]+)\.[ \t]*$',txt,re.M):
   for mod in mods.split():
    q=resolve(mod)
    if q is not None:found.append(q)
  return found
 closure={};order=[];visiting=set()
 def visit(p):
  if p in closure:return closure[p]
  if not p.is_file():raise FileNotFoundError(p)
  if p in visiting:raise RuntimeError('Cyclic proof imports: '+str(p))
  visiting.add(p);deps=set()
  for dep in imports(p):deps|=visit(dep)
  visiting.remove(p);deps.add(p);closure[p]=deps;order.append(p);return deps
 if args.support:visit(resolve(args.support))
 for family in families:visit(CASE/'rocq'/family/'attempts/001/Proof.v')
 if args.list_inputs:
  print('\n'.join(rel(p)for p in order));return
 tmp=None
 if args.resume_work:
  work=args.resume_work.resolve()
 elif args.record_run:
  stamp=datetime.now(timezone.utc).strftime('%Y%m%dT%H%M%S%f')
  work=CASE/'rocq/report/evidence'/('proof-replay-'+stamp);work.mkdir(parents=True)
 else:
  tmp=tempfile.TemporaryDirectory(prefix='five-get-transport-delay-');work=Path(tmp.name)
 checked=work/'checked';checked.mkdir(exist_ok=bool(args.resume_work))
 for n in namespaces:(checked/n).mkdir(parents=True,exist_ok=True)
 snapshots={}
 for original in order:
  matching=[n for n,q in namespaces.items()if original.is_relative_to(q)]
  n=max(matching,key=lambda x:len(str(namespaces[x])))
  target=checked/n/original.relative_to(namespaces[n]);target.parent.mkdir(parents=True,exist_ok=True)
  if args.resume_work:
   assert target.is_file()and sha(original)==sha(target),str(original)
  else:shutil.copyfile(original,target)
  snapshots[original]=target
 flags=[]
 for n in namespaces:flags+=['-Q',str(checked/n),n]
 bindings={};certs={}
 for family in families:
  label,theorem=FAMILIES[family];module=ns_for(family,True)+'.Proof'
  binding=[{'requested_goal':'Goal','theorem':module+'.'+theorem,'type':ns_for(family)+'.Spec.Goal'}]
  cert=checked/ns_for(family,True)/'GoalBinding.v';cert.parent.mkdir(parents=True,exist_ok=True)
  imp=[ns_for(family)+'.Spec',module]
  cert_source=(''.join('Require Import '+n+'.\n'for n in imp)+''.join('Definition goal_'+str(i)+' : '+v['type']+' := '+v['theorem']+'.\nPrint Assumptions goal_'+str(i)+'.\n'for i,v in enumerate(binding)))
  if args.resume_work:assert cert.read_text()==cert_source,str(cert)
  else:cert.write_text(cert_source)
  bindings[family]=(binding,imp,module);certs[family]=cert
 run=None
 if args.record_run:
  sys.path.insert(0,str(ROOT/'scripts'));from five_telemetry import Run
  if args.resume_work:
   candidates=list((work/'telemetry').glob('*/five-verify'));assert len(candidates)==1
   run=Run(candidates[0])
  else:run=Run.start(work/'telemetry','five-verify',[('compiled-dep-'+str(i+1),snapshots[p])for i,p in enumerate(order)]+[('GoalBinding-'+f,p)for f,p in certs.items()],{'purpose':'clean full source proof replay; model work measured in parent skill-session','families':families},parent=args.record_run,invocation_kind='tool-workflow')
 def command(argv,label,timeout=180):
  if args.resume_work:
   rows=[c for c in run.read('commands.json')if c['id'].split('-',1)[1]==label]
   assert len(rows)==1 and rows[0]['argv']==argv and rows[0]['status']=='passed'and rows[0]['exit_code']==0,label
   return rows[0]['id']
  if run:
   run.command(argv,label,timeout=timeout,cwd=ROOT);return run.read('commands.json')[-1]['id']
  subprocess.run(argv,cwd=ROOT,check=True,timeout=timeout);return None
 try:
  command(['rocq','--version'],'rocq-version')
  for i,p in enumerate(order):command(['rocq','compile',*flags,str(snapshots[p])],'compile-'+str(i+1)+'-'+p.stem,300)
  if args.support:command(['rocq','check','-silent',*flags,args.support],'kernel-support-'+args.support,300)
  receipts={}
  for family in families:
   binding,imp,module=bindings[family]
   proof_id=command(['rocq','check','-silent',*flags,module],'kernel-'+family,300)
   cert_compile=command(['rocq','compile',*flags,str(certs[family])],'goal-binding-'+family,180)
   cert_module=ns_for(family,True)+'.GoalBinding'
   cert_kernel=command(['rocq','check','-silent',*flags,cert_module],'goal-binding-kernel-'+family,300)
   receipts[family]=(proof_id,cert_compile,cert_kernel,cert_module)
  if run:run.finish('passed','Both exact requested get_transport_delay goals rebuilt and independently kernel checked with deterministic goal bindings.',{})
 except BaseException as err:
  if run:run.finish('failed',str(err),{},missing={'failure':str(err)})
  raise
 if args.publish:
  semantic_base=Path('/home/yangfp/.opam/five/lib/coq/user-contrib/compcert')
  semantic={str(p):sha(p)for name in ['Csem.v','Csyntax.v','Cexec.v','Cstrategy.v','Ctypes.v','Cop.v','Memory.v','Events.v','Floats.v','Archi.v']for p in semantic_base.rglob(name)}
  for family in families:
   attempt=CASE/'rocq'/family/'attempts/001';spec=CASE/'rocq'/family/'problem/Spec.v';proof=attempt/'Proof.v'
   deps=closure[proof];canonical=set(deps)|{attempt/'check.py',Path(__file__).resolve(),CASE/'prepare/source/get_transport_delay.c',CASE/'prepare/source/bindings.json',CASE/'align/model/compcert-manifest.json'}
   index={'schema':'five-proof-inputs/1','dependency_sha256':{rel(p):sha(p)for p in sorted(canonical)},'semantic_dependencies':semantic}
   dump(attempt/'inputs.json',index)
   binding,imp,module=bindings[family];proof_id,cert_compile,cert_kernel,cert_module=receipts[family]
   dep_hash={rel(snapshots[p]):sha(p)for p in sorted(deps)}
   pe=attempt/'evidence/proof-kernel-evidence.json';ce=attempt/'evidence/certificate-kernel-evidence.json'
   common={'kind':'rocq-kernel-check','run':rel(run.folder)}
   dump(pe,{**common,'command_id':proof_id,'theorems':[b['theorem']for b in binding],'statement_artifacts':[rel(snapshots[proof])],'dependency_sha256':dep_hash})
   dump(ce,{**common,'command_id':cert_kernel,'theorems':[cert_module+'.goal_0'],'statement_artifacts':[rel(certs[family])],'dependency_sha256':{**dep_hash,rel(certs[family]):sha(certs[family])}})
   rows=[]
   for p in sorted(canonical):
    row={'path':rel(p),'sha256':sha(p)}
    if p in snapshots:row['snapshot']=rel(snapshots[p])
    rows.append(row)
   dump(attempt/'evidence/goal-validation.json',{'schema':'five-proof-validation/1','index':{'path':rel(attempt/'inputs.json'),'sha256':sha(attempt/'inputs.json')},'inputs':rows,'kernel_evidence':rel(pe),'goal_bindings':binding,'certificate':{'path':rel(certs[family]),'sha256':sha(certs[family]),'module':cert_module,'imports':imp,'run':rel(run.folder),'compile_command_id':cert_compile,'kernel_command_id':cert_kernel,'kernel_evidence':rel(ce)}})
   print(family,rel(attempt/'evidence/goal-validation.json'))
 if tmp:tmp.cleanup()
 print('Rebuilt and independently kernel-checked '+args.support if args.support else 'Rebuilt exact current sources; independently checked original-Csem proof and exact frozen-goal binding.')

if __name__=='__main__':main()
