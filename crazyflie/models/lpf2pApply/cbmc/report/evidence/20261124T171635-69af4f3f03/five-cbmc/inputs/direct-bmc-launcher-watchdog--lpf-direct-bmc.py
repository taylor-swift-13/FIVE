import os,pathlib,sys,threading,time,signal,json
root=pathlib.Path('/home/yangfp/five');os.chdir(root);sys.path.insert(0,str(root/'scripts'));from five_telemetry import Run
r=Run(pathlib.Path('/tmp/lpf2p-cbmc-run').read_text());args=[str(root/'.tools/cbmc/usr/bin/cbmc'),'crazyflie/models/lpf2pApply/prepare/source/lpf2pApply.c','crazyflie/models/lpf2pApply/cbmc/harness.c','-I','crazyflie/models/lpf2pApply/prepare/source','--function','main','--64','--little-endian','--no-library','--bounds-check','--pointer-check','--pointer-overflow-check','--div-by-zero-check','--float-overflow-check','--nan-check','--signed-overflow-check','--unwinding-assertions','--unwind','64','--trace','--json-ui']
stop=threading.Event();events=[];owner=os.getpid()
def proc(pid):
 try:
  p=pathlib.Path('/proc')/str(pid);stat=(p/'stat').read_text().rsplit(')',1)[1].split();return int(stat[1]),stat[19],(p/'cmdline').read_bytes().split(b'\0')[:-1]
 except (OSError,ValueError):return None
def owned(pid):
 for _ in range(12):
  x=proc(pid)
  if x is None:return False
  pid=x[0]
  if pid==owner:return True
  if pid<2:return False
 return False
def monitor():
 bound=None;start=None
 while not stop.wait(.1):
  if bound is None:
   for p in pathlib.Path('/proc').iterdir():
    if not p.name.isdigit():continue
    pid=int(p.name);x=proc(pid)
    if x and x[2]==[v.encode()for v in args]and owned(pid):bound=(pid,x[1]);start=time.monotonic();events.append({'bound_pid':pid,'starttime':x[1]});break
  else:
   x=proc(bound[0])
   if x is None or x[1]!=bound[1]:events.append({'worker_exited':True});return
   if time.monotonic()-start>=1800:
    events.append({'inner_timeout_seconds':1800,'pid':bound[0]});os.kill(bound[0],signal.SIGTERM)
    if not stop.wait(2):
     x=proc(bound[0])
     if x and x[1]==bound[1]:os.kill(bound[0],signal.SIGKILL)
    return
thread=threading.Thread(target=monitor,daemon=True);thread.start()
try:print(r.command(args,'traditional-lpf2p-bmc',timeout=2100))
finally:
 stop.set();thread.join();(r.folder/'evidence/watchdog.json').write_text(json.dumps({'policy':'Direct original-C CBMC argv; GNU time outside exact owned leaf watchdog; inner1800/outer2100. Exit/starttime change stops monitor.','events':events},indent=2)+'\n')
