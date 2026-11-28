#!/usr/bin/env python3
"""Fresh original-Csem closure, exact goals, independent kernel and actual status read-back."""
from pathlib import Path
import argparse,hashlib,importlib.util,json,os,shutil,signal,subprocess,sys,tempfile,threading,time
attempt=Path(__file__).resolve().parent;root=attempt.parents[4];problem=attempt.parents[1]/'problem'
sys.path.insert(0,str(root/'scripts'))
from five_telemetry import Run,sha
from example_proof_gate import certificate_source,validate_current
p=argparse.ArgumentParser();p.add_argument('--record-run');p.add_argument('--show-policy',action='store_true');args=p.parse_args()
if args.show_policy:
 print(json.dumps({'direct_tool_argv':True,'inner_owned_rocq_leaf_timeout_seconds':1800,'outer_telemetry_timeout_seconds':2100,'owner':'descendant of checker PID; exact source/module argv plus PID/starttime; exits on disappearance/reuse; monitor cleaned on all outcomes'},indent=2));sys.exit(0)
config=json.loads((attempt/'evidence/build-config.json').read_text())
spec=importlib.util.spec_from_file_location('matrix_evidence_tools',root/'paparazzi/report/quat_rotation_paths/evidence_tools.py');h=importlib.util.module_from_spec(spec);spec.loader.exec_module(h)
bindings=json.loads((attempt/'evidence/exact-bindings.json').read_text());raw=json.loads((attempt/'evidence/cbmc-properties.json').read_text())
goals=[x['requested_goal']for x in bindings]
assert len(goals)==209 and len(set(goals))==209 and goals[:8]==['Nonvacuity','DisjointCall','AliasedCall','NoError','Termination','RuntimeMath','CopyObservation','Counterexample']
assert goals[8:]==[x['property']for x in raw['properties']] and sum(x['status']=='FAILURE'for x in raw['properties'])==1
assert next(x['property']for x in raw['properties']if x['status']=='FAILURE')=='main.assertion.6'
assert sha(problem/'Spec.v')=='f47120bea2a69b1b2bd275f9c656b248526f0beca04e8b5796c6c7c593695435'
request=json.loads((attempt/'evidence/inputs/request.json').read_text());assert sha(attempt/'evidence/inputs/request.json')==raw['request_sha256']
for n,d in request['input_sha256'].items():assert sha(root/n)==d,n
manifest_path=root/request['model_manifest']['path'];assert sha(manifest_path)==request['model_manifest']['sha256'];manifest=json.loads(manifest_path.read_text())
for row in [manifest['source'],*manifest['files'].values()]:assert sha(root/row['path'])==row['sha256'],row['path']
for n,d in manifest['semantic_dependencies'].items():assert sha(root/n)==d,n
imports=['FiveMatrixInplace.Spec','FiveMatrixInplaceAttempt001.Proof'];order=h.dependency_order(root,config['mappings'],config['modules'],imports)
run=Run(args.record_run)if args.record_run else None
if run:assert run.read('run.json')['status']=='running'
temporary=None
if run:build=run.folder/'evidence/checked'
else:temporary=tempfile.TemporaryDirectory(prefix='matrix-inplace-current-');build=Path(temporary.name)
flags=[]
for ns in config['mappings']:
 directory=build/ns;directory.mkdir(parents=True,exist_ok=True);flags+=['-Q',str(directory),ns]
rows=[]
for mod,source in order:
 ns=max((x for x in config['mappings']if mod.startswith(x+'.')),key=len);snapshot=(build/ns/(mod[len(ns)+1:].replace('.','/')+'.v'));snapshot.parent.mkdir(parents=True,exist_ok=True)
 if snapshot.exists():assert sha(snapshot)==sha(source),'snapshot mutation'
 else:shutil.copyfile(source,snapshot)
 rows.append({'module':mod,'source':str(source.relative_to(root)),'snapshot':str(snapshot.relative_to(root))if run else str(snapshot),'sha256':sha(source)})
 if run:run.capture(snapshot,'compiled-'+mod,'inputs')
cert=attempt/'GoalBinding.v';expected=certificate_source(imports,bindings)
if cert.exists():assert cert.read_text()==expected
else:cert.write_text(expected)
cert_snapshot=build/'FiveMatrixInplaceAttempt001/GoalBinding.v';shutil.copyfile(cert,cert_snapshot)
if run:run.capture(cert_snapshot,'compiled-exact-GoalBinding','inputs')
extra=[attempt/'check.py',attempt/'evidence/build-config.json',attempt/'evidence/exact-bindings.json',attempt/'evidence/cbmc-properties.json',attempt/'evidence/inputs/harness.c',attempt/'evidence/inputs/scope.json',attempt/'evidence/inputs/request.json',attempt/'evidence/runtime-config.json',manifest_path,root/manifest['source']['path'],root/'paparazzi/models/float_mat_inv_2d/prepare/source/bindings.json']
if run:
 for i,path in enumerate(extra):run.capture(path,'context-'+str(i),'inputs')
