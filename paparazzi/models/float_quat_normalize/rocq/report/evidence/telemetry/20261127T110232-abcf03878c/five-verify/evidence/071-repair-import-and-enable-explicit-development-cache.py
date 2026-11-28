
from pathlib import Path
r=Path('/home/yangfp/five');sup=r/'paparazzi/models/float_quat_normalize/rocq/support'
p=sup/'SoftwareSqrt.v';p.write_text(p.read_text().replace('FunctionEntry.access_preserved','BigstepSupport.access_preserved'))
p=sup/'build.py';s=p.read_text()
s=s.replace("'PprzTrigRelationSupport':'paparazzi/relations/trig_plain_compressed_12/support'}","'PprzTrigRelationSupport':'paparazzi/relations/trig_plain_compressed_12/support',\n'PprzTrigInitSupport':'paparazzi/relations/trig_plain_compressed_12/init_support',\n'FiveStabEulerSupport':'paparazzi/models/stab_sp_to_eulers_i/rocq/support'}")
old=""" for row in rows:
  run.command(['/home/yangfp/.opam/five/bin/rocq','compile',*flags,str(ROOT/row['snapshot'])],'compile-'+str(work.name)+'-'+row['module'],timeout=240,cwd=ROOT)
"""
new=""" reused=[];compiled=[]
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
   run.command(['/home/yangfp/.opam/five/bin/rocq','compile',*flags,str(dst)],'compile-'+str(work.name)+'-'+q,timeout=240,cwd=ROOT)
   compiled.append(q)
 (work/'development-cache.json').write_text(json.dumps({'scope':'Development only. Final accepted checks must use a fresh non-development tag and recompile every source.','reused':reused,'compiled':compiled},indent=2)+'\\n')
"""
assert old in s;s=s.replace(old,new);p.write_text(s)
print('Corrected imported access predicate. Development reuse is hash-bound; final acceptance remains cold compilation.')
