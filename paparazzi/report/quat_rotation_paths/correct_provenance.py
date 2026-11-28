exec(open('paparazzi/report/quat_rotation_paths/stages.py').read().split("if __name__")[0])
r=Run(json.loads((BASE/'prepare-correction-run.json').read_text())['run']);outs={}
for e in ENTRIES:
 C=case(e);p=C/'prepare';b=p/'source/bindings.json';r.capture(b,e+'-old-bindings',area='inputs');r.capture(p/'handoff.json',e+'-old-handoff',area='inputs');r.capture(C/'cbmc/handoff.json',e+'-old-cbmc-handoff',area='inputs')
 d=json.loads(b.read_text());ex=json.loads((p/'extraction.json').read_text());d['original_sources']=[{'path':z['upstream_path'],'sha256':z['upstream_sha256']}for z in ex['slices']];d['extraction']={'path':'prepare/extraction.json','sha256':sha(p/'extraction.json')};d['dependency_original_provenance']=ex['slices'];dump(b,d);outs[e+'-bindings']=b
 paths={x:C/'prepare'/q for x,q in {'source':'source/'+e+'.c','bindings':'source/bindings.json','types':'source/quat_types.h','verification-request':'verification-request.json','extraction':'extraction.json','costs':'report/costs.json'}.items()};hand(e,'prepare','proved',paths)
 d=json.loads((C/'cbmc/handoff.json').read_text());d['provenance_correction']={'run':str(r.folder.relative_to(R)),'reason':'original source path/hash and type/macro provenance added to bindings; compiled C/request/harness/raw result unchanged'}
 for o in d['outputs']:
  if o['role']=='bindings':o['sha256']=sha(b)
 dump(C/'cbmc/handoff.json',d)
r.finish('passed','Added explicit original path/hash/extraction provenance; compilation inputs unchanged.',outs)
dump(P/'prepare-correction-costs.json',{'schema':'five-stage-costs/1','raw_run':str(r.folder.relative_to(R)),'metrics':str((r.folder/'metrics.json').relative_to(R))})
for e in ENTRIES:
 p=case(e)/'prepare/report/costs.json';d=json.loads(p.read_text());d['correction_run_reference']=str(r.folder.relative_to(R));dump(p,d)
 # Bind changed stage costs as current preparation handoff.
 h=case(e)/'prepare/handoff.json';d=json.loads(h.read_text());
 for o in d['outputs']:
  if o['role']=='costs':o['sha256']=sha(p)
 dump(h,d)
