#!/usr/bin/env python3
"""Case-local strict replay and transparent current-input publication."""
from pathlib import Path
import argparse,importlib.util,json,os,shutil,signal,subprocess,sys,tempfile,threading,time

def setup(root):
 sys.path.insert(0,str(root/'scripts'))
 spec=importlib.util.spec_from_file_location('reset_case_tools',root/'paparazzi/report/quat_rotation_paths/evidence_tools.py');h=importlib.util.module_from_spec(spec);spec.loader.exec_module(h)
 return h

def publish(root,attempt,run,rows,extra,bindings,imports,certificate,compile_id,kernel_id,note):
 from five_telemetry import sha
 rel=lambda p:str(Path(p).relative_to(root));problem=attempt.parents[1]/'problem';namespace=bindings[0]['theorem'].rsplit('.',2)[0]
 dependencies={x['snapshot']:x['sha256']for x in rows}
 index={'schema':'five-proof-inputs/1','dependency_sha256':{**{x['source']:x['sha256']for x in rows},**{rel(x):sha(x)for x in extra}},'semantic_dependencies':{k:v for x in extra if x.name in ('manifest.json','compcert-manifest.json')for k,v in json.loads(x.read_text()).get('semantic_dependencies',{}).items()}}
 (attempt/'inputs.json').write_text(json.dumps(index,indent=2)+'\n')
 proof=next(x['snapshot']for x in rows if x['source']==rel(attempt/'Proof.v'))
 common={'kind':'rocq-kernel-check','run':rel(run.folder),'command_id':kernel_id,'theorems':[x['theorem']for x in bindings],'statement_artifacts':[proof],'dependency_sha256':dependencies,'indexing_note':note}
 (attempt/'evidence/kernel-evidence.json').write_text(json.dumps(common,indent=2)+'\n')
 certmod=namespace+'.GoalBinding';cr={**common,'theorems':[certmod+'.goal_'+str(i)for i in range(len(bindings))],'statement_artifacts':[rel(certificate)],'dependency_sha256':{**dependencies,rel(certificate):sha(certificate)}}
 (attempt/'evidence/certificate-kernel-evidence.json').write_text(json.dumps(cr,indent=2)+'\n')
 validation={'schema':'five-proof-validation/1','index':{'path':rel(attempt/'inputs.json'),'sha256':sha(attempt/'inputs.json')},'inputs':[{'path':x['source'],'sha256':x['sha256'],'snapshot':x['snapshot']}for x in rows]+[{'path':rel(x),'sha256':sha(x)}for x in extra],'kernel_evidence':rel(attempt/'evidence/kernel-evidence.json'),'goal_bindings':bindings,'certificate':{'path':rel(certificate),'sha256':sha(certificate),'module':certmod,'imports':imports,'run':rel(run.folder),'compile_command_id':compile_id,'kernel_command_id':kernel_id,'kernel_evidence':rel(attempt/'evidence/certificate-kernel-evidence.json')}}
 (attempt/'evidence/goal-validation.json').write_text(json.dumps(validation,indent=2)+'\n')
 goals=[x['requested_goal']for x in bindings];status={'schema':'five-proof-problem/1','status':'proved','active_attempt':'../attempts/001','specification':'Spec.v','requested_goals':goals};(problem/'status.json').write_text(json.dumps(status,indent=2)+'\n')
 actual=json.loads((problem/'status.json').read_text());assert actual==status
 return problem

