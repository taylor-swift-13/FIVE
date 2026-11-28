#!/usr/bin/env python3
from pathlib import Path
import importlib.util
attempt=Path(__file__).resolve().parent;root=attempt.parents[4]
shared=root/'crazyflie/models/pidReset/rocq/support/replay.py'
spec=importlib.util.spec_from_file_location('pid_reset_replay',shared);module=importlib.util.module_from_spec(spec);spec.loader.exec_module(module)
extra=[root/'crazyflie/models/pidReset/align/model/compcert-manifest.json',root/'crazyflie/models/pidUpdate/align/model/compcert-manifest.json',root/'crazyflie/models/pidReset/prepare/source/pidReset.c',root/'crazyflie/models/pidUpdate/prepare/source/pidUpdate.c',root/'crazyflie/models/pidReset/prepare/source/bindings.json',root/'crazyflie/models/pidUpdate/prepare/source/bindings.json',root/'crazyflie/models/pidReset/prepare/report/evidence/runtime-config.json',attempt/'evidence/inputs/harness.c',attempt/'evidence/inputs/scope.json',attempt/'evidence/inputs/request.json',attempt/'evidence/cbmc-properties.json']
# The installed independent checker is rocqchk; compile workers are rocqworker.
# This wrapper supplies an owned kernel watchdog without changing the frozen shared replay.
import os,signal,threading,time,json
stop=threading.Event();owner={}
def watch_kernel():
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
     if not aa or Path(aa[0]).name!='rocqchk'or not all(x in aa for x in ['FivePIDResetHistoryAttempt001.Proof','FivePIDResetHistoryAttempt001.GoalBinding']):continue
     stat=(f.parent/'stat').read_text().rsplit(')',1)[1].split();ancestor=int(stat[1])
     while ancestor!=os.getpid()and ancestor>1:ancestor=int((Path('/proc')/str(ancestor)/'stat').read_text().rsplit(')',1)[1].split()[1])
     if ancestor==os.getpid():identity=(int(f.parent.name),stat[19]);owner.update({'pid':identity[0],'starttime':identity[1],'executable':'rocqchk'});beg=time.monotonic();break
    except(OSError,ValueError):pass
thread=threading.Thread(target=watch_kernel,daemon=True);thread.start()
try:
 module.main(attempt,root,attempt/'evidence/build-config.json',extra,470)
finally:
 stop.set();thread.join(timeout=2)
 if owner:(attempt/'evidence/replay-kernel-watchdog.json').write_text(json.dumps({'inner_leaf_seconds':3600,'outer_seconds':3900,'owner':owner},indent=2)+'\n')
