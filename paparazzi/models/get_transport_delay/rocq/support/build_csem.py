#!/usr/bin/env python3
from pathlib import Path
import sys
ROOT=Path(__file__).resolve().parents[5]
sys.path.insert(0,str(ROOT/'scripts'))
from five_telemetry import Run
CASE=ROOT/'paparazzi/models/get_transport_delay'
G=ROOT/'paparazzi/relations/guidance_mode/support'
N={'FiveShared':ROOT/'shared','FiveGuidanceSemantics':G/'semantics','FiveGuidanceAllOrder':G/'allorder','FiveGuidanceAllocation':G/'allocation','FiveGuidanceEntry':G/'entry','FivePaparazziGetTransportDelay':CASE/'align/model','FivePaparazziGetTransportDelaySupport':CASE/'rocq/support','FivePaparazziUpdateMedianFilterF':ROOT/'paparazzi/models/update_median_filter_f/align/model','FivePaparazziUpdateMedianFilterFSupport':ROOT/'paparazzi/models/update_median_filter_f/rocq/support'}
for family,label in [('no_error','NoError'),('termination','Termination')]:
 N['GetTransportDelay'+label]=CASE/'rocq'/family/'problem'
 N['GetTransportDelay'+label+'Attempt002']=CASE/'rocq'/family/'attempts/002'
flags=[]
for n,p in N.items(): flags+=['-Q',str(p),n]
run=Run(Path(sys.argv[1]))
for name in sys.argv[2:]:
 p=CASE/'rocq/support'/name
 run.command(['rocq','compile',*flags,str(p)],'debug-'+p.stem,timeout=180,cwd=ROOT)