def main(attempt,root,config_path,extra_paths,count):
 h=setup(root)
 from five_telemetry import Run,sha
 from example_proof_gate import certificate_source,validate_current
 parser=argparse.ArgumentParser();parser.add_argument('--record-run');parser.add_argument('--show-policy',action='store_true');args=parser.parse_args()
 if args.show_policy:
  print(json.dumps({'direct_tool_argv':True,'inner_owned_leaf_seconds':3600,'outer_telemetry_seconds':3900,'identity':'exact source/module argv, descendant PID and starttime; monitor cleaned on every outcome'}));return
 conf=json.loads(config_path.read_text());binding_doc=json.loads((attempt/'evidence/exact-bindings.json').read_text());bindings=binding_doc['bindings'];imports=binding_doc['imports'];namespace=bindings[0]['theorem'].rsplit('.',2)[0]
 assert len(bindings)==count and len({x['requested_goal']for x in bindings})==count
 order=h.dependency_order(root,conf['mappings'],conf.get('modules',{}),imports)
 run=Run(args.record_run)if args.record_run else None
 temporary=None
 if run:assert run.read('run.json')['status']=='running';build=run.folder/'evidence/checked'
 else:temporary=tempfile.TemporaryDirectory(prefix='pid-reset-replay-');build=Path(temporary.name)
 flags=[]
 for ns in conf['mappings']:
  path=build/ns;path.mkdir(parents=True,exist_ok=True);flags+=['-Q',str(path),ns]
 rows=[]
 for module,source in order:
  ns=max((x for x in conf['mappings']if module.startswith(x+'.')),key=len);dst=build/ns/(module[len(ns)+1:].replace('.','/')+'.v');dst.parent.mkdir(parents=True,exist_ok=True)
  if dst.exists():assert sha(dst)==sha(source)
  else:shutil.copyfile(source,dst)
  rows.append({'module':module,'source':str(source.relative_to(root)),'snapshot':str(dst.relative_to(root))if run else str(dst),'sha256':sha(source)})
  if run:run.capture(dst,'compiled-'+module,'inputs')
 certificate=attempt/'GoalBinding.v';expected=certificate_source(imports,bindings)
 if certificate.exists():assert certificate.read_text()==expected
 else:certificate.write_text(expected)
 certdst=build/namespace/'GoalBinding.v';shutil.copyfile(certificate,certdst)
 if run:run.capture(certdst,'compiled-exact-GoalBinding','inputs')
 extra=list(dict.fromkeys([attempt/'check.py',Path(__file__).resolve(),config_path,attempt/'evidence/exact-bindings.json',*extra_paths]))
 if run:
  for i,path in enumerate(extra):run.capture(path,'context-'+str(i),'inputs')
 receipt={'schema':'five-checker-run/1','status':'running','inputs':rows,'commands':[],'policy':{'inner_owned_leaf_seconds':3600,'outer_telemetry_seconds':3900}}
 def command(argv,label):
  if not run:subprocess.run(argv,cwd=root,check=True);return
  stop=threading.Event();owner={}
  def watch():
   identity=None;beg=time.monotonic()
   while not stop.wait(.1):
    if identity:
     pid,start=identity
     try:
      stat=(Path('/proc')/str(pid)/'stat').read_text().rsplit(')',1)[1].split()
      if stat[19]!=start:return
      if time.monotonic()-beg>=3600:os.kill(pid,signal.SIGTERM);owner['terminated_owned_leaf']=pid;return
     except(FileNotFoundError,ProcessLookupError):return
    else:
     for f in Path('/proc').glob('[0-9]*/cmdline'):
      try:
       aa=[x.decode()for x in f.read_bytes().split(b'\0')if x]
       if not aa or 'rocqworker'not in aa[0]:continue
       if not all(x in aa for x in argv[2:]if x.endswith('.v')or x.endswith('.Proof')or x.endswith('.GoalBinding')):continue
       stat=(f.parent/'stat').read_text().rsplit(')',1)[1].split();ancestor=int(stat[1])
       while ancestor!=os.getpid()and ancestor>1:ancestor=int((Path('/proc')/str(ancestor)/'stat').read_text().rsplit(')',1)[1].split()[1])
       if ancestor==os.getpid():identity=(int(f.parent.name),stat[19]);owner.update({'pid':identity[0],'starttime':identity[1]});beg=time.monotonic();break
      except(OSError,ValueError):pass
  thread=threading.Thread(target=watch,daemon=True);thread.start()
  try:return run.command(argv,label,timeout=3900,cwd=root)
  finally:
   stop.set();thread.join(timeout=2);record=run.read('run.json')['commands'][-1];receipt['commands'].append({**record,'owned_leaf_watchdog':owner});(attempt/'evidence/checker-run.json').write_text(json.dumps(receipt,indent=2)+'\n')
 try:
  for row in rows:command(['/home/yangfp/.opam/five/bin/rocq','compile',*flags,str(root/row['snapshot'])if run else row['snapshot']],'compile-'+row['module'])
  cc=command(['/home/yangfp/.opam/five/bin/rocq','compile',*flags,str(certdst)],'compile-exact-GoalBinding')
  kc=command(['/home/yangfp/.opam/five/bin/rocq','check','-silent',*flags,namespace+'.Proof',namespace+'.GoalBinding'],'independent-kernel-all'+str(count))
  if not run:print('Fresh exact goal closure independently passed',count);return
  for row in rows:assert sha(root/row['source'])==row['sha256']and sha(root/row['snapshot'])==row['sha256']
  publish(root,attempt,run,rows,extra,bindings,imports,certdst,cc['id'],kc['id'],'Fresh snapshots captured before each actual strict replay compilation.')
  receipt['status']='passed';(attempt/'evidence/checker-run.json').write_text(json.dumps(receipt,indent=2)+'\n')
  run.finish('passed','Full current closure, all exact requested goals and independent kernel passed.',{'proof':attempt/'Proof.v','certificate':certdst})
  problem=attempt.parents[1]/'problem';actual=json.loads((problem/'status.json').read_text());assert actual['status']=='proved'and len(actual['requested_goals'])==count;validate_current(root,problem,attempt,actual)
  (attempt/'evidence/validation-result.json').write_text(json.dumps({'status':'passed','actual_status':actual,'validator':'example_proof_gate.validate_current'},indent=2)+'\n')
 except BaseException as err:
  if run and run.read('run.json')['status']=='running':run.finish('failed','Strict replay failed; actual logs retained. '+str(err),{'checker':attempt/'check.py'})
  raise
 finally:
  if temporary:temporary.cleanup()
