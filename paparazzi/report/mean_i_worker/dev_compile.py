from pathlib import Path
import re,subprocess,sys
R=Path('/home/yangfp/five');G=R/'paparazzi/relations/guidance_mode/support';C=R/'paparazzi/models/mean_i'
NS={'FiveShared':R/'shared','FiveGuidanceSemantics':G/'semantics','FiveGuidanceAllOrder':G/'allorder','FiveGuidanceAllocation':G/'allocation','FiveGuidanceEntry':G/'entry','FivePaparazziUpdateMedianFilterFSupport':R/'paparazzi/models/update_median_filter_f/rocq/support','PaparazziMeanI':C/'align/model','MeanISupport':C/'rocq/support','MeanINoError':C/'rocq/no_error/problem','MeanITermination':C/'rocq/termination/problem'}
flags=[]
for n,q in NS.items():flags+=['-Q',str(q),n]
done=set()
def visit(p):
 if p in done:return
 text=re.sub(r'\(\*.*?\*\)','',p.read_text(),flags=re.S)
 for prefix,mods in re.findall(r'From\s+([A-Za-z0-9_.]+)\s+Require\s+(?:Import|Export)\s+([^.]*)\.',text):
  for mod in mods.split():
   full=prefix+'.'+mod;matches=[n for n in NS if full.startswith(n+'.')]
   if matches:
    n=max(matches,key=len);visit((NS[n]/full[len(n)+1:].replace('.','/')).with_suffix('.v'))
 done.add(p)
 vo=p.with_suffix('.vo')
 if '--all' in sys.argv or not vo.exists() or vo.stat().st_mtime<p.stat().st_mtime:
  print('COMPILE',p,flush=True);subprocess.run(['rocq','compile',*flags,str(p)],check=True)
for name in [x for x in sys.argv[1:]if not x.startswith('--')]:visit(R/name)