receipt={'schema':'five-checker-run/1','status':'running','inputs':rows,'policy':{'inner_owned_leaf_seconds':1800,'outer_seconds':2100},'commands':[]}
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
     if time.monotonic()-beg>=1800:os.kill(pid,signal.SIGTERM);owner['terminated_owned_leaf']=pid;return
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
 try:return run.command(argv,label,timeout=2100,cwd=root)
 finally:
  stop.set();thread.join(timeout=2)
  record=run.read('run.json')['commands'][-1];receipt['commands'].append({**record,'owned_leaf_watchdog':owner});(attempt/'evidence/checker-run.json').write_text(json.dumps(receipt,indent=2)+'\n')
try:
 for row in rows:command(['/home/yangfp/.opam/five/bin/rocq','compile',*flags,str(root/row['snapshot'])if run else row['snapshot']],'compile-'+row['module'])
 cc=command(['/home/yangfp/.opam/five/bin/rocq','compile',*flags,str(cert_snapshot)],'compile-exact-GoalBinding')
 kc=command(['/home/yangfp/.opam/five/bin/rocq','check','-silent',*flags,'FiveMatrixInplaceAttempt001.Proof','FiveMatrixInplaceAttempt001.GoalBinding'],'independent-kernel-all209')
 receipt['status']='passed';(attempt/'evidence/checker-run.json').write_text(json.dumps(receipt,indent=2)+'\n')
 if not run:print('Fresh closure,209 exact goals and independent kernel passed');sys.exit(0)
 for row in rows:assert sha(root/row['source'])==row['sha256'] and sha(root/row['snapshot'])==row['sha256']
 rel=lambda p:str(Path(p).relative_to(root))
 index={'schema':'five-proof-inputs/1','dependency_sha256':{**{x['source']:x['sha256']for x in rows},**{rel(x):sha(x)for x in extra}},'semantic_dependencies':manifest['semantic_dependencies']};(attempt/'inputs.json').write_text(json.dumps(index,indent=2)+'\n')
 common={'kind':'rocq-kernel-check','run':rel(run.folder),'command_id':kc['id'],'theorems':[x['theorem']for x in bindings],'statement_artifacts':[next(x['snapshot']for x in rows if x['module']=='FiveMatrixInplaceAttempt001.Proof')],'dependency_sha256':{x['snapshot']:x['sha256']for x in rows}}
 (attempt/'evidence/kernel-evidence.json').write_text(json.dumps(common,indent=2)+'\n')
 cr={**common,'theorems':['FiveMatrixInplaceAttempt001.GoalBinding.goal_'+str(i)for i in range(209)],'statement_artifacts':[rel(cert_snapshot)],'dependency_sha256':{**common['dependency_sha256'],rel(cert_snapshot):sha(cert_snapshot)}};(attempt/'evidence/certificate-kernel-evidence.json').write_text(json.dumps(cr,indent=2)+'\n')
 validation={'schema':'five-proof-validation/1','index':{'path':rel(attempt/'inputs.json'),'sha256':sha(attempt/'inputs.json')},'inputs':[{'path':x['source'],'sha256':x['sha256'],'snapshot':x['snapshot']}for x in rows]+[{'path':rel(x),'sha256':sha(x)}for x in extra],'kernel_evidence':rel(attempt/'evidence/kernel-evidence.json'),'goal_bindings':bindings,'certificate':{'path':rel(cert_snapshot),'sha256':sha(cert_snapshot),'module':'FiveMatrixInplaceAttempt001.GoalBinding','imports':imports,'run':rel(run.folder),'compile_command_id':cc['id'],'kernel_command_id':kc['id'],'kernel_evidence':rel(attempt/'evidence/certificate-kernel-evidence.json')}}
 (attempt/'evidence/goal-validation.json').write_text(json.dumps(validation,indent=2)+'\n')
 run.finish('passed','All209 exact requested goals independently kernel-checked, including complete original-Csem alias counterexample and200 proved/one refuted actual current CBMC IDs.',{'proof':attempt/'Proof.v','certificate':cert_snapshot,'kernel':attempt/'evidence/kernel-evidence.json'})
 status={'schema':'five-proof-problem/1','status':'proved','active_attempt':'../attempts/001','specification':'Spec.v','requested_goals':goals};status_path=problem/'status.json';status_path.write_text(json.dumps(status,indent=2)+'\n');actual=json.loads(status_path.read_text());assert actual['status']=='proved'and actual['requested_goals']==goals and len(actual['requested_goals'])==209;validate_current(root,problem,attempt,actual)
 (attempt/'evidence/validation-result.json').write_text(json.dumps({'status':'passed','validator':'example_proof_gate.validate_current','actual_status':'proved','requested_goals':goals},indent=2)+'\n')
 audit=subprocess.run([sys.executable,str(root/'scripts/audit-costs.py'),'--run',str(run.folder)],capture_output=True,text=True);(attempt/'evidence/current-cost-audit.txt').write_text(audit.stdout+audit.stderr)
 print('Actual status read-back proved209; exact gate passed; independent kernel',kc['id'],'cost audit',audit.returncode)
except BaseException as err:
 if run and run.read('run.json')['status']=='running':run.finish('failed','Strict current check failed; actual logs/input snapshots retained. '+str(err),{'checker':attempt/'check.py'})
 raise
finally:
 if temporary:temporary.cleanup()
