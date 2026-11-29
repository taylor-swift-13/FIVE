from pathlib import Path
import re,json,hashlib,shutil,sys
ROOT=next(p for p in Path(__file__).resolve().parents if (p/'scripts/five_telemetry.py').is_file())
CASE=ROOT/'paparazzi/models/variance_f'
MAPPINGS={
'FivePaparazziUpdateMedianFilterFSupport':'paparazzi/models/update_median_filter_f/rocq/support',
'FiveVarianceRefutation':'paparazzi/models/variance_f/rocq/zero_variance_refutation/problem',
'FiveVarianceRefutationAttempt001':'paparazzi/models/variance_f/rocq/zero_variance_refutation/attempts/001',
'FiveVariance':'paparazzi/models/variance_f/align/model',
'FiveVarianceProof':'paparazzi/models/variance_f/rocq/support',
'FiveVarianceNoError':'paparazzi/models/variance_f/rocq/no_error/problem',
'FiveVarianceTermination':'paparazzi/models/variance_f/rocq/termination/problem',
'FiveVarianceNoErrorAttempt001':'paparazzi/models/variance_f/rocq/no_error/attempts/001',
'FiveVarianceTerminationAttempt001':'paparazzi/models/variance_f/rocq/termination/attempts/001',
'FivePIDTerminationSupport':'paparazzi/relations/pid_position_translation/attempts/002/safety',
'FiveShared':'shared',
'FiveGuidanceSemantics':'paparazzi/relations/guidance_mode/support/semantics',
'FiveGuidanceAllOrder':'paparazzi/relations/guidance_mode/support/allorder',
'FiveGuidanceSoftwareProof':'paparazzi/relations/guidance_mode/support/software',
'FiveGuidanceEntry':'paparazzi/relations/guidance_mode/support/entry',
'FiveGuidanceAllocation':'paparazzi/relations/guidance_mode/support/allocation',
'FiveGhSpeed':'paparazzi/models/gh_update_ref_from_speed_sp/align/model',
'FiveGhAccel':'paparazzi/models/gh_update_ref_from_accel_sp/align/model',
'FivePaparazziState':'paparazzi/relations/parameter_order/support',
'PprzTrigRelationSupport':'paparazzi/relations/trig_plain_compressed_12/support',
'PprzTrigInitSupport':'paparazzi/relations/trig_plain_compressed_12/init_support',
'FiveStabEulerSupport':'paparazzi/models/stab_sp_to_eulers_i/rocq/support'}
def sha(p):return hashlib.sha256(Path(p).read_bytes()).hexdigest()
def imports(p):
 s=re.sub(r'\(\*.*?\*\)','',p.read_text(),flags=re.S);rows=[]
 for prefix,names in re.findall(r'From\s+([\w.]+)\s+Require\s+(?:Import\s+|Export\s+)?([\w.\s]+?)\.',s):rows.extend(prefix+'.'+n for n in names.split())
 s=re.sub(r'From\s+[\w.]+\s+Require\s+(?:Import\s+|Export\s+)?[\w.\s]+?\.','',s)
 for names in re.findall(r'Require\s+(?:Import\s+|Export\s+)?([\w.\s]+?)\.(?=\s|$)',s):rows.extend(names.split())
 return rows
def graph(targets):
 order=[];visiting=set();done=set()
 def visit(q):
  if q in done:return
  ns=q.split('.')[0]
  if ns not in MAPPINGS:
   if ns.startswith(('Five','Pprz')):raise ValueError('Unknown local namespace '+q)
   return
  if q in visiting:raise ValueError('Cycle '+q)
  visiting.add(q);p=ROOT/MAPPINGS[ns]/(q[len(ns)+1:].replace('.','/')+'.v')
  if not p.is_file():raise FileNotFoundError(str(p))
  for dep in imports(p):visit(dep)
  visiting.remove(q);done.add(q);order.append((q,p))
 for q in targets:visit(q)
 return order
def build(run,targets,tag='development',kernel=False):
 base=CASE/'rocq/report/evidence'/tag;base.mkdir(parents=True,exist_ok=True)
 n=len(list(base.iterdir()))+1;work=base/f'{n:03d}';work.mkdir()
 order=graph(targets);flags=[]
 for ns in MAPPINGS:
  d=work/ns;d.mkdir(exist_ok=True);flags+=['-Q',str(d),ns]
 rows=[]
 for q,p in order:
  dst=work/(q.replace('.','/')+'.v');dst.parent.mkdir(parents=True,exist_ok=True);shutil.copyfile(p,dst)
  rows.append({'module':q,'path':str(p.relative_to(ROOT)),'sha256':sha(p),'snapshot':str(dst.relative_to(ROOT))})
 (work/'sources.json').write_text(json.dumps({'files':rows},indent=2)+'\n')
 reused=[];compiled=[]
 for row in rows:
  if tag!='development':run.capture(ROOT/row['snapshot'],tag+'-'+work.name+'-'+row['module'],area='inputs')
 for row in rows:
  q=row['module'];dst=ROOT/row['snapshot'];cached=None
  if tag=='development':
   required={qq:sha(pp) for qq,pp in graph([q])}
   for previous in sorted(base.iterdir(),reverse=True):
    if previous==work or not (previous/'sources.json').exists():continue
    oldrows=json.loads((previous/'sources.json').read_text())['files']
    oldmap={x['module']:x for x in oldrows}
    if all(qq in oldmap and oldmap[qq]['sha256']==hh for qq,hh in required.items()):
     oldvo=previous/(q.replace('.','/')+'.vo')
     if oldvo.is_file():cached=oldvo;break
  if cached is not None:
   shutil.copy2(cached,dst.with_suffix('.vo'));reused.append({'module':q,'cached_vo':str(cached.relative_to(ROOT)),'sha256':sha(cached)})
  else:
   run.command(['/home/yangfp/.opam/five/bin/rocq','compile','-time',*flags,str(dst)],'compile-'+str(work.name)+'-'+q,timeout=240,cwd=ROOT)
   compiled.append(q)
 (work/'development-cache.json').write_text(json.dumps({'scope':'Development only. Final accepted checks must use a fresh non-development tag and recompile every source.','reused':reused,'compiled':compiled},indent=2)+'\n')
 if kernel:run.command(['/home/yangfp/.opam/five/bin/rocq','check','-silent',*flags,*targets],'kernel-'+work.name,timeout=240,cwd=ROOT)
 print(json.dumps({'build':str(work),'modules':len(rows),'targets':targets,'compiled':True}))
 return work,flags,rows
