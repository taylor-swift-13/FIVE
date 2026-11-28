#!/usr/bin/env python3
"""Strict selected C-configuration compilation and independent check; stock library remains a separate historical question."""
from pathlib import Path
import argparse,importlib.util,json,shutil,sys,threading,time,os,signal
attempt=Path(__file__).resolve().parent;root=attempt.parents[4]
sys.path.insert(0,str(root/'scripts'))
from five_telemetry import Run,sha
spec=importlib.util.spec_from_file_location('complete_reset_tools',root/'paparazzi/report/quat_rotation_paths/evidence_tools.py');h=importlib.util.module_from_spec(spec);spec.loader.exec_module(h)
p=argparse.ArgumentParser();p.add_argument('--record-run',required=True);p.add_argument('--resume',action='store_true');p.add_argument('--module',action='append');p.add_argument('--kernel',action='store_true');p.add_argument('--fresh',action='store_true');args=p.parse_args();run=Run(args.record_run)
conf=json.loads((attempt/'evidence/build-config.json').read_text());mods=args.module or ['FivePIDCompleteResetAttempt003.Proof', 'FivePIDCompleteResetAttempt003.GoalBinding', 'FiveClosedFilterSafetyAttempt001.Proof', 'FiveClosedFilterSafetyAttempt001.GoalBinding', 'FiveClosedFilterTerminationAttempt001.Proof', 'FiveClosedFilterTerminationAttempt001.GoalBinding'];order=h.dependency_order(root,conf['mappings'],conf.get('modules',{}),mods)
build=run.folder/'evidence/checked';flags=[]
for ns in conf['mappings']:
 (build/ns).mkdir(parents=True,exist_ok=True);flags+=['-Q',str(build/ns),ns]
rows=[];reused=[];prior={}
for receipt_name in ['crazyflie/relations/pid_complete_reset/attempts/002/evidence/checker-run.json','crazyflie/relations/pid_complete_reset/attempts/001/evidence/checker-run.json','crazyflie/relations/pid_filtered_real_roundoff/attempts/001/evidence/checker-run.json','crazyflie/relations/pid_reset_filter_history/attempts/001/evidence/checker-run.json']:
 receipt=root/receipt_name
 for row in json.loads(receipt.read_text()).get('inputs',[]):
  snap=root/row['snapshot']
  if snap.is_file()and snap.with_suffix('.vo').is_file()and sha(snap)==row['sha256']:
   prior[row['module']]=(snap,row['sha256'],receipt_name,sha(receipt))
previous_rows={}
if(attempt/'evidence/checker-run.json').exists():previous_rows={x['module']:x['sha256']for x in json.loads((attempt/'evidence/checker-run.json').read_text()).get('inputs',[])}
def command(argv,label):
 stop=threading.Event();owner={}
 def watch():
  began=None;identity=None
  while not stop.wait(.2):
   if identity:
    pid,birth=identity
    try:
     stat=(Path('/proc')/str(pid)/'stat').read_text().rsplit(')',1)[1].split()
     if stat[19]!=birth:return
     if time.monotonic()-began>=1800:os.kill(pid,signal.SIGTERM);owner['terminated']=pid;return
    except(OSError,ProcessLookupError):return
   else:
    for pp in Path('/proc').glob('[0-9]*/cmdline'):
     try:
      aa=[x.decode()for x in pp.read_bytes().split(b'\0')if x]
      if not aa or Path(aa[0]).name not in ['rocqworker','rocqchk'] or argv[-1]not in aa:continue
      st=(pp.parent/'stat').read_text().rsplit(')',1)[1].split();q=int(st[1])
      while q>1 and q!=os.getpid():q=int((Path('/proc')/str(q)/'stat').read_text().rsplit(')',1)[1].split()[1])
      if q==os.getpid():identity=(int(pp.parent.name),st[19]);began=time.monotonic();owner.update({'pid':identity[0],'starttime':identity[1]});break
     except(OSError,ValueError):pass
 th=threading.Thread(target=watch,daemon=True);th.start()
 try:return run.command(argv,label,timeout=2100,cwd=root)
 finally:stop.set();th.join(timeout=1)
for mod,src in order:
 ns=max((x for x in conf['mappings']if mod.startswith(x+'.')),key=len);dst=build/ns/(mod[len(ns)+1:].replace('.','/')+'.v');dst.parent.mkdir(parents=True,exist_ok=True)
 if dst.exists()and sha(dst)!=sha(src):
  old=attempt/'evidence/failed-sources'/sha(dst)/mod.replace('.','/');old=old.with_suffix('.v');old.parent.mkdir(parents=True,exist_ok=True);shutil.copyfile(dst,old)
 shutil.copyfile(src,dst);row={'module':mod,'source':str(src.relative_to(root)),'snapshot':str(dst.relative_to(root)),'sha256':sha(src)};rows.append(row)
 if not args.fresh and mod in prior and prior[mod][1]==sha(src)and not mod.startswith(('FivePIDCompleteResetBound','FivePIDCompleteResetAttempt003','FiveCrazyflieFilterResetC')):
  snap,digest,receipt,receipt_sha=prior[mod];shutil.copyfile(snap.with_suffix('.vo'),dst.with_suffix('.vo'))
  run.capture(dst,'reused-source-'+mod+'-'+digest[:12],'inputs');run.capture(dst.with_suffix('.vo'),'reused-object-'+mod,'inputs')
  reused.append({'module':mod,'source_sha256':digest,'prior_compilation_receipt':receipt,'receipt_sha256':receipt_sha,'prior_snapshot':str(snap.relative_to(root)),'vo_sha256':sha(dst.with_suffix('.vo'))});continue
 if not args.resume or not dst.with_suffix('.vo').exists()or previous_rows.get(mod)!=sha(src):
  run.capture(dst,'compiled-'+mod+'-'+sha(dst)[:12],'inputs');command(['/home/yangfp/.opam/five/bin/rocq','compile',*flags,str(dst)],'compile-'+mod)
 else:
  # Resume uses current hashes; previous compile receipts stay in this same actual run.
  commands=run.read('run.json')['commands'];matched=[c for c in commands if c.get('status')=='passed'and c.get('argv',[])[-1:]==[str(dst)] and 'compile'in c.get('argv',[])]
  if not matched:run.capture(dst,'compiled-'+mod+'-'+sha(dst)[:12],'inputs');command(['/home/yangfp/.opam/five/bin/rocq','compile',*flags,str(dst)],'compile-'+mod)
(attempt/'evidence/checker-run.json').write_text(json.dumps({'schema':'five-checker-run/1','status':'compiled-scoped-goals','run':str(run.folder.relative_to(root)),'inputs':rows,'reused_dependencies':reused,'scope':'Actual source protocol join and all-n history independence for the frozen C-math binding without a library/interface premise; no stock libm equivalence claim.'},indent=2)+'\n')
if args.kernel:
 command(['/home/yangfp/.opam/five/bin/rocq','check','-silent',*flags,*mods],'independent-kernel-certified-subgoals')
 print('Independent kernel passed for all selected C-configuration targets; stock libm remains separate and unproved.',flush=True)
